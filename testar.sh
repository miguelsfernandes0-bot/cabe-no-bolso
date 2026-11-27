#!/usr/bin/env bash
# Compila e executa os testes automatizados; grava a saída em docs/resultados-testes.txt
set -e
cd "$(dirname "$0")"
./compilar.sh
rm -rf out-test
javac --release 17 -encoding UTF-8 -cp out -d out-test src/test/java/cabenobolso/TestesCabeNoBolso.java
java -cp out:out-test cabenobolso.TestesCabeNoBolso docs/resultados-testes.txt
