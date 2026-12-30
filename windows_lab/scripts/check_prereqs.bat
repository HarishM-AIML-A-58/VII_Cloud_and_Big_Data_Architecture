@echo off
rem ============================================================
rem  check_prereqs.bat
rem  Reports which tools each experiment needs and whether this
rem  machine has them. Read-only: installs nothing, changes nothing.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"

call "%C%" banner "PREREQUISITE CHECK - IT23731 Cloud and Big Data Architecture"

rem ---------- host ----------
call "%C%" section "Host"
echo.
echo   Windows version:
ver
echo.
echo   Architecture: %PROCESSOR_ARCHITECTURE%
call "%C%" isadmin
if "%ADMIN%"=="1" (
    call "%C%" ok "Running elevated (Administrator)."
) else (
    call "%C%" info "Running as a standard user. Some installs will prompt for elevation."
)

call "%C%" haswinget
if "%WINGET%"=="1"   (call "%C%" ok "winget available")     else (call "%C%" warn "winget not available (Windows 7/8 or older builds)")
if "%HASCHOCO%"=="1" (call "%C%" ok "Chocolatey available") else (call "%C%" info "Chocolatey not installed")

rem ---------- core toolchain ----------
call "%C%" section "Core toolchain"
echo.

call "%C%" findpy
if defined PY (
    for /f "delims=" %%v in ('%PY% -V 2^>^&1') do call "%C%" ok "Python   %%v"
) else (
    call "%C%" fail "Python   not found        - needed by experiments 3, 4, 7, 8, 10"
)

call "%C%" findjdk
if "%JDK_OK%"=="1" (
    for /f "delims=" %%v in ('javac -version 2^>^&1') do call "%C%" ok "JDK      %%v"
) else (
    if "%JAVA_OK%"=="1" (
        call "%C%" warn "JDK      java present but javac missing - needed by experiments 5, 9"
    ) else (
        call "%C%" fail "JDK      not found        - needed by experiments 5, 9"
    )
)

call "%C%" findcc
if defined CC (
    call "%C%" ok "C compiler %CC% (%CC_KIND%)"
) else (
    call "%C%" fail "C compiler not found      - needed by experiment 2"
)

rem ---------- per-experiment tools ----------
call "%C%" section "Experiment-specific tools"
echo.

set "P="
if exist "%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe" set "P=1"
if not defined P if exist "%ProgramFiles(x86)%\Oracle\VirtualBox\VBoxManage.exe" set "P=1"
if not defined P where /q VBoxManage && set "P=1"
if defined P (call "%C%" ok "VirtualBox              exp 1, 2, 6") else (call "%C%" warn "VirtualBox not found    exp 1, 2, 6")

set "P="
if exist "%ProgramFiles(x86)%\VMware\VMware Player\vmplayer.exe" set "P=1"
if not defined P if exist "%ProgramFiles%\VMware\VMware Workstation\vmware.exe" set "P=1"
if defined P (call "%C%" ok "VMware                  exp 1 alternative") else (call "%C%" info "VMware not found        exp 1 alternative")

call "%C%" have ssh
if "%HAVE%"=="1" (call "%C%" ok "ssh                     exp 6, 7, 11") else (call "%C%" warn "ssh not found           exp 6, 7, 11")

call "%C%" have scp
if "%HAVE%"=="1" (call "%C%" ok "scp                     exp 6") else (call "%C%" warn "scp not found           exp 6")

call "%C%" have curl
if "%HAVE%"=="1" (call "%C%" ok "curl                    exp 4, 8, 10, 11") else (call "%C%" info "curl not found          PowerShell is used instead")

call "%C%" have git
if "%HAVE%"=="1" (call "%C%" ok "git                     repository work") else (call "%C%" info "git not found           repository work")

call "%C%" have gcloud
if "%HAVE%"=="1" (call "%C%" ok "gcloud                  exp 3, 4 real deploy") else (call "%C%" info "gcloud not found        exp 3, 4 run locally instead")

call "%C%" have openstack
if "%HAVE%"=="1" (call "%C%" ok "openstack               exp 7") else (call "%C%" info "openstack not found     exp 7")

call "%C%" have aws
if "%HAVE%"=="1" (call "%C%" ok "aws                     exp 10, 11") else (call "%C%" info "aws not found           exp 10, 11")

call "%C%" have eb
if "%HAVE%"=="1" (call "%C%" ok "eb                      exp 10") else (call "%C%" info "eb not found            exp 10")

call "%C%" have docker
if "%HAVE%"=="1" (call "%C%" ok "docker                  exp 8, 9 alternative") else (call "%C%" info "docker not found        exp 8, 9 alternative")

set "P="
if defined HADOOP_HOME if exist "%HADOOP_HOME%\bin\hadoop.cmd" set "P=1"
if not defined P where /q hadoop && set "P=1"
if defined P (call "%C%" ok "hadoop                  exp 9 real cluster") else (call "%C%" info "hadoop not found        exp 9 runs locally instead")

if exist "%REPO%\windows_lab\build\exp08\minio.exe" (
    call "%C%" ok "minio.exe               exp 8"
) else (
    call "%C%" info "minio.exe not present   exp 8 downloads it on demand"
)

rem ---------- source files ----------
call "%C%" section "Repository source files"
echo.
call :chk "lab_exercises\exp2_c_program\hello.c"
call :chk "lab_exercises\exp3_exp4_gae\main.py"
call :chk "lab_exercises\exp3_exp4_gae\app.yaml"
call :chk "lab_exercises\exp5_cloudsim\CloudSimSchedulingDemo.java"
call :chk "lab_exercises\exp5_minio\minio_simulator.py"
call :chk "lab_exercises\exp6_file_transfer\transfer_helper.sh"
call :chk "lab_exercises\exp8_hadoop\WordCount.java"
call :chk "lab_exercises\exp9_aws_beanstalk\application.py"
call :chk "lab_exercises\exp10_aws_ec2\ec2_config.sh"
call :chk "windows_lab\support\LocalWordCount.java"

rem ---------- verdict ----------
call "%C%" section "What you can run right now"
echo.
call "%C%" step "No tools needed:        experiments 1, 6, 7, 11 (documented procedures)"
if defined CC     call "%C%" step "Ready:                  experiment 2"
if "%JDK_OK%"=="1" call "%C%" step "Ready:                  experiments 5, 9"
if defined PY     call "%C%" step "Ready:                  experiments 3, 4, 8, 10"
echo.
if not defined PY      call "%C%" step "Install Python to unlock experiments 3, 4, 8, 10"
if not "%JDK_OK%"=="1" call "%C%" step "Install a JDK to unlock experiments 5, 9"
if not defined CC      call "%C%" step "Install GCC to unlock experiment 2"
echo.
call "%C%" info "Menu option I installs Python, the JDK, GCC and Git in one pass."

call "%C%" holdon
exit /b 0

:chk
if exist "%REPO%\%~1" (
    echo   [ OK ]   %~1
) else (
    echo   [FAIL]   %~1   MISSING
)
goto :eof
