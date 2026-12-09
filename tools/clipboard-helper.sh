#!/usr/bin/env bash
set -euo pipefail

THUMB_DIR="/tmp/orion-clip-thumbs"

cmd="${1:-}"

case "$cmd" in
store)
    max_items="${2:-50}"
    cliphist -max-items "$max_items" store
    echo "stored"
    ;;
list)
    limit="${2:-50}"
    thumbs="${3:-1}"
    python3 - "$limit" "$thumbs" "$THUMB_DIR" <<'PY'
import json
import os
import re
import subprocess
import sys

limit = int(sys.argv[1])
thumbs = sys.argv[2]
thumb_dir = sys.argv[3]

image_re = re.compile(r"^\[\[ binary data ([^\]]+) \]\]$")

result = subprocess.run(["cliphist", "list"], capture_output=True, text=True, check=False)
entries = []
for line in result.stdout.splitlines():
    if len(entries) >= limit:
        break
    if not line.strip():
        continue
    if "\t" not in line:
        continue
    cid, preview = line.split("\t", 1)
    match = image_re.match(preview)
    is_image = match is not None
    meta = match.group(1) if match else ""
    thumb_path = ""
    if is_image and thumbs == "1":
        try:
            os.makedirs(thumb_dir, exist_ok=True)
            target = os.path.join(thumb_dir, f"{cid}.png")
            if not os.path.exists(target) or os.path.getsize(target) == 0:
                decoded = subprocess.run(["cliphist", "decode", cid], capture_output=True, check=False)
                if decoded.returncode == 0:
                    with open(target, "wb") as handle:
                        handle.write(decoded.stdout)
            thumb_path = target
        except Exception:
            thumb_path = ""
    entries.append({
        "id": cid,
        "preview": preview,
        "isImage": is_image,
        "meta": meta,
        "thumb": thumb_path,
    })

print(json.dumps(entries))
PY
    ;;
copy)
    id="${2:-}"
    if [ -n "$id" ]; then
        cliphist decode "$id" | wl-copy
    fi
    ;;
delete)
    id="${2:-}"
    if [ -n "$id" ]; then
        printf '%s\t\n' "$id" | cliphist delete
        rm -f -- "$THUMB_DIR/${id}.png"
    fi
    ;;
wipe)
    cliphist wipe
    rm -rf -- "$THUMB_DIR"
    ;;
*)
    echo "usage: $0 {store [max_items]|list [limit] [thumbs]|copy <id>|delete <id>|wipe}" >&2
    exit 1
    ;;
esac
