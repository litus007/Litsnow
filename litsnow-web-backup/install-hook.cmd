@echo off
rem Installs the post-commit hook that keeps the web client backup bundle current.
rem Usage: install-hook.cmd [path-to-web-clone]
rem The clone defaults to ..\.work\opennow-web, the scratch clone this project uses.
setlocal
set "REPO=%~dp0.."
set "CLONE=%~1"
if not defined CLONE if defined LITSNOW_WEB_CLONE set "CLONE=%LITSNOW_WEB_CLONE%"
if not defined CLONE set "CLONE=%REPO%\.work\opennow-web"

if not exist "%CLONE%\.git\hooks" (
	echo INSTALL_FAILED: no git clone at "%CLONE%"
	echo   Pass the path: install-hook.cmd C:\path\to\opennow-web
	exit /b 2
)

copy /y "%~dp0post-commit" "%CLONE%\.git\hooks\post-commit" >nul || exit /b 3
echo Installed post-commit hook in %CLONE%\.git\hooks\post-commit

pushd "%CLONE%"
sh ".git/hooks/post-commit"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" (
	echo INSTALL_FAILED: the hook ran but could not refresh the bundle.
	exit /b 4
)
echo Done. Every commit in the clone now refreshes litsnow-web-backup\litsnow-web.bundle
