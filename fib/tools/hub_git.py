#!/usr/bin/env python3
"""Git i pull requests de GitHub per al hub local.

Només biblioteca estàndard. Llegeix l'estat local amb `git`, consulta les PR
obertes de GitHub (amb token opcional) i pot publicar una branca i obrir o
crear una PR. Cap ordre destructiva: no fa merge, no canvia de branca i no
toca fitxers del checkout.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import time
from datetime import datetime
from pathlib import Path
from urllib.error import URLError, HTTPError
from urllib.parse import quote, urlencode
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[2]
PR_CACHE_TTL = 300
PR_ERROR_TTL = 60
GITHUB_REPO_FALLBACK = "Crimson-Star-Games-Hub/FIB"
PROTECTED_BRANCHES = ("main", "master")
TOKEN_FILE = Path.home() / ".config" / "fib-hub" / "github_token"
# Branques que l'usuari ha marcat com a integrades (ja no surten com a
# «sense PR»). És estat local de la màquina, fora del repo.
INTEGRATED_FILE = Path.home() / ".config" / "fib-hub" / "integrated_branches.json"
CONFLICT_CODES = {"UU", "AA", "DD", "AU", "UA", "DU", "UD"}

_PR_CACHE: dict = {"key": None, "ts": 0.0, "value": None}


class GitHubError(RuntimeError):
    pass


# --------------------------------------------------------------- git local
def _run_git(args: list[str], timeout: int = 20, extra_env: dict | None = None):
    env = os.environ.copy()
    env.setdefault("GIT_TERMINAL_PROMPT", "0")
    if extra_env:
        env.update(extra_env)
    try:
        return subprocess.run(
            ["git", "-C", str(ROOT), *args],
            capture_output=True, text=True, timeout=timeout, env=env,
            stdin=subprocess.DEVNULL,
        )
    except Exception as exc:
        return subprocess.CompletedProcess(["git", *args], 1, "", str(exc))


def _git_out(*args: str, timeout: int = 20) -> str:
    return _run_git(list(args), timeout=timeout).stdout.strip()


def _ref_exists(ref: str) -> bool:
    return _run_git(["rev-parse", "--verify", "--quiet", ref]).returncode == 0


def base_ref() -> str:
    for candidate in ("refs/remotes/origin/main", "refs/heads/main",
                      "refs/remotes/origin/master", "refs/heads/master"):
        if _ref_exists(candidate):
            if candidate.startswith("refs/remotes/origin/"):
                return "origin/" + candidate.rsplit("/", 1)[1]
            return candidate.rsplit("/", 1)[1]
    return "origin/main"


def base_name() -> str:
    return base_ref().rsplit("/", 1)[-1]


def _ahead_behind(ref: str, base: str) -> tuple[int | None, int | None]:
    if not (_ref_exists(ref) and _ref_exists(base)):
        return None, None
    res = _run_git(["rev-list", "--left-right", "--count", f"{base}...{ref}"])
    if res.returncode != 0:
        return None, None
    try:
        # `--left-right --count base...ref`: esquerra = només a base (behind),
        # dreta = només a ref (ahead).
        behind, ahead = res.stdout.strip().split()
        return int(ahead), int(behind)
    except Exception:
        return None, None


def _parse_porcelain(status_out: str) -> list[dict]:
    files: list[dict] = []
    for line in status_out.splitlines():
        if len(line) < 4:
            continue
        code = line[:2]
        path = line[3:].strip()
        if " -> " in path:
            path = path.split(" -> ", 1)[1].strip()
        path = path.strip('"')
        files.append({"status": code.strip() or "??", "path": path,
                      "conflict": code in CONFLICT_CODES or "U" in code})
    return files


def _parse_refs(ref_prefix: str) -> dict[str, dict]:
    fmt = "%(refname:short)%00%(objectname:short)%00%(committerdate:iso-strict)%00%(subject)"
    res = _run_git(["for-each-ref", f"--format={fmt}", ref_prefix])
    out: dict[str, dict] = {}
    for line in res.stdout.splitlines():
        parts = line.split("\x00")
        if len(parts) < 4:
            continue
        name, sha, date, subject = parts[0], parts[1], parts[2], parts[3]
        if ref_prefix == "refs/remotes/origin":
            if not name.startswith("origin/") or name == "origin/HEAD":
                continue
            name = name[len("origin/"):]
        if not name:
            continue
        out[name] = {"name": name, "head": sha, "date": date, "subject": subject}
    return out


def _current_branch() -> str:
    branch = _git_out("rev-parse", "--abbrev-ref", "HEAD")
    return branch or "?"


def _branch_head(ref: str) -> str:
    return _git_out("rev-parse", "--short", ref)


def recent_commits(limit: int = 5) -> list[dict]:
    fmt = "%h%x1f%s%x1f%an%x1f%cI"
    res = _run_git(["log", f"-n{int(limit)}", f"--format={fmt}"])
    commits: list[dict] = []
    for line in res.stdout.splitlines():
        parts = line.split("\x1f")
        if len(parts) >= 4:
            commits.append({"short": parts[0], "subject": parts[1],
                            "author": parts[2], "date": parts[3]})
    return commits


# --------------------------------------------------------------- GitHub
def parse_repo_slug(remote_url: str) -> str | None:
    url = (remote_url or "").strip()
    m = re.search(r"github\.com[:/]+([^/\s]+/[^/\s]+?)(?:\.git)?/?$", url)
    if m:
        return m.group(1).strip("/")
    return None


def github_repo() -> str:
    slug = parse_repo_slug(_git_out("remote", "get-url", "origin"))
    return slug or GITHUB_REPO_FALLBACK


def github_token() -> str:
    for name in ("GH_TOKEN", "GITHUB_TOKEN", "HUB_GITHUB_TOKEN"):
        value = os.environ.get(name, "").strip()
        if value:
            return value
    try:
        if TOKEN_FILE.exists():
            return TOKEN_FILE.read_text(encoding="utf-8").strip()
    except Exception:
        pass
    return ""


# ------------------------------------------------- branques integrades (local)
def _read_integrated() -> set[str]:
    try:
        data = json.loads(INTEGRATED_FILE.read_text(encoding="utf-8"))
    except Exception:
        return set()
    if isinstance(data, dict):
        data = data.get("integrated", [])
    if not isinstance(data, list):
        return set()
    return {str(name).strip() for name in data if str(name).strip()}


def _write_integrated(names: set[str]) -> None:
    INTEGRATED_FILE.parent.mkdir(parents=True, exist_ok=True)
    tmp = INTEGRATED_FILE.with_suffix(".tmp")
    tmp.write_text(
        json.dumps({"integrated": sorted(names)}, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    tmp.replace(INTEGRATED_FILE)


def mark_integrated(branch: str, integrated: bool = True) -> dict:
    """Marca o desmarca una branca com a integrada (deixa de comptar com a sense PR)."""
    branch = str(branch or "").strip()
    _valid_branch_name(branch)
    names = _read_integrated()
    if integrated:
        names.add(branch)
    else:
        names.discard(branch)
    _write_integrated(names)
    return {
        "ok": True,
        "branch": branch,
        "integrated": bool(integrated),
        "integrated_branches": sorted(names),
    }


def _api_json(path_or_url: str, method: str = "GET",
              payload: dict | None = None, timeout: int = 6):
    url = path_or_url if path_or_url.startswith("http") else "https://api.github.com" + path_or_url
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "fib-local-hub",
        "X-GitHub-Api-Version": "2022-11-28",
    }
    token = github_token()
    if token:
        headers["Authorization"] = f"Bearer {token}"
    data = None
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json"
    req = Request(url, data=data, headers=headers, method=method)
    try:
        with urlopen(req, timeout=timeout) as resp:
            raw = resp.read().decode("utf-8", errors="replace")
            return (json.loads(raw) if raw.strip() else None), None
    except HTTPError as exc:
        try:
            body = json.loads(exc.read().decode("utf-8", errors="replace"))
            msg = body.get("message") or str(body)
            errors = body.get("errors")
            if errors:
                msg += " — " + json.dumps(errors, ensure_ascii=False)
        except Exception:
            msg = str(exc)
        return None, f"GitHub {exc.code}: {msg}"
    except (URLError, TimeoutError, OSError) as exc:
        return None, f"no s'ha pogut connectar amb GitHub: {exc}"
    except Exception as exc:
        return None, str(exc)


def _ci_state(slug: str, sha: str) -> str:
    data, err = _api_json(f"/repos/{slug}/commits/{sha}/check-runs?per_page=20", timeout=5)
    if err or not isinstance(data, dict):
        return "desconegut"
    runs = data.get("check_runs") or []
    if not runs:
        return "sense"
    failure = {"failure", "cancelled", "timed_out", "action_required", "startup_failure"}
    good = {"success", "neutral", "skipped"}
    if any((r.get("conclusion") or "") in failure for r in runs):
        return "failure"
    if any(r.get("status") != "completed" for r in runs):
        return "pending"
    if all((r.get("conclusion") or "") in good for r in runs):
        return "success"
    return "pending"


def get_open_prs(refresh: bool = False) -> dict:
    """Retorna {ok, error, prs, by_branch} amb memòria cau per no esgotar l'API."""
    slug = github_repo()
    key = (slug, bool(github_token()))
    now = time.monotonic()
    cached = _PR_CACHE.get("value")
    if (not refresh and cached is not None and _PR_CACHE.get("key") == key
            and (now - float(_PR_CACHE.get("ts") or 0)) < (
                PR_CACHE_TTL if cached.get("ok") else PR_ERROR_TTL)):
        return cached
    data, err = _api_json(f"/repos/{slug}/pulls?state=open&per_page=100", timeout=6)
    if err or not isinstance(data, list):
        value = {"ok": False, "error": err or "resposta inesperada de GitHub",
                 "prs": [], "by_branch": {}}
    else:
        prs: list[dict] = []
        by_branch: dict[str, dict] = {}
        for idx, raw in enumerate(data):
            head = raw.get("head") or {}
            base = raw.get("base") or {}
            pr = {
                "number": raw.get("number"),
                "title": raw.get("title") or "",
                "url": raw.get("html_url") or "",
                "draft": bool(raw.get("draft")),
                "head": head.get("ref") or "",
                "head_sha": head.get("sha") or "",
                "base": base.get("ref") or "",
                "author": (raw.get("user") or {}).get("login") or "",
                "updated_at": raw.get("updated_at") or "",
                "created_at": raw.get("created_at") or "",
                "ci": _ci_state(slug, head.get("sha") or "") if idx < 10 else "desconegut",
            }
            prs.append(pr)
            if pr["head"]:
                by_branch[pr["head"]] = pr
        value = {"ok": True, "error": "", "prs": prs, "by_branch": by_branch}
    _PR_CACHE.update({"key": key, "ts": now, "value": value})
    return value


def _github_info() -> dict:
    slug = github_repo()
    return {
        "repo": slug,
        "url": f"https://github.com/{slug}",
        "base": base_name(),
        "token_available": bool(github_token()),
        "token_file": str(TOKEN_FILE),
    }


# --------------------------------------------------------------- estat general
def overview(with_prs: bool = True, refresh: bool = False) -> dict:
    branch = _current_branch()
    base = base_ref()
    base_n = base_name()
    files = _parse_porcelain(_run_git(["status", "--porcelain"]).stdout)
    conflicts = [f for f in files if f["conflict"]]
    ahead, behind = _ahead_behind("HEAD", base)
    pr_info = (get_open_prs(refresh=refresh) if with_prs
               else {"ok": False, "error": "no consultat", "prs": [], "by_branch": {}})
    prs_ok = bool(pr_info.get("ok"))
    pr_by_branch = pr_info.get("by_branch") or {}

    locals_ = _parse_refs("refs/heads")
    remotes_ = _parse_refs("refs/remotes/origin")
    names = set(locals_) | set(remotes_)
    integrated = _read_integrated()
    branches: list[dict] = []
    for name in sorted(names):
        if name in PROTECTED_BRANCHES or name.startswith("backup/") or name == "HEAD":
            continue
        local = locals_.get(name)
        remote = remotes_.get(name)
        ref = f"refs/heads/{name}" if local else f"refs/remotes/origin/{name}"
        b_ahead, b_behind = _ahead_behind(ref, base)
        is_current = name == branch
        if not ((b_ahead or 0) > 0 or is_current):
            continue
        if local and remote:
            res = _run_git(["rev-list", "--count",
                            f"refs/remotes/origin/{name}..refs/heads/{name}"])
            try:
                unpushed = int(res.stdout.strip() or 0)
            except ValueError:
                unpushed = (b_ahead or 0)
        elif local:
            unpushed = b_ahead or 0
        else:
            unpushed = 0
        pr = pr_by_branch.get(name) if prs_ok else None
        rec = local or remote or {}
        is_integrated = name in integrated
        branches.append({
            "name": name,
            "head": (local or remote or {}).get("head") or _branch_head(ref),
            "ahead": b_ahead,
            "behind": b_behind,
            "local": bool(local),
            "remote": bool(remote),
            "unpushed": unpushed,
            "is_current": is_current,
            "last_subject": rec.get("subject") or "",
            "last_date": rec.get("date") or "",
            "pr": pr,
            "integrated": is_integrated,
            "without_pr": bool(prs_ok and (b_ahead or 0) > 0 and pr is None
                               and not is_integrated),
            "pr_unknown": bool((not prs_ok) and (b_ahead or 0) > 0
                               and not is_integrated),
        })
    branches.sort(key=lambda b: (
        0 if b["is_current"] else 1,
        0 if (b["without_pr"] or b["pr_unknown"]) else 1,
        1 if b["integrated"] else 0,
        -(b["ahead"] or 0),
        b["name"].lower(),
    ))
    return {
        "repo": github_repo(),
        "base": base_n,
        "base_ref": base,
        "branch": branch,
        "head": _branch_head("HEAD"),
        "dirty": len(files),
        "files": files,
        "conflicts": conflicts,
        "ahead": ahead,
        "behind": behind,
        "branches": branches,
        "without_pr": sum(1 for b in branches if b["without_pr"]),
        "pr_unknown": sum(1 for b in branches if b["pr_unknown"]),
        "integrated": sum(1 for b in branches if b["integrated"]),
        "open_prs": pr_info.get("prs") or [],
        "prs_ok": prs_ok,
        "prs_error": pr_info.get("error") or "",
        "github": _github_info(),
        "fetched_at": datetime.now().isoformat(timespec="seconds"),
    }


def brief() -> dict:
    """Resum curt per al panell i la comanda `llista`."""
    data = overview(with_prs=True)
    return {
        "branch": data["branch"],
        "dirty": data["dirty"],
        "head": data["head"],
        "base": data["base"],
        "ahead": data["ahead"],
        "behind": data["behind"],
        "conflicts": len(data["conflicts"]),
        "without_pr": data["without_pr"],
        "pr_unknown": data["pr_unknown"],
        "open_prs": len(data["open_prs"]),
        "prs_ok": data["prs_ok"],
        "prs_error": data["prs_error"],
    }


# --------------------------------------------------------------- accions
def fetch_origin() -> dict:
    res = _run_git(["fetch", "--prune", "origin"], timeout=60)
    output = (res.stdout + res.stderr).strip()
    _PR_CACHE["ts"] = 0.0  # les PR es poden haver mogut; es torna a consultar
    return {"ok": res.returncode == 0, "output": output,
            "error": "" if res.returncode == 0 else (output or "git fetch ha fallat")}


def _valid_branch_name(branch: str) -> None:
    if not branch or branch.startswith("-") or branch in PROTECTED_BRANCHES:
        raise ValueError(f"branca no permesa: {branch!r}")
    res = _run_git(["check-ref-format", "--branch", branch])
    if res.returncode != 0:
        raise ValueError(f"nom de branca no vàlid: {branch!r}")


def _branch_ref(branch: str) -> str | None:
    if _ref_exists(f"refs/heads/{branch}"):
        return f"refs/heads/{branch}"
    if _ref_exists(f"refs/remotes/origin/{branch}"):
        return f"refs/remotes/origin/{branch}"
    return None


def format_pr_body(branch: str, commits: list[dict], base: str = "main") -> str:
    lines = ["## Què canvia", ""]
    if commits:
        for c in commits:
            lines.append(f"- {c.get('subject', '')} (`{c.get('short', '')}`)")
    else:
        lines.append("- (encara no hi ha commits per davant de main)")
    lines += [
        "", "## Per què", "",
        "- (explica aquí el motiu del canvi)", "",
        "## Proves", "",
        "- [ ] `python3 fib/tools/dialogue_editor.py --self-test`",
        "- [ ] Altres proves fetes: ...",
        "", "## Documentació", "",
        "- [ ] Actualitzada si cal (Hub local, Inici, Mecàniques...)",
        "", "## Notes", "",
        f"- Branca `{branch}` → `{base}` ({len(commits)} commit(s)).",
    ]
    return "\n".join(lines)


def _branch_commits(branch: str, ref: str) -> list[dict]:
    base = base_ref()
    fmt = "%h%x1f%s%x1f%an%x1f%cI%x1e"
    res = _run_git(["log", "--reverse", f"--format={fmt}", f"{base}..{ref}"])
    commits: list[dict] = []
    for rec in res.stdout.split("\x1e"):
        rec = rec.strip("\n")
        if not rec:
            continue
        parts = rec.split("\x1f")
        if len(parts) >= 4:
            commits.append({"short": parts[0], "subject": parts[1],
                            "author": parts[2], "date": parts[3]})
    return commits


def pr_draft(branch: str) -> dict:
    branch = str(branch or "").strip()
    _valid_branch_name(branch)
    ref = _branch_ref(branch)
    if ref is None:
        raise KeyError(f"branca no trobada: {branch}")
    commits = _branch_commits(branch, ref)
    title = commits[-1]["subject"] if commits else branch
    return {
        "branch": branch,
        "base": base_name(),
        "title": title,
        "body": format_pr_body(branch, commits, base_name()),
        "commits": commits,
        "local": _ref_exists(f"refs/heads/{branch}"),
        "remote": _ref_exists(f"refs/remotes/origin/{branch}"),
        "token_available": bool(github_token()),
        "github": _github_info(),
    }


def push_branch(branch: str) -> dict:
    _valid_branch_name(branch)
    if not _ref_exists(f"refs/heads/{branch}"):
        return {"ok": False, "output": "", "error": f"la branca local no existeix: {branch}"}
    res = _run_git(["push", "-u", "origin", branch], timeout=120)
    output = (res.stdout + res.stderr).strip()
    return {"ok": res.returncode == 0, "output": output,
            "error": "" if res.returncode == 0 else (output or "git push ha fallat")}


def create_pr(payload: dict) -> dict:
    branch = str(payload.get("branch") or "").strip()
    title = str(payload.get("title") or "").strip()
    body = str(payload.get("body") or "").strip()
    do_push = bool(payload.get("push", True))
    draft = bool(payload.get("draft", False))
    if not title:
        raise ValueError("cal un títol per a la PR")
    _valid_branch_name(branch)
    local = _ref_exists(f"refs/heads/{branch}")
    remote = _ref_exists(f"refs/remotes/origin/{branch}")
    if not local and not remote:
        raise KeyError(f"branca no trobada: {branch}")
    result: dict = {"ok": False, "branch": branch, "mode": "", "pushed": False}
    if do_push:
        if local:
            pushed = push_branch(branch)
            if not pushed["ok"]:
                result["error"] = "git push ha fallat"
                result["output"] = pushed["output"]
                return result
            result["pushed"] = True
            result["push_output"] = pushed["output"]
        elif not remote:
            result["error"] = "la branca no és local ni remota"
            return result
    slug = github_repo()
    if github_token():
        data, err = _api_json(
            f"/repos/{slug}/pulls", method="POST",
            payload={"title": title, "body": body, "head": branch,
                     "base": base_name(), "draft": draft},
            timeout=15,
        )
        _PR_CACHE["ts"] = 0.0
        if err or not isinstance(data, dict):
            result["error"] = err or "resposta inesperada de GitHub"
            return result
        result.update({
            "ok": True, "mode": "api",
            "pr": {
                "number": data.get("number"),
                "url": data.get("html_url") or "",
                "title": data.get("title") or title,
            },
        })
        return result
    qs = urlencode({"expand": "1", "title": title, "body": body})
    compare = (f"https://github.com/{slug}/compare/"
               f"{quote(base_name(), safe='')}...{quote(branch, safe='/')}?{qs}")
    result.update({
        "ok": True, "mode": "compare", "compare_url": compare,
        "message": "Branca publicada. Sense token cal obrir la URL i confirmar la PR a GitHub.",
    })
    return result
