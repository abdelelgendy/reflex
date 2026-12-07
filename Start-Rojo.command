#!/bin/zsh
cd -- "${0:A:h}" || exit 1
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
exec rojo serve default.project.json --address 127.0.0.1 --port 34921
