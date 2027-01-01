REM common script to build fltk, must be called by build-fltk-<COMPILER>.bat
REM got from https://www.fltk.org/ or https://github.com/fltk/fltk
REM usage : cd <fltk dir> && <path to phud>\scripts\build-fltk-<COMPILER>.bat [-latest]
REM   -latest : download the latest stable release from github (if not already present)
REM optional variables set by the caller :
REM   FLTK_CMAKE_OPTIONS : compiler specific cmake options
IF NOT DEFINED FLTK_CALLER (ECHO call build-fltk-^<COMPILER^>.bat instead && EXIT /B 1)
IF NOT DEFINED COMPILER (ECHO need to define COMPILER && EXIT /B 1)
REM everything is done in the current dir, avoid polluting the scripts dir
IF /I "%~dp0" == "%CD%\" (ECHO run this script from the dir where fltk must be built, not from %~dp0 && EXIT /B 1)
where /q 7z || ECHO Could not find the 7z command. Check that it is in the path. && EXIT /B 1
where /q cmake || ECHO Could not find the cmake command. Check that it is in the path. && EXIT /B 1
where /q ninja || ECHO Could not find the ninja command. Check that it is in the path. && EXIT /B 1

SET VERSION=1.4.5
REM SET VERSION=master
SET USE_LATEST=0

:parse_args
IF "" == "%~1" GOTO :args_parsed
IF /I "-latest" == "%~1" (
  SET USE_LATEST=1
) ELSE (
  ECHO unknown argument '%~1'
  ECHO usage : %FLTK_CALLER% [-latest]
  EXIT /B 1
)
SHIFT
GOTO :parse_args
:args_parsed

IF "1" == "%USE_LATEST%" (
  CALL :get_latest_version
  IF ERRORLEVEL 1 EXIT /B 1
)
ECHO using fltk version %VERSION%

SET LIB_NAME=fltk
SET SRC_DIR=%CD%\%LIB_NAME%-%VERSION%
SET ZIP_NAME_FROM_FLTK_WEB_SITE=%CD%\%LIB_NAME%-%VERSION%-source
REM SET ZIP_NAME_FROM_FLTK_WEB_SITE=%CD%\%LIB_NAME%-%VERSION%
IF EXIST "%SRC_DIR%" GOTO :build

IF "1" == "%USE_LATEST%" (
  CALL :download_version
  IF ERRORLEVEL 1 EXIT /B 1
)

REM look for fltk-a.b.c-source.zip
IF EXIST %ZIP_NAME_FROM_FLTK_WEB_SITE%.zip (
  7z x %ZIP_NAME_FROM_FLTK_WEB_SITE%.zip
  GOTO :build
) ELSE (
  ECHO Could not find the archive file %ZIP_NAME_FROM_FLTK_WEB_SITE%.zip
)
REM look for fltk-a.b.c-source.tar.bz2
IF EXIST %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.bz2 (
  7z x %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.bz2
  7z x %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar
  DEL %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar
  GOTO :build
) ELSE (
  ECHO Could not find the archive file %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.bz2
)
REM look for fltk-a.b.c-source.tar.gz
IF EXIST %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.gz (
  7z x %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.gz
  7z x %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar
  DEL %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar
  GOTO :build
) ELSE (
  ECHO Could not find the archive file %ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.gz
)
REM look for release-a.b.c.zip
SET ZIP_NAME_FROM_FLTK_GITHUB=%CD%\release-%VERSION%
IF EXIST %ZIP_NAME_FROM_FLTK_GITHUB%.zip (
  7z x %ZIP_NAME_FROM_FLTK_GITHUB%.zip
  SET SRC_DIR=%CD%\%LIB_NAME%-release-%VERSION%
  GOTO :build
) ELSE (
  ECHO Could not find the archive file %ZIP_NAME_FROM_FLTK_GITHUB%.zip
)
REM look for release-a.b.c.tar.gz
IF EXIST %ZIP_NAME_FROM_FLTK_GITHUB%.tar.gz (
  7z x %ZIP_NAME_FROM_FLTK_GITHUB%.tar.gz
  7z x %ZIP_NAME_FROM_FLTK_GITHUB%.tar
  DEL %ZIP_NAME_FROM_FLTK_GITHUB%.tar
  SET SRC_DIR=%CD%\%LIB_NAME%-release-%VERSION%
  GOTO :build
) ELSE (
  ECHO Could not find the archive file %ZIP_NAME_FROM_FLTK_GITHUB%.tar.gz
)
REM look for fltk-release-a.b.c.zip
SET ZIP_NAME_FROM_FLTK_GITHUB=%CD%\%LIB_NAME%-release-%VERSION%
IF EXIST %ZIP_NAME_FROM_FLTK_GITHUB%.zip (
  7z x %ZIP_NAME_FROM_FLTK_GITHUB%.zip
  SET SRC_DIR=%CD%\%LIB_NAME%-release-%VERSION%
  GOTO :build
) ELSE (
  ECHO Could not find the archive file %ZIP_NAME_FROM_FLTK_GITHUB%.zip
)
EXIT /B 1

:build
IF NOT EXIST "%SRC_DIR%" (ECHO Could not find the source dir '%SRC_DIR%' && EXIT /B 1)
SET BUILD_DIR=%CD%\%LIB_NAME%-build-%COMPILER%
IF EXIST "%BUILD_DIR%" (RMDIR /Q /S "%BUILD_DIR%")
MKDIR "%BUILD_DIR%"
PUSHD "%BUILD_DIR%"

cmake ^
  -G "Ninja" ^
  %FLTK_CMAKE_OPTIONS% ^
  -D CMAKE_BUILD_TYPE=Debug ^
  -D CMAKE_INSTALL_PREFIX="%BUILD_DIR%/install" ^
  -D FLTK_BUILD_EXAMPLES:BOOL=ON ^
  -D FLTK_BUILD_TEST:BOOL=OFF ^
  -D FLTK_MSVC_RUNTIME_DLL=OFF ^
  "%SRC_DIR%"
IF ERRORLEVEL 1 (ECHO cmake configuration failed && POPD && EXIT /B 1)
ninja all
IF ERRORLEVEL 1 (ECHO build failed && POPD && EXIT /B 1)
ninja install
IF ERRORLEVEL 1 (ECHO installation failed && POPD && EXIT /B 1)
POPD
ECHO fltk %VERSION% installed in '%BUILD_DIR%\install'
EXIT /B 0

REM ---------------------------------------------------------------------------
REM sets VERSION to the latest stable release (github "latest" excludes drafts
REM and pre-releases)
:get_latest_version
where /q powershell || ECHO Could not find the powershell command. && EXIT /B 1
SET LATEST_TAG=
FOR /F "usebackq delims=" %%v IN (`powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; (Invoke-RestMethod -Uri 'https://api.github.com/repos/fltk/fltk/releases/latest').tag_name"`) DO (
  SET LATEST_TAG=%%v
)
IF NOT DEFINED LATEST_TAG (ECHO Could not get the latest fltk release from github && EXIT /B 1)
REM tags are like release-1.4.5
SET VERSION=%LATEST_TAG:release-=%
ECHO latest stable fltk release is %VERSION%
EXIT /B 0

REM ---------------------------------------------------------------------------
REM downloads fltk-%VERSION%-source.tar.gz and checks its sha256
:download_version
SET ARCHIVE=%ZIP_NAME_FROM_FLTK_WEB_SITE%.tar.gz
IF EXIST "%ARCHIVE%" (ECHO '%ARCHIVE%' already downloaded && EXIT /B 0)
where /q curl || ECHO Could not find the curl command. Check that it is in the path. && EXIT /B 1
SET DOWNLOAD_URL=https://github.com/fltk/fltk/releases/download/release-%VERSION%
SET SUMS_FILE=%CD%\%LIB_NAME%-%VERSION%-sha256sums.txt
ECHO downloading %DOWNLOAD_URL%/%LIB_NAME%-%VERSION%-source.tar.gz
curl -fSL --progress-bar -o "%ARCHIVE%" "%DOWNLOAD_URL%/%LIB_NAME%-%VERSION%-source.tar.gz"
IF ERRORLEVEL 1 (ECHO download failed && DEL /Q "%ARCHIVE%" 2>NUL & EXIT /B 1)
curl -fsL -o "%SUMS_FILE%" "%DOWNLOAD_URL%/%LIB_NAME%-%VERSION%-sha256sums.txt"
IF ERRORLEVEL 1 (ECHO WARNING: could not download the sha256 sums, archive not checked && EXIT /B 0)
SET ARCHIVE_SHA256=
FOR /F "skip=1 delims=" %%h IN ('certutil -hashfile "%ARCHIVE%" SHA256') DO (
  IF NOT DEFINED ARCHIVE_SHA256 SET ARCHIVE_SHA256=%%h
)
SET ARCHIVE_SHA256=%ARCHIVE_SHA256: =%
findstr /I /C:"%ARCHIVE_SHA256%" "%SUMS_FILE%" >NUL
IF ERRORLEVEL 1 (ECHO sha256 mismatch for '%ARCHIVE%' && DEL /Q "%ARCHIVE%" "%SUMS_FILE%" & EXIT /B 1)
ECHO sha256 OK
DEL /Q "%SUMS_FILE%"
EXIT /B 0
