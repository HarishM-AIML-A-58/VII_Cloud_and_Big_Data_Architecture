@echo off
rem ============================================================
rem  Experiment 5
rem  Simulate a cloud scenario using CloudSim and run a
rem  scheduling algorithm that is not present in CloudSim.
rem
rem  CloudSimSchedulingDemo.java is self-contained Java, so it
rem  compiles and runs with nothing but a JDK.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "SRC=%REPO%\lab_exercises\exp5_cloudsim\CloudSimSchedulingDemo.java"
set "OUT=%REPO%\windows_lab\build\exp05"

call "%C%" banner "EXPERIMENT 5 - CloudSim Scheduling Simulation"

if not exist "%SRC%" (
    call "%C%" fail "Source not found: %SRC%"
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Found CloudSimSchedulingDemo.java"

rem ---------- JDK ----------
call "%C%" section "Step 1 - Java Development Kit"
call "%C%" findjdk

if "%JDK_OK%"=="1" (
    for /f "delims=" %%v in ('javac -version 2^>^&1') do call "%C%" ok "%%v"
) else (
    if "%JAVA_OK%"=="1" (
        call "%C%" warn "A Java runtime is present but javac is missing - a full JDK is needed."
    )
    call "%C%" install "EclipseAdoptium.Temurin.21.JDK" "temurin21" "https://adoptium.net/temurin/releases/" "Eclipse Temurin JDK 21"
    call "%C%" findjdk
)

if not "%JDK_OK%"=="1" (
    echo.
    call "%C%" fail "javac is not available."
    call "%C%" info "Install a JDK, then reopen this window so PATH updates."
    call "%C%" holdon
    exit /b 1
)

rem ---------- compile ----------
call "%C%" section "Step 2 - Compile the simulation"
if not exist "%OUT%" mkdir "%OUT%" >nul 2>&1
echo   javac -d "%OUT%" "%SRC%"
javac -d "%OUT%" "%SRC%"
if errorlevel 1 (
    echo.
    call "%C%" fail "Compilation failed."
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Compiled to windows_lab\build\exp05"
echo.
echo   Generated class files:
dir /b "%OUT%\*.class"

rem ---------- run ----------
call "%C%" section "Step 3 - Run the simulation"
echo.
java -cp "%OUT%" CloudSimSchedulingDemo
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="0" (
    call "%C%" ok "Simulation finished normally."
) else (
    call "%C%" warn "Simulation exited with code %RC%."
)

rem ---------- notes for the record ----------
call "%C%" section "About the scheduling algorithm"
call "%C%" info "The demo implements a custom scheduler that CloudSim does not ship with,"
call "%C%" info "alongside the built-in style policies, so the outputs can be compared."
echo.
call "%C%" ask "Show the source of the scheduling logic?"
if /i "%ANS%"=="Y" (
    echo.
    echo ------------------------------------------------------------
    type "%SRC%"
    echo ------------------------------------------------------------
)

call "%C%" section "Running against the real CloudSim toolkit"
call "%C%" step "1. Download CloudSim from https://github.com/Cloudslab/cloudsim/releases"
call "%C%" step "2. Extract it, then note the jars/ folder."
call "%C%" step "3. javac -cp \"cloudsim-x.y.z.jar;.\" YourSim.java"
call "%C%" step "4. java  -cp \"cloudsim-x.y.z.jar;.\" YourSim"
call "%C%" step "   Use semicolons in the Windows classpath, not colons."

call "%C%" section "Result"
call "%C%" ok "Experiment 5 complete - cloud scenario simulated with a custom scheduler."
call "%C%" holdon
exit /b 0
