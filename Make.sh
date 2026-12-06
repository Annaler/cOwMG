#!/usr/bin/env bash
set -euo pipefail

cc="${cc:-gcc}"
lk="${lk:-gcc}"
dir="$(pwd)"
cd "$(dirname "$0")"
src_dir="$(pwd)"
build="$src_dir/out"
trap 'rm -rf "$build"' EXIT
mkdir -p "$build"
cflag=(-O2 -I. -I./mi -I./thirdparty)
ldflags=()
if [ -z "${plat+set}" ]; then
    case "$(uname -s 2>/dev/null || echo unknown)" in
        MINGW*|MSYS*|CYGWIN|Windows_NT)
            ldflags+=(-static -static-libgcc)
            suf=".exe"
            ;;
        Darwin)
            suf=""
            ;;
        *)
            ldflags+=(-static)
            suf=""
            ;;
    esac
fi
elf="$src_dir/cOwMG$suf"

compile(){ "$cc" "${clags[@]}" -c "$1" -o "$build/$2"; }
compile main.c main.o
compile mi/menu.c menu.o
compile mi/utils.c utils.o
compile thirdparty/cJSON.c cJSON.o
"$lk" "${ldflags[@]}" \
    "$build/main.o" "$build/menu.o" "$build/utils.o" "$build/cJSON.o" \
    -o "$elf"
cd "$dir"
echo "successfully"
