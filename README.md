# ☁️ IT23731 Cloud and Big Data Architecture Laboratory — Official Record (R2023)

<div align="center">

![Rajalakshmi Engineering College](rec_purple_logo.png)

### **DEPARTMENT OF ARTIFICIAL INTELLIGENCE AND MACHINE LEARNING**
**RAJALAKSHMI ENGINEERING COLLEGE (AUTONOMOUS)**  
*Affiliated to Anna University, Chennai | Accredited by NAAC & NBA*

---

### 🎓 **STUDENT RECORD DETAILS**

| Attribute | Details |
| :--- | :--- |
| **Student Name** | **M HARISH** |
| **Register Number** | **231501058** |
| **Degree & Branch** | **B.Tech. Artificial Intelligence and Machine Learning** |
| **Year / Semester** | **IV Year / VII Semester** |
| **Course Code & Title** | **IT23731 Cloud and Big Data Architecture Laboratory (R2023)** |
| **Academic Year** | **2026 – 2027** |

---

</div>

## 📄 **Official Lab Record & Individual PDF Reports**

The official academic lab records for **IT23731 Cloud and Big Data Architecture Laboratory** completed by **M HARISH (Reg No: 231501058)**:

- 📑 **[Official Standalone Index of Experiments with QR Codes (PDF)](Index_of_Experiments_M_Harish_231501058.pdf)**
- 📕 **[Complete Consolidated Lab Record (26 Pages PDF)](IT23731_Cloud_and_Big_Data_Architecture_Lab_Record.pdf)**

### 📱 **Individual Experiment Reports (Scannable via QR Code)**

| Exp No. | Experiment Title | Individual PDF Report |
| :---: | :--- | :---: |
| **01** | Install VirtualBox and Create Ubuntu Linux Virtual Machine | 📄 [Experiment_1_VirtualBox_Ubuntu.pdf](experiments/Experiment_1_VirtualBox_Ubuntu.pdf) |
| **02** | Install GCC C Compiler in Linux VM & Execute Simple C Programs | 📄 [Experiment_2_GCC_C_Compiler.pdf](experiments/Experiment_2_GCC_C_Compiler.pdf) |
| **03** | Google Cloud CLI and App Engine Project Setup | 📄 [Experiment_3_Google_Cloud_CLI.pdf](experiments/Experiment_3_Google_Cloud_CLI.pdf) |
| **04** | Launching a Flask Web Application Locally | 📄 [Experiment_4_Flask_Web_App.pdf](experiments/Experiment_4_Flask_Web_App.pdf) |
| **05** | Cloud Object Storage Manager Using Python and MinIO | 📄 [Experiment_5_MinIO_Object_Storage.pdf](experiments/Experiment_5_MinIO_Object_Storage.pdf) |
| **06** | CloudSim Simulation with Shortest Job First (SJF) Scheduling | 📄 [Experiment_6_CloudSim_SJF_Scheduling.pdf](experiments/Experiment_6_CloudSim_SJF_Scheduling.pdf) |
| **07** | Procedure to Transfer Files from One Virtual Machine to Another | 📄 [Experiment_7_VM_File_Transfer.pdf](experiments/Experiment_7_VM_File_Transfer.pdf) |

---

## 📚 **Table of Experiments**

| Exp No. | Experiment Title | Tech Stack / Tool | Implementation File |
| :---: | :--- | :---: | :---: |
| **1** | Install VirtualBox and Create Ubuntu Linux Virtual Machine | VirtualBox, Ubuntu ISO | `Procedure / Setup` |
| **2** | Install GCC C Compiler in Linux VM & Execute Simple C Programs | GCC, C, Linux Shell | [`hello.c`](lab_exercises/exp2_c_program/hello.c) |
| **3** | Google App Engine SDK & Web Application Development | Python 3, Flask, GAE | [`main.py`](lab_exercises/exp3_exp4_gae/main.py) |
| **4** | Launching Web Applications Using GAE Development Tools | Google Cloud CLI, YAML | [`app.yaml`](lab_exercises/exp3_exp4_gae/app.yaml) |
| **5A** | Cloud Storage Manager — Object Storage using MinIO | MinIO SDK, Python | [`minio_simulator.py`](lab_exercises/exp5_minio/minio_simulator.py) |
| **5B** | CloudSim Virtual Machine Scheduling Simulation | Java, CloudSim 3.0.3 | [`CloudSimSchedulingDemo.java`](lab_exercises/exp5_cloudsim/CloudSimSchedulingDemo.java) |
| **6** | Inter-VM File Transfer Procedures (SCP, SFTP, HTTP, Netcat) | OpenSSH, Netcat, Python | [`transfer_helper.sh`](lab_exercises/exp6_file_transfer/transfer_helper.sh) |
| **7** | Procedure to Launch Virtual Machine Using OpenStack / TryStack | OpenStack, Nova, Horizon | `Procedure / Dashboard` |
| **8** | Single-Node Hadoop Cluster Setup & MapReduce WordCount Execution | Apache Hadoop, Java | [`WordCount.java`](lab_exercises/exp8_hadoop/WordCount.java) |
| **9** | Deploy Web Application with AWS Elastic Beanstalk | AWS Beanstalk, Python | [`application.py`](lab_exercises/exp9_aws_beanstalk/application.py) |
| **10** | Launching, Provisioning, and Configuring Amazon EC2 Instances | AWS EC2, Bash | [`ec2_config.sh`](lab_exercises/exp10_aws_ec2/ec2_config.sh) |

---

## 📂 **Repository Structure**

```
Cloud-Project/
├── IT23731_Cloud_and_Big_Data_Architecture_Lab_Record.pdf   # Official Compiled Academic PDF Record
├── README.md                                                 # Official GitHub Repository README
├── .gitignore                                                # Clean Git Exclusions File
├── rec_purple_logo.png                                       # REC Header Logo (PNG)
├── rec_logo_official.png                                     # Official REC Logo Image
├── rec_logo_official.svg                                     # REC Vector Graphic Logo
├── rec_logo.png                                              # Standard REC Logo
└── lab_exercises/                                            # Lab Source Codes & Automation Scripts
    ├── exp2_c_program/
    │   └── hello.c                  # GCC C Execution Example
    ├── exp3_exp4_gae/
    │   ├── app.yaml                 # App Engine Configuration
    │   ├── main.py                  # Flask Web App for GAE
    │   └── requirements.txt         # Dependencies
    ├── exp5_cloudsim/
    │   └── CloudSimSchedulingDemo.java  # CloudSim VM Scheduling Policy
    ├── exp5_minio/
    │   └── minio_simulator.py       # MinIO Bucket & Object Operations
    ├── exp6_file_transfer/
    │   └── transfer_helper.sh       # Inter-VM File Transfer Utilities
    ├── exp8_hadoop/
    │   └── WordCount.java           # MapReduce WordCount Implementation
    ├── exp9_aws_beanstalk/
    │   └── application.py           # AWS Elastic Beanstalk Python App
    └── exp10_aws_ec2/
        └── ec2_config.sh            # AWS EC2 Provisioning & Web Server Setup
```

---

## 🛠️ **Experiment Details & Execution Guides**

### **Experiment 1: VirtualBox & Ubuntu Linux VM Installation**
- **Objective:** Setup Oracle VirtualBox hypervisor and allocate virtual hardware resources (RAM, CPU, VDI) to install Ubuntu Linux 22.04 LTS.
- **Key Concepts:** Type-2 Hypervisor, Hardware Virtualization, Bridged/NAT Networking, Guest Additions.

### **Experiment 2: GCC C Compiler Installation & Program Execution**
- **Objective:** Configure GNU Compiler Collection (`gcc`) on Linux VM and execute system-level C applications.
- **Execution:**
  ```bash
  gcc hello.c -o hello
  ./hello
  ```

### **Experiment 3 & 4: Google App Engine Web App Deployment**
- **Objective:** Develop a cloud-native Python web application using Flask and deploy it locally using Google App Engine SDK/`gcloud` components.
- **Execution:**
  ```bash
  pip install -r lab_exercises/exp3_exp4_gae/requirements.txt
  python lab_exercises/exp3_exp4_gae/main.py
  ```

### **Experiment 5A: MinIO Cloud Object Storage**
- **Objective:** Demonstrate S3-compatible object storage management using MinIO server simulator in Python.
- **Execution:**
  ```bash
  python lab_exercises/exp5_minio/minio_simulator.py
  ```

### **Experiment 5B: CloudSim Virtual Machine Scheduling Algorithm**
- **Objective:** Simulate cloud infrastructure, data centers, host resource allocation, and VM scheduling algorithms using CloudSim framework.
- **Execution:**
  ```bash
  javac -cp "cloudsim-3.0.3.jar:." CloudSimSchedulingDemo.java
  java -cp "cloudsim-3.0.3.jar:." CloudSimSchedulingDemo
  ```

### **Experiment 6: Inter-VM File Transfer Protocols**
- **Objective:** Perform high-speed file transfer between virtual machines using SCP, SFTP, HTTP server, and Netcat socket communication.
- **Execution:**
  ```bash
  bash lab_exercises/exp6_file_transfer/transfer_helper.sh
  ```

### **Experiment 7: OpenStack / TryStack Infrastructure Launch**
- **Objective:** Provision virtual instances, keypairs, security groups, and floating IPs via OpenStack Horizon Dashboard and OpenStack CLI.

### **Experiment 8: Single-Node Hadoop Cluster & MapReduce**
- **Objective:** Configure HDFS (Hadoop Distributed File System) and YARN to execute MapReduce jobs for distributed text processing.
- **Execution:**
  ```bash
  javac -cp $(hadoop classpath) WordCount.java -d build/
  jar -cvf wordcount.jar -C build/ .
  hadoop jar wordcount.jar WordCount /input /output
  ```

### **Experiment 9: AWS Elastic Beanstalk Deployment**
- **Objective:** Deploy scalable PaaS web applications using AWS Elastic Beanstalk (`eb cli`) with automated load balancing and auto-scaling.
- **Execution:**
  ```bash
  python lab_exercises/exp9_aws_beanstalk/application.py
  ```

### **Experiment 10: AWS EC2 Instance Provisioning**
- **Objective:** Launch, configure, and automate web server installation on Amazon Web Services (AWS) EC2 Linux instances using User Data automation scripts.
- **Execution:**
  ```bash
  bash lab_exercises/exp10_aws_ec2/ec2_config.sh
  ```

---

## 📜 **Bonafide Certificate & Academic Integrity**

> This repository serves as the official digital and physical record repository for **IT23731 Cloud and Big Data Architecture Laboratory** completed by **M HARISH** (**Reg No: 231501058**), Department of Artificial Intelligence and Machine Learning, Rajalakshmi Engineering College.

---
*Maintained by [M HARISH](https://github.com/)*
