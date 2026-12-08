#!/usr/bin/env python3

import argparse
import json
import subprocess
import sys

from caelestia.utils.file import atomic_write
from caelestia.utils.paths import config_dir, templates_dir
from caelestia.utils.scheme import get_scheme
from caelestia.utils.theme import apply_terms, gen_replace, gen_sequences
from caelestia.utils.wallpaper import get_colours_for_wall


def apply_live_apps(colours: dict, mode: str) -> None:
    apply_terms(gen_sequences(colours))

    for version in ("gtk-3.0", "gtk-4.0"):
        path = config_dir.parent / version / "gtk.css"
        atomic_write(path, gen_replace(colours, templates_dir / "gtk.css", hash=True))

    subprocess.run(
        ["dconf", "write", "/org/gnome/desktop/interface/color-scheme", f"'prefer-{mode}'"],
        stderr=subprocess.DEVNULL,
        check=False,
    )


def main() -> None:
    parser = argparse.ArgumentParser()
    action = parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--wallpaper")
    action.add_argument("--restore", action="store_true")
    parser.add_argument("--no-smart", action="store_true")
    args = parser.parse_args()

    if args.restore:
        scheme = get_scheme()
        apply_live_apps(scheme.colours, scheme.mode)
        return

    data = get_colours_for_wall(args.wallpaper, args.no_smart)
    print(json.dumps(data))
    sys.stdout.flush()
    apply_live_apps(data["colours"], data["mode"])


if __name__ == "__main__":
    main()
