@echo off
rem ============================================================
rem  Experiment 1
rem  Install VirtualBox / VMware Workstation with different
rem  flavors of Linux or Windows on top of the host OS.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"

call "%C%" banner "EXPERIMENT 1 - Install a Hypervisor and a Guest OS"

rem ---------- host capability report ----------
call "%C%" section "Step 1 - Host machine report"
echo.
echo   Windows edition:
ver
echo.
echo   Processor and virtualization support:
wmic cpu get Name,NumberOfCores,VirtualizationFirmwareEnabled /format:list 2>nul | findstr /r /c:"[A-Za-z]"
if errorlevel 1 (
    rem wmic is absent on Windows 11 24H2+, fall back to PowerShell
    powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,VirtualizationFirmwareEnabled | Format-List" 2>nul
)
echo.
echo   Hyper-V / virtualization flags reported by the OS:
systeminfo 2>nul | findstr /i "Hyper-V Virtualization"

echo.
call "%C%" info "If virtualization shows FALSE, enable Intel VT-x / AMD-V in the BIOS."
call "%C%" info "Hyper-V and VirtualBox fight over the CPU. Turn Hyper-V off for best VM speed:"
call "%C%" step "bcdedit /set hypervisorlaunchtype off   (run as Administrator, then reboot)"

rem ---------- hypervisor detection ----------
call "%C%" section "Step 2 - Detect an installed hypervisor"

set "VBOX="
if exist "%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe" set "VBOX=%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe"
if not defined VBOX if exist "%ProgramFiles(x86)%\Oracle\VirtualBox\VBoxManage.exe" set "VBOX=%ProgramFiles(x86)%\Oracle\VirtualBox\VBoxManage.exe"
if not defined VBOX where /q VBoxManage && set "VBOX=VBoxManage"

set "VMWARE="
if exist "%ProgramFiles(x86)%\VMware\VMware Player\vmplayer.exe" set "VMWARE=%ProgramFiles(x86)%\VMware\VMware Player\vmplayer.exe"
if not defined VMWARE if exist "%ProgramFiles%\VMware\VMware Workstation\vmware.exe" set "VMWARE=%ProgramFiles%\VMware\VMware Workstation\vmware.exe"

if defined VBOX   call "%C%" ok   "VirtualBox found."
if defined VMWARE call "%C%" ok   "VMware found."
if not defined VBOX if not defined VMWARE call "%C%" warn "No hypervisor detected on this machine."

if not defined VBOX (
    call "%C%" install "Oracle.VirtualBox" "virtualbox" "https://www.virtualbox.org/wiki/Downloads" "Oracle VirtualBox"
    if exist "%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe" set "VBOX=%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe"
)

if defined VBOX (
    call "%C%" section "Step 3 - VirtualBox status"
    echo.
    echo   VBoxManage version:
    "%VBOX%" --version 2>nul
    echo.
    echo   Registered virtual machines:
    "%VBOX%" list vms 2>nul
    echo.
    echo   Running virtual machines:
    "%VBOX%" list runningvms 2>nul
    echo.
    echo   Host-only networks (used by Experiment 6 for VM-to-VM transfer):
    "%VBOX%" list hostonlyifs 2>nul | findstr /i "Name IPAddress"
)

rem ---------- guided VM creation ----------
call "%C%" section "Step 4 - Create a guest VM"

if not defined VBOX goto :noguide

echo.
call "%C%" ask "Create a blank Linux VM now (named CloudLab-Ubuntu, 2 vCPU / 2048 MB / 20 GB)?"
if /i not "%ANS%"=="Y" goto :noguide

set "VMNAME=CloudLab-Ubuntu"
"%VBOX%" showvminfo "%VMNAME%" >nul 2>&1
if not errorlevel 1 (
    call "%C%" warn "A VM called %VMNAME% already exists. Skipping creation."
    goto :attachiso
)

echo.
call "%C%" info "Creating and registering %VMNAME% ..."
"%VBOX%" createvm --name "%VMNAME%" --ostype Ubuntu_64 --register
if errorlevel 1 (
    call "%C%" fail "createvm failed. See the message above."
    goto :noguide
)
"%VBOX%" modifyvm  "%VMNAME%" --cpus 2 --memory 2048 --vram 128 --nic1 nat --nic2 hostonly --graphicscontroller vmsvga
"%VBOX%" createmedium disk --filename "%USERPROFILE%\VirtualBox VMs\%VMNAME%\%VMNAME%.vdi" --size 20480 --format VDI
"%VBOX%" storagectl "%VMNAME%" --name "SATA" --add sata --controller IntelAhci
"%VBOX%" storageattach "%VMNAME%" --storagectl "SATA" --port 0 --device 0 --type hdd --medium "%USERPROFILE%\VirtualBox VMs\%VMNAME%\%VMNAME%.vdi"
"%VBOX%" storagectl "%VMNAME%" --name "IDE" --add ide
call "%C%" ok "%VMNAME% created with an empty 20 GB disk."

:attachiso
echo.
call "%C%" info "The VM needs an installer ISO before it can boot."
call "%C%" ask "Do you have an ISO file on this machine to attach?"
if /i not "%ANS%"=="Y" goto :isolinks

set "ISO="
set /p "ISO=  Full path to the .iso file:  "
if not defined ISO goto :isolinks
if not exist "%ISO%" (
    call "%C%" fail "That path does not exist: %ISO%"
    goto :isolinks
)
"%VBOX%" storageattach "%VMNAME%" --storagectl "IDE" --port 0 --device 0 --type dvddrive --medium "%ISO%"
if errorlevel 1 (
    call "%C%" fail "Could not attach the ISO."
    goto :isolinks
)
call "%C%" ok "ISO attached."
echo.
call "%C%" ask "Start %VMNAME% now and begin the guest OS installation?"
if /i "%ANS%"=="Y" "%VBOX%" startvm "%VMNAME%" --type gui
goto :record

:isolinks
echo.
call "%C%" info "Common guest OS images used for this experiment:"
call "%C%" step "Ubuntu Desktop LTS   https://ubuntu.com/download/desktop"
call "%C%" step "Ubuntu Server LTS    https://ubuntu.com/download/server"
call "%C%" step "Fedora Workstation   https://fedoraproject.org/workstation/download"
call "%C%" step "Debian netinst       https://www.debian.org/distrib/netinst"
call "%C%" step "Windows 10 / 11 ISO  https://www.microsoft.com/software-download"
echo.
call "%C%" ask "Open the Ubuntu download page?"
if /i "%ANS%"=="Y" start "" "https://ubuntu.com/download/desktop"
goto :record

:noguide
echo.
call "%C%" info "Manual procedure, for the record write-up:"
call "%C%" step "1. Install VirtualBox and the Extension Pack."
call "%C%" step "2. New -- name the VM, pick the OS type and version."
call "%C%" step "3. Give it 2048 MB RAM and a 20 GB dynamically allocated VDI."
call "%C%" step "4. Settings -- Storage -- attach the installer ISO to the optical drive."
call "%C%" step "5. Settings -- Network -- Adapter 1 NAT, Adapter 2 Host-only."
call "%C%" step "6. Start the VM and complete the guest OS installation."
call "%C%" step "7. Devices -- Insert Guest Additions CD, then install them inside the guest."

:record
call "%C%" section "Result"
call "%C%" ok "Experiment 1 walkthrough finished."
call "%C%" info "Take screenshots of: VirtualBox Manager, VM settings, and the booted guest desktop."
call "%C%" holdon
exit /b 0
