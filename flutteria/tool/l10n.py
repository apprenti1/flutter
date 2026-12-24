#!/usr/bin/env python3
"""Fusionne les fragments ARB de chaque zone puis lance `flutter gen-l10n`.

Chaque zone (agent) écrit ses textes dans lib/l10n/src/<zone>_fr.arb et
<zone>_en.arb. Ce script :
  1. vérifie que chaque clé commence par un préfixe autorisé pour sa zone
     (ex. zone feed : feedLikeCount, postMenuReport, immersiveTitle) ;
  2. refuse une clé définie dans deux zones (doublon) ;
  3. vérifie que FR et EN ont exactement les mêmes clés ;
  4. écrit lib/l10n/app_fr.arb et app_en.arb (fichiers générés, ne pas éditer) ;
  5. lance `flutter gen-l10n` (sauf avec --no-gen).

Un fichier verrou (tool/.l10n.lock) évite que deux exécutions simultanées
(plusieurs agents en parallèle) écrivent en même temps.

Usage : python tool/l10n.py [--no-gen]
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent  # dossier flutteria/
SRC = ROOT / "lib" / "l10n" / "src"
OUT = ROOT / "lib" / "l10n"
LOCK = ROOT / "tool" / ".l10n.lock"
LOCALES = ("fr", "en")

# Préfixes autorisés par zone : une clé doit commencer par l'un d'eux.
ZONE_PREFIXES = {
    "core": ("core", "nav", "common", "auth", "error", "time", "category", "offline"),
    "feed": ("feed", "immersive", "post", "comment", "share"),
    "spot": ("spot", "map", "rating", "suggestion"),
    "create": ("create",),
    "people": ("people", "search", "profile", "notif", "settings", "follow"),
    "messages": ("messages", "conv", "chat"),
    "admin": ("admin",),
    "system": ("system",),
}


def acquire_lock(timeout: float = 120.0) -> int:
    """Crée le verrou de façon atomique ; attend s'il existe déjà."""
    start = time.time()
    while True:
        try:
            return os.open(LOCK, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
        except FileExistsError:
            # Verrou abandonné (processus tué) : on le considère périmé après 5 min.
            try:
                if time.time() - LOCK.stat().st_mtime > 300:
                    LOCK.unlink(missing_ok=True)
                    continue
            except FileNotFoundError:
                continue
            if time.time() - start > timeout:
                sys.exit(f"Verrou {LOCK} toujours présent après {timeout:.0f} s.")
            time.sleep(0.5)


def release_lock(fd: int) -> None:
    os.close(fd)
    LOCK.unlink(missing_ok=True)


def load(path: Path) -> dict:
    with path.open(encoding="utf-8") as f:
        return json.load(f)


def merge() -> list[str]:
    errors: list[str] = []
    merged = {loc: {"@@locale": loc} for loc in LOCALES}
    owner: dict[str, str] = {}  # clé -> zone qui la définit

    for zone, prefixes in ZONE_PREFIXES.items():
        data = {}
        for loc in LOCALES:
            path = SRC / f"{zone}_{loc}.arb"
            data[loc] = load(path) if path.exists() else {"@@locale": loc}
        keys = {
            loc: {k for k in data[loc] if not k.startswith("@")} for loc in LOCALES
        }
        for k in keys["fr"] ^ keys["en"]:
            errors.append(f"[{zone}] clé présente dans une seule langue : {k}")
        for k in keys["fr"] | keys["en"]:
            if not k.startswith(prefixes):
                errors.append(f"[{zone}] clé {k} : doit commencer par {prefixes}")
            if k in owner and owner[k] != zone:
                errors.append(f"clé {k} définie dans {owner[k]} et {zone}")
            owner[k] = zone
        for loc in LOCALES:
            for k, v in data[loc].items():
                if k == "@@locale":
                    continue
                merged[loc][k] = v

    if not errors:
        for loc in LOCALES:
            text = json.dumps(merged[loc], ensure_ascii=False, indent=2) + "\n"
            (OUT / f"app_{loc}.arb").write_text(text, encoding="utf-8")
    return errors


def flutter_cmd() -> str:
    found = shutil.which("flutter")
    if found:
        return found
    home = Path.home() / "dev" / "flutter" / "bin"
    bat = home / "flutter.bat"
    return str(bat if os.name == "nt" and bat.exists() else home / "flutter")


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    fd = acquire_lock()
    try:
        errors = merge()
        if errors:
            print("\n".join(errors), file=sys.stderr)
            sys.exit(1)
        print("app_fr.arb et app_en.arb régénérés.")
        if "--no-gen" not in sys.argv:
            subprocess.run([flutter_cmd(), "gen-l10n"], cwd=ROOT, check=True)
    finally:
        release_lock(fd)


if __name__ == "__main__":
    main()
