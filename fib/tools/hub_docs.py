#!/usr/bin/env python3
"""Documentació del vault d'Obsidian per al hub local.

Llegeix només `fib/documentation/FIB/` (les pàgines `.md` del vault) i en
genera el llistat, el cercador, els enllaços creables i un renderitzador
Markdown senzill sense dependències externes. Els enllaços `[[...]]` es
resolen contra les pàgines del vault i els enllaços trencats es marquen a
l'auditoria.
"""
from __future__ import annotations

import html
import re
import subprocess
from pathlib import Path
from urllib.parse import quote

ROOT = Path(__file__).resolve().parents[2]
DOCS_ROOT = ROOT / "fib" / "documentation" / "FIB"
INDEX_PAGE = "Inici"
OBSIDIAN_VAULT = "FIB"

FRONTMATTER_RE = re.compile(r"\A---\s*\n.*?\n---\s*(?:\n|\Z)", re.S)
WIKILINK_RE = re.compile(r"(!?)\[\[([^\]\n]+)\]\]")
MDLINK_RE = re.compile(r"(!?)\[([^\]]*)\]\(([^)\n]+)\)")
FENCE_RE = re.compile(r"^\s*```")
HEADING_RE = re.compile(r"^(#{1,6})\s+(.*?)\s*#*\s*$")
HR_RE = re.compile(r"^\s*(?:---+|\*\*\*+|___+)\s*$")
BULLET_RE = re.compile(r"^\s*[-*+]\s+(.*)$")
ORDERED_RE = re.compile(r"^\s*\d+\.\s+(.*)$")
TASK_RE = re.compile(r"^\[([ xX])\]\s+(.*)$")
TABLE_SEP_RE = re.compile(r"^\s*\|?\s*:?-{2,}:?\s*(?:\|\s*:?-{2,}:?\s*)+\|?\s*$")
IMAGE_EXTS = (".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg", ".avif")
ASSET_TYPES = {
    ".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg",
    ".gif": "image/gif", ".webp": "image/webp", ".svg": "image/svg+xml",
    ".avif": "image/avif",
}

INLINE_RE = re.compile(
    r"(`[^`\n]+`|!\[\[[^\]\n]+\]\]|\[\[[^\]\n]+\]\]|"
    r"!\[[^\]]*\]\([^)\n]+\)|\[[^\]]+\]\([^)\n]+\)|"
    r"\*\*[^*\n]+\*\*|__[^_\n]+__|\*[^*\n]+\*|_[^_\n]+_|~~[^~\n]+~~)"
)


# --------------------------------------------------------------- fitxers del vault
def _doc_files() -> dict[str, Path]:
    """Retorna {clau: ruta} per a totes les pàgines .md del vault."""
    if not DOCS_ROOT.exists():
        return {}
    files: dict[str, Path] = {}
    for path in sorted(DOCS_ROOT.rglob("*.md")):
        if ".obsidian" in path.parts:
            continue
        rel = path.relative_to(DOCS_ROOT).as_posix()
        key = rel[:-3] if rel.endswith(".md") else rel
        files[key] = path
    return files


def _lookup_table(files: dict[str, Path]) -> dict[str, str]:
    """Mapa de noms exactes, minúscules i basenames → clau real."""
    table: dict[str, str] = {}
    by_base: dict[str, list[str]] = {}
    for key in files:
        table[key.lower()] = key
        by_base.setdefault(key.split("/")[-1].lower(), []).append(key)
    for base, keys in by_base.items():
        if len(keys) == 1:
            table.setdefault(base, keys[0])
    return table


def resolve_doc(name: str) -> str | None:
    """Resol un nom (enllaç [[...]] o clau) a una clau de pàgina o None."""
    target = str(name or "").strip().replace("\\", "/")
    if not target:
        return None
    if target.lower().endswith(".md"):
        target = target[:-3]
    files = _doc_files()
    table = _lookup_table(files)
    if target in files:
        return target
    found = table.get(target.lower())
    if found:
        return found
    if "/" not in target:
        found = table.get(target.lower())
        if found:
            return found
    return None


def _modified_paths() -> set[str]:
    """Fitxers del vault modificats respecte HEAD (o sense seguir)."""
    try:
        res = subprocess.run(
            ["git", "-C", str(ROOT), "status", "--porcelain", "--", "fib/documentation/FIB"],
            capture_output=True, text=True, timeout=10,
        )
    except Exception:
        return set()
    out: set[str] = set()
    for line in res.stdout.splitlines():
        if len(line) < 4:
            continue
        path = line[3:].strip()
        if " -> " in path:
            path = path.split(" -> ", 1)[1].strip()
        path = path.strip('"')
        out.add(path)
    return out


def _clean_text(raw: str) -> str:
    raw = raw.replace("\r\n", "\n").replace("\r", "\n")
    return FRONTMATTER_RE.sub("", raw, count=1)


def _title_of(key: str, raw: str) -> str:
    for line in _clean_text(raw).splitlines():
        m = re.match(r"^#\s+(.+?)\s*$", line)
        if m:
            return re.sub(r"[*_`]", "", m.group(1)).strip()
    return key.split("/")[-1]


def _tags_of(raw: str) -> list[str]:
    m = re.match(r"\A---\s*\n(.*?)\n---\s*(?:\n|\Z)", raw, re.S)
    if not m:
        return []
    for line in m.group(1).splitlines():
        if line.strip().lower().startswith("tags:"):
            val = line.split(":", 1)[1].strip()
            if val.startswith("[") and val.endswith("]"):
                return [t.strip().strip("'\"") for t in val[1:-1].split(",") if t.strip()]
            return [t.strip() for t in val.split() if t.strip()]
    return []


def _strip_code(text: str) -> str:
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    text = re.sub(r"`[^`\n]*`", "", text)
    return text


def _iter_links(raw: str):
    """Itera (target, label, és_embed) dels enllaços [[...]] del text."""
    text = _strip_code(_clean_text(raw))
    for m in WIKILINK_RE.finditer(text):
        embed, inner = bool(m.group(1)), m.group(2).strip()
        target = inner.split("|", 1)[0].split("#", 1)[0].strip()
        label = inner.split("|", 1)[1].strip() if "|" in inner else target
        if target:
            yield target, label, embed


# --------------------------------------------------------------- llistat / cerca / auditoria
def list_docs() -> list[dict]:
    files = _doc_files()
    modified = _modified_paths()
    pages: list[dict] = []
    for key, path in files.items():
        try:
            raw = path.read_text(encoding="utf-8")
        except Exception:
            continue
        rel = path.relative_to(ROOT).as_posix()
        pages.append({
            "name": key,
            "filename": path.relative_to(DOCS_ROOT).as_posix(),
            "title": _title_of(key, raw),
            "tags": _tags_of(raw),
            "modified": rel in modified,
            "words": len(_clean_text(raw).split()),
        })
    pages.sort(key=lambda p: (0 if p["name"] == INDEX_PAGE else 1, p["title"].lower()))
    return pages


def search_docs(query: str) -> list[dict]:
    q = str(query or "").strip().lower()
    if not q:
        return []
    terms = [t for t in q.split() if t]
    results: list[dict] = []
    for key, path in _doc_files().items():
        try:
            raw = path.read_text(encoding="utf-8")
        except Exception:
            continue
        clean = _clean_text(raw)
        title = _title_of(key, raw)
        hits: list[dict] = []
        hay_title = (key + " " + title).lower()
        if all(t in hay_title for t in terms):
            hits.append({"line": 0, "snippet": title})
        for no, line in enumerate(raw.splitlines(), 1):
            low = line.lower()
            if all(t in low for t in terms):
                snippet = line.strip()
                if len(snippet) > 220:
                    pos = min(low.find(t) for t in terms)
                    start = max(0, pos - 80)
                    snippet = ("…" if start else "") + snippet[start:start + 220] + "…"
                hits.append({"line": no, "snippet": snippet})
                if len(hits) >= 4:
                    break
        if hits:
            results.append({"name": key, "title": title, "hits": hits})
    return results[:80]


def audit_docs() -> dict:
    files = _doc_files()
    lookup = _lookup_table(files)
    inbound: dict[str, list[str]] = {key: [] for key in files}
    indexed: set[str] = set()
    broken: list[dict] = []
    for key, path in files.items():
        try:
            raw = path.read_text(encoding="utf-8")
        except Exception:
            continue
        for target, label, embed in _iter_links(raw):
            resolved = lookup.get(target.replace("\\", "/").lower())
            if resolved is None and target.lower().endswith(".md"):
                resolved = lookup.get(target[:-3].lower())
            if resolved is None:
                # Els adjunts (imatges) no són pàgines: no els comptem com a trencats.
                if Path(target).suffix.lower() in IMAGE_EXTS:
                    continue
                broken.append({"from": key, "target": target, "label": label, "embed": embed})
                continue
            if resolved == key:
                continue
            inbound[resolved].append(key)
            if key == INDEX_PAGE:
                indexed.add(resolved)
    not_indexed = sorted(
        key for key in files if key != INDEX_PAGE and key not in indexed
    )
    orphans = sorted(
        key for key in files
        if key != INDEX_PAGE and not any(src != key for src in inbound.get(key, []))
    )
    return {
        "broken": sorted(broken, key=lambda b: (b["from"], b["target"])),
        "not_indexed": not_indexed,
        "orphans": orphans,
        "counts": {
            "pages": len(files), "broken": len(broken),
            "not_indexed": len(not_indexed), "orphans": len(orphans),
        },
    }


def overview() -> dict:
    pages = list_docs()
    audit = audit_docs()
    return {
        "pages": pages,
        "index": INDEX_PAGE,
        "obsidian_vault": OBSIDIAN_VAULT,
        "audit": audit,
        "counts": audit["counts"],
    }


# --------------------------------------------------------------- Markdown → HTML
def _esc(value: str) -> str:
    return html.escape(str(value), quote=True)


def _slug(text: str) -> str:
    slug = re.sub(r"[^\wÀ-ÿ-]+", "-", text.strip().lower(), flags=re.UNICODE)
    return slug.strip("-") or "seccio"


def _inline(text: str, lookup: dict[str, str]) -> str:
    out: list[str] = []
    pos = 0
    for m in INLINE_RE.finditer(text):
        if m.start() > pos:
            out.append(html.escape(text[pos:m.start()]))
        tok = m.group(0)
        if tok.startswith("`") and tok.endswith("`"):
            out.append("<code>" + html.escape(tok[1:-1]) + "</code>")
        elif tok.startswith("![["):
            m2 = WIKILINK_RE.match(tok)
            inner = m2.group(2).strip() if m2 else ""
            target = inner.split("|", 1)[0].split("#", 1)[0].strip()
            label = inner.split("|", 1)[1].strip() if "|" in inner else target
            suffix = Path(target).suffix.lower()
            if suffix in IMAGE_EXTS:
                out.append(f'<img class="doc-img" src="/api/doc-asset?name={quote(target)}" alt="{_esc(label)}" loading="lazy">')
            else:
                out.append(_wikilink(target, label, lookup))
        elif tok.startswith("[["):
            m2 = WIKILINK_RE.match(tok)
            inner = m2.group(2).strip() if m2 else ""
            target = inner.split("|", 1)[0].split("#", 1)[0].strip()
            label = inner.split("|", 1)[1].strip() if "|" in inner else target
            out.append(_wikilink(target, label, lookup))
        elif tok.startswith("!["):
            m2 = MDLINK_RE.match(tok)
            alt, url = (m2.group(2), m2.group(3).strip()) if m2 else ("", "")
            if re.match(r"^https?://", url, re.I):
                out.append(f'<img class="doc-img" src="{_esc(url)}" alt="{_esc(alt)}" loading="lazy">')
            elif Path(url).suffix.lower() in IMAGE_EXTS:
                out.append(f'<img class="doc-img" src="/api/doc-asset?name={quote(url)}" alt="{_esc(alt)}" loading="lazy">')
            else:
                out.append(html.escape(alt))
        elif tok.startswith("["):
            m2 = MDLINK_RE.match(tok)
            label, url = (m2.group(2), m2.group(3).strip()) if m2 else (tok, "")
            if re.match(r"^https?://|^mailto:", url, re.I):
                out.append(f'<a href="{_esc(url)}" target="_blank" rel="noopener noreferrer">{html.escape(label)}</a>')
            elif url.endswith(".md") or lookup.get(url.replace("\\", "/").lower()) is not None:
                target = url[:-3] if url.lower().endswith(".md") else url
                out.append(_wikilink(target, label or target, lookup))
            elif url.startswith("#"):
                out.append(f'<a href="{_esc(url)}">{html.escape(label)}</a>')
            else:
                out.append(f'<span title="{_esc(url)}">{html.escape(label)}</span>')
        elif tok.startswith("**") and tok.endswith("**"):
            out.append("<strong>" + _inline(tok[2:-2], lookup) + "</strong>")
        elif tok.startswith("__") and tok.endswith("__"):
            out.append("<strong>" + _inline(tok[2:-2], lookup) + "</strong>")
        elif tok.startswith("~~") and tok.endswith("~~"):
            out.append("<del>" + _inline(tok[2:-2], lookup) + "</del>")
        elif tok.startswith("*") and tok.endswith("*"):
            out.append("<em>" + _inline(tok[1:-1], lookup) + "</em>")
        elif tok.startswith("_") and tok.endswith("_"):
            out.append("<em>" + _inline(tok[1:-1], lookup) + "</em>")
        else:
            out.append(html.escape(tok))
        pos = m.end()
    if pos < len(text):
        out.append(html.escape(text[pos:]))
    return "".join(out)


def _wikilink(target: str, label: str, lookup: dict[str, str]) -> str:
    key = lookup.get(target.replace("\\", "/").lower())
    if key is None and target.lower().endswith(".md"):
        key = lookup.get(target[:-3].lower())
    if key:
        return (f'<a class="wikilink" href="#doc={quote(key)}" '
                f'data-doc="{_esc(key)}">{html.escape(label or key)}</a>')
    return (f'<span class="broken-link" title="Enllaç trencat: {_esc(target)}">'
            f'{html.escape(label or target)}</span>')


def _split_table_row(line: str) -> list[str]:
    text = line.strip()
    if text.startswith("|"):
        text = text[1:]
    if text.endswith("|"):
        text = text[:-1]
    cells: list[str] = []
    cur: list[str] = []
    i = 0
    while i < len(text):
        ch = text[i]
        if ch == "\\" and i + 1 < len(text) and text[i + 1] == "|":
            cur.append("|")
            i += 2
            continue
        if ch == "|":
            cells.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
        i += 1
    cells.append("".join(cur).strip())
    return cells


def _is_table_start(lines: list[str], i: int) -> bool:
    return (i + 1 < len(lines) and "|" in lines[i]
            and bool(TABLE_SEP_RE.match(lines[i + 1])))


def _is_block_start(lines: list[str], i: int) -> bool:
    line = lines[i]
    return bool(
        not line.strip() or FENCE_RE.match(line) or HEADING_RE.match(line)
        or HR_RE.match(line) or line.lstrip().startswith(">")
        or BULLET_RE.match(line) or ORDERED_RE.match(line)
        or _is_table_start(lines, i)
    )


def _render_blocks(lines: list[str], lookup: dict[str, str]) -> str:
    out: list[str] = []
    i = 0
    n = len(lines)
    while i < n:
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        if FENCE_RE.match(line):
            lang = line.strip()[3:].strip().split()[0] if line.strip()[3:].strip() else ""
            i += 1
            code: list[str] = []
            while i < n and not FENCE_RE.match(lines[i]):
                code.append(lines[i])
                i += 1
            if i < n:
                i += 1
            cls = f' class="lang-{_esc(lang)}"' if lang else ""
            out.append(f"<pre><code{cls}>{html.escape(chr(10).join(code))}</code></pre>")
            continue
        m = HEADING_RE.match(line)
        if m:
            level = len(m.group(1))
            content = m.group(2).strip()
            out.append(f'<h{level} id="{_esc(_slug(content))}">{_inline(content, lookup)}</h{level}>')
            i += 1
            continue
        if HR_RE.match(line):
            out.append("<hr>")
            i += 1
            continue
        if line.lstrip().startswith(">"):
            block: list[str] = []
            while i < n and lines[i].lstrip().startswith(">"):
                inner = lines[i].lstrip()[1:]
                block.append(inner[1:] if inner.startswith(" ") else inner)
                i += 1
            out.append("<blockquote>" + _render_blocks(block, lookup) + "</blockquote>")
            continue
        if _is_table_start(lines, i):
            headers = _split_table_row(lines[i])
            i += 2
            rows: list[list[str]] = []
            while i < n and lines[i].strip() and "|" in lines[i]:
                rows.append(_split_table_row(lines[i]))
                i += 1
            head_html = "".join(f"<th>{_inline(c, lookup)}</th>" for c in headers)
            body_html = "".join(
                "<tr>" + "".join(f"<td>{_inline(c, lookup)}</td>" for c in row) + "</tr>"
                for row in rows
            )
            out.append(f"<table><thead><tr>{head_html}</tr></thead><tbody>{body_html}</tbody></table>")
            continue
        if BULLET_RE.match(line) or ORDERED_RE.match(line):
            ordered = bool(ORDERED_RE.match(line)) and not BULLET_RE.match(line)
            pattern = ORDERED_RE if ordered else BULLET_RE
            items: list[str] = []
            while i < n:
                mm = pattern.match(lines[i])
                if not mm:
                    if (items and lines[i].strip()
                            and not _is_block_start(lines, i) and lines[i].startswith((" ", "\t"))):
                        items[-1] += " " + lines[i].strip()
                        i += 1
                        continue
                    break
                item_text = mm.group(1).strip()
                task = TASK_RE.match(item_text)
                if task:
                    checked = " checked" if task.group(1).lower() == "x" else ""
                    item_html = f'<input type="checkbox" disabled{checked}> ' + _inline(task.group(2), lookup)
                else:
                    item_html = _inline(item_text, lookup)
                items.append(f"<li>{item_html}</li>")
                i += 1
            tag = "ol" if ordered else "ul"
            out.append(f"<{tag}>" + "".join(items) + f"</{tag}>")
            continue
        para: list[str] = []
        while i < n and not _is_block_start(lines, i):
            para.append(lines[i].strip())
            i += 1
        out.append("<p>" + _inline(" ".join(para), lookup) + "</p>")
    return "\n".join(out)


def render_markdown(raw: str, lookup: dict[str, str] | None = None) -> str:
    if lookup is None:
        lookup = _lookup_table(_doc_files())
    text = _clean_text(raw)
    return _render_blocks(text.split("\n"), lookup)


# --------------------------------------------------------------- lectura d'una pàgina
def read_doc(name: str) -> dict:
    files = _doc_files()
    lookup = _lookup_table(files)
    key = resolve_doc(name)
    if key is None or key not in files:
        raise KeyError(f"pàgina no trobada: {name}")
    path = files[key]
    raw = path.read_text(encoding="utf-8")
    # Enllaços entrants d'altres pàgines
    backlinks: list[str] = []
    for other, opath in files.items():
        if other == key:
            continue
        try:
            oraw = opath.read_text(encoding="utf-8")
        except Exception:
            continue
        if any(lookup.get(t.replace("\\", "/").lower()) == key
               or (t.lower().endswith(".md") and lookup.get(t[:-3].lower()) == key)
               for t, _label, _embed in _iter_links(oraw)):
            backlinks.append(other)
    modified = (ROOT / path.relative_to(ROOT)).as_posix() in _modified_paths()
    audit = audit_docs()
    broken_here = [b for b in audit["broken"] if b["from"] == key]
    return {
        "name": key,
        "filename": path.relative_to(DOCS_ROOT).as_posix(),
        "title": _title_of(key, raw),
        "tags": _tags_of(raw),
        "html": render_markdown(raw, lookup),
        "backlinks": sorted(backlinks, key=lambda x: (x != INDEX_PAGE, x.lower())),
        "modified": modified,
        "broken_links": broken_here,
        "obsidian_vault": OBSIDIAN_VAULT,
    }


def asset_path(name: str) -> Path | None:
    """Ruta segura d'una imatge del vault (o None si no existeix)."""
    target = str(name or "").strip().replace("\\", "/")
    if not target or ".." in target.split("/"):
        return None
    if Path(target).suffix.lower() not in ASSET_TYPES:
        return None
    candidates = [DOCS_ROOT / target]
    if "/" not in target:
        candidates += [p for p in DOCS_ROOT.rglob(target) if p.is_file()]
    root = DOCS_ROOT.resolve()
    for path in candidates:
        try:
            resolved = path.resolve()
            resolved.relative_to(root)
        except Exception:
            continue
        if resolved.is_file():
            return resolved
    return None


def content_type_for(path: Path) -> str:
    return ASSET_TYPES.get(path.suffix.lower(), "application/octet-stream")
