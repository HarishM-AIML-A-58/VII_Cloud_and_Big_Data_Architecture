@echo off
rem ============================================================
rem  Experiment 2
rem  Install a C compiler in the virtual machine created using
rem  VirtualBox and execute simple programs.
rem
rem  This script does the Windows-host half: it installs a C
rem  toolchain, then compiles and runs lab_exercises/exp2_c_program.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "SRC=%REPO%\lab_exercises\exp2_c_program\hello.c"
set "OUT=%REPO%\windows_lab\build\exp02"

call "%C%" banner "EXPERIMENT 2 - C Compiler and Program Execution"

if not exist "%SRC%" (
    call "%C%" fail "Source not found: %SRC%"
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Found source: lab_exercises\exp2_c_program\hello.c"

rem ---------- compiler detection ----------
call "%C%" section "Step 1 - Locate a C compiler"
call "%C%" findcc

if defined CC (
    call "%C%" ok "Compiler available: %CC%  (%CC_KIND%)"
) else (
    call "%C%" install "BrechtSanders.WinLibs.POSIX.UCRT" "mingw" "https://winlibs.com/" "GCC for Windows (WinLibs MinGW-w64)"
    call "%C%" findcc
)

if not defined CC (
    echo.
    call "%C%" warn "Still no compiler on PATH."
    call "%C%" info "Options:"
    call "%C%" step "Reopen this window - a fresh install needs a new PATH."
    call "%C%" step "Or use the Linux guest VM:  sudo apt install build-essential"
    call "%C%" step "Or install MSYS2 / Visual Studio Build Tools."
    call "%C%" holdon
    exit /b 1
)

rem ---------- compile ----------
call "%C%" section "Step 2 - Compile"
if not exist "%OUT%" mkdir "%OUT%" >nul 2>&1

if /i "%CC_KIND%"=="msvc" (
    echo   cl /nologo /W3 /Fe:"%OUT%\hello.exe" "%SRC%"
    cl /nologo /W3 /Fe:"%OUT%\hello.exe" /Fo:"%OUT%\\" "%SRC%"
) else (
    echo   %CC% -Wall -O2 -o "%OUT%\hello.exe" "%SRC%"
    %CC% -Wall -O2 -o "%OUT%\hello.exe" "%SRC%"
)

if errorlevel 1 (
    echo.
    call "%C%" fail "Compilation failed."
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Built: windows_lab\build\exp02\hello.exe"

rem ---------- run ----------
call "%C%" section "Step 3 - Execute"
echo.
"%OUT%\hello.exe"
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="0" (
    call "%C%" ok "Program exited with code 0."
) else (
    call "%C%" warn "Program exited with code %RC%."
)

rem ---------- version evidence ----------
call "%C%" section "Step 4 - Toolchain version (for the record)"
echo.
if /i "%CC_KIND%"=="msvc" (
    cl 2>&1 | findstr /i "Version"
) else (
    %CC% --version
)

rem ---------- the VM half of the experiment ----------
call "%C%" section "Same experiment inside the VirtualBox guest"
call "%C%" step "sudo apt update"
call "%C%" step "sudo apt install -y build-essential"
call "%C%" step "gcc --version"
call "%C%" step "nano hello.c      (paste the same source)"
call "%C%" step "gcc -Wall -o hello hello.c"
call "%C%" step "./hello"

echo.
call "%C%" ask "Print the source file so you can copy it into the guest VM?"
if /i "%ANS%"=="Y" (
    echo.
    echo ------------------------------------------------------------
    type "%SRC%"
    echo ------------------------------------------------------------
)

call "%C%" section "Result"
call "%C%" ok "Experiment 2 complete - compiler installed, program compiled and executed."
call "%C%" holdon
exit /b 0
