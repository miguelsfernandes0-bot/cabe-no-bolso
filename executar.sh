#!/usr/bin/env bash
# Abre a aplicação. Opcional: caminho de um arquivo .cnb para abrir direto.
cd "$(dirname "$0")"
[ -d out ] || ./compilar.sh
java -cp out cabenobolso.Main "$@"
