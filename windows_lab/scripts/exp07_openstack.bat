@echo off
rem ============================================================
rem  Experiment 7
rem  Find a procedure to launch a virtual machine using TryStack
rem  (OpenStack demo version).
rem
rem  TryStack was shut down in 2019. This script uses the current
rem  equivalents: the OpenStack CLI against any OpenStack cloud,
rem  or a local DevStack / MicroStack sandbox.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "WORK=%REPO%\windows_lab\build\exp07"

call "%C%" banner "EXPERIMENT 7 - Launch a VM on OpenStack"

call "%C%" section "About TryStack"
call "%C%" info "TryStack (trystack.org) was retired in 2019 and no longer accepts signups."
call "%C%" info "The procedure below is the same, run against a live OpenStack cloud."
echo.
call "%C%" step "Option A - a public OpenStack cloud (OVH, Infomaniak, Open Telekom, a college cloud)"
call "%C%" step "Option B - OpenStack Passport free trials: https://www.openstack.org/passport/"
call "%C%" step "Option C - a local sandbox: DevStack or MicroStack inside the Experiment 1 VM"

rem ---------- client ----------
call "%C%" section "Step 1 - OpenStack command line client"
call "%C%" findpy
if not defined PY (
    call "%C%" install "Python.Python.3.12" "python" "https://www.python.org/downloads/windows/" "Python 3"
    call "%C%" findpy
)
if not defined PY (
    call "%C%" fail "Python is required for the OpenStack client."
    call "%C%" holdon
    exit /b 1
)

set "OSC=0"
where /q openstack && set "OSC=1"
if "%OSC%"=="1" (
    call "%C%" ok "openstack CLI is installed."
    openstack --version 2>nul
    goto :haveosc
)

call "%C%" warn "openstack CLI not found."
call "%C%" ask "Install python-openstackclient with pip now?"
if /i not "%ANS%"=="Y" goto :haveosc
echo.
%PY% -m pip install --user --disable-pip-version-check python-openstackclient
where /q openstack && set "OSC=1"
if "%OSC%"=="0" (
    call "%C%" warn "Installed, but not on PATH yet. Reopen this window."
    call "%C%" info "You can also call it as:  %PY% -m openstackclient ..."
)

:haveosc

rem ---------- credentials template ----------
call "%C%" section "Step 2 - Credentials"
if not exist "%WORK%" mkdir "%WORK%" >nul 2>&1
set "RCFILE=%WORK%\openstack_rc.bat"
if exist "%RCFILE%" (
    call "%C%" ok "Credentials file already present: windows_lab\build\exp07\openstack_rc.bat"
) else (
    (
        echo @echo off
        echo rem OpenStack credentials - Experiment 7
        echo rem Download the real values from Horizon:
        echo rem   Project - API Access - Download OpenStack RC File
        echo rem Fill these in, then:  call openstack_rc.bat
        echo.
        echo set "OS_AUTH_URL=https://your-cloud:5000/v3"
        echo set "OS_PROJECT_NAME=demo"
        echo set "OS_PROJECT_DOMAIN_NAME=Default"
        echo set "OS_USERNAME=your-username"
        echo set "OS_PASSWORD=your-password"
        echo set "OS_USER_DOMAIN_NAME=Default"
        echo set "OS_REGION_NAME=RegionOne"
        echo set "OS_IDENTITY_API_VERSION=3"
        echo set "OS_INTERFACE=public"
    ) > "%RCFILE%"
    call "%C%" ok "Template written: windows_lab\build\exp07\openstack_rc.bat"
)
echo.
call "%C%" warn "Do not commit real credentials. windows_lab\build\ is gitignored."

rem ---------- the launch procedure ----------
call "%C%" section "Step 3 - Procedure to launch a VM (CLI)"
echo.
echo   1. Load credentials
echo        call "%RCFILE%"
echo.
echo   2. Confirm the connection
echo        openstack token issue
echo        openstack catalog list
echo.
echo   3. Inspect available resources
echo        openstack image list
echo        openstack flavor list
echo        openstack network list
echo.
echo   4. Create a keypair
echo        openstack keypair create cloudlab-key ^> cloudlab-key.pem
echo.
echo   5. Create a security group allowing SSH and HTTP
echo        openstack security group create cloudlab-sg
echo        openstack security group rule create --proto tcp --dst-port 22 cloudlab-sg
echo        openstack security group rule create --proto tcp --dst-port 80 cloudlab-sg
echo.
echo   6. Launch the instance
echo        openstack server create ^
echo            --image "Ubuntu 22.04" ^
echo            --flavor m1.small ^
echo            --network private ^
echo            --key-name cloudlab-key ^
echo            --security-group cloudlab-sg ^
echo            cloudlab-instance
echo.
echo   7. Watch it come up
echo        openstack server list
echo        openstack server show cloudlab-instance
echo.
echo   8. Attach a floating IP
echo        openstack floating ip create public
echo        openstack server add floating ip cloudlab-instance ^<FLOATING_IP^>
echo.
echo   9. Connect
echo        ssh -i cloudlab-key.pem ubuntu@^<FLOATING_IP^>
echo.
echo  10. Clean up so the quota is released
echo        openstack server delete cloudlab-instance

call "%C%" section "Step 4 - Same procedure in the Horizon dashboard"
call "%C%" step "1. Log in to Horizon."
call "%C%" step "2. Project - Compute - Instances - Launch Instance."
call "%C%" step "3. Details: name the instance."
call "%C%" step "4. Source: pick an image, set the boot volume size."
call "%C%" step "5. Flavor: pick m1.small or similar."
call "%C%" step "6. Networks: select the private network."
call "%C%" step "7. Security Groups: allow SSH and HTTP."
call "%C%" step "8. Key Pair: create or import one."
call "%C%" step "9. Launch Instance, then associate a floating IP."
call "%C%" step "10. Use the Console tab for VNC access."

rem ---------- run it if configured ----------
if "%OSC%"=="0" goto :devstack

call "%C%" section "Step 5 - Run against your cloud"
echo.
call "%C%" ask "Have you filled in openstack_rc.bat with real credentials?"
if /i not "%ANS%"=="Y" goto :devstack

call "%RCFILE%"
echo.
call "%C%" info "Authenticating against %OS_AUTH_URL% ..."
openstack token issue 2>&1 | findstr /i "expires project_id id Missing Unable error"
if errorlevel 1 (
    call "%C%" warn "Authentication did not succeed. Check the values in openstack_rc.bat."
    goto :devstack
)
call "%C%" ok "Authenticated."
echo.
echo   Images:
openstack image list 2>nul
echo.
echo   Flavors:
openstack flavor list 2>nul
echo.
echo   Existing servers:
openstack server list 2>nul
echo.
call "%C%" info "Creating instances consumes real quota and may cost money."
call "%C%" info "Run the 'server create' command from Step 3 yourself when you are ready."

:devstack
call "%C%" section "Local sandbox instead of a public cloud"
call "%C%" info "Inside the Ubuntu VM from Experiment 1:"
call "%C%" step "sudo snap install microstack --beta --devmode"
call "%C%" step "sudo microstack init --auto --control"
call "%C%" step "microstack launch cirros --name cloudlab-instance"
echo.
call "%C%" info "Or full DevStack (needs 8 GB RAM in the VM):"
call "%C%" step "git clone https://opendev.org/openstack/devstack"
call "%C%" step "cd devstack && cp samples/local.conf . && ./stack.sh"

echo.
call "%C%" ask "Open the OpenStack Passport page for a free trial cloud?"
if /i "%ANS%"=="Y" start "" "https://www.openstack.org/passport/"

call "%C%" section "Result"
call "%C%" ok "Experiment 7 complete - VM launch procedure documented for OpenStack."
call "%C%" holdon
exit /b 0
