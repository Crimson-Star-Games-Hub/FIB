#!/usr/bin/env python3
"""Hub local del joc (abans: editor de diàlegs) — http://127.0.0.1:8765

S'executa des de l'arrel del repo i obre el navegador a
<http://127.0.0.1:8765>:

    python3 fib/tools/dialogue_editor.py [--port 8765] [--no-browser]

Pestanyes:
- **Panell**: resum accionable (diàlegs, To Do, peticions, feedback, git/PRs,
  salut de la documentació, últims commits i activitat recent).
- **Diàlegs**: l'editor de textos de sempre (només textos, mai l'estructura).
- **To Do**: llegeix i marca `documentation/FIB/TO DO.md` (la llista de
  sempre de l'Obsidian) i hi afegeix entrades noves a «Pendents».
- **Peticions**: prompts perquè l'usuari els copiï a Claude (gràfics) o a
  un altre agent. Els agents també les creen des de la terminal:
  `peticio --autor "OpenCode" --dest Claude --titol "..." --cos "..."`.
- **Feedback**: el que s'escriu dins del joc amb [F8]/[F9] (i manualment amb
  `feedback --cos "..."`). Si el hub no corre, el joc deixa cada nota a
  `tools/hub_feedback_inbox.jsonl` i el hub la fusiona en obrir la pestanya.
- **Documentació**: llegidor del vault `fib/documentation/FIB/` amb cerca,
  renderitzat Markdown, wikilinks, backlinks, auditoria i «Obre a Obsidian»
  (`hub_docs.py`).
- **Git i PRs**: estat de branques, PRs obertes, detecció de branques sense
  PR, marcatge local de branques integrades i publicació/creació de PR
  (`hub_git.py`). Els endpoints que fan push o creen PRs exigeixen
  `X-Hub-Action: 1` i comproven `Origin`.

`llista` imprimeix el resum sense servidor. Les peticions i el feedback
viuen a `tools/hub_store.json` (un sol fitxer, fàcil de commitar/revisar).

Principis:
- Només biblioteca estàndard; només escolta a 127.0.0.1.
- Només es poden editar textos: `text`, `speaker` (nodes), `label` de les
  respostes, `text_variants[].text` i les línies de les converses
  ambientals. L'estructura (`next`, `condition`, `effects`, `check`...)
  es mostra en lectura i mai no s'escriu.
- El desat substitueix només els literals JSON dels camps editats
  (cerca els seus spans al text cru), així la resta del fitxer —
  format, tabs, ordre — queda byte a byte igual i el diff de git mostra
  només els textos canviats.
- Després de desar valida el fitxer amb `dialogue_review.validate` i
  retorna els avisos. Marcar revisat/pendent regenera el registre.

Modes de prova sense servidor: `--self-test`.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import tempfile
import threading
import uuid
import webbrowser
from datetime import date, datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dialogue_review as dr  # noqa: E402
import hub_docs  # noqa: E402
import hub_git  # noqa: E402

ID_RE = re.compile(r"^[A-Za-z0-9_]+$")


# --------------------------------------------------------------- spans JSON
class _Scanner:
    """Localitza els spans (inici, fi) de cada literal string per camí."""

    def __init__(self, raw: str):
        self.raw = raw
        self.i = 0
        self.spans: dict[tuple, tuple[int, int]] = {}

    def _ws(self) -> None:
        while self.i < len(self.raw) and self.raw[self.i] in " \t\r\n":
            self.i += 1

    def _string(self) -> str:
        start = self.i
        self.i += 1  # cometa inicial
        while self.i < len(self.raw):
            ch = self.raw[self.i]
            if ch == "\\":
                self.i += 2
                continue
            self.i += 1
            if ch == '"':
                break
        return json.loads(self.raw[start:self.i])

    def parse(self, path: tuple = ()):
        self._ws()
        ch = self.raw[self.i]
        if ch == '"':
            start = self.i
            value = self._string()
            self.spans[path] = (start, self.i)
            return value
        if ch == "{":
            self.i += 1
            out = {}
            self._ws()
            if self.raw[self.i] == "}":
                self.i += 1
                return out
            while True:
                self._ws()
                key = self._string()
                self._ws()
                self.i += 1  # dos punts
                out[key] = self.parse(path + (key,))
                self._ws()
                if self.raw[self.i] == ",":
                    self.i += 1
                    continue
                self.i += 1  # }
                return out
        if ch == "[":
            self.i += 1
            out = []
            self._ws()
            if self.raw[self.i] == "]":
                self.i += 1
                return out
            index = 0
            while True:
                out.append(self.parse(path + (index,)))
                index += 1
                self._ws()
                if self.raw[self.i] == ",":
                    self.i += 1
                    continue
                self.i += 1  # ]
                return out
        start = self.i
        while self.i < len(self.raw) and self.raw[self.i] not in ",}] \t\r\n":
            self.i += 1
        return json.loads(self.raw[start:self.i])


def string_spans(raw: str) -> dict[tuple, tuple[int, int]]:
    scanner = _Scanner(raw)
    scanner.parse()
    return scanner.spans


def apply_text_edits(raw: str, edits: dict[tuple, str]) -> str:
    """Substitueix literals dels camins de `edits`; la resta no es toca."""
    spans = string_spans(raw)
    replacements = []
    for path, value in edits.items():
        if path not in spans:
            raise KeyError(f"camp no trobat: {'.'.join(str(p) for p in path)}")
        if not isinstance(value, str):
            raise TypeError(f"el valor de {path} no és un text")
        begin, end = spans[path]
        replacements.append((begin, end, json.dumps(value, ensure_ascii=False)))
    out = raw
    for begin, end, literal in sorted(replacements, reverse=True):
        out = out[:begin] + literal + out[end:]
    json.loads(out)  # explotarà si el resultat no és JSON vàlid
    return out


# --------------------------------------------------------------- projecció
def dialogue_path(stem: str) -> Path:
    return dr.DIALOGUES / f"{stem}.json"


def display_names() -> dict[str, str]:
    names = {}
    for path in dr.dialogue_files():
        try:
            dlg = dr.load(path)
        except Exception:
            continue
        if dlg.get("display_name"):
            names[path.stem] = str(dlg["display_name"])
            if dlg.get("npc_id"):
                names[str(dlg["npc_id"])] = str(dlg["display_name"])
    return names


def list_dialogues() -> list[dict]:
    rows = dr.read_all()
    return [{
        "id": row["stem"],
        "npc_id": row["id"],
        "name": row["name"],
        "zone": row["zone"],
        "zone_label": dr.ZONE_LABEL.get(row["zone"], row["zone"]),
        "state": row["review"].get("state", "pending"),
        "by": row["review"].get("by", ""),
        "date": row["review"].get("date", ""),
        "count": row["count"],
        "kind": row["kind"],
        "changed_count": len(row.get("changed") or {}),
        "changed": sorted((row.get("changed") or {}).keys()),
    } for row in rows]


def project(stem: str) -> dict:
    dlg = dr.load(dialogue_path(stem))
    rev = dr.review_of(dlg)
    # Línies editades o noves des que es van revisar (buit si no està revisat).
    changed = dr.changed_for(stem, dlg)
    names = display_names()
    base = {
        "id": stem,
        "npc_id": str(dlg.get("npc_id") or stem),
        "name": str(dlg.get("display_name") or stem),
        "review": rev,
        "zone_label": dr.ZONE_LABEL.get(rev.get("zone", ""), rev.get("zone", "")),
        "kind": "conversations" if "conversations" in dlg else "nodes",
    }
    if base["kind"] == "conversations":
        base["conversations"] = []
        for conv in dlg.get("conversations", []):
            if not isinstance(conv, dict):
                continue
            base["conversations"].append({
                "id": conv.get("id", ""),
                "a": conv.get("a", ""),
                "b": conv.get("b", ""),
                "a_name": names.get(conv.get("a", ""), conv.get("a", "")),
                "b_name": names.get(conv.get("b", ""), conv.get("b", "")),
                "place": conv.get("place", ""),
                "condition": conv.get("condition"),
                "lines": [{"speaker": ln.get("speaker", ""), "text": ln.get("text", ""),
                           "key": f"{conv.get('id', '?')}#{i}",
                           "changed": f"{conv.get('id', '?')}#{i}" in changed}
                          for i, ln in enumerate(conv.get("lines", []))
                          if isinstance(ln, dict)],
            })
        return base

    base["nodes"] = []
    for node_id, node in (dlg.get("nodes") or {}).items():
        if not isinstance(node, dict):
            continue
        choices = []
        for choice in node.get("choices", []) or []:
            if not isinstance(choice, dict):
                continue
            choices.append({
                "label": choice.get("label", ""),
                "has_label": "label" in choice,
                "structure": {k: v for k, v in choice.items() if k != "label"},
            })
        base["nodes"].append({
            "id": node_id,
            "speaker": node.get("speaker", ""),
            "has_speaker": "speaker" in node,
            "text": node.get("text", ""),
            "has_text": "text" in node,
            "text_changed": node_id in changed,
            "paragraph_speakers": node.get("paragraph_speakers"),
            "variants": [{"condition": v.get("condition"),
                          "text": v.get("text", ""),
                          "key": f"{node_id}#v{i}",
                          "changed": f"{node_id}#v{i}" in changed}
                         for i, v in enumerate(node.get("text_variants", []) or [])
                         if isinstance(v, dict)],
            "choices": choices,
            "structure": {k: v for k, v in node.items()
                          if k not in ("speaker", "text", "choices",
                                       "text_variants", "paragraph_speakers")},
        })
    return base


def edits_from_payload(payload: dict, dlg: dict) -> dict[tuple, str]:
    """Traduïx el payload del navegador a camins JSON (només textos)."""
    edits: dict[tuple, str] = {}
    if "conversations" in dlg:
        by_id = {c.get("id"): c for c in dlg.get("conversations", [])}
        for conv_id, texts in (payload.get("conversations") or {}).items():
            conv = by_id[conv_id]
            index = dlg["conversations"].index(conv)
            if len(texts) != len(conv.get("lines", [])):
                raise ValueError(f"{conv_id}: nombre de línies no coincideix")
            for line_no, text in enumerate(texts):
                if "text" in conv["lines"][line_no]:
                    edits[("conversations", index, "lines", line_no, "text")] = text
        return edits

    nodes = dlg.get("nodes") or {}
    for node_id, data in (payload.get("nodes") or {}).items():
        node = nodes[node_id]
        # Camps absents al JSON (p. ex. un node sense `speaker` que parla per
        # `paragraph_speakers`): no es poden crear per spans, se salten.
        if "speaker" in data and "speaker" in node:
            edits[("nodes", node_id, "speaker")] = data["speaker"]
        if "text" in data and "text" in node:
            edits[("nodes", node_id, "text")] = data["text"]
        for var_no, text in enumerate(data.get("variants", [])):
            if "text" in (node.get("text_variants") or [])[var_no]:
                edits[("nodes", node_id, "text_variants", var_no, "text")] = text
        for choice_no, label in enumerate(data.get("labels", [])):
            if "label" in (node.get("choices") or [])[choice_no]:
                edits[("nodes", node_id, "choices", choice_no, "label")] = label
    return edits


def edited_line_keys(dlg: dict, edits: dict[tuple, str]) -> list[str]:
    """Claus de línia (`dialogue_review.paragraph_lines`) dels camps editats."""
    keys: list[str] = []
    for path in edits:
        if len(path) >= 3 and path[0] == "nodes" and path[2] == "text":
            keys.append(str(path[1]))
        elif len(path) >= 5 and path[0] == "nodes" and path[2] == "text_variants":
            keys.append(f"{path[1]}#v{path[3]}")
        elif len(path) >= 5 and path[0] == "conversations" and path[2] == "lines":
            conv = (dlg.get("conversations") or [])[path[1]]
            keys.append(f"{conv.get('id', '?')}#{path[3]}")
    return keys


def save_dialogue(stem: str, payload: dict) -> dict:
    path = dialogue_path(stem)
    raw = path.read_text(encoding="utf-8")
    dlg = json.loads(raw)
    edits = edits_from_payload(payload, dlg)
    new_raw = apply_text_edits(raw, edits)
    fd, tmp_name = tempfile.mkstemp(dir=path.parent, suffix=".tmp.json")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(new_raw)
        os.replace(tmp_name, path)
    except BaseException:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)
        raise
    # Qui edita una línia des d'aquí l'ha revisada: la línia base s'actualitza
    # només per a les línies desades (si el diàleg era revisat). Les edicions
    # fetes fora de l'editor continuen sortint com a «per revisar».
    if dr.review_of(json.loads(new_raw)).get("state") in ("reviewed", "locked"):
        dr.accept_lines(stem, json.loads(new_raw), edited_line_keys(dlg, edits))
    errors, warnings = dr.validate(path)
    return {"ok": True, "errors": errors, "warnings": warnings}


def accept_line(stem: str, key: str) -> dict:
    """Marca una sola línia com a revisada (botó «✓ Línia revisada»)."""
    path = dialogue_path(stem)
    dlg = dr.load(path)
    dr.accept_lines(stem, dlg, [key])
    return {"ok": True, "key": key,
            "changed": sorted(dr.changed_for(stem, dlg).keys())}


def mark_dialogue(stem: str, state: str, by: str) -> dict:
    path = dialogue_path(stem)
    if state == "reviewed":
        dr._set_review_fields(path, state="reviewed", date=date.today().isoformat(),
                              **({"by": by} if by else {}))
        dr.refresh_baseline(stem, dr.load(path))
    elif state == "pending":
        dr._set_review_fields(path, state="pending", date="", by="")
        baseline = dr.load_baseline()
        baseline.pop(stem, None)
        dr.save_baseline(baseline)
    else:
        raise ValueError(f"estat no admès: {state}")
    dr.REGISTRY.write_text(dr.render_registry(), encoding="utf-8")
    return {"ok": True, "review": dr.review_of(dr.load(path))}


# --------------------------------------------------------------- hub (panell/to-do/peticions/feedback)
ROOT = dr.ROOT
TODO_PATH = ROOT / "fib" / "documentation" / "FIB" / "TO DO.md"
HUB_STORE = Path(__file__).resolve().parent / "hub_store.json"
FEEDBACK_INBOX = Path(__file__).resolve().parent / "hub_feedback_inbox.jsonl"
_STORE_LOCK = threading.RLock()
TODO_RE = re.compile(r"^- \[( |x|X)\]\s+(.*)$")
REQUEST_STATUSES = ("pendent", "en curs", "fet", "descartat")
FEEDBACK_STATUSES = ("nou", "revisat", "fet", "descartat")
FEEDBACK_KINDS = ("bug", "poliment", "idea", "text/lore", "altre")


def _new_id() -> str:
    return datetime.now().strftime("%Y%m%d-%H%M%S") + "-" + uuid.uuid4().hex[:6]


def _now() -> str:
    return datetime.now().isoformat(timespec="seconds")


def _empty_store() -> dict:
    return {"requests": [], "feedback": []}


def load_store() -> dict:
    if HUB_STORE.exists():
        try:
            data = json.loads(HUB_STORE.read_text(encoding="utf-8"))
            if isinstance(data, dict):
                data.setdefault("requests", [])
                data.setdefault("feedback", [])
                return data
        except Exception:
            pass
    return _empty_store()


def save_store(data: dict) -> None:
    tmp = HUB_STORE.with_suffix(".tmp.json")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, HUB_STORE)


def merge_feedback_inbox(data: dict) -> bool:
    """Fusiona les notes que el joc ha deixat a la safata (hub tancat)."""
    if not FEEDBACK_INBOX.exists() or FEEDBACK_INBOX.stat().st_size == 0:
        return False
    known = {f.get("id") for f in data["feedback"]}
    changed = False
    for line in FEEDBACK_INBOX.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            entry = json.loads(line)
        except Exception:
            continue
        if isinstance(entry, dict) and entry.get("id") not in known and str(entry.get("text", "")).strip():
            entry.setdefault("status", "nou")
            entry.setdefault("kind", "altre")
            data["feedback"].append(entry)
            changed = True
    FEEDBACK_INBOX.write_text("", encoding="utf-8")
    return changed


def hub_data() -> dict:
    with _STORE_LOCK:
        data = load_store()
        if merge_feedback_inbox(data):
            save_store(data)
        return data


def _changed_entry(data: dict, section: str, entry_id: str, status: str,
                   allowed: tuple) -> dict:
    if status not in allowed:
        raise ValueError(f"estat no admès: {status} (usa: {', '.join(allowed)})")
    with _STORE_LOCK:
        for entry in data[section]:
            if entry.get("id") == entry_id:
                entry["status"] = status
                save_store(data)
                return entry
    raise KeyError(f"entrada no trobada: {entry_id}")


def add_request(payload: dict) -> dict:
    title = str(payload.get("title", "")).strip()
    prompt = str(payload.get("prompt") or payload.get("body") or "").strip()
    if not title or not prompt:
        raise ValueError("cal un títol i el text del prompt")
    entry = {
        "id": str(payload.get("id") or _new_id()),
        "created": str(payload.get("created") or _now()),
        "author": str(payload.get("author", "")).strip() or "?",
        "dest": str(payload.get("dest", "")).strip() or "Claude (gràfics)",
        "title": title,
        "prompt": prompt,
        "context": str(payload.get("context", "")).strip(),
        "status": "pendent",
    }
    with _STORE_LOCK:
        data = hub_data()
        data["requests"].insert(0, entry)
        save_store(data)
    return entry


def add_feedback(payload: dict) -> dict:
    text = str(payload.get("text") or payload.get("body") or "").strip()
    if not text:
        raise ValueError("el feedback no pot ser buit")
    kind = str(payload.get("kind", "altre")).strip() or "altre"
    context = payload.get("context") if isinstance(payload.get("context"), dict) else {}
    if payload.get("context") and not isinstance(payload.get("context"), dict):
        context = {"nota": str(payload.get("context"))}
    entry = {
        "id": str(payload.get("id") or _new_id()),
        "created": str(payload.get("created") or _now()),
        "author": str(payload.get("author", "")).strip() or "in-game [F8]/[F9]",
        "kind": kind if kind in FEEDBACK_KINDS else "altre",
        "text": text,
        "context": context,
        "status": "nou",
    }
    with _STORE_LOCK:
        data = hub_data()
        data["feedback"].insert(0, entry)
        save_store(data)
    return entry


def parse_todo_lines(lines: list) -> list:
    entries, section = [], ""
    for no, line in enumerate(lines):
        if line.startswith("## "):
            section = line[3:].strip()
        m = TODO_RE.match(line)
        if m:
            raw = m.group(2).strip()
            bold = re.match(r"\*\*(.+?)\*\*", raw)
            title = bold.group(1) if bold else raw.split("—")[0].strip()
            entries.append({"line": no, "done": m.group(1).lower() == "x",
                            "section": section, "title": title, "text": raw})
    return entries


def read_todo() -> list:
    if not TODO_PATH.exists():
        return []
    return parse_todo_lines(TODO_PATH.read_text(encoding="utf-8").splitlines())


def apply_todo_toggle(lines: list, line_no: int, done: bool) -> list:
    if not (0 <= line_no < len(lines)) or not TODO_RE.match(lines[line_no]):
        raise ValueError(f"la línia {line_no} no és una casella del TO DO")
    mark = "x" if done else " "
    lines[line_no] = TODO_RE.sub(lambda m: f"- [{mark}] {m.group(2)}", lines[line_no], count=1)
    return lines


def toggle_todo(line_no: int, done: bool) -> dict:
    lines = TODO_PATH.read_text(encoding="utf-8").splitlines()
    apply_todo_toggle(lines, line_no, done)
    TODO_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return {"ok": True}


def add_todo(text: str, detail: str = "") -> dict:
    text = text.strip()
    if not text:
        raise ValueError("el text del TO DO no pot ser buit")
    lines = TODO_PATH.read_text(encoding="utf-8").splitlines()
    entry = f"- [ ] **{text}**" + (f" — {detail.strip()}" if detail.strip() else "")
    head = next((i for i, l in enumerate(lines) if l.strip() == "## Pendents"), None)
    if head is None:
        lines += ["", "## Pendents", "", entry]
    else:
        end = next((i for i in range(head + 1, len(lines)) if lines[i].startswith("## ")),
                   len(lines))
        at = end
        while at > head + 1 and not lines[at - 1].strip():
            at -= 1
        lines.insert(at, entry)
    TODO_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return {"ok": True, "entry": entry}


def git_summary(with_prs: bool = True) -> dict:
    if with_prs:
        return hub_git.brief()
    data = hub_git.overview(with_prs=False)
    return {
        "branch": data["branch"], "dirty": data["dirty"], "head": data["head"],
        "base": data["base"], "ahead": data["ahead"], "behind": data["behind"],
        "conflicts": len(data["conflicts"]), "without_pr": 0,
        "pr_unknown": data["pr_unknown"], "open_prs": 0,
        "prs_ok": False, "prs_error": "no consultat",
    }


def hub_summary(with_prs: bool = True) -> dict:
    data = hub_data()
    todo = read_todo()
    dlg = list_dialogues()
    by_state: dict = {}
    for d in dlg:
        by_state[d["state"]] = by_state.get(d["state"], 0) + 1
    docs = hub_docs.overview()
    activity: list[dict] = []
    for r in data["requests"]:
        activity.append({"type": "request", "title": r.get("title", ""),
                         "author": r.get("author", ""), "status": r.get("status", ""),
                         "created": r.get("created", "")})
    for f in data["feedback"]:
        text = str(f.get("text", "")).replace("\n", " ")
        activity.append({"type": "feedback", "title": f.get("kind", "") + " · " + text[:90],
                         "author": f.get("author", ""), "status": f.get("status", ""),
                         "created": f.get("created", "")})
    activity.sort(key=lambda a: a.get("created", ""), reverse=True)
    return {
        "dialogues_total": len(dlg), "dialogues_by_state": by_state,
        "todo_total": len(todo), "todo_pending": sum(1 for t in todo if not t["done"]),
        "requests_pending": sum(1 for r in data["requests"] if r.get("status") == "pendent"),
        "requests_total": len(data["requests"]),
        "feedback_new": sum(1 for f in data["feedback"] if f.get("status") == "nou"),
        "feedback_total": len(data["feedback"]),
        "docs": docs["counts"],
        "recent_commits": hub_git.recent_commits(5),
        "recent_activity": activity[:6],
        "git": git_summary(with_prs),
    }


# --------------------------------------------------------------- HTTP
PAGE = r"""<!doctype html>
<html lang="ca"><head><meta charset="utf-8">
<title>Hub del joc · FIB</title>
<style>
:root{--gold:#d4a94e;--gold-dim:#8a6d2f;--bg:#111008;--panel:#1c1810;--line:#3a3220;--text:#e8e0cc;--dim:#a89a7d}
*{box-sizing:border-box}
html{scrollbar-gutter:stable;scrollbar-width:auto;scrollbar-color:var(--gold-dim) #14110a}
::-webkit-scrollbar{width:16px;height:16px}
::-webkit-scrollbar-track{background:#14110a}
::-webkit-scrollbar-thumb{background:var(--gold-dim);border-radius:8px;border:3px solid #14110a}
::-webkit-scrollbar-thumb:hover{background:var(--gold)}
body{margin:0;font:15px/1.45 Georgia,serif;background:var(--bg);color:var(--text)}
header{position:sticky;top:0;z-index:10;background:var(--bg);display:flex;gap:12px;align-items:center;padding:10px 16px;border-bottom:1px solid var(--line)}
header h1{font-size:19px;color:var(--gold);margin:0;letter-spacing:1px}
input,select,textarea{background:#0d0b07;color:var(--text);border:1px solid var(--line);border-radius:4px;padding:7px 9px;font:inherit}
textarea{width:100%;min-height:64px;resize:vertical}
button{background:#2a2210;color:var(--gold);border:1px solid var(--gold-dim);border-radius:4px;padding:7px 13px;font:inherit;cursor:pointer}
button:hover{border-color:var(--gold)}
#layout{display:flex;align-items:flex-start}
#side{width:340px;flex:none;position:sticky;top:57px;height:calc(100vh - 57px);border-right:1px solid var(--line);display:flex;flex-direction:column;padding:10px}
#side .filters{display:flex;flex-direction:column;gap:8px;margin-bottom:10px}
#list{overflow-y:auto;flex:1;scrollbar-gutter:stable;padding-right:6px}
.item{padding:7px 9px;border-radius:4px;cursor:pointer;border:1px solid transparent}
.item:hover{background:var(--panel)} .item.sel{background:var(--panel);border-color:var(--gold-dim)}
.item .nm{color:var(--gold)} .item .sub{font-size:12.5px;color:var(--dim)}
.tag{font-size:11.5px;border:1px solid var(--line);border-radius:10px;padding:1px 8px;color:var(--dim)}
.tag.reviewed{color:#9fc46a;border-color:#55663a}.tag.draft{color:#d8b45e}
.tag.changed{color:#f2b8a0;border-color:#a04a3a;background:#3a1414}
textarea.warnfield{border-color:#c05a3a;background:#241008}
.lineok{font-size:12.5px;padding:4px 10px;margin-top:5px}
#main{flex:1;min-width:0;padding:16px 36px 48px 22px}
.card{background:var(--panel);border:1px solid var(--line);border-radius:6px;padding:13px 15px;margin-bottom:14px}
.card h3{margin:0 0 8px;color:var(--gold);font-size:16px}
.card label{display:block;font-size:12.5px;color:var(--dim);margin:9px 0 3px;text-transform:uppercase;letter-spacing:.6px}
.struct{font-size:12.5px;color:var(--dim);background:#14110a;border:1px dashed var(--line);border-radius:4px;padding:8px 10px;margin-top:9px;white-space:pre-wrap}
.choice{margin-top:9px}.choice .meta{font-size:12.5px;color:var(--dim);margin-top:2px}
#toast{position:fixed;right:16px;bottom:16px;background:#22300f;border:1px solid #7a9a4a;color:#dcebc2;padding:10px 16px;border-radius:5px;display:none}
#toast.bad{background:#3a1414;border-color:#9a4a4a;color:#f2d2d2}
#errbox{color:#f0b9b9;white-space:pre-wrap;margin:10px 0}
.warn{color:#e8cf8f;font-size:13.5px;white-space:pre-wrap}
nav.tabs{display:flex;gap:6px;flex-wrap:wrap}
nav.tabs button{background:#14110a}
nav.tabs button.sel{background:var(--gold);color:#14110a;border-color:var(--gold);font-weight:bold}
nav.tabs .badge{background:#7a2e2e;color:#fff;border-radius:9px;padding:0 7px;font-size:12px;margin-left:5px}
.tabpage{display:none}.tabpage.sel{display:block}
.sheet{max-width:1000px;padding:18px 22px 48px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:12px;margin-bottom:20px}
.stat{background:var(--panel);border:1px solid var(--line);border-radius:6px;padding:14px}
.stat b{display:block;font-size:26px;color:var(--gold)}
.stat span{color:var(--dim);font-size:13px}
form.card{display:grid;gap:8px}
form.card label{font-size:12.5px;color:var(--dim);text-transform:uppercase;letter-spacing:.6px}
.row{display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.kv{font-size:12.5px;color:var(--dim);white-space:pre-wrap}
pre.prompt{background:#0d0b07;border:1px solid var(--line);border-radius:4px;padding:10px;white-space:pre-wrap;font:13.5px/1.5 ui-monospace,monospace}
.todoitem{display:flex;gap:10px;align-items:flex-start}
.todoitem input{margin-top:5px;transform:scale(1.25);accent-color:var(--gold)}
.todoitem.done .tt{text-decoration:line-through;color:var(--dim)}
/* documentació */
#docsLayout{display:flex;align-items:flex-start}
#docsSide{width:340px;flex:none;position:sticky;top:57px;height:calc(100vh - 57px);border-right:1px solid var(--line);display:flex;flex-direction:column;padding:10px}
#docsSide .filters{display:flex;flex-direction:column;gap:8px;margin-bottom:10px}
#docList{overflow-y:auto;flex:1;scrollbar-gutter:stable;padding-right:6px}
#docMain{flex:1;min-width:0;padding:16px 36px 48px 22px}
.doc-content{max-width:920px}
.doc-content h1{font-size:27px;color:var(--gold);border-bottom:1px solid var(--line);padding-bottom:7px;margin-top:8px}
.doc-content h2{font-size:21px;color:var(--gold)}
.doc-content h3{font-size:17px;color:var(--gold)}
.doc-content a{color:#e8cf8f}
.doc-content table{border-collapse:collapse;margin:12px 0;width:100%;font-size:14px}
.doc-content th,.doc-content td{border:1px solid var(--line);padding:5px 8px;vertical-align:top;text-align:left}
.doc-content th{background:#14110a;color:var(--gold)}
.doc-content code{background:#14110a;padding:1px 4px;border-radius:3px;font:13px/1.4 ui-monospace,monospace}
.doc-content pre{background:#0d0b07;border:1px solid var(--line);border-radius:4px;padding:10px;overflow-x:auto}
.doc-content pre code{background:none;padding:0}
.doc-content blockquote{border-left:3px solid var(--gold-dim);margin:10px 0;padding:2px 12px;color:var(--dim)}
.doc-content ul,.doc-content ol{padding-left:24px}
.doc-content li{margin:4px 0}
.doc-content input[type=checkbox]{accent-color:var(--gold);margin-right:6px}
.doc-img{max-width:100%;height:auto;border:1px solid var(--line);border-radius:4px;margin:5px 0}
.wikilink{color:#e8cf8f;text-decoration:underline;cursor:pointer}
.broken-link{color:#f2b8a0;text-decoration:line-through dotted;cursor:help}
.auditbox{font-size:13px;border:1px solid var(--line);border-radius:4px;padding:8px 10px;margin:6px 0;background:#14110a}
.auditbox.bad{border-color:#9a4a4a}
.auditbox summary{cursor:pointer;color:var(--gold)}
.auditlist{margin:5px 0 0;padding-left:18px;color:var(--dim)}
.auditlist li{margin:2px 0}
.chip{display:inline-block;border:1px solid var(--line);border-radius:10px;padding:1px 7px;font-size:12px;color:var(--dim);margin:0 5px 3px 0;white-space:nowrap}
.chip.warn{color:#e8cf8f;border-color:#8a6d2f}
.chip.bad{color:#f2b8a0;border-color:#a04a3a;background:#3a1414}
.chip.ok{color:#9fc46a;border-color:#55663a}
.doc-meta{color:var(--dim);font-size:13px}
.actionitem{display:flex;gap:10px;align-items:center;padding:6px 0;border-bottom:1px dashed var(--line)}
.actionitem:last-child{border-bottom:none}
.commitrow{display:flex;gap:10px;padding:5px 0;border-bottom:1px dashed var(--line);font-size:13.5px}
.commitrow:last-child{border-bottom:none}
.commitrow code{color:var(--gold);white-space:nowrap}
.gitbranch{display:flex;gap:10px;align-items:flex-start;justify-content:space-between;flex-wrap:wrap;padding:10px 12px;border:1px solid var(--line);border-radius:5px;margin-bottom:8px;background:#14110a}
.gitbranch.cur{border-color:var(--gold-dim)}
.gitbranch.integrated{opacity:.65}
.gitbranch .grow{flex:1;min-width:260px}
.gitbranch .gname{color:var(--gold);font-weight:bold}
.gitbranch .gsub{color:var(--dim);font-size:13px;margin-top:3px;word-break:break-word}
.prcard{padding:10px 12px;border:1px solid var(--line);border-radius:5px;margin-bottom:8px;background:#14110a}
.prcard h3{margin:0 0 4px;font-size:15px}
.filediff{font:13px/1.5 ui-monospace,monospace;max-height:220px;overflow:auto;background:#0d0b07;border:1px solid var(--line);border-radius:4px;padding:8px;white-space:pre-wrap}
</style></head>
<body>
<header><h1>HUB DEL JOC · FIB</h1>
<nav class="tabs" id="tabs">
<button data-tab="panel" class="sel">Panell</button>
<button data-tab="dialogues">Diàlegs</button>
<button data-tab="todo">To Do<span class="badge" id="badgeTodo" style="display:none"></span></button>
<button data-tab="requests">Peticions<span class="badge" id="badgeReq" style="display:none"></span></button>
<button data-tab="feedback">Feedback<span class="badge" id="badgeFb" style="display:none"></span></button>
<button data-tab="docs">Documentació</button>
<button data-tab="git">Git i PRs<span class="badge" id="badgeGit" style="display:none"></span></button>
</nav>
<span style="flex:1"></span>
<span id="dlgActions" class="row" style="display:none">
<label style="color:var(--dim)">El teu nom <input id="by" size="12"></label>
<button id="btnSave">Desa</button>
<button id="btnReviewed">✓ Revisat</button>
<button id="btnPending">Torna a pendent</button></span></header>
<section id="tab-panel" class="tabpage sel"><div class="sheet">
<h2>Panell</h2><p style="color:var(--dim)">L'estat del projecte d'un cop d'ull. Es refresca sol cada 30 s.</p>
<div class="row" style="margin-bottom:12px"><button id="btnRefreshSummary">⟳ Refresca el panell</button><button onclick="showTab('docs')">Documentació</button><button onclick="showTab('git')">Git i PRs</button><span id="summaryUpdated" class="doc-meta"></span></div>
<div class="grid" id="summaryGrid"></div>
<div class="card"><h3>Accions pendents</h3><div id="panelActions"></div></div>
<div class="card"><h3>Últims commits</h3><div id="recentCommits"></div></div>
<div class="card"><h3>Activitat recent</h3><div id="recentActivity"></div></div>
<h3>Comandes útils</h3><pre class="prompt"># Deixar una petició per a Claude (des d'una sessió d'agent):
python3 fib/tools/dialogue_editor.py peticio --autor "OpenCode" --dest Claude --titol "X" --cos "prompt..."
# Feedback manual / resum sense servidor:
python3 fib/tools/dialogue_editor.py feedback --cos "..." --kind bug
python3 fib/tools/dialogue_editor.py llista
# Dins del joc: [F8]/[F9] obre la pantalla de feedback (també sense hub obert:
# deixa la nota a tools/hub_feedback_inbox.jsonl perquè es fusioni aquí).</pre>
</div></section>
<section id="tab-dialogues" class="tabpage"><div id="layout">
<aside id="side"><div class="filters">
<input id="q" placeholder="Cercar nom o id…">
<select id="zoneF"></select><select id="stateF">
<option value="all">Tots els estats</option><option value="pending">Pendents</option>
<option value="draft">En revisió</option><option value="reviewed">Revisats</option>
<option value="locked">Tancats</option></select>
<span id="count" style="color:var(--dim);font-size:13px"></span></div>
<div id="list"></div></aside>
<main id="main"><p style="color:var(--dim)">Tria un diàleg de la llista.</p></main>
</div></section>
<section id="tab-todo" class="tabpage"><div class="sheet">
<h2>To Do</h2><p style="color:var(--dim)">Sincronitzat amb <code>documentation/FIB/TO DO.md</code> — marcar aquí marca allà.</p>
<form class="card" id="todoForm"><label>Nova tasca (títol)</label><input id="todoText" required>
<label>Detall (opcional)</label><input id="todoDetail">
<button type="submit">＋ Afegeix a «Pendents»</button></form>
<div class="row"><input id="todoQ" placeholder="Cercar…">
<select id="todoF"><option value="pending">Pendents</option><option value="done">Fets</option><option value="all">Tots</option></select>
<span id="todoCount" style="color:var(--dim)"></span></div>
<div id="todoList" style="margin-top:12px"></div></div></section>
<section id="tab-requests" class="tabpage"><div class="sheet">
<h2>Peticions</h2><p style="color:var(--dim)">Prompts perquè l'usuari els copiï a Claude (gràfics) o a un altre agent. Els agents també les deixen amb la comanda <code>peticio</code>.</p>
<form class="card" id="reqForm">
<div class="row"><label>Autor <input id="reqAuthor" size="16" placeholder="OpenCode / Muse…"></label>
<label>Destí <select id="reqDest"><option>Claude (gràfics)</option><option>OpenCode (codi)</option><option>DeepSeek</option><option>Usuari</option></select></label></div>
<label>Títol</label><input id="reqTitle" required>
<label>Prompt</label><textarea id="reqPrompt" rows="6" required></textarea>
<label>Context (opcional: fitxers, mides, referències)</label><textarea id="reqContext" rows="3"></textarea>
<button type="submit">＋ Deixa la petició</button></form>
<div id="reqList" style="margin-top:12px"></div></div></section>
<section id="tab-feedback" class="tabpage"><div class="sheet">
<h2>Feedback</h2><p style="color:var(--dim)">Notes escrites dins del joc amb [F8]/[F9] (i les manuals de la terminal). Botó «Copia el prompt» per passar-les a l'agent que ho hagi d'arreglar.</p>
<div class="row"><input id="fbQ" placeholder="Cercar…">
<select id="fbF"><option value="nou">Nous</option><option value="revisat">Revisats</option><option value="fet">Fets</option><option value="descartat">Descartats</option><option value="all">Tots</option></select>
<button id="fbRefresh">⟳ Refresca</button></div>
<div id="fbList" style="margin-top:12px"></div></div></section>
<section id="tab-docs" class="tabpage"><div id="docsLayout">
<aside id="docsSide"><div class="filters">
<input id="docQ" placeholder="Cercar a la documentació…">
<select id="docF"><option value="all">Totes les pàgines</option><option value="modified">Modificades</option></select>
<div class="row"><button id="docInici" type="button">Inici</button><button id="docAuditToggle" type="button">Salut dels enllaços</button></div>
<span id="docCount" class="doc-meta"></span></div>
<div id="docAudit" class="auditbox" style="display:none"></div>
<div id="docList"></div></aside>
<main id="docMain"><p style="color:var(--dim)">Tria una pàgina de la documentació del joc.</p></main>
</div></section>
<section id="tab-git" class="tabpage"><div class="sheet" style="max-width:1120px">
<h2>Git i pull requests</h2>
<p class="doc-meta">Branques amb commits fora de <code>main</code>, PRs obertes i publicació de branques. No fa merge ni canvia de branca.</p>
<div class="row"><button id="gitRefresh">⟳ Refresca</button><button id="gitFetch">⇩ Fetch origin</button><span id="gitRepo" class="doc-meta"></span></div>
<div id="gitUpdate" style="margin-top:12px"></div>
<div id="gitCurrent" style="margin-top:12px"></div>
<h3>Branques amb commits fora de main</h3>
<div class="row" style="margin-bottom:8px"><button id="gitShowIntegrated" style="display:none">Mostra integrades</button><span id="gitIntegratedInfo" class="doc-meta"></span></div>
<div id="gitBranches"></div>
<h3>Pull requests obertes</h3>
<div id="gitPrs"></div>
<div class="card" id="prCreateBox" style="display:none">
<h3>Nova PR · <span id="prBranchName"></span></h3>
<p id="prHint" class="doc-meta"></p>
<label>Branca base</label><input id="prBase" disabled style="width:100%">
<label>Títol</label><input id="prTitle" style="width:100%">
<label>Descripció</label><textarea id="prBody" rows="15" spellcheck="false"></textarea>
<div class="row"><label><input type="checkbox" id="prPush" checked> Publica la branca abans (git push)</label><label><input type="checkbox" id="prDraft"> Esborrany</label></div>
<div class="row"><button id="prSubmit">Publica i crea PR</button><button id="prClose">Tanca</button></div>
<div id="prResult" style="margin-top:10px"></div>
</div>
</div></section>
<div id="toast"></div>
<script>
const $=s=>document.querySelector(s);
let all=[], current=null, dirty=false;
const byInput=$('#by'); byInput.value=localStorage.getItem('dlg_by')||'';
byInput.addEventListener('change',()=>localStorage.setItem('dlg_by',byInput.value));
function el(tag,cls,txt){const e=document.createElement(tag);if(cls)e.className=cls;if(txt!=null)e.textContent=txt;return e}
function toast(msg,bad){const t=$('#toast');t.textContent=msg;t.className=bad?'bad':'';t.style.display='block';setTimeout(()=>t.style.display='none',4500)}
function renderList(){
  const q=$('#q').value.toLowerCase(), z=$('#zoneF').value, s=$('#stateF').value;
  const list=$('#list'); list.textContent='';
  let shown=0;
  for(const d of all){
    if(z && d.zone!==z) continue; if(s!=='all' && d.state!==s) continue;
    if(q && !(d.name+' '+d.id+' '+d.npc_id).toLowerCase().includes(q)) continue;
    shown++;
    const item=el('div','item'+(current&&current.id===d.id?' sel':''));
    const nm=el('div','nm',d.name); const sub=el('div','sub',d.id+' · '+d.zone_label+' · '+d.count+' '+(d.kind==='conversations'?'converses':'nodes'));
    const tag=el('span','tag '+d.state,d.state);
    nm.append(' ',tag);
    if(d.changed_count)nm.append(' ',el('span','tag changed','⚠ '+d.changed_count+' per revisar'));
    item.append(nm,sub);
    item.onclick=()=>openDlg(d.id);
    list.append(item);
  }
  $('#count').textContent=shown+' / '+all.length+' diàlegs';
}
function structText(obj){const ks=Object.keys(obj||{});return ks.length?('🔒 Estructura (no editable): '+ks.map(k=>k==='next'?('→ '+obj[k]):(k+'='+JSON.stringify(obj[k]))).join(' · ')):''}
function addField(card,label,value,attrs,rows,changedKey){
  card.append(el('label','',(changedKey?'⚠ PER REVISAR (editada des de la revisió) · ':'')+label));
  const ta=el('textarea'); ta.value=value||''; if(rows)ta.rows=rows;
  if(changedKey)ta.classList.add('warnfield');
  for(const k in attrs)ta.dataset[k]=attrs[k];
  ta.addEventListener('input',()=>dirty=true);
  card.append(ta);
  if(changedKey){
    const b=el('button','lineok','✓ Línia revisada'); b.dataset.accept=changedKey;
    card.append(b);
  }
  return ta;
}
document.addEventListener('click',e=>{
  const b=e.target.closest&&e.target.closest('[data-accept]');
  if(!b||!current)return;
  fetch('/api/line-reviewed',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({id:current.id,key:b.dataset.accept})})
  .then(r=>r.json()).then(d=>{
    if(d.error){toast(d.error,true);return}
    toast('✓ Línia «'+d.key+'» marcada com a revisada');
    fetch('/api/dialogues').then(r=>r.json()).then(x=>{all=x.dialogues;renderList();openDlgSoft(current.id)});
  });
});
function openDlg(id){
  if(dirty && !confirm('Tens canvis sense desar. Vols canviar de diàleg igualment?'))return;
  fetch('/api/dialogue?id='+encodeURIComponent(id)).then(r=>r.json()).then(d=>{
    if(d.error){toast(d.error,true);return}
    current=d; dirty=false; renderList();
    const m=$('#main'); m.textContent='';
    m.append(el('h2','',d.name+' ← '+d.id));
    const meta=el('p','',d.review.state+' · zona: '+d.zone_label+(d.review.by?(' · revisat per '+d.review.by+' el '+(d.review.date||'')):''));
    meta.style.color='var(--dim)'; m.append(meta);
    if(d.kind==='conversations'){
      for(const c of d.conversations){
        const card=el('div','card');
        card.append(el('h3','',c.id+' — '+c.a_name+' × '+c.b_name+(c.place?(' · '+c.place):'')));
        c.lines.forEach((ln,i)=>{
          addField(card,(ln.speaker==='a'?c.a_name:ln.speaker==='b'?c.b_name:ln.speaker),ln.text,{kind:'convline',conv:c.id,line:i},0,ln.changed?ln.key:null);
        });
        if(c.condition)card.append(el('div','struct','🔒 Condició: '+JSON.stringify(c.condition)));
        m.append(card);
      }
    } else {
      for(const n of d.nodes){
        const card=el('div','card'); card.dataset.node=n.id;
        const head=el('h3','','node «'+n.id+'»');
        card.append(head);
        if(n.has_speaker)addField(card,'Parlant',n.speaker,{kind:'speaker',node:n.id},1);
        if(n.has_text)addField(card,'Text',n.text,{kind:'text',node:n.id},Math.min(10,Math.max(3,n.text.split('\n').length)),n.text_changed?n.id:null);
        n.variants.forEach((v,i)=>{
          addField(card,'Variant si '+JSON.stringify(v.condition),v.text,{kind:'variant',node:n.id,var:i},3,v.changed?v.key:null);
        });
        n.choices.forEach((ch,i)=>{
          const box=el('div','choice');
          if(ch.has_label)addField(box,'Resposta '+(i+1),ch.label,{kind:'label',node:n.id,choice:i},1);
          const st=structText(ch.structure); if(st)box.append(el('div','meta',st));
          card.append(box);
        });
        if(n.paragraph_speakers)card.append(el('div','struct','🔒 paragraph_speakers: '+n.paragraph_speakers.join(' · ')+'\n(afegeix o treu paràgrafs amb «\\n\\n» i avisa: la llista ha de coincidir)'));
        const st=structText(n.structure); if(st)card.append(el('div','struct',st));
        m.append(card);
      }
    }
    m.scrollTop=0;
  });
}
function collect(){
  const payload={nodes:{},conversations:{}};
  document.querySelectorAll('textarea[data-kind]').forEach(ta=>{
    const k=ta.dataset.kind;
    if(k==='convline'){(payload.conversations[ta.dataset.conv]=payload.conversations[ta.dataset.conv]||[])[+ta.dataset.line]=ta.value}
    else{const n=payload.nodes[ta.dataset.node]=payload.nodes[ta.dataset.node]||{};
      if(k==='speaker')n.speaker=ta.value;
      else if(k==='text')n.text=ta.value;
      else if(k==='variant'){(n.variants=n.variants||[])[+ta.dataset.var]=ta.value}
      else if(k==='label'){(n.labels=n.labels||[])[+ta.dataset.choice]=ta.value}}
  });
  for(const id in payload.nodes){const n=payload.nodes[id]; if(n.variants)n.variants=n.variants.filter(v=>v!==undefined); if(n.labels)n.labels=n.labels.filter(v=>v!==undefined)}
  return payload;
}
$('#btnSave').onclick=()=>{
  if(!current)return;
  fetch('/api/dialogue?id='+encodeURIComponent(current.id),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(collect())})
  .then(r=>r.json()).then(d=>{
    if(d.error){toast(d.error,true);return}
    dirty=false;
    let msg='🍁 Desat.';
    const w=[...(d.errors||[]).map(e=>'ERROR: '+e),...(d.warnings||[]).map(e=>'avís: '+e)];
    if(w.length)msg+=' '+w.join(' ');
    toast(msg,(d.errors||[]).length>0);
  });
};
function mark(state){
  if(!current)return;
  fetch('/api/mark',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({id:current.id,state,by:byInput.value})})
  .then(r=>r.json()).then(d=>{
    if(d.error){toast(d.error,true);return}
    toast(state==='reviewed'?'✓ Marcat com a revisat':'Tornat a pendent');
    fetch('/api/dialogues').then(r=>r.json()).then(x=>{all=x.dialogues;renderList();openDlgSoft(current.id)});
  });
}
function openDlgSoft(id){const keep=dirty;dirty=false;openDlg(id);dirty=keep}
$('#btnReviewed').onclick=()=>mark('reviewed');
$('#btnPending').onclick=()=>mark('pending');
$('#q').addEventListener('input',renderList);
$('#zoneF').addEventListener('change',renderList);
$('#stateF').addEventListener('change',renderList);
fetch('/api/dialogues').then(r=>r.json()).then(x=>{
  all=x.dialogues; const zf=$('#zoneF');
  zf.append(el('option','','Totes les zones')); zf.lastChild.value='';
  for(const [id,label] of Object.entries(x.zones)){const o=el('option','',label);o.value=id;zf.append(o)}
  renderList();
});
// ---------------------------------------------------------- hub
let activeTab='panel', todoEntries=[], reqs=[], fbs=[];
let docsPages=[], docsAudit=null, docsVault='FIB', docsCurrent=null, docsSearchResults=null, docsSearchTimer=null, docsPending=null;
let gitData=null, gitDraft=null, showIntegrated=false;
const REQ_ST=['pendent','en curs','fet','descartat'], FB_ST=['nou','revisat','fet','descartat'];
function postJSON(url,obj){return fetch(url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(obj)}).then(r=>r.json())}
function postAction(url,obj){
  return fetch(url,{method:'POST',headers:{'Content-Type':'application/json','X-Hub-Action':'1'},body:JSON.stringify(obj||{})})
    .then(async r=>{const d=await r.json().catch(()=>({error:'resposta no JSON'}));if(!r.ok&&!d.error)d.error='HTTP '+r.status;return d});
}
function setBadge(id,n){const b=$(id);b.style.display=n>0?'':'none';b.textContent=n}
function showTab(name){
  activeTab=name;
  document.querySelectorAll('#tabs button').forEach(b=>b.classList.toggle('sel',b.dataset.tab===name));
  document.querySelectorAll('.tabpage').forEach(s=>s.classList.toggle('sel',s.id==='tab-'+name));
  $('#dlgActions').style.display=name==='dialogues'?'flex':'none';
  ({panel:loadSummary,todo:loadTodo,requests:loadRequests,feedback:loadFeedback,
    docs:loadDocs,git:()=>loadGit(false),dialogues:()=>{}})[name]();
}
document.querySelectorAll('#tabs button').forEach(b=>b.onclick=()=>showTab(b.dataset.tab));
const tabNames=['panel','dialogues','todo','requests','feedback','docs','git'];
const tabFromHash=()=>{
  const raw=location.hash.replace('#','');
  if(raw.startsWith('doc=')){showTab('docs');openDoc(decodeURIComponent(raw.slice(4)));return}
  if(tabNames.includes(raw))showTab(raw);
};
window.addEventListener('hashchange',tabFromHash);
function stat(grid,label,value,sub){const c=el('div','stat');c.append(el('b','',String(value)),el('span','',label+(sub?' — '+sub:'')));grid.append(c)}
function loadSummary(){
  fetch('/api/summary').then(r=>r.json()).then(s=>{
    const g=$('#summaryGrid');g.textContent='';
    const git=s.git||{}, d=s.docs||{};
    stat(g,'Diàlegs pendents de revisió',(s.dialogues_by_state||{}).pending||0,s.dialogues_total+' en total');
    stat(g,'To Do pendents',s.todo_pending,s.todo_total+' entrades');
    stat(g,'Peticions per enviar',s.requests_pending,s.requests_total+' en total');
    stat(g,'Feedback nou',s.feedback_new,s.feedback_total+' en total');
    stat(g,'Git ('+git.branch+')',git.dirty+' sense commitar',(git.head||'')+' · '+git.branch);
    stat(g,'Branca vs '+git.base,(git.ahead==null?'?':git.ahead)+' per davant',(git.behind==null?'?':git.behind)+' per darrere');
    stat(g,'PRs obertes',git.open_prs==null?0:git.open_prs,git.prs_ok?'a GitHub':'GitHub no consultat');
    stat(g,'Branques sense PR',git.without_pr==null?0:git.without_pr,git.pr_unknown?git.pr_unknown+' per consultar':'commits fora de main');
    stat(g,'Documentació',(d.pages==null?0:d.pages)+' pàgines',(d.broken||0)+' trencats · '+(d.not_indexed||0)+' fora d\'índex · '+(d.orphans||0)+' òrfenes');
    setBadge('#badgeTodo',s.todo_pending);setBadge('#badgeReq',s.requests_pending);setBadge('#badgeFb',s.feedback_new);
    setBadge('#badgeGit',git.without_pr||0);
    renderPanelActions(s);
    renderPanelCommits(s.recent_commits||[]);
    renderPanelActivity(s.recent_activity||[]);
    $('#summaryUpdated').textContent='Actualitzat '+new Date().toLocaleTimeString();
  }).catch(()=>{});
}
function renderPanelActions(s){
  const list=$('#panelActions');list.textContent='';
  const g=s.git||{}, d=s.docs||{}, items=[];
  if(g.conflicts>0)items.push({txt:'Hi ha '+g.conflicts+' conflicte(s) de merge a resoldre',tab:'git',bad:true});
  if(g.dirty>0)items.push({txt:g.dirty+' fitxer(s) sense commitar a '+g.branch,tab:'git',bad:false});
  if(g.behind>0)items.push({txt:'La branca està '+g.behind+' commit(s) per darrere de '+g.base+'; convé actualitzar-la',tab:'git',bad:true});
  if(g.without_pr>0)items.push({txt:'Hi ha '+g.without_pr+' branca(es) amb commits fora de '+g.base+' sense PR',tab:'git',bad:false});
  const gm=g.main||{};
  if(gm.behind>0)items.push({txt:'main està '+gm.behind+' commit(s) per darrere d\'origin/main; el pots actualitzar des de Git i PRs',tab:'git',bad:false});
  if(gm.ahead>0)items.push({txt:'main local té '+gm.ahead+' commit(s) que no són a origin/main',tab:'git',bad:true});
  if(!g.prs_ok&&g.prs_error)items.push({txt:'No s\'ha pogut consultar GitHub: '+g.prs_error,tab:'git',bad:true});
  if(d.broken>0)items.push({txt:d.broken+' enllaç(s) trencat(s) a la documentació',tab:'docs',bad:false});
  if(d.not_indexed>0)items.push({txt:d.not_indexed+' pàgina(es) fora de l\'índex Inici',tab:'docs',bad:false});
  if(d.orphans>0)items.push({txt:d.orphans+' pàgina(es) òrfena(es) a la documentació',tab:'docs',bad:false});
  if(s.feedback_new>0)items.push({txt:s.feedback_new+' nota(es) de feedback noves',tab:'feedback',bad:false});
  if(s.requests_pending>0)items.push({txt:s.requests_pending+' petició(peticions) pendents d\'enviar',tab:'requests',bad:false});
  if(!items.length){list.append(el('div','doc-meta','Cap acció urgent.'));return}
  for(const it of items){
    const row=el('div','actionitem');
    const txt=el('span','',(it.bad?'⚠ ':'• ')+it.txt);txt.style.flex='1';
    if(it.bad)txt.style.color='#f2b8a0';
    const b=el('button','','Anar');b.onclick=()=>showTab(it.tab);
    row.append(txt,b);list.append(row);
  }
}
function renderPanelCommits(commits){
  const box=$('#recentCommits');box.textContent='';
  if(!commits.length){box.append(el('div','doc-meta','Sense commits.'));return}
  for(const c of commits){
    const row=el('div','commitrow');const code=el('code','',c.short);
    const subj=el('span','',c.subject);subj.style.flex='1';
    const meta=el('span','doc-meta',(c.author||'')+(c.date?' · '+c.date.slice(0,10):''));
    row.append(code,subj,meta);box.append(row);
  }
}
function renderPanelActivity(items){
  const box=$('#recentActivity');box.textContent='';
  if(!items.length){box.append(el('div','doc-meta','Sense activitat recent.'));return}
  for(const it of items){
    const row=el('div','actionitem');
    const tag=el('span','chip'+(it.status==='nou'||it.status==='pendent'?' warn':''),it.type==='request'?'petició':'feedback');
    const txt=el('span','',it.title||'');txt.style.flex='1';
    const meta=el('span','doc-meta',(it.status||'')+' · '+(it.created||'').replace('T',' '));
    row.append(tag,txt,meta);box.append(row);
  }
}
function copyText(txt,msg){navigator.clipboard.writeText(txt).then(()=>toast(msg||'Copiat al porta-retalls.')).catch(()=>toast('Cal seleccionar i copiar manualment.',true))}
function statusSelect(value,opts,onchange){
  const sel=el('select');for(const o of opts){const op=el('option','',o);op.value=o;if(o===value)op.selected=true;sel.append(op)}
  sel.onchange=()=>onchange(sel.value);return sel;
}
// To Do
function loadTodo(){
  fetch('/api/todo').then(r=>r.json()).then(x=>{todoEntries=x.entries;renderTodo()});
}
function renderTodo(){
  const q=$('#todoQ').value.toLowerCase(),f=$('#todoF').value,list=$('#todoList');list.textContent='';let n=0;
  for(const t of todoEntries){
    if(f==='pending'&&t.done)continue; if(f==='done'&&!t.done)continue;
    if(q&&!(t.title+' '+t.text).toLowerCase().includes(q))continue;
    n++;
    const card=el('div','card todoitem'+(t.done?' done':''));const cb=el('input');cb.type='checkbox';cb.checked=t.done;
    cb.onchange=()=>postJSON('/api/todo',{action:'toggle',line:t.line,done:cb.checked}).then(d=>{if(d.error){toast(d.error,true);loadTodo()}else{toast(t.done?'Reoberta.':'Marcada com a feta.');loadTodo();loadSummary()}});
    const body=el('div');body.append(el('div','tt',t.title),el('div','kv',t.text.replace(/\*\*/g,'')+(t.section?'\n§ '+t.section:'')));card.append(cb,body);list.append(card);
  }
  $('#todoCount').textContent=n+' entrades';
}
$('#todoQ').addEventListener('input',renderTodo);$('#todoF').addEventListener('change',renderTodo);
$('#todoForm').onsubmit=e=>{e.preventDefault();postJSON('/api/todo',{action:'add',text:$('#todoText').value,detail:$('#todoDetail').value}).then(d=>{if(d.error)toast(d.error,true);else{toast('Afegida al TO DO.');$('#todoText').value='';$('#todoDetail').value='';loadTodo();loadSummary()}})};
// Peticions
function reqPromptText(r){
  return 'DESTÍ: '+r.dest+'\nTÍTOL: '+r.title+'\nAUTOR DE LA PETICIÓ: '+r.author+' ('+r.created+')\n'+
  (r.context?'CONTEXT:\n'+r.context+'\n':'')+'\nPROMPT:\n'+r.prompt+
  '\n\nRecorda el protocol del projecte (FIB/Underground): la part gràfica es fa al generador .py (mai retocant el GLB a mà) i OpenCode integra el codi.';
}
function loadRequests(){fetch('/api/requests').then(r=>r.json()).then(x=>{reqs=x.requests;renderRequests()})}
function renderRequests(){
  const list=$('#reqList');list.textContent='';
  if(!reqs.length)list.append(el('p','','Sense peticions. Deixa\'n una amb el formulari o amb la comanda «peticio».'));
  for(const r of reqs){
    const card=el('div','card');card.append(el('h3','',r.title));
    card.append(el('div','kv',r.dest+' · de '+r.author+' · '+r.created+(r.context?'\nContext: '+r.context:'')));
    card.append(el('pre','prompt',r.prompt));
    const row=el('div','row');
    const cp=el('button','','⧉ Copia el prompt');cp.onclick=()=>copyText(reqPromptText(r));
    row.append(cp,statusSelect(r.status,REQ_ST,st=>postJSON('/api/requests/status',{id:r.id,status:st}).then(()=>{toast('Estat actualitzat.');loadRequests();loadSummary()})));
    card.append(row);list.append(card);
  }
}
$('#reqForm').onsubmit=e=>{e.preventDefault();postJSON('/api/requests',{author:$('#reqAuthor').value,dest:$('#reqDest').value,title:$('#reqTitle').value,prompt:$('#reqPrompt').value,context:$('#reqContext').value}).then(d=>{if(d.error)toast(d.error,true);else{toast('Petició desada.');e.target.reset();loadRequests();loadSummary()}})};
// Feedback
function fbPromptText(f){
  const ctx=f.context&&Object.keys(f.context).length?'\nCONTEXT (del joc): '+JSON.stringify(f.context):'';
  return 'Feedback escrit dins del joc ('+f.kind+', '+f.created+'):'+ctx+'\n\n'+f.text+'\n\nInvestiga-ho al codi, fes el canvi mínim que calgui i marca el feedback com a «fet» al hub.';
}
function loadFeedback(){fetch('/api/feedback').then(r=>r.json()).then(x=>{fbs=x.feedback;renderFeedback()})}
function renderFeedback(){
  const q=$('#fbQ').value.toLowerCase(),f=$('#fbF').value,list=$('#fbList');list.textContent='';let n=0;
  for(const fb of fbs){
    if(f!=='all'&&fb.status!==f)continue;
    if(q&&!(fb.text+' '+fb.kind).toLowerCase().includes(q))continue;
    n++;
    const card=el('div','card');card.append(el('h3','',fb.kind+' · '+fb.created));
    card.append(el('pre','prompt',fb.text));
    if(fb.context&&Object.keys(fb.context).length)card.append(el('div','kv','Context: '+JSON.stringify(fb.context)));
    const row=el('div','row');const cp=el('button','','⧉ Copia el prompt');cp.onclick=()=>copyText(fbPromptText(fb));
    row.append(cp,statusSelect(fb.status,FB_ST,st=>postJSON('/api/feedback/status',{id:fb.id,status:st}).then(()=>{toast('Estat actualitzat.');loadFeedback();loadSummary()})));
    card.append(row);list.append(card);
  }
  if(!n)list.append(el('p','','Res aquí amb aquest filtre.'));
}
$('#fbQ').addEventListener('input',renderFeedback);$('#fbF').addEventListener('change',renderFeedback);
$('#fbRefresh').onclick=loadFeedback;
// ---------------------------------------------------------- documentació
function docLink(name,label){const a=el('a','wikilink',label||name);a.href='#doc='+encodeURIComponent(name);a.dataset.doc=name;return a}
document.addEventListener('click',e=>{
  const a=e.target.closest&&e.target.closest('a[data-doc]');
  if(!a)return;
  e.preventDefault();
  openDoc(a.dataset.doc);
});
function renderDocAudit(){
  const box=$('#docAudit');box.textContent='';
  const a=docsAudit||{counts:{},broken:[],not_indexed:[],orphans:[]};
  const c=a.counts||{};
  const total=(c.broken||0)+(c.not_indexed||0)+(c.orphans||0);
  box.className='auditbox'+(total?' bad':'');
  const det=el('details');det.open=total>0;
  det.append(el('summary','','Salut dels enllaços: '+(total?(total===1?'1 avís':total+' avisos'):'tot bé')));
  if(c.pages!=null)det.append(el('div','doc-meta',c.pages+' pàgines al vault'));
  if(a.broken&&a.broken.length){
    det.append(el('div','kv','Enllaços trencats ('+a.broken.length+'):'));
    const ul=el('ul','auditlist');
    for(const b of a.broken){
      const li=el('li');li.append(docLink(b.from,b.from),document.createTextNode(' → '));
      const sp=el('span','broken-link',b.target);sp.title='Enllaç trencat';li.append(sp);ul.append(li);
    }
    det.append(ul);
  }
  if(a.not_indexed&&a.not_indexed.length){
    det.append(el('div','kv','No enllaçades des d\'Inici ('+a.not_indexed.length+'):'));
    const ul=el('ul','auditlist');for(const n of a.not_indexed){const li=el('li');li.append(docLink(n,n));ul.append(li)}det.append(ul);
  }
  if(a.orphans&&a.orphans.length){
    det.append(el('div','kv','Òrfenes ('+a.orphans.length+'):'));
    const ul=el('ul','auditlist');for(const n of a.orphans){const li=el('li');li.append(docLink(n,n));ul.append(li)}det.append(ul);
  }
  if(!total)det.append(el('div','doc-meta','Cap enllaç trencat, cap pàgina fora de l\'índex ni òrfena.'));
  box.append(det);
}
function renderDocList(){
  const list=$('#docList');list.textContent='';
  const f=$('#docF').value;
  if(docsSearchResults!==null){
    $('#docCount').textContent=docsSearchResults.length+' resultats';
    if(!docsSearchResults.length)list.append(el('p','doc-meta','Cap resultat.'));
    for(const r of docsSearchResults){
      const item=el('div','item'+(docsCurrent===r.name?' sel':''));
      item.append(el('div','nm',r.title),el('div','sub',r.name));
      if(r.hits&&r.hits.length){
        const sn=el('div','sub',r.hits.slice(0,2).map(h=>'L'+h.line+': '+h.snippet).join('\n'));
        sn.style.whiteSpace='pre-wrap';sn.style.fontSize='12px';item.append(sn);
      }
      item.onclick=()=>openDoc(r.name);list.append(item);
    }
    return;
  }
  let pages=docsPages.slice();
  if(f==='modified')pages=pages.filter(p=>p.modified);
  $('#docCount').textContent=pages.length+' pàgines';
  for(const p of pages){
    const item=el('div','item'+(docsCurrent===p.name?' sel':''));
    const nm=el('div','nm',p.title);
    if(p.modified)nm.append(' ',el('span','tag changed','modificada'));
    item.append(nm,el('div','sub',p.name+(p.words?' · '+p.words+' paraules':'')));
    item.onclick=()=>openDoc(p.name);list.append(item);
  }
}
function loadDocs(){
  fetch('/api/docs').then(r=>r.json()).then(o=>{
    docsPages=o.pages||[];docsAudit=o.audit||null;docsVault=o.obsidian_vault||'FIB';
    renderDocAudit();renderDocList();
    if(!docsCurrent&&!docsPending&&!location.hash.startsWith('#doc='))openDoc(o.index||'Inici');
  }).catch(()=>toast('No s\'ha pogut carregar la documentació',true));
}
function openDoc(name){
  docsPending=name;
  fetch('/api/doc?name='+encodeURIComponent(name)).then(r=>r.json()).then(d=>{
    docsPending=null;
    if(d.error){toast(d.error,true);return}
    docsCurrent=d.name;docsVault=d.obsidian_vault||docsVault;
    renderDocList();
    history.replaceState(null,'','#doc='+encodeURIComponent(d.name));
    const m=$('#docMain');m.textContent='';
    const bar=el('div','row');bar.style.marginBottom='6px';
    const ob=el('a','','Obre a Obsidian');
    ob.href='obsidian://open?vault='+encodeURIComponent(docsVault)+'&file='+encodeURIComponent(d.name);
    ob.style.cssText='background:#2a2210;color:var(--gold);border:1px solid var(--gold-dim);border-radius:4px;padding:7px 13px;text-decoration:none';
    const cp=el('button','','⧉ Copia el nom');cp.onclick=()=>copyText(d.name,'Nom copiat.');
    const ini=el('button','','Inici');ini.onclick=()=>openDoc('Inici');
    bar.append(ob,cp,ini);
    const metaBits=[d.filename];if(d.modified)metaBits.push('modificada respecte git');
    if(d.tags&&d.tags.length)metaBits.push('etiquetes: '+d.tags.join(', '));
    const meta=el('p','doc-meta',metaBits.join(' · '));
    const content=el('div','doc-content');content.innerHTML=d.html;
    m.append(bar,meta,content);
    if(d.broken_links&&d.broken_links.length){
      const box=el('div','auditbox bad');box.style.marginTop='14px';
      box.append(el('div','kv','Enllaços trencats en aquesta pàgina:'));
      const ul=el('ul','auditlist');
      for(const b of d.broken_links){const li=el('li','',b.target);ul.append(li)}
      box.append(ul);m.append(box);
    }
    if(d.backlinks&&d.backlinks.length){
      const bl=el('div','card');bl.style.marginTop='18px';bl.append(el('h3','','Enllaços entrants'));
      const row=el('div','row');for(const b of d.backlinks)row.append(docLink(b,b));
      bl.append(row);m.append(bl);
    }
  }).catch(()=>{docsPending=null;toast('No s\'ha pogut carregar la pàgina',true)});
}
$('#docQ').addEventListener('input',()=>{
  clearTimeout(docsSearchTimer);
  const q=$('#docQ').value.trim();
  if(!q){docsSearchResults=null;renderDocList();return}
  docsSearchTimer=setTimeout(()=>{
    fetch('/api/docs/search?q='+encodeURIComponent(q)).then(r=>r.json()).then(x=>{
      docsSearchResults=x.results||[];renderDocList();
    }).catch(()=>toast('Cerca fallida',true));
  },200);
});
$('#docF').addEventListener('change',renderDocList);
$('#docInici').onclick=()=>openDoc('Inici');
$('#docAuditToggle').onclick=()=>{const b=$('#docAudit');b.style.display=b.style.display==='none'?'block':'none'};
// ---------------------------------------------------------- git i PRs
function loadGit(refresh){
  return fetch('/api/git'+(refresh?'?refresh=1':'')).then(r=>r.json()).then(g=>{
    if(g.error){toast(g.error,true);return}
    gitData=g;renderGit();
  }).catch(()=>toast('No s\'ha pogut llegir l\'estat de git',true));
}
function renderGit(){
  const g=gitData;if(!g)return;
  $('#gitRepo').textContent=g.repo+' · base '+g.base+' · actualitzat '+String(g.fetched_at||'').replace('T',' ');
  renderGitUpdate(g);
  const cur=$('#gitCurrent');cur.textContent='';
  const card=el('div','card');
  card.append(el('h3','','Branca actual: '+g.branch));
  const chips=el('div','');
  chips.append(el('span','chip'+(g.ahead?' warn':' ok'),(g.ahead==null?'?':g.ahead)+' per davant de '+g.base));
  chips.append(el('span','chip'+(g.behind?' bad':' ok'),(g.behind==null?'?':g.behind)+' per darrere'));
  chips.append(el('span','chip'+(g.dirty?' warn':' ok'),g.dirty+' fitxers sense commitar'));
  if(g.conflicts&&g.conflicts.length)chips.append(el('span','chip bad',g.conflicts.length+' conflictes'));
  if(g.github&&g.github.token_available)chips.append(el('span','chip ok','token de GitHub configurat'));
  else chips.append(el('span','chip','sense token: la PR s\'obre a GitHub'));
  card.append(chips);
  if(g.files&&g.files.length){
    const det=el('details');det.append(el('summary','','Fitxers amb canvis'));
    det.append(el('div','filediff',g.files.map(f=>(f.status+'   ').slice(0,4)+' '+f.path).join('\n')));
    card.append(det);
  }
  const act=el('div','row');
  if((g.ahead||0)>0){
    const b=el('button','','Prepara PR d\'aquesta branca');b.onclick=()=>openPrEditor(g.branch);act.append(b);
  }else{
    act.append(el('span','doc-meta','Aquesta branca no té commits per davant de '+g.base+(g.dirty?' (cal fer-ne commit primer)':'')));
  }
  card.append(act);cur.append(card);

  const bl=$('#gitBranches');bl.textContent='';
  const allBranches=(g.branches||[]).filter(b=>(b.ahead||0)>0);
  const integratedCount=allBranches.filter(b=>b.integrated).length;
  $('#gitShowIntegrated').style.display=integratedCount?'':'none';
  $('#gitShowIntegrated').textContent=(showIntegrated?'Amaga':'Mostra')+' integrades ('+integratedCount+')';
  $('#gitIntegratedInfo').textContent=integratedCount?(showIntegrated?'les integrades també surten a la llista':'amagades del recompte de sense PR'):'';
  const listBranches=allBranches.filter(b=>showIntegrated||!b.integrated);
  if(!listBranches.length)bl.append(el('p','doc-meta',integratedCount?'Cap branca pendent; hi ha '+integratedCount+' marcada(es) com a integrada(es).':'Cap branca amb commits per davant de '+g.base+'.'));
  for(const b of listBranches){
    const row=el('div','gitbranch'+(b.is_current?' cur':'')+(b.integrated?' integrated':''));
    const left=el('div','grow');
    const nm=el('div','gname',b.name+(b.is_current?' (actual)':''));
    let sub=(b.ahead+' per davant · '+(b.behind||0)+' per darrere')+' · '+(b.local?'local':'només remot')+(b.remote?' · remota':' · sense publicar')+(b.unpushed?' · '+b.unpushed+' sense pujar':'');
    if(b.last_subject)sub+='\n'+b.last_subject;
    const subEl=el('div','gsub',sub);subEl.style.whiteSpace='pre-wrap';
    left.append(nm,subEl);
    const chips=el('div','');
    if(b.integrated){chips.append(el('span','chip ok','Integrada'))}
    if(b.pr){chips.append(el('span','chip ok','PR #'+b.pr.number))}
    else if(b.pr_unknown){chips.append(el('span','chip warn','PR per consultar'))}
    else if(!b.integrated){chips.append(el('span','chip bad','Sense PR'))}
    if(b.pr&&b.pr.ci){const cls=b.pr.ci==='success'?' ok':b.pr.ci==='failure'?' bad':b.pr.ci==='pending'?' warn':'';chips.append(el('span','chip'+cls,'CI: '+b.pr.ci))}
    left.append(chips);
    const acts=el('div','row');
    if(b.pr&&b.pr.url){const a=el('a','','Obre la PR #'+b.pr.number);a.href=b.pr.url;a.target='_blank';a.rel='noopener';a.style.color='var(--gold)';acts.append(a)}
    const pb=el('button','','Prepara PR');pb.onclick=()=>openPrEditor(b.name);acts.append(pb);
    const ib=el('button','',b.integrated?'Desmarca integrada':'Marcar com a integrada');
    ib.onclick=()=>setBranchIntegrated(b.name,!b.integrated);acts.append(ib);
    row.append(left,acts);bl.append(row);
  }

  const pl=$('#gitPrs');pl.textContent='';
  if(!g.prs_ok){
    const warn=el('div','card');warn.append(el('h3','','No s\'han pogut consultar les PRs'),el('div','warn',g.prs_error||'Error desconegut'));pl.append(warn);
  }else if(!g.open_prs||!g.open_prs.length){pl.append(el('p','doc-meta','Cap PR oberta.'))}
  else{
    for(const p of g.open_prs){
      const c=el('div','prcard');
      c.append(el('h3','','#'+p.number+' · '+p.title));
      c.append(el('div','doc-meta',(p.author||'?')+' · '+p.head+' → '+p.base+' · actualitzada '+String(p.updated_at||'').replace('T',' ')+(p.draft?' · esborrany':'')));
      const chips=el('div','');
      const cls=p.ci==='success'?' ok':p.ci==='failure'?' bad':p.ci==='pending'?' warn':'';
      chips.append(el('span','chip'+cls,'CI: '+(p.ci||'desconegut')));
      const a=el('a','','Obre a GitHub');a.href=p.url;a.target='_blank';a.rel='noopener';a.style.color='var(--gold)';a.style.marginLeft='6px';
      chips.append(a);c.append(chips);pl.append(c);
    }
  }
  setBadge('#badgeGit',g.without_pr||0);
}
function renderGitUpdate(g){
  const box=$('#gitUpdate');box.textContent='';
  const m=g.main||{},ck=g.checkout||{};
  const card=el('div','card');
  card.append(el('h3','','Actualitza el codi local'));
  const chips=el('div','');
  if(!m.exists)chips.append(el('span','chip warn','main no existeix localment'));
  else if((m.ahead||0)>0)chips.append(el('span','chip bad',m.ahead+' commit(s) propis a main'));
  else if((m.behind||0)>0)chips.append(el('span','chip warn',m.behind+' per darrere d\'origin/main'));
  else chips.append(el('span','chip ok','main al dia amb origin/main'));
  if(m.local_sha)chips.append(el('span','chip','main '+m.local_sha));
  if(m.remote_sha)chips.append(el('span','chip','origin/'+g.base+' '+m.remote_sha));
  if(m.checked_out)chips.append(el('span','chip'+(m.checked_out_dirty?' warn':' ok'),'checkout '+m.checked_out+(m.checked_out_dirty?' ('+m.checked_out_dirty+' canvis)':' net')));
  card.append(chips);
  const mainRow=el('div','row');
  const mb=el('button','','Actualitza main');
  mb.disabled=!m.can_update;
  if(!m.can_update&&m.reason)mb.title=m.reason;
  mb.onclick=()=>runUpdate('main',mb);
  mainRow.append(mb);
  if(!m.can_update&&m.reason)mainRow.append(el('span','doc-meta',m.reason));
  else mainRow.append(el('span','doc-meta','fetch + merge --ff-only d\'origin/'+g.base));
  card.append(mainRow);
  if(g.branch!==g.base){
    const ckRow=el('div','row');ckRow.style.marginTop='8px';
    const cb=el('button','','Actualitza aquesta branca ('+g.branch+')');
    cb.disabled=!ck.can_update;
    if(!ck.can_update&&ck.reason)cb.title=ck.reason;
    cb.onclick=()=>runUpdate('checkout',cb);
    ckRow.append(cb);
    if(!ck.can_update&&ck.reason)ckRow.append(el('span','doc-meta',ck.reason));
    else ckRow.append(el('span','doc-meta','fast-forward net a origin/'+g.base+' si el checkout és net'));
    card.append(ckRow);
  }else{
    card.append(el('div','doc-meta','Aquest és el checkout de main: el botó de dalt també n\'actualitza els fitxers.'));
  }
  card.append(el('div','doc-meta','Només fa fast-forward: no fa merge amb conflictes, ni rebase, ni toca fitxers sense commitar.'));
  const res=el('div','');res.id='gitUpdateResult';card.append(res);
  box.append(card);
}
function runUpdate(kind,btn){
  btn.disabled=true;
  const url=kind==='main'?'/api/git/update-main':'/api/git/update-checkout';
  postAction(url,{}).then(d=>{
    const box=$('#gitUpdateResult');if(box)box.textContent='';
    if(!d.ok){
      toast(d.error||'No s\'ha pogut actualitzar',true);
      if(box){box.append(el('div','warn',d.error||'Error'));if(d.output)box.append(el('pre','prompt',d.output));}
      btn.disabled=false;
      return;
    }
    toast(d.message||'Actualitzat.');
    loadGit(false).then(()=>{
      const nb=$('#gitUpdateResult');
      if(nb){nb.textContent='';nb.append(el('div','chip ok',d.message||'Actualitzat.'));if(d.output)nb.append(el('pre','prompt',d.output));}
    });
    loadSummary();
  }).catch(()=>{btn.disabled=false;toast('Error de connexió',true)});
}
function setBranchIntegrated(branch,integrated){
  postAction('/api/git/integrated',{branch:branch,integrated:integrated}).then(d=>{
    if(!d.ok){toast(d.error||'No s\'ha pogut desar',true);return}
    toast(integrated?'Branca marcada com a integrada.':'Branca desmarcada.');
    loadGit(false);loadSummary();
  }).catch(()=>toast('No s\'ha pogut desar l\'estat de la branca',true));
}
function openPrEditor(branch){
  fetch('/api/git/pr-draft?branch='+encodeURIComponent(branch)).then(r=>r.json()).then(d=>{
    if(d.error){toast(d.error,true);return}
    gitDraft=d;
    $('#prCreateBox').style.display='block';
    $('#prBranchName').textContent=d.branch;
    $('#prBase').value=d.base;
    $('#prTitle').value=d.title;
    $('#prBody').value=d.body;
    $('#prPush').checked=!!d.local;
    $('#prPush').disabled=!d.local;
    $('#prDraft').checked=false;
    $('#prResult').textContent='';
    $('#prHint').textContent=(d.token_available?
      'Token de GitHub detectat: la PR es crearà directament per l\'API després del push.':
      'Sense token de GitHub: es farà el push i s\'obrirà GitHub amb el formulari omplert; cal confirmar la PR allà.')+
      ((d.commits&&d.commits.length)?' · '+d.commits.length+' commit(s)':'');
    $('#prSubmit').disabled=false;
    $('#prCreateBox').scrollIntoView({behavior:'smooth',block:'start'});
  }).catch(()=>toast('No s\'ha pogut preparar la PR',true));
}
$('#prClose').onclick=()=>{$('#prCreateBox').style.display='none';gitDraft=null};
$('#prSubmit').onclick=()=>{
  if(!gitDraft)return;
  const title=$('#prTitle').value.trim();
  if(!title){toast('Cal un títol per a la PR',true);return}
  const body=$('#prBody').value;
  const btn=$('#prSubmit');btn.disabled=true;
  const payload={branch:gitDraft.branch,title:title,body:body,push:$('#prPush').checked,draft:$('#prDraft').checked};
  postAction('/api/git/pr',payload).then(d=>{
    btn.disabled=false;
    const res=$('#prResult');res.textContent='';
    if(!d.ok){
      toast(d.error||'Error en crear la PR',true);
      res.append(el('div','warn',d.error||'Error desconegut'));
      if(d.output)res.append(el('pre','prompt',d.output));
      return;
    }
    if(d.mode==='api'){
      toast('PR #'+d.pr.number+' creada.');
      res.append(el('div','chip ok','PR #'+d.pr.number+' creada'));
      const a=el('a','','Obre la PR a GitHub');a.href=d.pr.url;a.target='_blank';a.rel='noopener';a.style.color='var(--gold)';res.append(a);
      loadGit(true);loadSummary();
    }else if(d.mode==='compare'){
      toast('Branca publicada. Obre la URL per confirmar la PR.');
      res.append(el('div','doc-meta',d.message||''));
      const a=el('a','','Obre el formulari de PR a GitHub');a.href=d.compare_url;a.target='_blank';a.rel='noopener';a.style.color='var(--gold)';res.append(a);
      const row=el('div','row');
      const cp=el('button','','⧉ Copia la URL');cp.onclick=()=>copyText(d.compare_url);
      const cpt=el('button','','⧉ Copia títol i descripció');cpt.onclick=()=>copyText(title+'\n\n'+body);
      row.append(cp,cpt);res.append(row);
      loadGit(true);loadSummary();
      window.open(d.compare_url,'_blank','noopener');
    }
  }).catch(()=>{btn.disabled=false;toast('Error de connexió',true)});
};
$('#gitRefresh').onclick=()=>loadGit(true);
$('#gitShowIntegrated').onclick=()=>{showIntegrated=!showIntegrated;renderGit()};
$('#gitFetch').onclick=()=>{
  const b=$('#gitFetch');b.disabled=true;
  postAction('/api/git/fetch',{}).then(d=>{
    b.disabled=false;
    if(d.ok){toast('Fetch fet.'+(d.output?' '+d.output:''));loadGit(true);loadSummary()}
    else{toast(d.error||'Fetch ha fallat',true)}
  }).catch(()=>{b.disabled=false;toast('No s\'ha pogut fer fetch',true)});
};
$('#btnRefreshSummary').onclick=()=>{loadSummary();toast('Panell refrescat.')};
showTab('panel');tabFromHash();
setInterval(()=>{if(activeTab==='panel')loadSummary();else if(activeTab==='feedback')loadFeedback();else if(activeTab==='requests')loadRequests();else if(activeTab==='todo')loadTodo();else if(activeTab==='git'&&$('#prCreateBox').style.display==='none')loadGit(false)},30000);
</script></body></html>"""


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):  # silenci: només errors d'API
        if " 4" in fmt % args or " 5" in fmt % args:
            super().log_message(fmt, *args)

    def _send(self, code: int, body: bytes, content_type: str) -> None:
        self.send_response(code)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _json(self, code: int, obj) -> None:
        self._send(code, json.dumps(obj, ensure_ascii=False).encode(),
                   "application/json; charset=utf-8")

    def _stem(self) -> str | None:
        stem = parse_qs(urlparse(self.path).query).get("id", [""])[0]
        if not ID_RE.match(stem) or not dialogue_path(stem).exists():
            return None
        return stem

    def _body(self) -> dict:
        length = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(length) or b"{}")

    def _query(self, name: str, default: str = "") -> str:
        return parse_qs(urlparse(self.path).query).get(name, [default])[0]

    def _guard_action(self) -> None:
        """Les accions que fan git push o creen PRs necessiten capçalera pròpia.

        Així una web qualsevol no pot fer-ne un POST encreuat al localhost.
        """
        if self.headers.get("X-Hub-Action") != "1":
            raise PermissionError("cal la capçalera X-Hub-Action: 1")
        origin = self.headers.get("Origin")
        if origin:
            parsed = urlparse(origin)
            port = parsed.port
            if (parsed.hostname not in ("127.0.0.1", "localhost")
                    or (port is not None and port != self.server.server_port)):
                raise PermissionError("origen no permès")

    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        try:
            if parsed.path == "/":
                self._send(200, PAGE.encode(), "text/html; charset=utf-8")
            elif parsed.path == "/api/dialogues":
                self._json(200, {"dialogues": list_dialogues(),
                                 "zones": dict(dr.ZONES)})
            elif parsed.path == "/api/dialogue":
                stem = self._stem()
                if stem is None:
                    self._json(404, {"error": "diàleg no trobat"})
                else:
                    self._json(200, project(stem))
            elif parsed.path == "/api/summary":
                self._json(200, hub_summary())
            elif parsed.path == "/api/todo":
                self._json(200, {"entries": read_todo()})
            elif parsed.path == "/api/requests":
                self._json(200, {"requests": hub_data()["requests"]})
            elif parsed.path == "/api/feedback":
                self._json(200, {"feedback": hub_data()["feedback"],
                                 "kinds": list(FEEDBACK_KINDS)})
            elif parsed.path == "/api/docs":
                self._json(200, hub_docs.overview())
            elif parsed.path == "/api/doc":
                try:
                    self._json(200, hub_docs.read_doc(self._query("name")))
                except KeyError as exc:
                    self._json(404, {"error": str(exc)})
            elif parsed.path == "/api/docs/search":
                self._json(200, {"results": hub_docs.search_docs(self._query("q"))})
            elif parsed.path == "/api/doc-asset":
                asset = hub_docs.asset_path(self._query("name"))
                if asset is None:
                    self._json(404, {"error": "recurs no trobat"})
                else:
                    self._send(200, asset.read_bytes(), hub_docs.content_type_for(asset))
            elif parsed.path == "/api/git":
                refresh = self._query("refresh", "0") in ("1", "true", "yes")
                self._json(200, hub_git.overview(with_prs=True, refresh=refresh))
            elif parsed.path == "/api/git/pr-draft":
                try:
                    self._json(200, hub_git.pr_draft(self._query("branch")))
                except (KeyError, ValueError) as exc:
                    self._json(400, {"error": str(exc)})
            else:
                self._json(404, {"error": "ruta no trobada"})
        except Exception as exc:  # l'editor no ha de caure mai en silenci
            self._json(500, {"error": str(exc)})

    def do_POST(self) -> None:
        parsed = urlparse(self.path)
        try:
            if parsed.path == "/api/dialogue":
                stem = self._stem()
                if stem is None:
                    self._json(404, {"error": "diàleg no trobat"})
                    return
                self._json(200, save_dialogue(stem, self._body()))
            elif parsed.path == "/api/mark":
                body = self._body()
                stem = str(body.get("id", ""))
                if not ID_RE.match(stem) or not dialogue_path(stem).exists():
                    self._json(404, {"error": "diàleg no trobat"})
                    return
                self._json(200, mark_dialogue(stem, str(body.get("state", "")),
                                              str(body.get("by", ""))))
            elif parsed.path == "/api/line-reviewed":
                body = self._body()
                stem = str(body.get("id", ""))
                if not ID_RE.match(stem) or not dialogue_path(stem).exists():
                    self._json(404, {"error": "diàleg no trobat"})
                    return
                self._json(200, accept_line(stem, str(body.get("key", ""))))
            elif parsed.path == "/api/todo":
                body = self._body()
                if body.get("action") == "add":
                    self._json(200, add_todo(str(body.get("text", "")),
                                             str(body.get("detail", ""))))
                else:
                    self._json(200, toggle_todo(int(body.get("line", -1)),
                                                bool(body.get("done", False))))
            elif parsed.path == "/api/requests":
                self._json(200, {"ok": True, "entry": add_request(self._body())})
            elif parsed.path == "/api/requests/status":
                body = self._body()
                entry = _changed_entry(hub_data(), "requests", str(body.get("id", "")),
                                       str(body.get("status", "")), REQUEST_STATUSES)
                self._json(200, {"ok": True, "entry": entry})
            elif parsed.path == "/api/feedback":
                self._json(200, {"ok": True, "entry": add_feedback(self._body())})
            elif parsed.path == "/api/feedback/status":
                body = self._body()
                entry = _changed_entry(hub_data(), "feedback", str(body.get("id", "")),
                                       str(body.get("status", "")), FEEDBACK_STATUSES)
                self._json(200, {"ok": True, "entry": entry})
            elif parsed.path == "/api/git/fetch":
                self._guard_action()
                self._json(200, hub_git.fetch_origin())
            elif parsed.path == "/api/git/update-main":
                self._guard_action()
                self._json(200, hub_git.update_main())
            elif parsed.path == "/api/git/update-checkout":
                self._guard_action()
                self._json(200, hub_git.update_checkout())
            elif parsed.path == "/api/git/integrated":
                self._guard_action()
                body = self._body()
                self._json(200, hub_git.mark_integrated(
                    str(body.get("branch", "")),
                    bool(body.get("integrated", True)),
                ))
            elif parsed.path == "/api/git/pr":
                self._guard_action()
                self._json(200, hub_git.create_pr(self._body()))
            else:
                self._json(404, {"error": "ruta no trobada"})
        except PermissionError as exc:
            self._json(403, {"error": str(exc)})
        except (ValueError, KeyError, TypeError, json.JSONDecodeError) as exc:
            self._json(400, {"error": str(exc)})
        except Exception as exc:
            self._json(500, {"error": str(exc)})


# --------------------------------------------------------------- self-test
def self_test() -> int:
    raw = ('{\n\t"npc_id": "prova",\n\t"nodes": {\n\t\t"n1": {\n'
           '\t\t\t"text": "Hola \\u00abmón\\u00bb.\\n\\nSegon paràgraf.",\n'
           '\t\t\t"choices": [{"label": "Què?", "next": "fi", '
           '"condition": {"flag": "x", "value": true}}]\n\t\t},\n'
           '\t\t"fi": {"text": "Adéu.", "choices": []}\n\t}\n}\n')
    before = json.loads(raw)
    out = apply_text_edits(raw, {
        ("nodes", "n1", "text"): "Nou text.\n\nAmb «cometes» i accents: àè.",
        ("nodes", "n1", "choices", 0, "label"): "Com va?",
        ("nodes", "fi", "text"): "",
    })
    after = json.loads(out)
    assert after["nodes"]["n1"]["text"].startswith("Nou text.")
    assert after["nodes"]["n1"]["choices"][0]["label"] == "Com va?"
    assert after["nodes"]["n1"]["choices"][0]["next"] == "fi"
    assert after["nodes"]["n1"]["choices"][0]["condition"] == {"flag": "x", "value": True}
    assert after["nodes"]["fi"]["text"] == ""
    # Fora dels literals editats, el fitxer és byte a byte igual:
    def strip(scope, paths):
        spans = string_spans(scope)
        res = scope
        picked = sorted((spans[p] for p in paths), reverse=True)
        for begin, end in picked:
            res = res[:begin] + '""' + res[end:]
        return res
    paths = [("nodes", "n1", "text"), ("nodes", "n1", "choices", 0, "label"),
             ("nodes", "fi", "text")]
    assert strip(raw, paths) == strip(out, paths), "la resta ha de quedar intacta"
    assert "before" not in after
    # Node sense `speaker` (parla per paragraph_speakers): el payload el pot
    # dur buit igualment; s'ha de saltar, no fer explotar tot el desat.
    payload = {"nodes": {"fi": {"speaker": "", "text": "Fins aviat."}}}
    edits = edits_from_payload(payload, json.loads(raw))
    assert ("nodes", "fi", "speaker") not in edits
    out2 = apply_text_edits(raw, edits)
    assert json.loads(out2)["nodes"]["fi"]["text"] == "Fins aviat."
    assert "speaker" not in json.loads(out2)["nodes"]["fi"]
    # Revisió per línia: editar un text d'un diàleg revisat marca només
    # aquella línia; acceptar-la torna a deixar el fitxer net.
    sample = {"nodes": {"a": {"text": "Hola.", "text_variants": [{"text": "Ei."}]},
                        "b": {"text": "Adéu."}}}
    base = dr.hashes_of(sample)
    assert dr.compute_changed(sample, base) == {}
    sample["nodes"]["a"]["text"] = "Hola, món."
    assert dr.compute_changed(sample, base) == {"a": "editada"}
    sample["nodes"]["b"]["text_variants"] = [{"text": "Adeu."}]
    changed = dr.compute_changed(sample, base)
    assert changed.get("b#v0") == "nova" and changed.get("a") == "editada"
    assert edited_line_keys(sample, {("nodes", "a", "text"): "x",
                                     ("nodes", "a", "text_variants", 0, "text"): "y"}
                            ) == ["a", "a#v0"]
    # Hub: el parseig del TO DO i el canvi de casella no toquen la resta.
    todo_lines = ["## Pendents", "", "- [ ] **Fer X** — detall", "- [x] Fet Y", "text pla"]
    entries = parse_todo_lines(todo_lines)
    assert len(entries) == 2 and entries[0]["title"] == "Fer X" and entries[1]["done"]
    apply_todo_toggle(todo_lines, 2, True)
    assert todo_lines[2].startswith("- [x] **Fer X**") and todo_lines[4] == "text pla"
    raised = False
    try:
        apply_todo_toggle(todo_lines, 4, True)
    except ValueError:
        raised = True
    assert raised, "marcar una línia que no és casella ha de fallar"
    for payload in ({"title": "", "prompt": "x"},):
        raised = False
        try:
            add_request(payload)
        except ValueError:
            raised = True
        assert raised
    raised = False
    try:
        add_feedback({"text": "  "})
    except ValueError:
        raised = True
    assert raised
    # Documentació: render bàsic, wikilinks, rutes segures i auditoria.
    sample = ("---\ntags: [prova]\n---\n# Títol\n\nText amb **negreta** i "
              "[[Inici|inici]] i [[No existeix]].\n\n- [ ] tasca\n\n"
              "| A | B |\n|---|---|\n| 1 | 2 |\n\n```js\nconst x = 1;\n```\n")
    out_html = hub_docs.render_markdown(sample)
    assert "<h1" in out_html and "<strong>negreta</strong>" in out_html
    assert 'class="wikilink"' in out_html and "broken-link" in out_html
    assert "<table>" in out_html and 'type="checkbox"' in out_html
    assert "const x = 1;" in out_html
    assert hub_docs.resolve_doc("Inici") == "Inici"
    assert hub_docs.resolve_doc("../fora") is None
    assert hub_docs.asset_path("../fora.png") is None
    audit = hub_docs.audit_docs()
    assert set(audit["counts"]) == {"pages", "broken", "not_indexed", "orphans"}
    assert audit["counts"]["pages"] >= 1
    assert hub_git.parse_repo_slug("git@github.com:Org/Repo.git") == "Org/Repo"
    assert hub_git.parse_repo_slug("https://github.com/Org/Repo.git") == "Org/Repo"
    body = hub_git.format_pr_body("codi/x", [{"short": "abc1234", "subject": "Prova"}])
    assert "Prova" in body and "codi/x" in body and "## Proves" in body
    raised = False
    try:
        hub_git._valid_branch_name("main")
    except ValueError:
        raised = True
    assert raised
    old_integrated_file = hub_git.INTEGRATED_FILE
    try:
        with tempfile.TemporaryDirectory() as tmp:
            hub_git.INTEGRATED_FILE = Path(tmp) / "integrated_branches.json"
            res = hub_git.mark_integrated("codi/prova", True)
            assert res["ok"] and hub_git._read_integrated() == {"codi/prova"}
            hub_git.mark_integrated("codi/prova", False)
            assert not hub_git._read_integrated()
            raised = False
            try:
                hub_git.mark_integrated("main", True)
            except ValueError:
                raised = True
            assert raised
    finally:
        hub_git.INTEGRATED_FILE = old_integrated_file
    # Actualització fast-forward de main i del checkout en un repo temporal.
    old_root = hub_git.ROOT
    try:
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            bare, work, other = tmp / "origin.git", tmp / "work", tmp / "other"
            bare.mkdir()
            work.mkdir()

            def git(cwd, *args):
                res = hub_git._run_git_at(cwd, list(args))
                assert res.returncode == 0, (args, res.stdout, res.stderr)
                return res

            git(bare, "init", "--bare")
            git(work, "init", "-b", "main")
            git(work, "config", "user.name", "Prova")
            git(work, "config", "user.email", "prova@example.com")
            (work / "fitxer.txt").write_text("A\n", encoding="utf-8")
            git(work, "add", "fitxer.txt")
            git(work, "commit", "-m", "A")
            git(work, "remote", "add", "origin", str(bare))
            git(work, "push", "-u", "origin", "main")
            git(bare, "symbolic-ref", "HEAD", "refs/heads/main")
            git(tmp, "clone", str(bare), str(other))
            git(other, "config", "user.name", "Prova")
            git(other, "config", "user.email", "prova@example.com")
            (other / "fitxer.txt").write_text("B\n", encoding="utf-8")
            git(other, "add", "fitxer.txt")
            git(other, "commit", "-m", "B")
            git(other, "push", "origin", "main")
            hub_git.ROOT = work
            # Branca neta sense commits propis: el checkout es pot avançar.
            git(work, "checkout", "-b", "prova")
            res = hub_git.update_checkout()
            assert res["ok"] and res["updated"], res
            assert (work / "fitxer.txt").read_text(encoding="utf-8") == "B\n"
            assert hub_git._current_branch() == "prova"
            # main no checkoutejada: només s'actualitza la referència local.
            res = hub_git.update_main()
            assert res["ok"] and res["updated"], res
            assert hub_git._git_out("rev-parse", "main") == hub_git._git_out("rev-parse", "origin/main")
            # main checkoutejada i bruta: es rebutja sense tocar el fitxer.
            git(work, "checkout", "main")
            (work / "fitxer.txt").write_text("brut\n", encoding="utf-8")
            (other / "fitxer.txt").write_text("C\n", encoding="utf-8")
            git(other, "add", "fitxer.txt")
            git(other, "commit", "-m", "C")
            git(other, "push", "origin", "main")
            res = hub_git.update_main()
            assert not res["ok"] and "sense commitar" in res["error"], res
            assert (work / "fitxer.txt").read_text(encoding="utf-8") == "brut\n"
            # Neta: el fast-forward actualitza també els fitxers del checkout.
            (work / "fitxer.txt").write_text("B\n", encoding="utf-8")
            res = hub_git.update_main()
            assert res["ok"] and res["updated"], res
            assert (work / "fitxer.txt").read_text(encoding="utf-8") == "C\n"
    finally:
        hub_git.ROOT = old_root
    print("self-test OK: només canvien els literals demanats; l'estructura queda intacta.")
    return 0


def cli_hub(argv: list) -> int | None:
    """Verbs de terminal per als agents (sense servidor). None = mode servidor."""
    if not argv or argv[0] not in ("peticio", "feedback", "llista", "todo-add"):
        return None
    verb, rest = argv[0], argv[1:]
    opts: dict = {}
    i = 0
    while i < len(rest):
        if rest[i].startswith("--") and i + 1 < len(rest):
            opts[rest[i][2:]] = rest[i + 1]
            i += 2
        else:
            i += 1
    try:
        if verb == "peticio":
            entry = add_request({"author": opts.get("autor", "agent"), "dest": opts.get("dest", "Claude (gràfics)"),
                                 "title": opts.get("titol", opts.get("title", "")), "prompt": opts.get("cos", opts.get("prompt", "")),
                                 "context": opts.get("context", "")})
            print(f"Petició {entry['id']} desada per a {entry['dest']}: {entry['title']}")
        elif verb == "feedback":
            entry = add_feedback({"author": opts.get("autor", "terminal"), "kind": opts.get("kind", "altre"),
                                  "text": opts.get("cos", opts.get("text", ""))})
            print(f"Feedback {entry['id']} desat ({entry['kind']}).")
        elif verb == "todo-add":
            print(add_todo(opts.get("titol", opts.get("text", "")), opts.get("detall", opts.get("detail", "")))["entry"])
        else:  # llista
            s = hub_summary(False)
            print(f"Diàlegs: {s['dialogues_total']} ({s['dialogues_by_state']})")
            print(f"To Do: {s['todo_pending']}/{s['todo_total']} pendents · Peticions: {s['requests_pending']} pendents · "
                  f"Feedback: {s['feedback_new']} nous")
            print(f"Git: {s['git']['branch']} @{s['git']['head']} ({s['git']['dirty']} sense commitar · "
                  f"{s['git']['ahead']} per davant / {s['git']['behind']} per darrere de {s['git']['base']})")
            print(f"Docs: {s['docs']['pages']} pàgines · {s['docs']['broken']} enllaços trencats · "
                  f"{s['docs']['not_indexed']} fora de l'índex")
    except (ValueError, KeyError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2
    return 0


def main() -> int:
    cli_result = cli_hub(sys.argv[1:])
    if cli_result is not None:
        return cli_result
    parser = argparse.ArgumentParser(
        description="Hub local de FIB (diàlegs, To Do, peticions, feedback, documentació, git i PRs)")
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--no-browser", action="store_true")
    parser.add_argument("--self-test", action="store_true",
                        help="prova les substitucions sense obrir servidor")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    url = f"http://127.0.0.1:{args.port}/"
    print(f"Hub de FIB a {url} (Ctrl+C per sortir)")
    if not args.no_browser:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nEditor tancat.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
