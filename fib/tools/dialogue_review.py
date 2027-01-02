#!/usr/bin/env python3
"""Eina de revisió de diàlegs (fase 1 del workflow de reescriptura).

Els diàlegs viuen a `fib/dialogues/*.json` i aquest camp a l'arrel de cada
fitxer diu com està la revisió de textos (NO forma part del joc):

    "_review": {"state": "pending", "zone": "raso",
                "origin_author": "...", "origin_since": "2026-12-26",
                "by": "", "date": "", "notes": ""}

Estats: pending | draft | reviewed | locked.

Subcomandes:
    seed            afegeix `_review` als fitxers que no en tenen (preserva
                    el format existent: només insereix una línia a dalt)
    register        genera `documentation/FIB/Registre de diàlegs.md`
    check [--strict] valida estructura de tots els diàlegs
    status          recompte per estat i zona
    mark-reviewed ID... [--zone Z] [--origin-author A] [--by NOM]
    mark-pending   ID... [--zone Z]
    baseline       guarda el hash de cada línia dels diàlegs revisats
    changed        llista les línies editades o noves des de la revisió

Revisió per línia: quan un diàleg es marca revisat, `baseline` desa a
`tools/review_baseline.json` el hash de cada text (`tools/review_baseline.json`
no és part del joc). Si després algú edita una línia d'un diàleg revisat,
`check` ho avisa per aquella línia concreta i l'editor local la marca
per revisar — caldrà repassar només la línia, no tot el diàleg.

Només biblioteca estàndard. S'executa des de l'arrel del repo:
    python3 fib/tools/dialogue_review.py check
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIALOGUES = ROOT / "fib" / "dialogues"
SCRIPTS = ROOT / "fib" / "scripts"
REGISTRY = ROOT / "fib" / "documentation" / "FIB" / "Registre de diàlegs.md"
# Hash de cada línia tal com era quan es va marcar revisada, per fitxer.
BASELINE_PATH = ROOT / "fib" / "tools" / "review_baseline.json"

STATES = ("pending", "draft", "reviewed", "locked")

# Ordre i etiqueta de cada zona al registre.
ZONES = [
    ("raso", "El Raso"),
    ("mansion", "La mansió · El Banquet"),
    ("motel", "El Motel"),
    ("carretera", "Carretera i viatges"),
    ("caos_arrabal", "Ciudad Caos · El Arrabal"),
    ("caos_casco", "Ciudad Caos · El Casco Viejo"),
    ("caos_ensanche", "Ciudad Caos · El Ensanche"),
    ("caos_estacion", "Ciudad Caos · La Estación"),
    ("granada", "Granada"),
    ("puerto", "Puerto Hundido"),
    ("zaragoza", "Zaragoza"),
    ("terrassa", "Terrassa · Hospital Universitari"),
    ("ambientals", "Converses ambientals i sistema"),
    ("altres", "Altres"),
]
ZONE_LABEL = dict(ZONES)

# Scripts que col·loquen NPCs: de quina zona és cada `dialogue_id` que hi surt.
SPAWNER_ZONE = {
    "raso_npc_spawner.gd": "raso", "raso_community.gd": "raso",
    "raso_government.gd": "raso", "esglesia_spawner.gd": "raso",
    "ajuntament_spawner.gd": "raso", "hospital_spawner.gd": "raso",
    "camp_spawner.gd": "raso", "conserves_spawner.gd": "raso",
    "npc_spawner.gd": "mansion", "motel_spawner.gd": "motel",
    "caos_arrabal_spawner.gd": "caos_arrabal",
    "caos_casco_spawner.gd": "caos_casco", "caos_caridad_spawner.gd": "caos_casco",
    "caos_coso_spawner.gd": "caos_casco",
    "caos_ensanche_spawner.gd": "caos_ensanche",
    "caos_estacion_spawner.gd": "caos_estacion",
    "caos_almacen_spawner.gd": "caos_estacion",
    "granada_spawner.gd": "granada",
    "puerto_hundido_spawner.gd": "puerto", "puerto_cauce_spawner.gd": "puerto",
    "zaragoza_asamblea_spawner.gd": "zaragoza",
    "hospital_universitari_spawner.gd": "terrassa",
    "hospital_universitari_interior_spawner.gd": "terrassa",
}

# Fitxers heretats sense prefix clar (es refereixen per npc_id, no per spawner).
ZONE_BY_ID = {
    "alcalde": "raso", "carlos": "raso", "sargento": "raso",
    "guarda": "mansion", "guarda_vip": "mansion", "guarda_despatx": "mansion",
    "guarda_ajuntament": "raso", "capella": "raso", "feligres": "raso",
    "habitant_raso": "raso", "doctor_garcia": "raso", "pilar": "raso",
    "raso_guarda": "raso", "raso_govern": "raso", "paco": "raso",
    "vandal_lider": "raso", "vandal_guarda": "raso", "traginer_port": "raso",
    "acte_public_andres": "raso", "converses_npc": "ambientals",
    "llit": "ambientals", "casa_intrusio": "raso",
    "casa_intrusio_reincident": "raso", "casa_intrusio_suborn_25": "raso",
    "casa_intrusio_suborn_40": "raso", "casa_intrusio_suborn_60": "raso",
    "cambrer": "mansion", "cuiner": "mansion", "mutant": "mansion",
    "mercader": "mansion", "viatger": "mansion", "innkeeper": "mansion",
    "vip_magnat": "mansion", "vip_directora": "mansion",
    "elias": "motel", "jonatan": "motel", "maria_motel": "motel",
    "hospital_universitari": "terrassa", "caravana": "carretera",
}

# Prefixos de fitxers nous: si segueixen la convenció, la zona surt sola.
ZONE_PREFIX = [
    ("raso_", "raso"), ("puerto_", "puerto"), ("granada_", "granada"),
    ("arrabal_", "caos_arrabal"), ("casco_", "caos_casco"),
    ("coso_", "caos_casco"), ("ensanche_", "caos_ensanche"),
    ("estacion_", "caos_estacion"), ("carretera_", "carretera"),
    ("camio", "carretera"), ("camioneta", "carretera"),
    ("cotxe", "carretera"), ("conserves_", "raso"),
]


def dialogue_files() -> list[Path]:
    return sorted(DIALOGUES.glob("*.json"))


def load(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def spawner_zones() -> dict[str, str]:
    """Mapa dialogue_id -> zona segons els spawners (i altres scripts lògics)."""
    found: dict[str, str] = {}
    for script in SCRIPTS.rglob("*.gd"):
        zone = SPAWNER_ZONE.get(script.name)
        if zone is None:
            continue
        text = script.read_text(encoding="utf-8", errors="ignore")
        for did in re.findall(r'"dialogue_id":\s*&"([^"]+)"', text):
            found.setdefault(did, zone)
        # Mapes tipus DIALOGUE_IDS: "Nom": &"id" (Ajuntament).
        for did in re.findall(r'":\s*&"([^"]+)"', text):
            found.setdefault(did, zone)
    return found


def zone_for(did: str, from_spawners: dict[str, str]) -> str:
    if did in ZONE_BY_ID:
        return ZONE_BY_ID[did]
    if did in from_spawners:
        return from_spawners[did]
    for prefix, zone in ZONE_PREFIX:
        if did.startswith(prefix):
            return zone
    return "altres"


def origin_of(path: Path) -> tuple[str, str]:
    """Autor i data del commit que va crear el fitxer (informatiu, no prova)."""
    rel = path.relative_to(ROOT)
    try:
        out = subprocess.run(
            ["git", "log", "--follow", "--diff-filter=A",
             "--format=%an|%ad", "--date=short", "--", str(rel)],
            capture_output=True, text=True, cwd=ROOT, timeout=30,
        ).stdout.strip().splitlines()
    except Exception:
        return "", ""
    if not out:
        return "", ""
    author, _, when = out[-1].partition("|")
    return author.strip(), when.strip()


def referenced_ids() -> set[str]:
    refs: set[str] = set()
    for script in SCRIPTS.rglob("*.gd"):
        text = script.read_text(encoding="utf-8", errors="ignore")
        refs |= set(re.findall(r'"dialogue_id":\s*&"([A-Za-z0-9_]+)"', text))
        refs |= set(re.findall(r'&"([A-Za-z0-9_]+)"', text))
    return refs


def review_of(dlg: dict) -> dict:
    rev = dlg.get("_review")
    return rev if isinstance(rev, dict) else {}


# ------------------------------------------------- revisió per línia (hashs)
def line_hash(text: str) -> str:
    return hashlib.sha1((text or "").encode("utf-8")).hexdigest()[:12]


def paragraph_lines(dlg: dict) -> dict[str, str]:
    """Clau estable de cada línia editable -> text actual.

    Nodes: el `text` sencer del node (clau = id del node) i cada variant
    (`node#v0`, `node#v1`...). Converses ambientals: `conversa#índex`.
    """
    out: dict[str, str] = {}
    if isinstance(dlg.get("conversations"), list):
        for conv in dlg["conversations"]:
            if not isinstance(conv, dict):
                continue
            for i, ln in enumerate(conv.get("lines") or []):
                if isinstance(ln, dict):
                    out[f"{conv.get('id', '?')}#{i}"] = str(ln.get("text", ""))
        return out
    for node_id, node in (dlg.get("nodes") or {}).items():
        if not isinstance(node, dict):
            continue
        if "text" in node:
            out[str(node_id)] = str(node.get("text", ""))
        for i, variant in enumerate(node.get("text_variants") or []):
            if isinstance(variant, dict) and "text" in variant:
                out[f"{node_id}#v{i}"] = str(variant.get("text", ""))
    return out


def hashes_of(dlg: dict) -> dict[str, str]:
    return {k: line_hash(v) for k, v in paragraph_lines(dlg).items()}


def load_baseline() -> dict:
    try:
        data = json.loads(BASELINE_PATH.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) else {}
    except Exception:
        return {}


def save_baseline(baseline: dict) -> None:
    BASELINE_PATH.write_text(
        json.dumps(baseline, ensure_ascii=False, indent=1, sort_keys=True) + "\n",
        encoding="utf-8")


def compute_changed(dlg: dict, baseline_entry: dict | None) -> dict[str, str]:
    """{clau: 'editada'|'nova'|'esborrada'} contra la línia base revisada."""
    if not baseline_entry:
        return {}
    current = hashes_of(dlg)
    out: dict[str, str] = {}
    for key, h in current.items():
        if key not in baseline_entry:
            out[key] = "nova"
        elif baseline_entry[key] != h:
            out[key] = "editada"
    for key in baseline_entry:
        if key not in current:
            out[key] = "esborrada"
    return out


def changed_for(stem: str, dlg: dict, baseline: dict | None = None) -> dict[str, str]:
    """Canvis des de la revisió; buit si el fitxer no està revisat/en té base."""
    rev = review_of(dlg)
    if rev.get("state") not in ("reviewed", "locked"):
        return {}
    base = load_baseline() if baseline is None else baseline
    return compute_changed(dlg, base.get(stem))


def accept_lines(stem: str, dlg: dict, keys: list[str]) -> None:
    """Marca unes línies concretes com a revisades (des de l'editor local)."""
    current = hashes_of(dlg)
    baseline = load_baseline()
    entry = dict(baseline.get(stem) or {})
    for key in keys:
        if key in current:
            entry[key] = current[key]
        else:
            entry.pop(key, None)
    baseline[stem] = entry
    save_baseline(baseline)


def refresh_baseline(stem: str, dlg: dict) -> None:
    baseline = load_baseline()
    baseline[stem] = hashes_of(dlg)
    save_baseline(baseline)


def cmd_baseline(_args) -> int:
    baseline = load_baseline()
    made = 0
    for path in dialogue_files():
        try:
            dlg = load(path)
        except Exception:
            continue
        if review_of(dlg).get("state") in ("reviewed", "locked"):
            baseline[path.stem] = hashes_of(dlg)
            made += 1
    save_baseline(baseline)
    print(f"Línia base guardada per a {made} diàlegs revisats a {BASELINE_PATH.relative_to(ROOT)}.")
    return 0


def cmd_changed(_args) -> int:
    baseline = load_baseline()
    total = 0
    for path in dialogue_files():
        try:
            dlg = load(path)
        except Exception:
            continue
        changed = changed_for(path.stem, dlg, baseline)
        if changed:
            total += len(changed)
            detail = ", ".join(f"{k} ({v})" for k, v in sorted(changed.items()))
            print(f"⚠ {path.stem}: {len(changed)} línies per revisar: {detail}")
    print(f"\n{total} línies editades o noves en diàlegs revisats.")
    return 0


def count_of(dlg: dict) -> int:
    if isinstance(dlg.get("conversations"), list):
        return len(dlg["conversations"])
    nodes = dlg.get("nodes")
    return len(nodes) if isinstance(nodes, dict) else 0


# ---------------------------------------------------------------- seed
def cmd_seed(_args) -> int:
    from_spawners = spawner_zones()
    seeded = 0
    for path in dialogue_files():
        stem = path.stem
        raw = path.read_text(encoding="utf-8")
        if '"_review"' in raw[:4000]:
            continue
        dlg = json.loads(raw)
        did = str(dlg.get("npc_id") or stem)
        author, since = origin_of(path)
        review = {
            "state": "pending",
            "zone": zone_for(did, from_spawners),
            "origin_author": author,
            "origin_since": since,
            "by": "",
            "date": "",
            "notes": "",
        }
        line = '  "_review": ' + json.dumps(review, ensure_ascii=False) + ",\n"
        first, _, rest = raw.partition("\n")
        if first.strip() == "{" and rest:
            # Mateixa indentació que la segona línia del fitxer.
            indent = re.match(r"[ \t]*", rest.splitlines()[0]).group(0) or "  "
            line = line.replace("  ", indent, 1)
            path.write_text("{\n" + line + rest, encoding="utf-8")
        else:  # format inesperat: reescriu sencer preservant l'ordre de claus
            dlg["_review"] = review
            path.write_text(json.dumps(dlg, ensure_ascii=False, indent=2) + "\n",
                            encoding="utf-8")
        seeded += 1
        print(f"seed  {stem}  zona={review['zone']}  origen={author or '?'} {since}")
    print(f"\n{seeded} fitxers sembrats; {len(dialogue_files()) - seeded} ja en tenien.")
    return 0


# ---------------------------------------------------------------- mark
def _set_review_fields(path: Path, **fields) -> None:
    """Canvia camps de `_review` sense reformatar la resta del fitxer."""
    raw = path.read_text(encoding="utf-8")
    for key, value in fields.items():
        pattern = re.compile(r'("%s": )"[^"]*"' % re.escape(key))
        start = raw.find('"_review"')
        m = pattern.search(raw, start if start >= 0 else 0)
        if m:
            raw = raw[:m.start()] + m.group(1) + json.dumps(value, ensure_ascii=False) + raw[m.end():]
    path.write_text(raw, encoding="utf-8")


def cmd_mark(args) -> int:
    targets: list[Path] = []
    for path in dialogue_files():
        try:
            dlg = load(path)
        except Exception:
            continue
        rev = review_of(dlg)
        if args.ids and path.stem not in args.ids and str(dlg.get("npc_id")) not in args.ids:
            continue
        if args.zone and rev.get("zone") != args.zone:
            continue
        if args.origin_author and rev.get("origin_author") != args.origin_author:
            continue
        targets.append(path)
    if not targets:
        print("Cap diàleg coincideix amb el filtre.")
        return 1
    if args.command == "mark-reviewed":
        today = date.today().isoformat()
        for path in targets:
            _set_review_fields(path, state="reviewed", date=today,
                               **({"by": args.by} if args.by else {}))
            # La línia base per línia queda amb el text tal com s'ha revisat.
            refresh_baseline(path.stem, load(path))
        print(f"{len(targets)} diàlegs marcats com a revisats ({today}).")
    else:
        baseline = load_baseline()
        for path in targets:
            _set_review_fields(path, state="pending", date="", by="")
            baseline.pop(path.stem, None)
        save_baseline(baseline)
        print(f"{len(targets)} diàlegs tornats a pendents.")
    return 0


# ---------------------------------------------------------------- check
def validate(path: Path) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []
    stem = path.stem
    try:
        dlg = load(path)
    except Exception as exc:
        return [f"JSON invàlid: {exc}"], warnings
    if not isinstance(dlg, dict):
        return ["l'arrel no és un objecte JSON"], warnings

    rev = dlg.get("_review")
    if not isinstance(rev, dict):
        errors.append("falta `_review` (executa `seed`)")
    else:
        if rev.get("state") not in STATES:
            errors.append(f"estat de revisió no vàlid: {rev.get('state')!r} "
                          f"(fes {', '.join(STATES)})")
        if not str(rev.get("zone", "")).strip():
            errors.append("`_review.zone` buida")
        if rev.get("state") in ("reviewed", "locked"):
            if not str(rev.get("by", "")).strip():
                warnings.append("revisat sense autor (`_review.by` buit)")
            if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", str(rev.get("date", ""))):
                warnings.append("revisat sense data (`_review.date`)")
            changed = changed_for(stem, dlg)
            if changed:
                detail = ", ".join(f"{k} ({v})" for k, v in sorted(changed.items()))
                warnings.append(f"{len(changed)} línies editades o noves des de "
                                f"la revisió, per repassar: {detail}")

    if isinstance(dlg.get("conversations"), list):
        for conv in dlg["conversations"]:
            cid = conv.get("id", "?") if isinstance(conv, dict) else "?"
            if not isinstance(conv, dict) or not conv.get("a") or not conv.get("b"):
                errors.append(f"conversa {cid}: falten `a`/`b`")
            elif not conv.get("lines"):
                errors.append(f"conversa {cid}: sense línies")
        return errors, warnings

    if str(dlg.get("npc_id", "")) != stem:
        warnings.append(f"`npc_id` és {dlg.get('npc_id')!r} i el fitxer es diu {stem}")
    nodes = dlg.get("nodes")
    if not isinstance(nodes, dict) or not nodes:
        errors.append("falta `nodes` o és buit")
        return errors, warnings
    start = dlg.get("start_node")
    if start not in nodes:
        errors.append(f"`start_node` {start!r} no existeix a `nodes`")

    reachable: set[str] = set()
    stack = [start] + [c.get("node") for c in dlg.get("condition_start", []) or []
                       if isinstance(c, dict)]
    while stack:
        node_id = stack.pop()
        if node_id in reachable or node_id not in nodes:
            continue
        reachable.add(node_id)
        node = nodes[node_id]
        if isinstance(node, dict):
            stack += [c.get("next") for c in node.get("choices", []) or []
                      if isinstance(c, dict) and c.get("next")]

    for node_id, node in nodes.items():
        if not isinstance(node, dict):
            errors.append(f"node {node_id}: no és un objecte")
            continue
        for choice in node.get("choices", []) or []:
            if isinstance(choice, dict):
                nxt = choice.get("next")
                if nxt is not None and nxt != "" and nxt not in nodes:
                    errors.append(f"node {node_id}: `next` inexistent {nxt!r}")
        speakers = node.get("paragraph_speakers")
        if isinstance(speakers, list):
            paras = str(node.get("text", "")).count("\n\n") + 1
            if len(speakers) != paras:
                warnings.append(f"node {node_id}: `paragraph_speakers` té "
                                f"{len(speakers)} entrades per a {paras} paràgrafs")
        for variant in node.get("text_variants", []) or []:
            if not (isinstance(variant, dict) and variant.get("text")):
                warnings.append(f"node {node_id}: variant sense `text`")
    orphan = sorted(set(nodes) - reachable)
    if orphan:
        warnings.append("nodes no arribables des de l'inici (poden entrar per "
                        f"efectes o `start_dialogue_at`): {', '.join(orphan)}")
    return errors, warnings


def cmd_check(args) -> int:
    n_err = n_warn = 0
    for path in dialogue_files():
        errors, warnings = validate(path)
        for msg in errors:
            print(f"ERROR  {path.name}: {msg}")
        for msg in warnings:
            print(f"avís   {path.name}: {msg}")
        n_err += len(errors)
        n_warn += len(warnings)
    stale = registry_stale_error()
    if stale:
        print(f"ERROR  Registre de diàlegs.md: {stale}")
        n_err += 1
    print(f"\n{n_err} errors, {n_warn} avisos, {len(dialogue_files())} fitxers.")
    return 1 if n_err or (args.strict and n_warn) else 0


# ---------------------------------------------------------------- status/register
def read_all():
    rows = []
    baseline = load_baseline()
    for path in dialogue_files():
        try:
            dlg = load(path)
        except Exception:
            continue
        rev = review_of(dlg)
        rows.append({
            "stem": path.stem,
            "id": str(dlg.get("npc_id") or path.stem),
            "name": str(dlg.get("display_name") or ""),
            "count": count_of(dlg),
            "kind": "converses" if "conversations" in dlg else "nodes",
            "review": rev,
            "zone": str(rev.get("zone") or "altres"),
            "changed": changed_for(path.stem, dlg, baseline),
        })
    return rows


def cmd_status(_args) -> int:
    rows = read_all()
    by_state: dict[str, int] = {}
    by_zone: dict[str, int] = {}
    for row in rows:
        state = row["review"].get("state", "sense _review")
        by_state[state] = by_state.get(state, 0) + 1
        by_zone[row["zone"]] = by_zone.get(row["zone"], 0) + 1
    print("Per estat:  " + ", ".join(f"{s}={by_state.get(s, 0)}" for s in STATES
                                     + ("sense _review",) if by_state.get(s)))
    print("Per zona:")
    for zone, _label in ZONES:
        if by_zone.get(zone):
            done = sum(1 for r in rows if r["zone"] == zone
                       and r["review"].get("state") in ("reviewed", "locked"))
            print(f"  {ZONE_LABEL[zone]:38s} {done}/{by_zone[zone]} revisats")
    return 0


def render_registry(rows=None) -> str:
    """Contingut del registre generat (el fa servir `register` i el `check`)."""
    if rows is None:
        rows = read_all()
    refs = referenced_ids()
    present = {r["id"] for r in rows} | {r["stem"] for r in rows}
    missing = sorted(refs - present)
    not_referenced = [r for r in rows if r["id"] not in refs and r["stem"] not in refs]

    lines = [
        "---",
        "tags: [diàlegs, revisió]",
        "---",
        "",
        "# Registre de diàlegs",
        "",
        "> [!warning] Pàgina generada — no l'editis a mà",
        "> La genera `python3 fib/tools/dialogue_review.py register`. "
        "L'estat de cada diàleg viu al camp `_review` del seu JSON a "
        "`fib/dialogues/`; actualitza'l amb `mark-reviewed`/`mark-pending` "
        "i torna a generar aquesta pàgina.",
        "",
    ]
    total = len(rows)
    done = sum(1 for r in rows if r["review"].get("state") in ("reviewed", "locked"))
    lines.append(f"**{done}/{total} diàlegs revisats.** "
                 "Flux de treball: [[Guia de diàlegs i lore]] §8.")
    lines.append("")

    for zone, label in ZONES:
        zone_rows = [r for r in rows if r["zone"] == zone]
        if not zone_rows:
            continue
        lines.append(f"## {label}")
        lines.append("")
        lines.append("| | Diàleg | Nom | " + ("Converses" if zone == "ambientals" else "Nodes")
                     + " | Origen (fitxer) | Estat |")
        lines.append("|---|---|---|---|---|---|")
        for row in zone_rows:
            rev = row["review"]
            state = str(rev.get("state") or "sense _review")
            box = "[x]" if state in ("reviewed", "locked") else "[ ]"
            when = str(rev.get("date") or "")
            by = str(rev.get("by") or "")
            state_txt = state + (f" ({when}" + (f", {by})" if by else ")") if when else "")
            origin = str(rev.get("origin_author") or "" )
            since = str(rev.get("origin_since") or "")
            if origin or since:
                origin_txt = f"{origin} {since}".strip()
            else:
                origin_txt = "—"
            name = row["name"].replace("|", "\\|")
            lines.append(f"| - {box} | `{row['id']}` | {name} | {row['count']} | "
                         f"{origin_txt} | {state_txt} |")
        lines.append("")

    lines.append("## Anomalies")
    lines.append("")
    if missing:
        lines.append("**Referenciats a scripts però sense fitxer de diàleg:** "
                     + ", ".join(f"`{m}`" for m in missing))
        lines.append("")
    else:
        lines.append("Cap `dialogue_id` referenciat no té fitxer. ✓")
        lines.append("")
    if not_referenced:
        lines.append("**Fitxers que cap script no referencia per id** "
                     "(poden entrar per `npc_id` per defecte o ser especials):")
        lines.append("")
        for row in not_referenced:
            lines.append(f"- `{row['id']}`")
        lines.append("")
    return "\n".join(lines)


def cmd_register(_args) -> int:
    text = render_registry()
    REGISTRY.write_text(text, encoding="utf-8")
    rows = read_all()
    done = sum(1 for r in rows if r["review"].get("state") in ("reviewed", "locked"))
    print(f"Registre generat: {REGISTRY.relative_to(ROOT)} ({len(rows)} diàlegs, {done} revisats).")
    return 0


def registry_stale_error() -> str:
    """Error si el registre escrit no és el que es generaria ara mateix."""
    if not REGISTRY.exists():
        return "falta el registre de diàlegs (executa `register`)"
    try:
        current = REGISTRY.read_text(encoding="utf-8")
    except Exception as exc:
        return f"no es pot llegir el registre: {exc}"
    if current != render_registry():
        return "el registre de diàlegs està desactualitzat (executa `register`)"
    return ""


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("seed", help="afegeix `_review` als fitxers que no en tenen")
    sub.add_parser("register", help="genera el registre de diàlegs")
    sub.add_parser("status", help="recompte per estat i zona")
    sub.add_parser("baseline", help="guarda el hash de cada línia dels diàlegs revisats")
    sub.add_parser("changed", help="llista les línies editades o noves des de la revisió")
    p_check = sub.add_parser("check", help="valida tots els diàlegs")
    p_check.add_argument("--strict", action="store_true",
                         help="també falla amb avisos")
    for name in ("mark-reviewed", "mark-pending"):
        p = sub.add_parser(name, help=f"marca diàlegs com a {'revisats' if name.endswith('reviewed') else 'pendents'}")
        p.add_argument("ids", nargs="*", help="ids de diàleg (opcional si uses filtres)")
        p.add_argument("--zone", help="només aquesta zona (p. ex. raso)")
        p.add_argument("--origin-author", help="només els creat per aquest autor git")
        p.add_argument("--by", default="", help="nom de qui revisa")
    args = parser.parse_args()
    handler = {
        "seed": cmd_seed, "register": cmd_register, "status": cmd_status,
        "baseline": cmd_baseline, "changed": cmd_changed,
        "check": cmd_check, "mark-reviewed": cmd_mark, "mark-pending": cmd_mark,
    }[args.command]
    return handler(args)


if __name__ == "__main__":
    sys.exit(main())
