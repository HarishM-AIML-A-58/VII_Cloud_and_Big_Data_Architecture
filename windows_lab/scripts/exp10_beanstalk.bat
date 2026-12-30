@echo off
rem ============================================================
rem  Experiment 10 (additional)
rem  Deploy a web application with AWS Elastic Beanstalk (PaaS).
rem
rem  Runs application.py locally the same way Beanstalk's WSGI
rem  container does, then documents and optionally performs the
rem  real eb deployment.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "APPDIR=%REPO%\lab_exercises\exp9_aws_beanstalk"
set "APP=%APPDIR%\application.py"
set "VENV=%REPO%\windows_lab\build\eb_venv"
set "WORK=%REPO%\windows_lab\build\exp10"
set "PORT=5000"

call "%C%" banner "EXPERIMENT 10 - AWS Elastic Beanstalk Deployment"

if not exist "%APP%" (
    call "%C%" fail "Application not found: %APP%"
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Found application.py"
if not exist "%WORK%" mkdir "%WORK%" >nul 2>&1

rem ---------- python + flask ----------
call "%C%" section "Step 1 - Python and Flask"
call "%C%" findpy
if not defined PY (
    call "%C%" install "Python.Python.3.12" "python" "https://www.python.org/downloads/windows/" "Python 3"
    call "%C%" findpy
)
if not defined PY (
    call "%C%" fail "Python is required."
    call "%C%" holdon
    exit /b 1
)
for /f "delims=" %%v in ('%PY% -V 2^>^&1') do call "%C%" ok "%%v"

if not exist "%VENV%\Scripts\python.exe" (
    call "%C%" info "Creating a virtual environment ..."
    %PY% -m venv "%VENV%"
)
set "VPY=%VENV%\Scripts\python.exe"
if not exist "%VPY%" set "VPY=%PY%"

"%VPY%" -c "import flask" >nul 2>&1
if errorlevel 1 (
    call "%C%" info "Installing Flask ..."
    "%VPY%" -m pip install --upgrade pip --disable-pip-version-check -q
    "%VPY%" -m pip install --disable-pip-version-check -q "Flask>=3.0"
    if errorlevel 1 (
        call "%C%" fail "Could not install Flask. Check your network."
        call "%C%" holdon
        exit /b 1
    )
)
"%VPY%" -c "import flask;print('Flask', flask.__version__)"
call "%C%" ok "Dependencies ready."

rem ---------- deployment bundle ----------
call "%C%" section "Step 2 - Build the deployment bundle"
set "REQ=%WORK%\requirements.txt"
(
    echo Flask^>=3.0
) > "%REQ%"
call "%C%" ok "Wrote requirements.txt (Beanstalk installs this on the instance)"

set "ZIP=%WORK%\beanstalk-app.zip"
if exist "%ZIP%" del /q "%ZIP%" >nul 2>&1
powershell -NoProfile -Command "try{Compress-Archive -Path '%APP%','%REQ%' -DestinationPath '%ZIP%' -Force; exit 0}catch{exit 1}" >nul 2>&1
if exist "%ZIP%" (
    call "%C%" ok "Bundle created: windows_lab\build\exp10\beanstalk-app.zip"
    call "%C%" info "This is exactly what you upload in the Beanstalk console."
) else (
    call "%C%" warn "Could not create the zip. Bundle the files manually if you need it."
)
echo.
call "%C%" info "Beanstalk looks for a WSGI callable named 'application' in application.py."
"%VPY%" -c "import sys;sys.path.insert(0,r'%APPDIR%');import application as m;print('WSGI callable found:', hasattr(m,'application'))"

rem ---------- run locally ----------
call "%C%" section "Step 3 - Run the application locally"
echo.
call "%C%" step "URL: http://127.0.0.1:%PORT%/"
call "%C%" warn "application.py binds 0.0.0.0, so it is reachable from your local network"
call "%C%" warn "and has no authentication. Stop it when the experiment is done."
echo.
call "%C%" ask "Start the application now?"
if /i not "%ANS%"=="Y" goto :deploy

call "%C%" info "Opening a separate window for the server ..."
start "Beanstalk App - port %PORT%" cmd /k ""%VPY%" "%APP%""
ping -n 4 127.0.0.1 >nul 2>&1

echo.
where /q curl
if not errorlevel 1 (
    echo   curl http://127.0.0.1:%PORT%/
    curl -s --max-time 8 "http://127.0.0.1:%PORT%/"
    echo.
) else (
    powershell -NoProfile -Command "try{(Invoke-WebRequest -Uri 'http://127.0.0.1:%PORT%/' -TimeoutSec 8 -UseBasicParsing).StatusCode}catch{'Not responding yet.'}"
)
echo.
start "" "http://127.0.0.1:%PORT%/"
call "%C%" ok "Application running. Close its window to stop it."

rem ---------- real deployment ----------
:deploy
call "%C%" section "Step 4 - Deploy to AWS Elastic Beanstalk"
set "HASEB=0"
set "HASAWS=0"
where /q eb  && set "HASEB=1"
where /q aws && set "HASAWS=1"

if "%HASAWS%"=="1" (call "%C%" ok "aws CLI installed.") else (call "%C%" warn "aws CLI not found.")
if "%HASEB%"=="1"  (call "%C%" ok "eb CLI installed.")  else (call "%C%" warn "eb CLI not found.")

if not "%HASAWS%"=="0" goto :ebcheck
echo.
call "%C%" ask "Install the AWS CLI?"
if /i "%ANS%"=="Y" call "%C%" install "Amazon.AWSCLI" "awscli" "https://aws.amazon.com/cli/" "AWS CLI v2"

:ebcheck
if not "%HASEB%"=="0" goto :ebdone
echo.
call "%C%" ask "Install the eb CLI with pip?"
if /i not "%ANS%"=="Y" goto :ebdone
%PY% -m pip install --user --disable-pip-version-check awsebcli
where /q eb && set "HASEB=1"
if "%HASEB%"=="0" call "%C%" info "Installed. Reopen this window so PATH picks up 'eb'."

:ebdone

echo.
call "%C%" info "Deployment procedure:"
call "%C%" step "aws configure                     (access key, secret, region)"
call "%C%" step "cd lab_exercises\exp9_aws_beanstalk"
call "%C%" step "eb init -p python-3.11 cloudlab-app --region ap-south-1"
call "%C%" step "eb create cloudlab-env --instance-type t3.micro --single"
call "%C%" step "eb status"
call "%C%" step "eb open"
call "%C%" step "eb logs"
call "%C%" step "eb deploy                         (push a new version)"
call "%C%" step "eb terminate cloudlab-env         (delete it, stops the billing)"
echo.
call "%C%" warn "eb create provisions real EC2, ELB and S3 resources that cost money."
call "%C%" warn "Always run 'eb terminate' when the experiment is recorded."
echo.
call "%C%" info "Console route instead of the CLI:"
call "%C%" step "1. Elastic Beanstalk - Create application."
call "%C%" step "2. Platform: Python. Upload beanstalk-app.zip as the application code."
call "%C%" step "3. Presets: Single instance (free tier eligible)."
call "%C%" step "4. Create, wait for the health to go green, open the environment URL."

call "%C%" section "Result"
call "%C%" ok "Experiment 10 complete - PaaS application bundled, run and deployment documented."
call "%C%" holdon
exit /b 0
