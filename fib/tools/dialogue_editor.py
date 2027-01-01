#!/usr/bin/env python3
"""Editor local de textos de diàleg (fase 2 del workflow de revisió).

S'executa des de l'arrel del repo i obre el navegador a
<http://127.0.0.1:8765>:

    python3 fib/tools/dialogue_editor.py [--port 8765] [--no-browser]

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
import webbrowser
from datetime import date
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dialogue_review as dr  # noqa: E402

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


# --------------------------------------------------------------- HTTP
PAGE = r"""<!doctype html>
<html lang="ca"><head><meta charset="utf-8">
<title>Editor de diàlegs · FIB</title>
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
</style></head>
<body>
<header><h1>EDITOR DE DIÀLEGS</h1>
<span style="color:var(--dim)">Textos sí · estructura no. Es desa al JSON conservant el format.</span>
<span style="flex:1"></span>
<label style="color:var(--dim)">El teu nom <input id="by" size="12"></label>
<button id="btnSave">Desa</button>
<button id="btnReviewed">✓ Revisat</button>
<button id="btnPending">Torna a pendent</button></header>
<div id="layout">
<aside id="side"><div class="filters">
<input id="q" placeholder="Cercar nom o id…">
<select id="zoneF"></select><select id="stateF">
<option value="all">Tots els estats</option><option value="pending">Pendents</option>
<option value="draft">En revisió</option><option value="reviewed">Revisats</option>
<option value="locked">Tancats</option></select>
<span id="count" style="color:var(--dim);font-size:13px"></span></div>
<div id="list"></div></aside>
<main id="main"><p style="color:var(--dim)">Tria un diàleg de la llista.</p></main>
</div><div id="toast"></div>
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
            else:
                self._json(404, {"error": "ruta no trobada"})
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
    print("self-test OK: només canvien els literals demanats; l'estructura queda intacta.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Editor local de textos de diàleg")
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--no-browser", action="store_true")
    parser.add_argument("--self-test", action="store_true",
                        help="prova les substitucions sense obrir servidor")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    url = f"http://127.0.0.1:{args.port}/"
    print(f"Editor de diàlegs a {url} (Ctrl+C per sortir)")
    if not args.no_browser:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nEditor tancat.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
