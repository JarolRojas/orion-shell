#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

QMLLINT="/usr/lib/qt6/bin/qmllint"
if [[ ! -x "$QMLLINT" ]]; then
    QMLLINT="$(command -v qmllint 2>/dev/null || true)"
fi

if [[ -z "$QMLLINT" ]]; then
    printf '[check-gates] ENV ERROR: qmllint not found (install qt6-declarative)\n' >&2
    exit 2
fi

mapfile -t CHANGED_QML < <(
    {
        git diff --name-only --diff-filter=ACMR HEAD -- '*.qml' 2>/dev/null || true
        git ls-files --others --exclude-standard -- '*.qml' 2>/dev/null || true
        git diff --name-only --diff-filter=ACMR origin/stable..HEAD -- '*.qml' 2>/dev/null || true
    } | sort -u
)

if (( ${#CHANGED_QML[@]} > 0 )); then
    QML_ERR="$(mktemp)"
    trap 'rm -f "$QML_ERR"' EXIT
    for file in "${CHANGED_QML[@]}"; do
        [[ -f "$file" ]] || continue
        if ! "$QMLLINT" --bare --max-warnings -1 \
            --import disable --unqualified disable --unresolved-type disable \
            "$file" >"$QML_ERR" 2>&1; then
            cat "$QML_ERR" >&2
            printf '[check-gates] FAIL: QML syntax error in %s\n' "$file" >&2
            exit 1
        fi
    done
    printf '[check-gates] OK: qmllint syntax passed (%d QML files)\n' "${#CHANGED_QML[@]}"

    if grep -nE 'anchors\.(left|right):.*OrionConfig' "${CHANGED_QML[@]}" >&2; then
        printf '[check-gates] FAIL: do not toggle anchors.left/right with OrionConfig; use atomic x: bindings\n' >&2
        exit 1
    fi
    printf '[check-gates] OK: zero dynamic OrionConfig anchors.left/right bindings\n'
else
    printf '[check-gates] OK: no modified QML files to lint\n'
fi

mapfile -t SHELL_FILES < <(
    {
        find tools -maxdepth 2 -type f -name '*.sh' 2>/dev/null || true
        if [[ -f install.sh ]]; then
            printf '%s\n' install.sh
        fi
    } | sort -u
)
for file in "${SHELL_FILES[@]}"; do
    bash -n "$file"
done
printf '[check-gates] OK: bash -n passed (%d scripts)\n' "${#SHELL_FILES[@]}"

mapfile -t LUA_FILES < <(
    {
        git ls-files -- '*.lua' 2>/dev/null || true
        git ls-files --others --exclude-standard -- '*.lua' 2>/dev/null || true
    } | sort -u
)
if (( ${#LUA_FILES[@]} > 0 )) && command -v luac >/dev/null 2>&1; then
    for file in "${LUA_FILES[@]}"; do
        [[ -f "$file" ]] || continue
        luac -p "$file"
    done
    printf '[check-gates] OK: luac -p passed (%d Lua files)\n' "${#LUA_FILES[@]}"
fi

printf '[check-gates] OK: all gates passed\n'
