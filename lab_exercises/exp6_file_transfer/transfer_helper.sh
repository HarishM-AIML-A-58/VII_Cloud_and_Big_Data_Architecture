#!/bin/bash
# Experiment 6: File Transfer Procedures Between Virtual Machines

VM1_IP="192.168.56.101"
VM2_IP="192.168.56.102"
USER="ubuntu"
FILE="data.txt"

echo "=========================================="
echo " VM-to-VM Inter-Cloud File Transfer Tools "
echo "=========================================="

echo "[1] Procedure 1: Transfer using SCP (Secure Copy Protocol)"
echo "Command: scp $FILE $USER@$VM2_IP:/home/$USER/"
# scp $FILE $USER@$VM2_IP:/home/$USER/

echo -e "\n[2] Procedure 2: Transfer using SFTP (SSH File Transfer)"
echo "Command: sftp $USER@$VM2_IP <<< 'put $FILE'"

echo -e "\n[3] Procedure 3: Transfer using Python Simple HTTP Server"
echo "On Source VM: python3 -m http.server 8000"
echo "On Target VM: wget http://$VM1_IP:8000/$FILE"

echo -e "\n[4] Procedure 4: Transfer using Netcat (nc)"
echo "On Target VM (Receiver): nc -l -p 1234 > $FILE"
echo "On Source VM (Sender):   nc $VM2_IP 1234 < $FILE"

echo -e "\n[5] Procedure 5: VirtualBox Shared Folders Mechanism"
echo "Command: sudo mount -t vboxsf SharedFolder /mnt/shared"
echo "=========================================="
