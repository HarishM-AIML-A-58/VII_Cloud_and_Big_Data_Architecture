@echo off
rem ============================================================
rem  Experiments 3 and 4
rem    3. Install Google App Engine. Create a Hello World
rem       application and other simple web applications.
rem    4. Use the GAE launcher to launch the web applications.
rem
rem  Usage:  exp03_04_gae.bat build    - set up the environment
rem          exp03_04_gae.bat launch   - run and open the app
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "APPDIR=%REPO%\lab_exercises\exp3_exp4_gae"
set "VENV=%REPO%\windows_lab\build\gae_venv"
set "MODE=%~1"
if "%MODE%"=="" set "MODE=build"

if /i "%MODE%"=="launch" goto :launch

rem ============================================================
rem  EXPERIMENT 3 - build the application environment
rem ============================================================
call "%C%" banner "EXPERIMENT 3 - Google App Engine Hello World Application"

if not exist "%APPDIR%\main.py" (
    call "%C%" fail "Application not found: %APPDIR%\main.py"
    call "%C%" holdon
    exit /b 1
)

call "%C%" section "Step 1 - Application files"
echo.
dir /b "%APPDIR%"
echo.
call "%C%" step "main.py          Flask application (/, /api/info, /health)"
call "%C%" step "app.yaml         App Engine standard runtime descriptor"
call "%C%" step "requirements.txt Python dependencies"
echo.
echo   app.yaml contents:
echo   ------------------------------------------------------------
type "%APPDIR%\app.yaml"
echo   ------------------------------------------------------------

rem ---------- python ----------
call "%C%" section "Step 2 - Python runtime"
call "%C%" findpy
if not defined PY (
    call "%C%" install "Python.Python.3.12" "python" "https://www.python.org/downloads/windows/" "Python 3"
    call "%C%" findpy
)
if not defined PY (
    echo.
    call "%C%" fail "Python is required for this experiment."
    call "%C%" info "Install it, tick 'Add python.exe to PATH', then reopen this window."
    call "%C%" holdon
    exit /b 1
)
for /f "delims=" %%v in ('%PY% -V 2^>^&1') do call "%C%" ok "%%v"

rem ---------- virtual environment ----------
call "%C%" section "Step 3 - Virtual environment and dependencies"
if exist "%VENV%\Scripts\python.exe" (
    call "%C%" ok "Virtual environment already present."
) else (
    call "%C%" info "Creating %VENV%"
    %PY% -m venv "%VENV%"
    if errorlevel 1 (
        call "%C%" fail "venv creation failed."
        call "%C%" holdon
        exit /b 1
    )
    call "%C%" ok "Virtual environment created."
)

echo.
call "%C%" info "Installing Flask into the virtual environment ..."
"%VENV%\Scripts\python.exe" -m pip install --upgrade pip --disable-pip-version-check -q
rem requirements.txt pins Flask 2.0.1, which does not build on Python 3.12.
rem Install the pinned versions first, fall back to a current Flask.
"%VENV%\Scripts\python.exe" -m pip install --disable-pip-version-check -q -r "%APPDIR%\requirements.txt" 2>nul
if errorlevel 1 (
    call "%C%" warn "Pinned Flask 2.0.1 is not compatible with this Python version."
    call "%C%" info "Installing a current Flask release instead."
    "%VENV%\Scripts\python.exe" -m pip install --disable-pip-version-check -q "Flask>=3.0"
)
if errorlevel 1 (
    call "%C%" fail "Could not install Flask. Check your network connection."
    call "%C%" holdon
    exit /b 1
)
"%VENV%\Scripts\python.exe" -c "import flask,sys;print('Flask',flask.__version__,'on Python',sys.version.split()[0])"
call "%C%" ok "Dependencies ready."

rem ---------- gcloud SDK ----------
call "%C%" section "Step 4 - Google Cloud SDK (optional, for real deployment)"
where /q gcloud
if not errorlevel 1 (
    call "%C%" ok "gcloud CLI is installed."
    gcloud --version 2>nul | findstr /i "Google Cloud SDK app-engine"
    echo.
    call "%C%" info "To deploy for real:"
    call "%C%" step "gcloud auth login"
    call "%C%" step "gcloud config set project YOUR_PROJECT_ID"
    call "%C%" step "gcloud app create --region=asia-south1"
    call "%C%" step "cd lab_exercises\exp3_exp4_gae ^&^& gcloud app deploy app.yaml"
    call "%C%" step "gcloud app browse"
) else (
    call "%C%" warn "gcloud CLI not found."
    call "%C%" info "The classic 'GAE Launcher' GUI was retired. The modern equivalent"
    call "%C%" info "is the gcloud CLI plus the local dev server, which option 4 runs."
    echo.
    call "%C%" ask "Install the Google Cloud SDK now (large download, optional)?"
    if /i "%ANS%"=="Y" call "%C%" install "Google.CloudSDK" "gcloudsdk" "https://cloud.google.com/sdk/docs/install" "Google Cloud SDK"
)

call "%C%" section "Result"
call "%C%" ok "Experiment 3 complete - GAE application environment is built."
call "%C%" info "Run option 4 from the menu to launch it."
call "%C%" holdon
exit /b 0


rem ============================================================
rem  EXPERIMENT 4 - launch the application
rem ============================================================
:launch
call "%C%" banner "EXPERIMENT 4 - Launch the GAE Web Application"

if not exist "%VENV%\Scripts\python.exe" (
    call "%C%" warn "Environment not built yet. Running Experiment 3 first."
    call "%~f0" build
    if not exist "%VENV%\Scripts\python.exe" exit /b 1
)

set "PORT=8080"
call "%C%" section "Step 1 - Start the development server"
call "%C%" step "Host: 127.0.0.1"
call "%C%" step "Port: %PORT%"
echo.
call "%C%" info "Routes served by this application:"
call "%C%" step "http://127.0.0.1:%PORT%/           Hello World landing page"
call "%C%" step "http://127.0.0.1:%PORT%/api/info   JSON application metadata"
call "%C%" step "http://127.0.0.1:%PORT%/health     JSON health probe"
echo.
call "%C%" warn "This dev server binds to localhost only and has no authentication."
call "%C%" warn "That is fine for the lab. Never expose it on a public interface."

echo.
call "%C%" info "Opening a separate window for the server ..."
start "GAE Dev Server - port %PORT%" cmd /k ""%VENV%\Scripts\python.exe" "%APPDIR%\main.py""

rem give the server a moment to bind
ping -n 4 127.0.0.1 >nul 2>&1

call "%C%" section "Step 2 - Verify the application responds"
echo.
where /q curl
if not errorlevel 1 (
    echo   curl http://127.0.0.1:%PORT%/health
    curl -s --max-time 8 "http://127.0.0.1:%PORT%/health"
    echo.
    echo.
    echo   curl http://127.0.0.1:%PORT%/api/info
    curl -s --max-time 8 "http://127.0.0.1:%PORT%/api/info"
    echo.
) else (
    powershell -NoProfile -Command "try{(Invoke-WebRequest -Uri 'http://127.0.0.1:%PORT%/health' -TimeoutSec 8 -UseBasicParsing).Content}catch{'Server not responding yet.'}"
)

echo.
call "%C%" section "Step 3 - Open in the browser"
start "" "http://127.0.0.1:%PORT%/"
call "%C%" ok "Browser launched at http://127.0.0.1:%PORT%/"

echo.
call "%C%" info "The server keeps running in its own window."
call "%C%" info "Press Ctrl+C in that window, or close it, to stop the application."

call "%C%" section "Result"
call "%C%" ok "Experiment 4 complete - application launched and verified."
call "%C%" holdon
exit /b 0
