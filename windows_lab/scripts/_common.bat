@echo off
rem ============================================================
rem  _common.bat - shared helper routines for the Windows lab kit
rem  IT23731 Cloud and Big Data Architecture Laboratory
rem
rem  Usage:   call "%~dp0_common.bat" <routine> [args...]
rem
rem  NOTE: this file deliberately does NOT use setlocal, so that
rem        routines can hand values back to the caller through
rem        ordinary environment variables (PY, JDK_OK, CC, ...).
rem ============================================================

if "%~1"=="" goto :eof
goto %~1


rem ------------------------------------------------------------
rem  :banner "Title"
rem ------------------------------------------------------------
:banner
echo.
echo ============================================================
echo   %~2
echo ============================================================
echo.
goto :eof


rem ------------------------------------------------------------
rem  :section "Sub heading"
rem ------------------------------------------------------------
:section
echo.
echo ------------------------------------------------------------
echo   %~2
echo ------------------------------------------------------------
goto :eof


rem ------------------------------------------------------------
rem  :step "text"      indented bullet
rem ------------------------------------------------------------
:step
echo    - %~2
goto :eof


rem ------------------------------------------------------------
rem  :ok "text" / :warn "text" / :fail "text"
rem ------------------------------------------------------------
:ok
echo   [ OK ]   %~2
goto :eof

:warn
echo   [WARN]   %~2
goto :eof

:fail
echo   [FAIL]   %~2
goto :eof

:info
echo   [INFO]   %~2
goto :eof


rem ------------------------------------------------------------
rem  :holdon            wait for the user before returning
rem ------------------------------------------------------------
:holdon
echo.
echo ------------------------------------------------------------
pause
goto :eof


rem ------------------------------------------------------------
rem  :have <exe>        sets HAVE=1 when <exe> is on PATH
rem ------------------------------------------------------------
:have
set "HAVE=0"
where /q "%~2" && set "HAVE=1"
goto :eof


rem ------------------------------------------------------------
rem  :isadmin           sets ADMIN=1 when running elevated
rem ------------------------------------------------------------
:isadmin
set "ADMIN=0"
fltmc >nul 2>&1 && set "ADMIN=1"
goto :eof


rem ------------------------------------------------------------
rem  :haswinget         sets WINGET=1 / HASCHOCO=1
rem ------------------------------------------------------------
:haswinget
set "WINGET=0"
set "HASCHOCO=0"
where /q winget && set "WINGET=1"
where /q choco  && set "HASCHOCO=1"
goto :eof


rem ------------------------------------------------------------
rem  :findpy            sets PY to a usable Python launcher
rem ------------------------------------------------------------
:findpy
set "PY="
py -3 -V >nul 2>&1 && set "PY=py -3"
if not defined PY (
    python -V >nul 2>&1 && set "PY=python"
)
if not defined PY (
    python3 -V >nul 2>&1 && set "PY=python3"
)
rem The Microsoft Store stub answers "python" but cannot run code.
if defined PY (
    %PY% -c "print(1)" >nul 2>&1 || set "PY="
)
goto :eof


rem ------------------------------------------------------------
rem  :findjdk           sets JDK_OK=1 when javac + java exist
rem ------------------------------------------------------------
:findjdk
set "JDK_OK=0"
set "JAVA_OK=0"
java -version  >nul 2>&1 && set "JAVA_OK=1"
javac -version >nul 2>&1 && set "JDK_OK=1"
goto :eof


rem ------------------------------------------------------------
rem  :findcc            sets CC to a usable C compiler
rem ------------------------------------------------------------
:findcc
set "CC="
set "CC_KIND="
gcc --version >nul 2>&1   && set "CC=gcc"   && set "CC_KIND=gcc"
if not defined CC (
    clang --version >nul 2>&1 && set "CC=clang" && set "CC_KIND=clang"
)
if not defined CC (
    cl >nul 2>&1 && set "CC=cl" && set "CC_KIND=msvc"
)
goto :eof


rem ------------------------------------------------------------
rem  :openurl <url>
rem ------------------------------------------------------------
:openurl
start "" "%~2"
goto :eof


rem ------------------------------------------------------------
rem  :ask "question"    sets ANS=Y or ANS=N
rem ------------------------------------------------------------
:ask
set "ANS=N"
where /q choice || goto :ask_fallback
choice /c YN /n /m "  %~2 [Y/N] "
if errorlevel 2 goto :eof
set "ANS=Y"
goto :eof

:ask_fallback
rem choice.exe missing (rare, stripped builds) - fall back to set /p
set "_REPLY="
set /p "_REPLY=  %~2 [Y/N] "
if /i "%_REPLY%"=="Y" set "ANS=Y"
if /i "%_REPLY%"=="YES" set "ANS=Y"
goto :eof


rem ------------------------------------------------------------
rem  :install <winget-id> <choco-id> <fallback-url> "Name"
rem
rem  Tries winget, then Chocolatey, then offers the vendor page.
rem  Sets INSTALLED=1 when a package manager reported success.
rem ------------------------------------------------------------
:install
set "INSTALLED=0"
set "_WID=%~2"
set "_CID=%~3"
set "_URL=%~4"
set "_NAME=%~5"

echo.
call "%~dp0_common.bat" warn "%_NAME% was not found on this machine."
echo.
call "%~dp0_common.bat" ask "Try to install %_NAME% automatically?"
if /i not "%ANS%"=="Y" goto :install_manual

call "%~dp0_common.bat" haswinget

if "%WINGET%"=="1" if not "%_WID%"=="-" (
    echo.
    call "%~dp0_common.bat" info "Installing via winget: %_WID%"
    winget install -e --id "%_WID%" --accept-source-agreements --accept-package-agreements
    if not errorlevel 1 set "INSTALLED=1"
)

if "%INSTALLED%"=="1" goto :install_done

if "%HASCHOCO%"=="1" if not "%_CID%"=="-" (
    echo.
    call "%~dp0_common.bat" info "Installing via Chocolatey: %_CID%"
    choco install "%_CID%" -y
    if not errorlevel 1 set "INSTALLED=1"
)

if "%INSTALLED%"=="1" goto :install_done

:install_manual
echo.
call "%~dp0_common.bat" info "Automatic install unavailable or declined."
call "%~dp0_common.bat" step "Download page: %_URL%"
if "%_URL%"=="-" goto :eof
rem The ask and the ANS test must stay outside a ( ) block: a variable set by a
rem call inside a block is not visible to later lines of that same block.
call "%~dp0_common.bat" ask "Open the download page in your browser?"
if /i "%ANS%"=="Y" start "" "%_URL%"
goto :eof

:install_done
echo.
call "%~dp0_common.bat" ok "%_NAME% installed."
call "%~dp0_common.bat" info "Close and reopen this window so PATH picks up the new tool."
goto :eof


rem ------------------------------------------------------------
rem  :pipinstall <package> [package...]
rem  Installs into the user site so no admin rights are needed.
rem ------------------------------------------------------------
:pipinstall
call "%~dp0_common.bat" findpy
if not defined PY (
    call "%~dp0_common.bat" fail "Python is not available - cannot install %~2."
    goto :eof
)
echo.
call "%~dp0_common.bat" info "pip install --user %~2 %~3 %~4"
%PY% -m pip install --user --disable-pip-version-check %~2 %~3 %~4
goto :eof
