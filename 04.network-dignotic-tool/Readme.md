# 🚀 Linux Network Diagnostic & Troubleshooting Tool

## 📌 Project Overview

The **Linux Network Diagnostic Tool** is a Bash-based automation project designed to identify, analyze, and troubleshoot common Linux networking problems.

It provides a menu-driven interface to check network interfaces, IP configuration, connectivity, DNS resolution, gateway availability, and NetworkManager connections.

This tool helps Linux System Administrators and Network Engineers perform initial network troubleshooting before configuring services such as Apache Web Server, NFS, and other network-dependent applications.

---

## 🎯 Problem Statement

In a Linux server environment, network-related problems can affect application availability and server communication.

Common problems include:

- Incorrect IP address configuration.
- Network interface being down.
- Default gateway unreachable.
- Internet connectivity failure.
- DNS resolution problems.
- NetworkManager connection issues.
- Apache Web Server inaccessible from other systems.

Manually checking each issue using multiple Linux commands takes time and requires technical knowledge.

**Solution:** This project automates common network diagnostic checks through a single menu-driven Bash script.

---

## 🛠️ Technologies & Tools Used

| Technology | Purpose |
|---|---|
| Bash Shell Scripting | Automation |
| Linux | Operating System |
| nmcli | NetworkManager configuration |
| ip | IP and interface information |
| ping | Connectivity testing |
| getent | DNS resolution |
| awk | Text processing |
| tee | Logging command output |

---

## ⚙️ Commands Used + Problems + Solutions

### 1. Network Interface Troubleshooting

**Problem:** Network interface is down or not receiving network connectivity.

Commands:
```bash
ip link show
ip addr show
nmcli device status
```

**Solution:** Identify interface status, assigned IP address, and device connectivity.

### 2. IP Address Configuration

**Problem:** Server has an incorrect or missing IP address.

Commands:
```bash
ip addr
nmcli connection show
nmcli device show
```

**Solution:** Verify IP configuration and identify incorrect network settings.

### 3. Gateway Connectivity

**Problem:** Linux server cannot communicate with the default gateway.

Commands:
```bash
ip route
ping -c 4 <gateway-ip>
```

**Solution:** Check the default route and test gateway reachability.

### 4. Internet Connectivity

**Problem:** Server cannot access external networks.

Command:
```bash
ping -c 4 8.8.8.8
```

**Solution:** Test external IP connectivity to identify possible network or routing issues.

### 5. DNS Troubleshooting

**Problem:** Server can access IP addresses but cannot resolve domain names.

Commands:
```bash
getent hosts google.com
cat /etc/resolv.conf
```

**Solution:** Verify DNS name resolution and inspect DNS configuration.

### 6. NetworkManager Connection Management

**Problem:** Network connection is inactive or incorrectly configured.

Commands:
```bash
nmcli connection show
nmcli connection up <connection-name>
nmcli connection down <connection-name>
```

**Solution:** Display, activate, deactivate, and manage network connections.

### 7. Static IP and DHCP Configuration

**Problem:** Server requires a static IP or automatic IP assignment.

Commands:
```bash
nmcli connection show
nmcli device status
```

**Solution:** Create static IP and DHCP connection profiles through the automation script.

---

## 🌐 Real-World Use Case: Apache Web Server Troubleshooting

When hosting a website using Apache on a Linux server, network configuration is important.

For example, Apache service may be running, but users cannot access the website from another system.

Instead of directly assuming Apache is faulty, we can use this project to check the network layer first.

### Troubleshooting Workflow

| Step | Problem to Check | Diagnostic Action |
|---|---|---|
| 1 | Network interface down | Check interface status |
| 2 | Incorrect server IP | Verify IP address |
| 3 | Gateway unreachable | Test gateway |
| 4 | Internet unavailable | Test external connectivity |
| 5 | DNS not working | Check name resolution |
| 6 | Website inaccessible | Continue with Apache and firewall checks |

### Additional Apache Troubleshooting Commands

```bash
systemctl status httpd
```
Checks Apache service status on RHEL-based systems.

```bash
ss -tulnp | grep :80
```
Checks whether a service is listening on HTTP port 80.

```bash
firewall-cmd --list-all
```
Checks firewall configuration.

```bash
curl -I http://localhost
```
Tests the local Apache HTTP response.

**Important:** This project handles initial network diagnostics. Apache service, firewall, SELinux, and application-level troubleshooting require additional checks.

---

## 🔄 Project Working Flow

```text
       Start Project
            |
            v
    Check Dependencies
            |
            v
     Display Main Menu
            |
            v
    Select Diagnostic Task
            |
            v
    Execute Linux Commands
            |
            v
    Display Diagnostic Output
            |
            v
       Save Logs
            |
            v
      Return to Menu
```

---

## 📂 Project Structure

```text
network-dignotic-tool/
│
├── main.sh
│
├── modules/
│   │
│   ├── validation.sh
│   ├── ip_config.sh
│   ├── interface.sh
│   ├── connection.sh
│   ├── network_config.sh
│   ├── connectivity.sh
│   └── logging.sh
│
├── logs/
│   └── network-diagnostic.log
│
└── README.md
```

---

## ✨ Key Features

- Automated network diagnostics.
- Network interface monitoring.
- IP address and CIDR validation.
- Static IP and DHCP configuration.
- Gateway connectivity testing.
- Internet connectivity testing.
- DNS resolution checking.
- NetworkManager connection management.
- Error handling and input validation.
- Automatic diagnostic logging.
- Modular Bash scripting architecture.
- Menu-driven user interface.

---

## ▶️ Installation & Execution

### Clone Repository

```bash
git clone https://github.com/pranavadhau-11/network-diagnostic-tool.git
```

### Navigate to Project

```bash
cd network-diagnostic-tool
```

### Give Execute Permission

```bash
chmod +x main.sh
```

### Run Project

```bash
sudo ./main.sh
```

**Requirements:**
- Linux operating system.
- Bash shell.
- NetworkManager and nmcli.
- iproute2.
- ping and getent utilities.
- Root privileges for network configuration changes.

---

## 📋 Advantages of This Project

1. **Time Saving:** Performs multiple network diagnostic checks from one menu.
2. **Automation:** Reduces repetitive manual command execution.
3. **Troubleshooting:** Helps identify common network configuration and connectivity issues.
4. **Apache Support:** Provides initial network checks before troubleshooting website accessibility.
5. **Log Management:** Saves diagnostic output for future analysis.
6. **Modular Design:** Makes the project easier to maintain and extend.
7. **Practical Learning:** Demonstrates real Linux administration and networking concepts.

---

## 💼 Real-World Applications

This project can be useful during:

- Linux Server Network Troubleshooting.
- Apache Web Server Deployment.
- NFS Server Configuration.
- Static IP Configuration.
- DHCP Troubleshooting.
- DNS Troubleshooting.
- Network Connectivity Testing.
- Linux System Administration.

---

## 📚 Skills Demonstrated

- Linux System Administration
- Bash Shell Scripting
- Linux Networking
- NetworkManager
- IP Addressing and Subnetting
- DNS and Gateway Troubleshooting
- Apache Web Server Basics
- Error Handling
- Logging and Automation
- Modular Script Development

---

## 👨‍💻 Author

**Pranav Adhau**

Aspiring Linux System Administrator | Network Engineer | Cloud & DevOps Enthusiast

GitHub: https://github.com/pranavadhau-11

---

