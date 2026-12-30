@echo off
rem ============================================================
rem  install_toolchain.bat
rem  Installs the four tools the offline experiments need:
rem    Python 3, a JDK, GCC, Git
rem
rem  Every install is optional and asked for one at a time.
rem  Nothing is installed silently.
rem ============================================================

set "C=%~dp0_common.bat"

call "%C%" banner "INSTALL THE COMMON TOOLCHAIN"

call "%C%" isadmin
call "%C%" haswinget

echo.
if "%ADMIN%"=="1" (
    call "%C%" ok "Running as Administrator."
) else (
    call "%C%" warn "Not running as Administrator - each installer will show a UAC prompt."
    call "%C%" info "To avoid the prompts, right-click RUN_LAB.bat and choose 'Run as administrator'."
)

if "%WINGET%"=="1" (
    call "%C%" ok "winget is available and will be used."
    goto :pkgmgr_done
)
if "%HASCHOCO%"=="1" (
    call "%C%" ok "Chocolatey is available and will be used."
    goto :pkgmgr_done
)

call "%C%" warn "Neither winget nor Chocolatey is available on this machine."
call "%C%" info "winget ships with Windows 10 1809+ and Windows 11 as 'App Installer'."
call "%C%" info "On Windows 7 or 8, use the vendor download pages this script offers."
echo.
call "%C%" ask "Install Chocolatey first (needs Administrator)?"
if /i not "%ANS%"=="Y" goto :pkgmgr_done
if "%ADMIN%"=="0" (
    call "%C%" fail "Chocolatey needs an Administrator prompt. Re-run this elevated."
    goto :pkgmgr_done
)
echo.
call "%C%" info "Running the official Chocolatey bootstrap ..."
powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))"
call "%C%" haswinget
if "%HASCHOCO%"=="1" call "%C%" ok "Chocolatey installed."

:pkgmgr_done

rem ---------- Python ----------
call "%C%" section "1 of 4 - Python 3"
call "%C%" findpy
if defined PY (
    for /f "delims=" %%v in ('%PY% -V 2^>^&1') do call "%C%" ok "Already installed: %%v"
) else (
    call "%C%" install "Python.Python.3.12" "python" "https://www.python.org/downloads/windows/" "Python 3.12"
    call "%C%" info "If you install manually, tick 'Add python.exe to PATH' on the first screen."
)

rem ---------- JDK ----------
call "%C%" section "2 of 4 - Java Development Kit"
call "%C%" findjdk
if "%JDK_OK%"=="1" (
    for /f "delims=" %%v in ('javac -version 2^>^&1') do call "%C%" ok "Already installed: %%v"
) else (
    call "%C%" install "EclipseAdoptium.Temurin.21.JDK" "temurin21" "https://adoptium.net/temurin/releases/" "Eclipse Temurin JDK 21"
    call "%C%" info "Pick the JDK, not the JRE - experiments 5 and 9 need javac."
)

rem ---------- C compiler ----------
call "%C%" section "3 of 4 - C compiler"
call "%C%" findcc
if defined CC (
    call "%C%" ok "Already installed: %CC% (%CC_KIND%)"
) else (
    call "%C%" install "BrechtSanders.WinLibs.POSIX.UCRT" "mingw" "https://winlibs.com/" "GCC for Windows (WinLibs MinGW-w64)"
    call "%C%" info "MSYS2 and Visual Studio Build Tools also work for experiment 2."
)

rem ---------- Git ----------
call "%C%" section "4 of 4 - Git"
call "%C%" have git
if "%HAVE%"=="1" (
    for /f "delims=" %%v in ('git --version 2^>^&1') do call "%C%" ok "Already installed: %%v"
) else (
    call "%C%" install "Git.Git" "git" "https://git-scm.com/download/win" "Git for Windows"
)

rem ---------- optional cloud CLIs ----------
call "%C%" section "Optional - cloud CLIs"
call "%C%" info "These are only needed to deploy to a real cloud provider."
call "%C%" info "Every experiment runs locally without them."
echo.
call "%C%" ask "Install the AWS CLI (experiments 10, 11)?"
if /i "%ANS%"=="Y" call "%C%" install "Amazon.AWSCLI" "awscli" "https://aws.amazon.com/cli/" "AWS CLI v2"

echo.
call "%C%" ask "Install the Google Cloud SDK (experiments 3, 4)?"
if /i "%ANS%"=="Y" call "%C%" install "Google.CloudSDK" "gcloudsdk" "https://cloud.google.com/sdk/docs/install" "Google Cloud SDK"

echo.
call "%C%" ask "Install VirtualBox (experiments 1, 2, 6)?"
if /i "%ANS%"=="Y" call "%C%" install "Oracle.VirtualBox" "virtualbox" "https://www.virtualbox.org/wiki/Downloads" "Oracle VirtualBox"

rem ---------- wrap up ----------
call "%C%" section "Done"
call "%C%" warn "Close this window and reopen RUN_LAB.bat so new tools appear on PATH."
call "%C%" info "Then use menu option C to confirm everything is detected."
call "%C%" holdon
exit /b 0
