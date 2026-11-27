@echo off
rem Compila o codigo-fonte para a pasta out\
cd /d "%~dp0"
if exist out rmdir /s /q out
javac --release 17 -encoding UTF-8 -d out src\main\java\cabenobolso\*.java src\main\java\cabenobolso\model\*.java src\main\java\cabenobolso\controller\*.java src\main\java\cabenobolso\persistence\*.java src\main\java\cabenobolso\simulacao\*.java src\main\java\cabenobolso\view\*.java
echo Compilado em out\
