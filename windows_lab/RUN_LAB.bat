@echo off
rem ============================================================
rem  IT23731 Cloud and Big Data Architecture Laboratory
rem  Windows launcher - M HARISH (231501058)
rem
rem  Double-click this file on any Windows 7 / 8 / 10 / 11 box.
rem  Nothing is installed without asking first.
rem ============================================================

setlocal
title IT23731 Cloud and Big Data Architecture Lab

set "ROOT=%~dp0"
set "SDIR=%ROOT%scripts\"
set "REPO=%ROOT%..\"
set "COMMON=%SDIR%_common.bat"

if not exist "%COMMON%" (
    echo.
    echo   ERROR: scripts\_common.bat is missing.
    echo   Keep RUN_LAB.bat and the scripts folder together.
    echo.
    pause
    exit /b 1
)

:menu
cls
echo ============================================================
echo    IT23731  CLOUD AND BIG DATA ARCHITECTURE  LABORATORY
echo    Windows Experiment Runner
echo ------------------------------------------------------------
echo    M HARISH   -   231501058   -   AI and ML   -   REC
echo ============================================================
echo.
echo    SYLLABUS EXPERIMENTS
echo.
echo      1.  Install VirtualBox / VMware and a guest OS
echo      2.  Install a C compiler in the VM and run a program
echo      3.  Google App Engine - Hello World web application
echo      4.  Launch the GAE application with the dev server
echo      5.  CloudSim scheduling simulation (custom algorithm)
echo      6.  Transfer files between two virtual machines
echo      7.  Launch a VM on OpenStack (TryStack replacement)
echo.
echo    ADDITIONAL EXPERIMENTS IN THIS RECORD
echo.
echo      8.  MinIO S3-compatible object storage
echo      9.  Hadoop MapReduce word count
echo     10.  AWS Elastic Beanstalk deployment
echo     11.  AWS EC2 instance provisioning
echo.
echo    UTILITIES
echo.
echo      C.  Check every prerequisite on this machine
echo      I.  Install the common toolchain (Python, JDK, GCC, Git)
echo      R.  Open the repository folder
echo      Q.  Quit
echo.
set "CH="
set /p "CH=  Select an option:  "

rem Note: each option gets its own label. Writing these as
rem   if ... call foo & goto menu
rem would run the goto unconditionally, so only option 1 would ever work.
if /i "%CH%"=="1"  goto o1
if /i "%CH%"=="2"  goto o2
if /i "%CH%"=="3"  goto o3
if /i "%CH%"=="4"  goto o4
if /i "%CH%"=="5"  goto o5
if /i "%CH%"=="6"  goto o6
if /i "%CH%"=="7"  goto o7
if /i "%CH%"=="8"  goto o8
if /i "%CH%"=="9"  goto o9
if /i "%CH%"=="10" goto o10
if /i "%CH%"=="11" goto o11
if /i "%CH%"=="C"  goto oC
if /i "%CH%"=="I"  goto oI
if /i "%CH%"=="R"  goto oR
if /i "%CH%"=="Q"  goto bye
if /i "%CH%"=="0"  goto bye

echo.
echo   "%CH%" is not one of the options.
call :pause2
goto menu

:o1
call "%SDIR%exp01_virtualbox.bat"
goto menu
:o2
call "%SDIR%exp02_c_compiler.bat"
goto menu
:o3
call "%SDIR%exp03_04_gae.bat" build
goto menu
:o4
call "%SDIR%exp03_04_gae.bat" launch
goto menu
:o5
call "%SDIR%exp05_cloudsim.bat"
goto menu
:o6
call "%SDIR%exp06_file_transfer.bat"
goto menu
:o7
call "%SDIR%exp07_openstack.bat"
goto menu
:o8
call "%SDIR%exp08_minio.bat"
goto menu
:o9
call "%SDIR%exp09_hadoop.bat"
goto menu
:o10
call "%SDIR%exp10_beanstalk.bat"
goto menu
:o11
call "%SDIR%exp11_aws_ec2.bat"
goto menu
:oC
call "%SDIR%check_prereqs.bat"
goto menu
:oI
call "%SDIR%install_toolchain.bat"
goto menu
:oR
start "" "%REPO%"
goto menu

:pause2
rem timeout is absent on some stripped builds; ping is always there.
timeout /t 2 >nul 2>&1 || ping -n 3 127.0.0.1 >nul 2>&1
goto :eof

:bye
echo.
echo   Done. Closing the lab runner.
echo.
endlocal
exit /b 0
