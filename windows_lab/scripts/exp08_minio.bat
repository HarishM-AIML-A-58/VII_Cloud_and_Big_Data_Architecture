@echo off
rem ============================================================
rem  Experiment 8 (additional)
rem  MinIO S3-compatible cloud object storage.
rem
rem  Starts a local MinIO server, installs the Python SDK, and
rem  runs lab_exercises/exp5_minio/minio_simulator.py against it.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "APP=%REPO%\lab_exercises\exp5_minio\minio_simulator.py"
set "WORK=%REPO%\windows_lab\build\exp08"
set "MINIO=%WORK%\minio.exe"
set "DATA=%WORK%\data"
set "VENV=%REPO%\windows_lab\build\minio_venv"

call "%C%" banner "EXPERIMENT 8 - MinIO S3-Compatible Object Storage"

if not exist "%APP%" (
    call "%C%" fail "Simulator not found: %APP%"
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Found minio_simulator.py"
if not exist "%WORK%" mkdir "%WORK%" >nul 2>&1
if not exist "%DATA%" mkdir "%DATA%" >nul 2>&1

rem ---------- python + SDK ----------
call "%C%" section "Step 1 - Python and the MinIO SDK"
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

echo.
"%VPY%" -c "import minio" >nul 2>&1
if errorlevel 1 (
    call "%C%" info "Installing the minio package ..."
    "%VPY%" -m pip install --upgrade pip --disable-pip-version-check -q
    "%VPY%" -m pip install --disable-pip-version-check -q minio
    if errorlevel 1 (
        call "%C%" fail "Could not install the minio package. Check your network."
        call "%C%" holdon
        exit /b 1
    )
)
"%VPY%" -c "import minio;print('minio SDK', minio.__version__)"
call "%C%" ok "SDK ready."

rem ---------- server binary ----------
call "%C%" section "Step 2 - MinIO server"
set "SERVER_READY=0"
set "MINIO_URL=https://dl.min.io/server/minio/release/windows-amd64/minio.exe"

if exist "%MINIO%" (
    call "%C%" ok "minio.exe already downloaded."
    set "SERVER_READY=1"
    goto :serverstep
)
where /q minio && set "MINIO=minio" && set "SERVER_READY=1"
if "%SERVER_READY%"=="1" (
    call "%C%" ok "minio found on PATH."
    goto :serverstep
)

call "%C%" warn "MinIO server binary not present."
echo.
call "%C%" info "It is a single ~100 MB .exe, no installer, nothing written outside this folder."
call "%C%" ask "Download the MinIO server now?"
if /i not "%ANS%"=="Y" goto :serverstep

echo.
call "%C%" info "Downloading from dl.min.io ..."
where /q curl
if errorlevel 1 goto :dl_ps
curl -L --progress-bar -o "%MINIO%" "%MINIO_URL%"
goto :dl_check

:dl_ps
powershell -NoProfile -Command "try{Invoke-WebRequest -Uri '%MINIO_URL%' -OutFile '%MINIO%' -UseBasicParsing}catch{exit 1}"

:dl_check
if exist "%MINIO%" (
    call "%C%" ok "Downloaded to windows_lab\build\exp08\minio.exe"
    set "SERVER_READY=1"
) else (
    call "%C%" fail "Download failed."
)

:serverstep

rem ---------- start server ----------
if "%SERVER_READY%"=="0" goto :noserver

call "%C%" section "Step 3 - Start the server"
echo.
call "%C%" step "API endpoint : http://127.0.0.1:9000"
call "%C%" step "Web console  : http://127.0.0.1:9001"
call "%C%" step "Access key   : minioadmin"
call "%C%" step "Secret key   : minioadmin"
echo.
call "%C%" warn "minioadmin/minioadmin are MinIO's well-known defaults, and this"
call "%C%" warn "server binds to localhost only. Never use these on a reachable host."

rem is something already listening on 9000?
netstat -ano | findstr /r /c:":9000 .*LISTENING" >nul 2>&1
if not errorlevel 1 (
    call "%C%" ok "A server is already listening on port 9000. Reusing it."
    goto :runsim
)

echo.
call "%C%" info "Launching MinIO in a separate window ..."
set "MINIO_ROOT_USER=minioadmin"
set "MINIO_ROOT_PASSWORD=minioadmin"
rem MINIO_ROOT_USER / MINIO_ROOT_PASSWORD are set above and inherited by the child window.
start "MinIO Server - 127.0.0.1:9000" cmd /k ""%MINIO%" server "%DATA%" --address 127.0.0.1:9000 --console-address 127.0.0.1:9001"

call "%C%" info "Waiting for the server to accept connections ..."
set "TRIES=0"
:waitport
set /a TRIES+=1
ping -n 2 127.0.0.1 >nul 2>&1
netstat -ano | findstr /r /c:":9000 .*LISTENING" >nul 2>&1
if not errorlevel 1 goto :portup
if %TRIES% lss 15 goto :waitport
call "%C%" warn "Port 9000 is not listening yet. Check the MinIO window for errors."
goto :portdone

:portup
call "%C%" ok "MinIO is listening on 127.0.0.1:9000"

:portdone

echo.
call "%C%" ask "Open the MinIO web console in your browser?"
if /i "%ANS%"=="Y" start "" "http://127.0.0.1:9001"

:runsim
call "%C%" section "Step 4 - Run the object storage simulator"
echo.
call "%C%" info "The simulator is interactive: create buckets, upload, list, download, remove."
call "%C%" info "Choose option 6 (Exit) in its menu to come back here."
echo.
"%VPY%" "%APP%"
echo.
call "%C%" ok "Simulator session ended."

call "%C%" section "Equivalent operations with the mc client"
call "%C%" step "mc alias set local http://127.0.0.1:9000 minioadmin minioadmin"
call "%C%" step "mc mb local/cloudlab-bucket"
call "%C%" step "mc cp somefile.txt local/cloudlab-bucket/"
call "%C%" step "mc ls --recursive local/cloudlab-bucket"
call "%C%" step "mc rm local/cloudlab-bucket/somefile.txt"
goto :result

:noserver
call "%C%" section "Running without a local server"
call "%C%" info "The simulator needs an S3-compatible endpoint. Alternatives:"
call "%C%" step "Docker:  docker run -p 9000:9000 -p 9001:9001 quay.io/minio/minio server /data --console-address :9001"
call "%C%" step "Inside the Linux VM:  wget https://dl.min.io/server/minio/release/linux-amd64/minio"
call "%C%" step "Or point the simulator at play.min.io (MinIO's public sandbox)."
echo.
call "%C%" info "Data written to play.min.io is public. Use throwaway content only."

:result
call "%C%" section "Result"
call "%C%" ok "Experiment 8 complete - S3-compatible object storage exercised."
call "%C%" holdon
exit /b 0
