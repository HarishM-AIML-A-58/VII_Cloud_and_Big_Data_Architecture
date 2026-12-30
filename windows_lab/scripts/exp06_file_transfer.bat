@echo off
rem ============================================================
rem  Experiment 6
rem  Find a procedure to transfer files from one virtual machine
rem  to another virtual machine.
rem
rem  Runs the transfer procedures from the Windows host using the
rem  OpenSSH client that ships with Windows 10 and 11.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "WORK=%REPO%\windows_lab\build\exp06"

call "%C%" banner "EXPERIMENT 6 - File Transfer Between Virtual Machines"

rem ---------- tooling ----------
call "%C%" section "Step 1 - Transfer tools on this host"
set "HAVE_SCP=0"
set "HAVE_SFTP=0"
set "HAVE_SSH=0"
where /q scp  && set "HAVE_SCP=1"
where /q sftp && set "HAVE_SFTP=1"
where /q ssh  && set "HAVE_SSH=1"

if "%HAVE_SSH%"=="1"  (call "%C%" ok   "ssh found")  else (call "%C%" warn "ssh not found")
if "%HAVE_SCP%"=="1"  (call "%C%" ok   "scp found")  else (call "%C%" warn "scp not found")
if "%HAVE_SFTP%"=="1" (call "%C%" ok   "sftp found") else (call "%C%" warn "sftp not found")

if not "%HAVE_SCP%"=="0" goto :havescp

echo.
call "%C%" info "OpenSSH Client is an optional Windows feature. Enable it with:"
call "%C%" step "Settings - System - Optional features - Add - OpenSSH Client"
call "%C%" step "or, as Administrator:"
call "%C%" step "  DISM /Online /Add-Capability /CapabilityName:OpenSSH.Client~~~~0.0.1.0"
echo.
call "%C%" isadmin
if "%ADMIN%"=="0" (
    call "%C%" info "Re-run this script from an Administrator prompt to enable it automatically."
    goto :havescp
)
call "%C%" ask "Enable the OpenSSH Client feature now?"
if /i not "%ANS%"=="Y" goto :havescp
DISM /Online /Add-Capability /CapabilityName:OpenSSH.Client~~~~0.0.1.0
where /q scp && set "HAVE_SCP=1"
where /q ssh && set "HAVE_SSH=1"

:havescp

rem ---------- sample payload ----------
call "%C%" section "Step 2 - Create the file to transfer"
if not exist "%WORK%" mkdir "%WORK%" >nul 2>&1
set "PAYLOAD=%WORK%\data.txt"
(
    echo IT23731 Cloud and Big Data Architecture Laboratory
    echo Experiment 6 - VM to VM File Transfer
    echo Student: M HARISH
    echo Register Number: 231501058
    echo ------------------------------------------------------------
    echo This file was generated on the Windows host and transferred
    echo to a virtual machine to demonstrate inter-VM file movement.
    echo Generated: %DATE% %TIME%
) > "%PAYLOAD%"
call "%C%" ok "Created windows_lab\build\exp06\data.txt"
echo.
type "%PAYLOAD%"

rem ---------- target details ----------
call "%C%" section "Step 3 - Virtual machine details"
set "VM1=192.168.56.101"
set "VM2=192.168.56.102"
set "VMUSER=ubuntu"
echo.
call "%C%" info "Defaults match a VirtualBox host-only network."
call "%C%" info "Press Enter at each prompt to keep the value in brackets."
set /p "VM1=  Source VM IP      [%VM1%] : "
set /p "VM2=  Destination VM IP [%VM2%] : "
set /p "VMUSER=  Guest username    [%VMUSER%] : "

echo.
call "%C%" step "Source VM      : %VM1%"
call "%C%" step "Destination VM : %VM2%"
call "%C%" step "Guest user     : %VMUSER%"

rem ---------- reachability ----------
call "%C%" section "Step 4 - Reachability check"
echo.
echo   Pinging %VM2% ...
ping -n 2 -w 1500 "%VM2%" >nul 2>&1
set "VM2_UP=0"
if not errorlevel 1 set "VM2_UP=1"
if "%VM2_UP%"=="1" (
    call "%C%" ok "%VM2% responds to ping."
) else (
    call "%C%" warn "%VM2% did not respond. The VM may be off, or ICMP is blocked."
)

rem ---------- the five procedures ----------
call "%C%" section "Step 5 - Transfer procedures"

echo.
echo   [1] SCP - single file, host to VM
echo       scp "%PAYLOAD%" %VMUSER%@%VM2%:/home/%VMUSER%/
echo.
echo   [2] SCP - recursive directory copy
echo       scp -r "%WORK%" %VMUSER%@%VM2%:/home/%VMUSER%/exp06/
echo.
echo   [3] SCP - VM to VM, relayed through this host with -3
echo       scp -3 %VMUSER%@%VM1%:/home/%VMUSER%/data.txt %VMUSER%@%VM2%:/home/%VMUSER%/
echo.
echo   [4] SFTP - interactive session
echo       sftp %VMUSER%@%VM2%
echo         put "%PAYLOAD%"
echo         ls -l
echo         get remote_file.txt
echo         bye
echo.
echo   [5] rsync over SSH - run from inside the source VM
echo       rsync -avz -e ssh /home/%VMUSER%/data.txt %VMUSER%@%VM2%:/home/%VMUSER%/
echo.
echo   [6] Shared folder - no network needed
echo       VBoxManage sharedfolder add "VM-NAME" --name share --hostpath "%WORK%" --automount
echo       then inside the guest:  sudo mount -t vboxsf share /mnt/share

if "%HAVE_SCP%"=="0" goto :wrapup

call "%C%" section "Step 6 - Run a real transfer"
echo.
call "%C%" ask "Transfer data.txt to %VMUSER%@%VM2% with scp now?"
if /i not "%ANS%"=="Y" goto :wrapup

echo.
call "%C%" info "You will be prompted for the guest password."
echo   scp "%PAYLOAD%" %VMUSER%@%VM2%:/home/%VMUSER%/
echo.
scp -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new "%PAYLOAD%" "%VMUSER%@%VM2%:/home/%VMUSER%/"
if errorlevel 1 (
    echo.
    call "%C%" fail "Transfer failed."
    call "%C%" info "Common causes:"
    call "%C%" step "The destination VM is not running."
    call "%C%" step "openssh-server is not installed in the guest: sudo apt install -y openssh-server"
    call "%C%" step "The host-only adapter is not configured, so the IP is wrong."
    call "%C%" step "The guest firewall blocks port 22."
    goto :wrapup
)
call "%C%" ok "File transferred to %VM2%."

echo.
if not "%HAVE_SSH%"=="1" goto :wrapup
call "%C%" ask "Verify the file landed, by listing it over ssh?"
if /i not "%ANS%"=="Y" goto :wrapup
echo.
ssh -o ConnectTimeout=10 "%VMUSER%@%VM2%" "ls -l /home/%VMUSER%/data.txt && echo '--- contents ---' && cat /home/%VMUSER%/data.txt"

:wrapup
call "%C%" section "Prerequisites inside each guest VM"
call "%C%" step "sudo apt update && sudo apt install -y openssh-server rsync"
call "%C%" step "sudo systemctl enable --now ssh"
call "%C%" step "ip addr show    (note the host-only adapter address)"
call "%C%" step "In VirtualBox, give both VMs a Host-only adapter so they share a subnet."

call "%C%" section "Result"
call "%C%" ok "Experiment 6 complete - transfer procedures documented and exercised."
call "%C%" holdon
exit /b 0
