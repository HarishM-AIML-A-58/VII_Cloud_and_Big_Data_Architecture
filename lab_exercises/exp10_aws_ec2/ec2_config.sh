#!/bin/bash
# Experiment 10: AWS EC2 Instance User Data Bootstrapping & Configuration Script

echo "=========================================="
echo " Bootstrapping AWS EC2 Instance (Amazon Linux 2 / Ubuntu) "
echo "=========================================="

# 1. Update packages
sudo apt update -y || sudo yum update -y

# 2. Install Web Server (Nginx) and Python3
sudo apt install -y nginx python3 || sudo yum install -y nginx python3

# 3. Enable and Start Nginx Service
sudo systemctl enable nginx
sudo systemctl start nginx

# 4. Create custom Index Landing Page
cat << 'EOF' | sudo tee /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
    <title>AWS EC2 Instance Running</title>
    <style>
        body { font-family: sans-serif; text-align: center; margin-top: 100px; background-color: #0f172a; color: #f8fafc; }
        .box { border: 2px solid #38bdf8; display: inline-block; padding: 40px; border-radius: 12px; background: #1e293b; }
        h1 { color: #38bdf8; }
    </style>
</head>
<body>
    <div class="box">
        <h1>AWS EC2 Cloud Instance Provisioned Successfully</h1>
        <p>Instance Type: t2.micro (Free Tier)</p>
        <p>Security Group Rules: HTTP (80), SSH (22) Allowed</p>
        <p>Web Server Status: Running (Nginx)</p>
    </div>
</body>
</html>
EOF

echo "[+] EC2 Instance User Data Script Execution Complete."
