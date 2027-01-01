rem @ECHO OFF
REM got from https://www.fltk.org/ or https://github.com/fltk/fltk
REM usage : run it from the dir where fltk must be built, e.g.
REM   cd c:\prog\lib\fltk && <path to phud>\scripts\build-fltk-vs2026.bat [-latest]
SETLOCAL
WHERE /q clang && (echo ERROR: clang is in the PATH! && EXIT /B 1)
WHERE /q gcc && (echo ERROR: gcc is in the PATH! && EXIT /B 1)
SET FLTK_CALLER=%~nx0
SET FLTK_CMAKE_OPTIONS=
CALL %~dp0build-fltk.bat %*
ENDLOCAL & EXIT /B %ERRORLEVEL%
