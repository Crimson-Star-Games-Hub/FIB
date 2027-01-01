#!/usr/bin/env python3
"""Genera els àudios de doblatge dels diàlegs amb l'API de VoiceStudio.

Llegeix els diàlegs de `fib/dialogues/*.json`, en parteix el text en paràgrafs
exactament com ho fa `DialogueManager._split_paragraphs()` i demana cada
paràgraf a l'API de VoiceStudio (motor OmniVoice). Desa un fitxer d'àudio per
paràgraf i escriu el manifest que llegeix el joc (`VoiceLines`).

Perquè un NPC soni SEMPRE igual, cada NPC té un **perfil de veu** a VoiceStudio
(`FIB <nom>`): el script en crea un la primera vegada a partir d'una mostra
generada amb el `seed` del NPC i, a partir d'aleshores, tots els paràgrafs es
clonen d'aquell perfil.

Ús:
    python fib/tools/voice_gen.py                     # tots els NPC configurats
    python fib/tools/voice_gen.py --npc doctor_garcia
    python fib/tools/voice_gen.py --npc doctor_garcia --force
    python fib/tools/voice_gen.py --check             # només comprova el manifest
    python fib/tools/voice_gen.py --audition 4242,777 --npc doctor_garcia

La configuració de veu per NPC viu a `fib/dialogues/voices/voices.json`.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid
from pathlib import Path

# Arrel del projecte Godot (aquest fitxer viu a fib/tools/).
PROJECT_DIR = Path(__file__).resolve().parent.parent
DIALOGUE_DIR = PROJECT_DIR / "dialogues"
VOICE_CFG_DIR = DIALOGUE_DIR / "voices"
VOICE_CFG_PATH = VOICE_CFG_DIR / "voices.json"
PRONUNCIATION_PATH = VOICE_CFG_DIR / "pronunciation.json"
MANIFEST_PATH = VOICE_CFG_DIR / "manifest.json"
AUDIO_DIR = PROJECT_DIR / "assets" / "Voice"

MANIFEST_VERSION = 1
RETRIES = 3
TIMEOUT_SECONDS = 600
## Espera entre intents quan el servidor respon 429 (límits de generació).
RATE_LIMIT_WAIT = 20


# --- Utilitats de text (han de coincidir amb dialogue_manager.gd) ------------


def split_paragraphs(text: str) -> list[str]:
    """Mateixa partició que `DialogueManager._split_paragraphs()`."""
    result = []
    for chunk in text.split("\n\n"):
        trimmed = chunk.strip()
        if trimmed:
            result.append(trimmed)
    if not result:
        result.append(text.strip())
    return result


def text_hash(text: str) -> str:
    """Mateix hash que `String.sha256_text()` de Godot, escurçat."""
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:12]


def key_for(npc_id: str, node_id: str, paragraph_index: int) -> str:
    return f"{npc_id}/{node_id}/{paragraph_index}"


def audio_rel_path(npc_id: str, node_id: str, paragraph_index: int, ext: str) -> str:
    return f"res://assets/Voice/{npc_id}/{node_id}__{paragraph_index}.{ext}"


def audio_fs_path(npc_id: str, node_id: str, paragraph_index: int, ext: str) -> Path:
    return AUDIO_DIR / npc_id / f"{node_id}__{paragraph_index}.{ext}"


# --- Text de síntesi (etiquetes i pronunciació) ------------------------------

_BRACKET_TAG_RE = re.compile(r"\[[^\]]*\]")
# Etiquetes de reacció que OmniVoice entén nativament (RIURE, sospir, etc.):
# no són text per llegir, sinó ordres per al motor. La resta de blocs entre
# claudàtors ([ ÈXIT ], [ FRACÀS ]...) són interfície i no es pronuncien.
_NATIVE_REACTION_TAGS = {
    "[laughter]", "[sigh]", "[confirmation-en]", "[question-en]",
    "[question-ah]", "[question-oh]", "[question-ei]", "[question-yi]",
    "[surprise-ah]", "[surprise-oh]", "[surprise-wa]", "[surprise-yo]",
    "[dissatisfaction-hnn]",
}
_LAUGH_RE = re.compile(
    r"(?i)\b(?:j[aeiou]){2,}[a-z]*\b|\bjej+\b|\bh(?:a|e|i){2,}\b")


def strip_bracket_tags(text: str) -> str:
    """Treu els blocs entre claudàtors (p. ex. `[ ÈXIT ]`, `[ FRACÀS ]`).

    Aquests marcadors són per a la interfície del joc, no per llegir-los en veu
    alta: el text mostrat no canvia, però el motor de veu només rep la resta.
    Les etiquetes de reacció natives d'OmniVoice (`[laughter]`, `[sigh]`...) es
    conserven perquè no es pronuncien, sinó que guien el motor.
    """
    def keep_or_drop(match: re.Match) -> str:
        tag = match.group(0)
        return tag if tag.lower() in _NATIVE_REACTION_TAGS else " "

    cleaned = _BRACKET_TAG_RE.sub(keep_or_drop, text)
    cleaned = re.sub(r"[ \t]+", " ", cleaned)
    cleaned = re.sub(r"\s+([,.;:!?…])", r"\1", cleaned)
    return cleaned.strip()


def load_pronunciation() -> dict:
    """Carrega les correccions de pronunciació (`node/índex` → `{seed, replace}`)."""
    if PRONUNCIATION_PATH.exists():
        data = load_json(PRONUNCIATION_PATH)
        if isinstance(data, dict):
            return data
    return {}


def line_override(pronunciation: dict, npc_id: str, node_id: str,
                  paragraph_index: int) -> dict:
    raw = pronunciation.get(npc_id, {})
    if not isinstance(raw, dict):
        return {}
    value = raw.get(f"{node_id}/{paragraph_index}", {})
    return value if isinstance(value, dict) else {}


def speech_text(text: str, override: dict) -> str:
    """Text que es passa al motor: sense claudàtors i amb els canvis de pronunciació."""
    spoken = strip_bracket_tags(text)
    # Rialles escrites com «jaja», «jeje», «Jej»...: el motor les llegiria com
    # a paraules. L'etiqueta nativa [laughter] produeix una rialla de veritat.
    spoken = _LAUGH_RE.sub("[laughter]", spoken)
    replacements = override.get("replace", [])
    if isinstance(replacements, list):
        for pair in replacements:
            if isinstance(pair, list) and len(pair) == 2:
                old, new = str(pair[0]), str(pair[1])
                if old:
                    spoken = spoken.replace(old, new)
    return spoken


def line_seed(voice_cfg: dict, override: dict) -> int:
    return int(override.get("seed", voice_cfg["seed"]))


def line_speed(cfg: dict, voice_cfg: dict, override: dict) -> float:
    return float(override.get("speed", voice_cfg.get("speed", cfg.get("speed", 1.0))))


# --- Configuració i manifest -------------------------------------------------


def load_json(path: Path) -> dict:
    with path.open("r", encoding="utf-8") as fh:
        return json.load(fh)


def write_json(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    with tmp.open("w", encoding="utf-8", newline="\n") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2, sort_keys=True)
        fh.write("\n")
    os.replace(tmp, path)


def load_config() -> dict:
    if not VOICE_CFG_PATH.exists():
        sys.exit(f"No existeix la configuració de veus: {VOICE_CFG_PATH}")
    cfg = load_json(VOICE_CFG_PATH)
    cfg.setdefault("api", "http://127.0.0.1:3900")
    cfg.setdefault("format", "mp3")
    cfg.setdefault("language", "catalan")
    cfg.setdefault("speed", 1.0)
    cfg.setdefault("voices", {})
    return cfg


def load_manifest() -> dict:
    if MANIFEST_PATH.exists():
        data = load_json(MANIFEST_PATH)
        if isinstance(data, dict) and isinstance(data.get("entries"), dict):
            return data
    return {"version": MANIFEST_VERSION, "entries": {}}


# --- API de VoiceStudio ------------------------------------------------------


def post_json(url: str, payload: dict, timeout: int = TIMEOUT_SECONDS) -> bytes:
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=body,
        headers={"Content-Type": "application/json; charset=utf-8"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def get_json(url: str, timeout: int = 30):
    with urllib.request.urlopen(url, timeout=timeout) as resp:
        return json.loads(resp.read())


def post_multipart(url: str, fields: dict, files: dict, timeout: int = TIMEOUT_SECONDS) -> dict:
    """POST multipart/form-data sense dependències externes."""
    boundary = uuid.uuid4().hex
    body = b""
    for key, value in fields.items():
        body += (
            f'--{boundary}\r\nContent-Disposition: form-data; name="{key}"\r\n\r\n'
            f"{value}\r\n"
        ).encode("utf-8")
    for key, (filename, data) in files.items():
        body += (
            f'--{boundary}\r\nContent-Disposition: form-data; name="{key}"; '
            f'filename="{filename}"\r\nContent-Type: audio/wav\r\n\r\n'
        ).encode("utf-8") + data + b"\r\n"
    body += f"--{boundary}--\r\n".encode("utf-8")
    req = urllib.request.Request(
        url,
        data=body,
        headers={"Content-Type": f"multipart/form-data; boundary={boundary}"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read())


def synthesize(cfg: dict, voice_cfg: dict, text: str, profile: str = "",
               seed: int | None = None, speed: float | None = None) -> bytes:
    """Genera un àudio. Amb `profile`, clona aquella veu; sense, deixa que el
    model en triï una de determinista a partir del `seed` (mode audition)."""
    payload = {
        "model": "tts-1",
        "input": text,
        "voice": profile or voice_cfg.get("voice", "alloy"),
        "response_format": cfg["format"],
        "language": voice_cfg.get("language", cfg["language"]),
        "speed": voice_cfg.get("speed", cfg["speed"]) if speed is None else speed,
        "seed": voice_cfg["seed"] if seed is None else seed,
    }
    # Paràmetres de qualitat (VoiceStudio). Només s'envien si estan definits,
    # perquè el servidor tingui l'última paraula en els valors per defecte.
    for key in ("num_step", "guidance_scale", "denoise", "preprocess_prompt",
                "chunk_duration", "chunk_threshold", "duration"):
        value = voice_cfg.get(key, cfg.get(key))
        if value is not None:
            payload[key] = value
    url = cfg["api"].rstrip("/") + "/v1/audio/speech"
    last_error = None
    for attempt in range(1, RETRIES + 1):
        try:
            return post_json(url, payload)
        except urllib.error.HTTPError as exc:
            # 429 = el servidor limita les peticions seguides (per exemple, si
            # s'acaba de fer servir l'ASR o hi ha una altra feina engegada).
            last_error = exc
            if attempt < RETRIES:
                time.sleep(RATE_LIMIT_WAIT * attempt if exc.code == 429 else 2 * attempt)
        except (urllib.error.URLError, TimeoutError, ConnectionError) as exc:
            last_error = exc
            if attempt < RETRIES:
                time.sleep(2 * attempt)
    raise RuntimeError(f"VoiceStudio no ha respost ({last_error})")


def ensure_profile(cfg: dict, npc_id: str, voice_cfg: dict) -> str:
    """Retorna el perfil de veu del NPC, creant-lo si encara no existeix.

    Per què un perfil: en mode «auto» el model tria un parlant a cada petició,
    encara que el `seed` sigui el mateix, i llavors cada paràgraf sonava amb
    una veu diferent. El perfil fixa una mostra de referència i tots els
    paràgrafs es clonen d'ella.
    """
    name = voice_cfg.get("profile", "")
    if not name:
        return ""
    api = cfg["api"].rstrip("/")
    profiles = get_json(api + "/profiles")
    for row in profiles:
        if row.get("name") == name:
            # Un perfil «design» torna a dissenyar la veu a cada petició: cada
            # línia sortiria amb un timbre diferent. Només val un clon fix.
            if row.get("kind") != "clone":
                sys.exit(
                    f"El perfil de veu «{name}» ({row.get('id', '?')}) és de tipus "
                    f"«{row.get('kind', '?')}» i no un clon fix. Esborra'l a "
                    "VoiceStudio o canvia'n el nom a voices.json i torna a "
                    "executar el generador perquè en creï un de clonat."
                )
            return name
    paragraphs = collect_paragraphs(npc_id)
    if not paragraphs:
        sys.exit(f"{npc_id} no té text per crear el perfil de veu")
    pronunciation = load_pronunciation()
    first = paragraphs[0]
    override = line_override(pronunciation, npc_id, first[0], first[1])
    ref_text = speech_text(first[2], override)
    ref_seed = line_seed(voice_cfg, override)
    ref_speed = line_speed(cfg, voice_cfg, override)
    ref_wav = synthesize({**cfg, "format": "wav"}, voice_cfg, ref_text,
                         seed=ref_seed, speed=ref_speed)
    row = post_multipart(
        api + "/profiles",
        {
            "name": name,
            "ref_text": ref_text,
            "language": voice_cfg.get("language", cfg["language"]),
            "kind": "clone",
            "seed": str(voice_cfg["seed"]),
        },
        {"ref_audio": ("ref.wav", ref_wav)},
    )
    print(f"  + perfil de veu creat: {name} ({row.get('id', '?')})")
    return name


# --- Feina -------------------------------------------------------------------


def dialogue_nodes(path: Path) -> dict:
    data = load_json(path)
    if not isinstance(data, dict):
        return {}
    nodes = data.get("nodes", {})
    return nodes if isinstance(nodes, dict) else {}


def dialogue_display_name(path: Path) -> str:
    data = load_json(path)
    if not isinstance(data, dict):
        return ""
    return str(data.get("display_name", ""))


def _same_speaker(speaker: str, display_name: str) -> bool:
    """El `speaker` del node pot ser el nom curt del mateix NPC («Jove» per a
    «Jove de El Raso», «Guàrdia» per a «Guàrdia de l'Alcalde»): compta com el
    mateix si un nom normalitzat és prefix de l'altre. Un tercer personatge
    («Voluntària de la parròquia» en un node de «Gent del govern») no ho és.
    """
    def norm(s: str) -> str:
        s = s.strip().lower()
        for a, b in (("à", "a"), ("è", "e"), ("é", "e"), ("í", "i"),
                     ("ï", "i"), ("ò", "o"), ("ó", "o"), ("ú", "u")):
            s = s.replace(a, b)
        return " ".join(s.split())

    sp, dn = norm(speaker), norm(display_name)
    return sp == dn or dn.startswith(sp + " ") or sp.startswith(dn + " ")


def collect_paragraphs(npc_id: str) -> list[tuple[str, int, str]]:
    """Retorna [(node_id, índex, text)] del diàleg d'un NPC.

    Els paràgrafs marcats com a narració (`paragraph_speakers` = `narrador`) o
    posats en boca d'un altre personatge no es doblen amb la veu de l'NPC.
    """
    path = DIALOGUE_DIR / f"{npc_id}.json"
    if not path.exists():
        sys.exit(f"No existeix el diàleg: {path}")
    display_name = dialogue_display_name(path)
    out = []
    for node_id, node in dialogue_nodes(path).items():
        if not isinstance(node, dict):
            continue
        text = node.get("text")
        if not isinstance(text, str) or not text.strip():
            continue
        base_speaker = str(node.get("speaker", display_name)).strip()
        overrides = node.get("paragraph_speakers", [])
        if not isinstance(overrides, list):
            overrides = []
        for index, paragraph in enumerate(split_paragraphs(text)):
            speaker = base_speaker
            if index < len(overrides) and isinstance(overrides[index], str):
                override = overrides[index].strip()
                if override:
                    speaker = override
            if speaker.strip().lower() == "narrador":
                continue
            if display_name and not _same_speaker(speaker, display_name):
                continue
            out.append((node_id, index, paragraph))
    return out


QUALITY_KEYS = ("num_step", "guidance_scale", "denoise", "preprocess_prompt",
                "chunk_duration", "chunk_threshold", "duration")


def declared_quality(cfg: dict, voice_cfg: dict) -> dict:
    return {k: voice_cfg.get(k, cfg.get(k)) for k in QUALITY_KEYS
            if voice_cfg.get(k, cfg.get(k)) is not None}


def expected_speech_hash(text: str, spoken: str) -> str | None:
    return text_hash(spoken) if spoken != text else None


def manifest_entry(cfg: dict, voice_cfg: dict, npc_id: str, node_id: str,
                   index: int, text: str, spoken: str, seed: int,
                   voice_label: str, speed: float, quality: dict) -> dict:
    ext = cfg["format"]
    data = {
        "file": audio_rel_path(npc_id, node_id, index, ext),
        "hash": text_hash(text),
        "chars": len(text),
        "voice": voice_label,
        "speed": speed,
    }
    speech_hash = expected_speech_hash(text, spoken)
    if speech_hash is not None:
        data["speech_hash"] = speech_hash
    default_seed = int(voice_cfg["seed"])
    if seed != default_seed:
        data["seed"] = seed
    data.update(quality)
    return data


def generate_npc(cfg: dict, manifest: dict, npc_id: str, force: bool,
                 only_keys: set[str] | None = None) -> tuple[int, int, int]:
    voice_cfg = cfg["voices"].get(npc_id)
    if not voice_cfg or "seed" not in voice_cfg:
        print(f"  ! {npc_id}: sense configuració de veu, es salta")
        return (0, 0, 0)
    ext = cfg["format"]
    paragraphs = collect_paragraphs(npc_id)
    if only_keys:
        paragraphs = [p for p in paragraphs
                      if key_for(npc_id, p[0], p[1]) in only_keys]
    profile = ensure_profile(cfg, npc_id, voice_cfg)
    voice_label = f"profile:{profile}" if profile else f"seed:{voice_cfg['seed']}"
    # Paràmetres de qualitat declarats a la config (si n'hi ha).
    quality = declared_quality(cfg, voice_cfg)
    pronunciation = load_pronunciation()
    default_seed = int(voice_cfg["seed"])
    created = skipped = failed = 0
    total = len(paragraphs)
    for i, (node_id, index, text) in enumerate(paragraphs, 1):
        key = key_for(npc_id, node_id, index)
        override = line_override(pronunciation, npc_id, node_id, index)
        spoken = speech_text(text, override)
        seed = line_seed(voice_cfg, override)
        speed = line_speed(cfg, voice_cfg, override)
        digest = text_hash(text)
        speech_hash = expected_speech_hash(text, spoken)
        target = audio_fs_path(npc_id, node_id, index, ext)
        entry = manifest["entries"].get(key)
        up_to_date = (
            not force
            and target.exists()
            and entry
            and entry.get("hash") == digest
            and entry.get("speech_hash") == speech_hash
            and int(entry.get("seed", default_seed)) == seed
            and entry.get("voice") == voice_label
            and abs(float(entry.get("speed", 1.0)) - speed) < 0.001
            and entry.get("file") == audio_rel_path(npc_id, node_id, index, ext)
        )
        # Comprova també els paràmetres de qualitat declarats.
        if up_to_date:
            for qk, qv in quality.items():
                if entry.get(qk) != qv:
                    up_to_date = False
                    break
        if up_to_date:
            skipped += 1
            continue
        print(f"  [{i}/{total}] {key} ({len(text)} caràcters)")
        try:
            audio = synthesize(cfg, voice_cfg, spoken, profile, seed=seed, speed=speed)
        except Exception as exc:  # noqa: BLE001 - seguim amb la resta
            print(f"    x error: {exc}")
            failed += 1
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(audio)
        manifest["entries"][key] = manifest_entry(
            cfg, voice_cfg, npc_id, node_id, index, text, spoken, seed,
            voice_label, speed, quality)
        write_json(MANIFEST_PATH, manifest)
        created += 1
    print(
        f"  {npc_id}: {created} generats, {skipped} al dia, {failed} fallits "
        f"({total} paràgrafs)"
    )
    return (created, skipped, failed)


def check(cfg: dict, manifest: dict) -> int:
    """Retorna quants problemes hi ha (fitxers absents o text canviat)."""
    pronunciation = load_pronunciation()
    problems = 0
    for npc_id in cfg["voices"]:
        voice_cfg = cfg["voices"][npc_id]
        expected_voice = (
            f"profile:{voice_cfg['profile']}" if voice_cfg.get("profile")
            else f"seed:{voice_cfg.get('seed')}"
        )
        default_seed = int(voice_cfg["seed"])
        paragraphs = collect_paragraphs(npc_id)
        missing = stale = 0
        for node_id, index, text in paragraphs:
            key = key_for(npc_id, node_id, index)
            override = line_override(pronunciation, npc_id, node_id, index)
            spoken = speech_text(text, override)
            seed = line_seed(voice_cfg, override)
            expected_speed = line_speed(cfg, voice_cfg, override)
            speech_hash = expected_speech_hash(text, spoken)
            entry = manifest["entries"].get(key)
            if not entry:
                missing += 1
                continue
            if entry.get("hash") != text_hash(text):
                stale += 1
                continue
            if entry.get("speech_hash") != speech_hash:
                stale += 1
                continue
            if int(entry.get("seed", default_seed)) != seed:
                stale += 1
                continue
            if entry.get("voice") != expected_voice:
                stale += 1
                continue
            if abs(float(entry.get("speed", 1.0)) - expected_speed) >= 0.001:
                stale += 1
                continue
            quality_stale = False
            for qk in QUALITY_KEYS:
                expected_q = voice_cfg.get(qk, cfg.get(qk))
                if expected_q is None:
                    continue
                if entry.get(qk) != expected_q:
                    quality_stale = True
                    break
            if quality_stale:
                stale += 1
                continue
            rel = entry.get("file", "")
            fs_path = PROJECT_DIR / rel.replace("res://", "")
            if not fs_path.exists():
                missing += 1
        problems += missing + stale
        print(f"  {npc_id}: {missing} sense àudio, {stale} amb text, veu o ritme canviats")
    return problems


def audition(cfg: dict, npc_id: str, seeds: list[int], out_dir: Path) -> None:
    """Genera una mostra curta per cada seed per triar la veu a orella."""
    paragraphs = collect_paragraphs(npc_id)
    if not paragraphs:
        sys.exit(f"{npc_id} no té text")
    # La primera línia sol identificar prou bé el personatge.
    sample = paragraphs[0][2]
    out_dir.mkdir(parents=True, exist_ok=True)
    for seed in seeds:
        voice_cfg = {"seed": seed, "speed": cfg["speed"]}
        print(f"  seed {seed}…")
        audio = synthesize(cfg, voice_cfg, sample)
        target = out_dir / f"{npc_id}_seed{seed}.{cfg['format']}"
        target.write_bytes(audio)
        print(f"    -> {target}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Doblatge dels NPCs amb VoiceStudio")
    parser.add_argument("--npc", action="append", default=[], help="NPC a generar (pot repetir-se)")
    parser.add_argument("--key", action="append", default=[],
                        help="Clau concreta a generar (npc/node/paràgraf; pot repetir-se)")
    parser.add_argument("--force", action="store_true", help="Regenera encara que estigui al dia")
    parser.add_argument("--check", action="store_true", help="Només comprova el manifest")
    parser.add_argument("--audition", default="", help="Seeds separats per comes per sentir mostres")
    parser.add_argument("--out", default="", help="Carpeta de sortida de les mostres")
    args = parser.parse_args()

    cfg = load_config()
    manifest = load_manifest()

    if args.check:
        problems = check(cfg, manifest)
        print(f"{len(cfg['voices'])} NPCs revisats, {problems} problemes")
        return 1 if problems else 0

    if args.audition:
        seeds = [int(s) for s in args.audition.split(",") if s.strip()]
        npc = args.npc[0] if args.npc else next(iter(cfg["voices"]))
        out_dir = Path(args.out) if args.out else Path(os.environ.get("TEMP", ".")) / "fib_voice_audition"
        audition(cfg, npc, seeds, out_dir)
        return 0

    npcs = args.npc or list(cfg["voices"].keys())
    only_keys = set(args.key)
    if only_keys:
        key_npcs = [k.split("/", 1)[0] for k in only_keys]
        npcs = [n for n in npcs if n in key_npcs] if args.npc else list(dict.fromkeys(key_npcs))
    print(f"VoiceStudio: {cfg['api']} · format {cfg['format']} · {len(npcs)} NPC(s)")
    totals = [0, 0, 0]
    for npc in npcs:
        created, skipped, failed = generate_npc(
            cfg, manifest, npc, args.force, only_keys or None)
        totals = [totals[0] + created, totals[1] + skipped, totals[2] + failed]
    print(
        f"Fet: {totals[0]} generats, {totals[1]} al dia, {totals[2]} fallits. "
        f"Manifest: {MANIFEST_PATH}"
    )
    return 1 if totals[2] else 0


if __name__ == "__main__":
    raise SystemExit(main())
