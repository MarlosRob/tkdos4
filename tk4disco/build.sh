#!/bin/sh
# Gera TK4DISCO.exe (Windows 10/11, 64 bits) e tk4cli (Linux) a partir dos fontes.
# Tambem gera a edicao em ingles (TK4DISCO_EN.exe, tk4cli_en.exe): lang_en.py troca os textos da tela
# e grava os fontes em build_en/; os fontes em portugues nao mudam.
# Precisa do compilador Zig (pip install ziglang) para o .exe e do gcc para o tk4cli.
set -e
cd "$(dirname "$0")"
python3 -m ziglang cc -target x86_64-windows-gnu -O2 -Wall -Wextra -municode -Wl,--subsystem,windows \
  -o TK4DISCO.exe tk4win.c tk4fs.c -lcomctl32 -lcomdlg32 -lshell32 -lole32 -lgdi32
python3 -m ziglang cc -target x86_64-windows-gnu -O2 -Wall -Wextra -o tk4cli.exe tk4cli.c tk4fs.c
gcc -O2 -Wall -Wextra -o tk4cli tk4cli.c tk4fs.c
python3 -I lang_en.py
python3 -m ziglang cc -target x86_64-windows-gnu -O2 -Wall -Wextra -municode -Wl,--subsystem,windows \
  -o TK4DISCO_EN.exe build_en/tk4win.c build_en/tk4fs.c -lcomctl32 -lcomdlg32 -lshell32 -lole32 -lgdi32
python3 -m ziglang cc -target x86_64-windows-gnu -O2 -Wall -Wextra -o tk4cli_en.exe build_en/tk4cli.c build_en/tk4fs.c
gcc -O2 -Wall -Wextra -o tk4cli_en build_en/tk4cli.c build_en/tk4fs.c
