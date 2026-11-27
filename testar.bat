@echo off
cd /d "%~dp0"
call compilar.bat
if exist out-test rmdir /s /q out-test
javac --release 17 -encoding UTF-8 -cp out -d out-test src\test\java\cabenobolso\TestesCabeNoBolso.java
java -cp out;out-test cabenobolso.TestesCabeNoBolso docs\resultados-testes.txt
