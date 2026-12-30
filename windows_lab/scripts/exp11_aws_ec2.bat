@echo off
rem ============================================================
rem  Experiment 11 (additional)
rem  Provision an AWS EC2 instance (IaaS) and serve a web page.
rem
rem  ec2_config.sh in lab_exercises/exp10_aws_ec2 is the guest
rem  user-data script. This wrapper validates it, documents the
rem  launch procedure, and drives the aws CLI when one is set up.
rem ============================================================

set "C=%~dp0_common.bat"
for %%I in ("%~dp0..\..") do set "REPO=%%~fI"
set "UD=%REPO%\lab_exercises\exp10_aws_ec2\ec2_config.sh"
set "WORK=%REPO%\windows_lab\build\exp11"

call "%C%" banner "EXPERIMENT 11 - AWS EC2 Instance Provisioning"

if not exist "%UD%" (
    call "%C%" fail "User-data script not found: %UD%"
    call "%C%" holdon
    exit /b 1
)
call "%C%" ok "Found ec2_config.sh (EC2 user-data script)"
if not exist "%WORK%" mkdir "%WORK%" >nul 2>&1

rem ---------- inspect user data ----------
call "%C%" section "Step 1 - The user-data script"
call "%C%" info "EC2 runs this as root on first boot, so the instance"
call "%C%" info "comes up with a web server already serving a page."
echo.
echo ------------------------------------------------------------
type "%UD%"
echo ------------------------------------------------------------
echo.
findstr /b /c:"#!" "%UD%" >nul 2>&1
if errorlevel 1 (
    call "%C%" warn "No shebang on line 1 - EC2 needs '#!/bin/bash' to run user data."
) else (
    call "%C%" ok "Shebang present, so EC2 will execute it."
)

rem ---------- aws cli ----------
call "%C%" section "Step 2 - AWS CLI"
set "HASAWS=0"
where /q aws && set "HASAWS=1"
if "%HASAWS%"=="1" (
    call "%C%" ok "aws CLI installed."
    aws --version 2>&1
) else (
    call "%C%" install "Amazon.AWSCLI" "awscli" "https://aws.amazon.com/cli/" "AWS CLI v2"
    where /q aws && set "HASAWS=1"
)

if "%HASAWS%"=="0" goto :console

echo.
call "%C%" info "Checking for configured credentials ..."
aws sts get-caller-identity >"%WORK%\whoami.json" 2>nul
if errorlevel 1 (
    call "%C%" warn "No working credentials found."
    call "%C%" info "Set them up with:  aws configure"
    call "%C%" info "You need an access key id, a secret key, and a region such as ap-south-1."
    set "HASCREDS=0"
) else (
    call "%C%" ok "Credentials are valid. Identity:"
    type "%WORK%\whoami.json"
    set "HASCREDS=1"
)

rem ---------- procedure ----------
call "%C%" section "Step 3 - Launch procedure (aws CLI)"
echo.
echo   1. Create a key pair for SSH
echo        aws ec2 create-key-pair --key-name cloudlab-key ^
echo            --query "KeyMaterial" --output text ^> cloudlab-key.pem
echo.
echo   2. Create a security group
echo        aws ec2 create-security-group --group-name cloudlab-sg ^
echo            --description "Cloud lab SSH and HTTP"
echo.
echo   3. Open only the ports the experiment needs
echo        aws ec2 authorize-security-group-ingress --group-name cloudlab-sg ^
echo            --protocol tcp --port 80 --cidr 0.0.0.0/0
echo        aws ec2 authorize-security-group-ingress --group-name cloudlab-sg ^
echo            --protocol tcp --port 22 --cidr YOUR.PUBLIC.IP.ADDR/32
echo.
echo   4. Find a current Amazon Linux 2023 AMI for your region
echo        aws ssm get-parameters --names ^
echo            /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64 ^
echo            --query "Parameters[0].Value" --output text
echo.
echo   5. Launch the instance with the user-data script attached
echo        aws ec2 run-instances ^
echo            --image-id ^<AMI_ID^> ^
echo            --instance-type t2.micro ^
echo            --key-name cloudlab-key ^
echo            --security-groups cloudlab-sg ^
echo            --user-data file://ec2_config.sh ^
echo            --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=cloudlab-instance}]"
echo.
echo   6. Wait for it, then read the public address
echo        aws ec2 describe-instances --filters "Name=tag:Name,Values=cloudlab-instance" ^
echo            --query "Reservations[].Instances[].[InstanceId,State.Name,PublicIpAddress]" --output table
echo.
echo   7. Verify the web server
echo        curl http://^<PUBLIC_IP^>/
echo        ssh -i cloudlab-key.pem ec2-user@^<PUBLIC_IP^>
echo.
echo   8. Terminate it so the free tier hours are not consumed
echo        aws ec2 terminate-instances --instance-ids ^<INSTANCE_ID^>

echo.
call "%C%" warn "Port 22 open to 0.0.0.0/0 exposes SSH to the whole internet."
call "%C%" warn "Restrict it to your own address, as shown in step 3."
call "%C%" warn "run-instances creates a billable resource. Terminate it when you are done."

rem ---------- read-only account inspection ----------
if not "%HASCREDS%"=="1" goto :console

call "%C%" section "Step 4 - Inspect your account (read-only)"
echo.
call "%C%" ask "List your existing EC2 instances and the region's default VPC?"
if /i not "%ANS%"=="Y" goto :console

echo.
echo   Configured region:
aws configure get region
echo.
echo   Existing instances:
aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,InstanceType,State.Name,PublicIpAddress]" --output table 2>nul
echo.
echo   Latest Amazon Linux 2023 AMI for this region:
aws ssm get-parameters --names /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64 --query "Parameters[0].Value" --output text 2>nul
echo.
echo   Available t2/t3 micro offerings:
aws ec2 describe-instance-types --instance-types t2.micro t3.micro --query "InstanceTypes[].[InstanceType,VCpuInfo.DefaultVCpus,MemoryInfo.SizeInMiB]" --output table 2>nul
echo.
call "%C%" ok "Read-only inspection done. Nothing was created."
call "%C%" info "Run the 'run-instances' command from Step 3 yourself when you are ready."

:console
call "%C%" section "Console route instead of the CLI"
call "%C%" step "1. EC2 - Instances - Launch instances."
call "%C%" step "2. Name: cloudlab-instance."
call "%C%" step "3. AMI: Amazon Linux 2023 (free tier eligible)."
call "%C%" step "4. Instance type: t2.micro or t3.micro."
call "%C%" step "5. Key pair: create cloudlab-key and download the .pem."
call "%C%" step "6. Network settings: allow SSH from My IP, allow HTTP from anywhere."
call "%C%" step "7. Advanced details - User data: paste the contents of ec2_config.sh."
call "%C%" step "8. Launch, wait for 2/2 status checks to pass."
call "%C%" step "9. Open http://<Public IPv4 address>/ in a browser."
call "%C%" step "10. Instance state - Terminate instance when the record is done."

echo.
call "%C%" ask "Copy ec2_config.sh to the clipboard for pasting into the console?"
if /i "%ANS%"=="Y" (
    type "%UD%" | clip
    call "%C%" ok "User-data script copied to the clipboard."
)

call "%C%" section "Result"
call "%C%" ok "Experiment 11 complete - IaaS provisioning procedure documented and validated."
call "%C%" holdon
exit /b 0
