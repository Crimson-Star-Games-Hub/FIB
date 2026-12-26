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


def synthesize(cfg: dict, voice_cfg: dict, text: str, profile: str = "") -> bytes:
    """Genera un àudio. Amb `profile`, clona aquella veu; sense, deixa que el
    model en triï una de determinista a partir del `seed` (mode audition)."""
    payload = {
        "model": "tts-1",
        "input": text,
        "voice": profile or voice_cfg.get("voice", "alloy"),
        "response_format": cfg["format"],
        "language": voice_cfg.get("language", cfg["language"]),
        "speed": voice_cfg.get("speed", cfg["speed"]),
        "seed": voice_cfg["seed"],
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
            return name
    paragraphs = collect_paragraphs(npc_id)
    if not paragraphs:
        sys.exit(f"{npc_id} no té text per crear el perfil de veu")
    ref_text = paragraphs[0][2]
    ref_wav = synthesize({**cfg, "format": "wav"}, voice_cfg, ref_text)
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
            if display_name and speaker != display_name:
                continue
            out.append((node_id, index, paragraph))
    return out


def generate_npc(cfg: dict, manifest: dict, npc_id: str, force: bool) -> tuple[int, int, int]:
    voice_cfg = cfg["voices"].get(npc_id)
    if not voice_cfg or "seed" not in voice_cfg:
        print(f"  ! {npc_id}: sense configuració de veu, es salta")
        return (0, 0, 0)
    ext = cfg["format"]
    paragraphs = collect_paragraphs(npc_id)
    profile = ensure_profile(cfg, npc_id, voice_cfg)
    voice_label = f"profile:{profile}" if profile else f"seed:{voice_cfg['seed']}"
    speed = float(voice_cfg.get("speed", cfg.get("speed", 1.0)))
    # Paràmetres de qualitat declarats a la config (si n'hi ha).
    quality_keys = ("num_step", "guidance_scale", "denoise", "preprocess_prompt",
                    "chunk_duration", "chunk_threshold", "duration")
    declared_quality = {k: voice_cfg.get(k, cfg.get(k)) for k in quality_keys
                        if voice_cfg.get(k, cfg.get(k)) is not None}
    created = skipped = failed = 0
    total = len(paragraphs)
    for i, (node_id, index, text) in enumerate(paragraphs, 1):
        key = key_for(npc_id, node_id, index)
        digest = text_hash(text)
        target = audio_fs_path(npc_id, node_id, index, ext)
        entry = manifest["entries"].get(key)
        up_to_date = (
            not force
            and target.exists()
            and entry
            and entry.get("hash") == digest
            and entry.get("voice") == voice_label
            and abs(float(entry.get("speed", 1.0)) - speed) < 0.001
            and entry.get("file") == audio_rel_path(npc_id, node_id, index, ext)
        )
        # Comprova també els paràmetres de qualitat declarats.
        if up_to_date:
            for qk, qv in declared_quality.items():
                if entry.get(qk) != qv:
                    up_to_date = False
                    break
        if up_to_date:
            skipped += 1
            continue
        print(f"  [{i}/{total}] {key} ({len(text)} caràcters)")
        try:
            audio = synthesize(cfg, voice_cfg, text, profile)
        except Exception as exc:  # noqa: BLE001 - seguim amb la resta
            print(f"    x error: {exc}")
            failed += 1
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(audio)
        entry_data = {
            "file": audio_rel_path(npc_id, node_id, index, ext),
            "hash": digest,
            "chars": len(text),
            "voice": voice_label,
            "speed": speed,
        }
        entry_data.update(declared_quality)
        manifest["entries"][key] = entry_data
        write_json(MANIFEST_PATH, manifest)
        created += 1
    print(
        f"  {npc_id}: {created} generats, {skipped} al dia, {failed} fallits "
        f"({total} paràgrafs)"
    )
    return (created, skipped, failed)


def check(cfg: dict, manifest: dict) -> int:
    """Retorna quants problemes hi ha (fitxers absents o text canviat)."""
    problems = 0
    for npc_id in cfg["voices"]:
        voice_cfg = cfg["voices"][npc_id]
        expected_voice = (
            f"profile:{voice_cfg['profile']}" if voice_cfg.get("profile")
            else f"seed:{voice_cfg.get('seed')}"
        )
        expected_speed = float(voice_cfg.get("speed", cfg.get("speed", 1.0)))
        paragraphs = collect_paragraphs(npc_id)
        missing = stale = 0
        for node_id, index, text in paragraphs:
            key = key_for(npc_id, node_id, index)
            entry = manifest["entries"].get(key)
            if not entry:
                missing += 1
                continue
            if entry.get("hash") != text_hash(text):
                stale += 1
                continue
            if entry.get("voice") != expected_voice:
                stale += 1
                continue
            if abs(float(entry.get("speed", 1.0)) - expected_speed) >= 0.001:
                stale += 1
                continue
            quality_keys = ("num_step", "guidance_scale", "denoise", "preprocess_prompt",
                            "chunk_duration", "chunk_threshold", "duration")
            quality_stale = False
            for qk in quality_keys:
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
    print(f"VoiceStudio: {cfg['api']} · format {cfg['format']} · {len(npcs)} NPC(s)")
    totals = [0, 0, 0]
    for npc in npcs:
        created, skipped, failed = generate_npc(cfg, manifest, npc, args.force)
        totals = [totals[0] + created, totals[1] + skipped, totals[2] + failed]
    print(
        f"Fet: {totals[0]} generats, {totals[1]} al dia, {totals[2]} fallits. "
        f"Manifest: {MANIFEST_PATH}"
    )
    return 1 if totals[2] else 0


if __name__ == "__main__":
    raise SystemExit(main())
