# Windows Lab Kit — IT23731 Cloud and Big Data Architecture

Runs every experiment in this record from a Windows machine. One double-click
entry point, no installer, nothing written outside this folder.

**M HARISH — 231501058 — AI and ML — Rajalakshmi Engineering College**

---

## How to use it

1. Copy the whole repository folder to the Windows machine (USB, zip, or `git clone`).
2. Double-click **`RUN_LAB.bat`**.
3. Press **C** first — it reports which tools are present and what each experiment needs.
4. Press **I** if tools are missing, then close and reopen the window so `PATH` updates.
5. Pick an experiment number.

Right-click `RUN_LAB.bat` → *Run as administrator* if you want the installs to
skip their UAC prompts. Everything else works as a standard user.

## Menu

| Option | Experiment | What it does on Windows |
|---|---|---|
| 1 | Install VirtualBox/VMware + guest OS | Reports CPU virtualization support, installs VirtualBox, optionally creates a `CloudLab-Ubuntu` VM and attaches an ISO |
| 2 | C compiler in the VM | Installs GCC, compiles and runs `hello.c`, prints the guest-VM commands too |
| 3 | GAE Hello World application | Builds a venv, installs Flask, inspects `app.yaml`, offers the gcloud SDK |
| 4 | Launch the GAE application | Starts the dev server in its own window, verifies `/health` and `/api/info`, opens the browser |
| 5 | CloudSim scheduling simulation | Compiles and runs `CloudSimSchedulingDemo.java` — real output, JDK only |
| 6 | VM-to-VM file transfer | Enables the OpenSSH client, generates `data.txt`, documents six procedures, performs a real `scp` |
| 7 | Launch a VM on OpenStack | Installs the `openstack` CLI, writes a credentials template, full CLI + Horizon procedure |
| 8 | MinIO object storage | Downloads `minio.exe`, starts it on `127.0.0.1:9000`, runs the interactive simulator |
| 9 | Hadoop MapReduce word count | Runs a real map/shuffle/reduce job with counters; documents the Hadoop submit path |
| 10 | AWS Elastic Beanstalk | Builds the deployment zip, runs the app locally, documents `eb` deployment |
| 11 | AWS EC2 provisioning | Validates the user-data script, read-only account inspection, full launch procedure |
| C | Prerequisite check | Read-only audit of tools and source files |
| I | Install toolchain | Python, JDK, GCC, Git, plus optional cloud CLIs |

## Runs fully offline

These produce real, recordable output with no cloud account and no network
(once the toolchain is installed):

- **2** — C compilation and execution
- **5** — CloudSim scheduling simulation
- **9** — MapReduce word count with job counters
- **3, 4** — GAE application on the local dev server
- **10** — Beanstalk application served locally
- **8** — MinIO, after the one-time `minio.exe` download

Experiments **1, 6, 7, 11** involve VMs or cloud providers, so those scripts
validate what they can locally and walk through the rest of the procedure.

## Two notes on the syllabus

**TryStack (experiment 7) was retired in 2019** and no longer accepts signups.
The script uses the current equivalents instead: the `openstack` CLI against any
OpenStack cloud, an OpenStack Passport trial, or a local MicroStack/DevStack
sandbox. The launch procedure itself is unchanged.

**The Google App Engine Launcher GUI (experiment 4) was also discontinued.** Its
replacement is the `gcloud` CLI plus the local dev server, which is what option 4
runs.

## Requirements

| Tool | Needed for | Installed by option I |
|---|---|---|
| Python 3 | 3, 4, 7, 8, 10 | yes |
| JDK (with `javac`) | 5, 9 | yes — Temurin 21 |
| GCC | 2 | yes — WinLibs MinGW-w64 |
| Git | repository work | yes |
| VirtualBox | 1, 2, 6 | optional |
| OpenSSH client | 6, 7, 11 | ships with Windows 10/11 |
| aws / eb / gcloud / openstack CLIs | real cloud deployment | optional |

Windows 10 and 11 use `winget`. On Windows 7 and 8 there is no `winget`, so the
scripts offer Chocolatey or the vendor download pages.

## Layout

```
windows_lab/
  RUN_LAB.bat              <- double-click this
  scripts/
    _common.bat            shared helpers (banners, tool detection, installs)
    check_prereqs.bat      option C
    install_toolchain.bat  option I
    exp01_virtualbox.bat ... exp11_aws_ec2.bat
  support/
    LocalWordCount.java    JDK-only MapReduce job for experiment 9
  build/                   all generated output (gitignored)
```

Everything generated — compiled classes, virtual environments, `minio.exe`,
downloaded binaries, job output — goes under `build/`, which is gitignored.
Delete that folder to reset the kit.

### Why `support/LocalWordCount.java` exists

`lab_exercises/exp8_hadoop/WordCount.java` is the real Hadoop job and needs the
Hadoop jars plus `winutils.exe` to compile on Windows. `LocalWordCount.java`
reproduces the same map, shuffle and reduce stages with nothing but the JDK, so
experiment 9 produces real output and real counters on any Windows machine. The
script still detects a Hadoop install and gives the submit commands when one is
present.

## Safety

- Nothing is installed without a Y/N prompt.
- Local servers (Flask, MinIO) have no authentication. The GAE dev server binds
  to localhost; `application.py` binds `0.0.0.0`, so it is visible on your local
  network while it runs. Close their windows when you are done.
- `minioadmin/minioadmin` are MinIO's documented defaults and are fine for a
  localhost lab, not for anything reachable.
- No script creates a billable cloud resource. The AWS and OpenStack scripts do
  read-only inspection and print the `run-instances` / `server create` /
  `eb create` commands for you to run deliberately. Each one includes the
  matching teardown command — run it once the record is done.
- Credentials templates land in `build/`, which is gitignored. Don't commit real keys.

## Troubleshooting

**A tool was just installed but is "not found".** `PATH` is read when the window
opens. Close it and reopen `RUN_LAB.bat`.

**`javac` missing but `java` works.** A JRE is installed, not a JDK. Option I
installs Temurin 21.

**Experiment 6 `scp` fails.** The guest needs `openssh-server`
(`sudo apt install -y openssh-server`), both VMs need a Host-only adapter, and
the IP comes from `ip addr show` inside the guest.

**VMs run very slowly.** Hyper-V and VirtualBox contend for the CPU. As
Administrator: `bcdedit /set hypervisorlaunchtype off`, then reboot.

**MinIO port 9000 already in use.** The script detects an existing listener and
reuses it.

## Verification status

Compiled and executed on JDK 21 / clang / Python 3 before shipping:

- `LocalWordCount.java` — compiles clean, correct map/shuffle/reduce output and counters
- `CloudSimSchedulingDemo.java` — compiles clean, scheduling simulation runs end to end
- `hello.c` — compiles clean with `-Wall`, exits 0
- `main.py`, `application.py`, `minio_simulator.py` — syntax verified; `application` WSGI callable present

The `.bat` files were lint-checked for unmatched `goto` labels and unbalanced
parentheses. They have not been executed on Windows — that needs a Windows
machine. Run option **C** first; it is read-only and will surface anything
environment-specific.
