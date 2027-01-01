@ECHO OFF
REM got from https://www.fltk.org/ or https://github.com/fltk/fltk
REM usage : run it from the dir where fltk must be built, e.g.
REM   cd c:\prog\lib\fltk && <path to phud>\scripts\build-fltk-clang_msvc.bat [-latest]
SETLOCAL
SET FLTK_CALLER=%~nx0
SET FLTK_CMAKE_OPTIONS=-D CMAKE_C_COMPILER=clang -D CMAKE_CXX_COMPILER=clang++
CALL %~dp0build-fltk.bat %*
ENDLOCAL & EXIT /B %ERRORLEVEL%
