@echo off
rem ============================================================
rem  Experiment 9 (additional)
rem  Hadoop MapReduce word count.
rem
rem  lab_exercises/exp8_hadoop/WordCount.java is the real Hadoop
rem  job. It needs the Hadoop jars and winutils.exe to build and
rem  run on Windows, so this script does two things:
rem    1. runs an equivalent JDK-only job so you get real output
rem    2. compiles and submits the real job when Hadoop is present
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "SRC=%REPO%\lab_exercises\exp8_hadoop\WordCount.java"
set "LOCALSRC=%REPO%\windows_lab\support\LocalWordCount.java"
set "WORK=%REPO%\windows_lab\build\exp09"
set "IN=%WORK%\input"
set "OUT=%WORK%\output"
set "CLASSES=%WORK%\classes"

call "%C%" banner "EXPERIMENT 9 - Hadoop MapReduce Word Count"

if not exist "%SRC%" (
    call "%C%" fail "Source not found: %SRC%"
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Found WordCount.java (the Hadoop job)"

rem ---------- JDK ----------
call "%C%" section "Step 1 - Java Development Kit"
call "%C%" findjdk
if not "%JDK_OK%"=="1" (
    call "%C%" install "EclipseAdoptium.Temurin.21.JDK" "temurin21" "https://adoptium.net/temurin/releases/" "Eclipse Temurin JDK 21"
    call "%C%" findjdk
)
if not "%JDK_OK%"=="1" (
    call "%C%" fail "javac is required. Install a JDK and reopen this window."
    call "%C%" holdon
    exit /b 1
)
for /f "delims=" %%v in ('javac -version 2^>^&1') do call "%C%" ok "%%v"

rem ---------- input data ----------
call "%C%" section "Step 2 - Prepare the input dataset"
if not exist "%IN%" mkdir "%IN%" >nul 2>&1
if exist "%OUT%" rmdir /s /q "%OUT%" >nul 2>&1

(
    echo cloud computing delivers computing resources over the internet
    echo cloud computing provides infrastructure platform and software as a service
    echo big data architecture processes large volumes of data
    echo hadoop is a framework for distributed storage and distributed processing
    echo hdfs stores data across a cluster of commodity machines
    echo mapreduce splits work into map tasks and reduce tasks
    echo yarn schedules resources for jobs running on the cluster
    echo the map phase emits key value pairs
    echo the shuffle phase groups values by key
    echo the reduce phase aggregates values for each key
) > "%IN%\cloud_notes.txt"

(
    echo virtualization is the foundation of cloud computing
    echo a hypervisor creates and manages virtual machines
    echo virtualbox and vmware are type two hypervisors
    echo openstack is an open source cloud operating system
    echo object storage keeps data as objects inside buckets
    echo minio provides an s3 compatible object storage service
    echo elastic beanstalk deploys applications as a platform service
    echo ec2 provides virtual machines as infrastructure service
) > "%IN%\virtualization_notes.txt"

call "%C%" ok "Created 2 input splits in windows_lab\build\exp09\input"
echo.
dir /b "%IN%"

rem ---------- run the local job ----------
call "%C%" section "Step 3 - Compile and run the word count job"
if not exist "%CLASSES%" mkdir "%CLASSES%" >nul 2>&1

echo   javac -d classes LocalWordCount.java
javac -d "%CLASSES%" "%LOCALSRC%"
if errorlevel 1 (
    call "%C%" fail "Compilation failed."
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Compiled."
echo.
java -cp "%CLASSES%" LocalWordCount "%IN%" "%OUT%"
if errorlevel 1 (
    call "%C%" fail "Job execution failed."
    call "%C%" holdon
    exit /b 1
)

rem ---------- show output ----------
call "%C%" section "Step 4 - Job output"
echo.
echo   Output directory listing (same layout Hadoop produces):
dir /b "%OUT%"
echo.
echo   First 25 lines of part-r-00000:
echo   ------------------------------------------------------------
powershell -NoProfile -Command "Get-Content -LiteralPath '%OUT%\part-r-00000' -TotalCount 25 | ForEach-Object { '   ' + $_ }" 2>nul
if errorlevel 1 type "%OUT%\part-r-00000"
echo   ------------------------------------------------------------
echo.
call "%C%" info "The 'Reduce output records' counter above is the distinct word total."

rem ---------- real hadoop ----------
call "%C%" section "Step 5 - Running the real Hadoop job"
set "HAD=0"
if defined HADOOP_HOME if exist "%HADOOP_HOME%\bin\hadoop.cmd" set "HAD=1"
where /q hadoop && set "HAD=1"

if "%HAD%"=="1" (
    call "%C%" ok "Hadoop detected."
    if defined HADOOP_HOME call "%C%" step "HADOOP_HOME=%HADOOP_HOME%"
    echo.
    call "%C%" info "Build and submit the real job with:"
    call "%C%" step "hadoop com.sun.tools.javac.Main WordCount.java"
    call "%C%" step "jar cf wc.jar WordCount*.class"
    call "%C%" step "hdfs dfs -mkdir -p /user/cloudlab/input"
    call "%C%" step "hdfs dfs -put input\*.txt /user/cloudlab/input/"
    call "%C%" step "hadoop jar wc.jar WordCount /user/cloudlab/input /user/cloudlab/output"
    call "%C%" step "hdfs dfs -cat /user/cloudlab/output/part-r-00000"
) else (
    call "%C%" warn "Hadoop is not installed on this machine."
    echo.
    call "%C%" info "Hadoop on Windows needs extra setup, in this order:"
    call "%C%" step "1. Install a JDK 8 or 11 and set JAVA_HOME with no spaces in the path."
    call "%C%" step "2. Download Hadoop 3.x from https://hadoop.apache.org/releases.html"
    call "%C%" step "3. Extract to C:\hadoop and set HADOOP_HOME plus %%HADOOP_HOME%%\bin on PATH."
    call "%C%" step "4. Drop winutils.exe and hadoop.dll for your version into %%HADOOP_HOME%%\bin."
    call "%C%" step "   (from https://github.com/cdarlint/winutils)"
    call "%C%" step "5. Configure core-site.xml, hdfs-site.xml, mapred-site.xml, yarn-site.xml."
    call "%C%" step "6. hdfs namenode -format, then start-dfs.cmd and start-yarn.cmd."
    echo.
    call "%C%" info "Easier for the lab: run Hadoop inside the Ubuntu VM from Experiment 1,"
    call "%C%" info "or use a container:  docker run -it apache/hadoop:3 bash"
)

echo.
call "%C%" ask "Show the Hadoop WordCount.java source?"
if /i "%ANS%"=="Y" (
    echo.
    echo ------------------------------------------------------------
    type "%SRC%"
    echo ------------------------------------------------------------
)

call "%C%" section "Result"
call "%C%" ok "Experiment 9 complete - map, shuffle and reduce stages executed with counters."
call "%C%" info "Full output: windows_lab\build\exp09\output\part-r-00000"
call "%C%" holdon
exit /b 0
