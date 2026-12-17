# J-SYS
# Overview & Why I built it
J-SYS is a script that collects a wide range of information about a the PC that you run this program. The program was a good introduction into pulling system details and will help me in future projects. The project is designed to be used with another script to achieve a larger program.

# Features
The program collects the following information:
**System Information**
- Computer Name
- OS, Build Num and Uptime
- Windows Version
- Manufacturer
- Model
- Processor
- System Type

**CPU Information**
- CPU Load
- Processor Name
- Logical Processor Count
- Core Count
- Maximum Clock Speed

**RAM Information**
- Total RAM
- Available RAM
- Used RAM
- RAM Usage Percentage

**Storage Information**
- Drive Letter
- Total Capacity
- Used Storage
- Storage Usage Percentage
- Drive Bus Type

**Network Information**
- Active Network Adapter
- Connection Status
- IPv4 Address
- Network Adapter Description

**Active Processes**
- Process Name
- Process ID
- Memory Usage (MB)

**System Health**
- Battery Percentage
- Charging Status
- System Temp
- Windows Last Boot Time

# Requirements
- A Windows computer 
- Powershell (built using 7.7 so I recommend anything newer!)
- An internet connection (for network functionality)
- This execution policy (optional but recommened): "Set-ExecutionPolicy RemoteSigned -Scope CurrentUser"

# Install and Run
Run this command:
```Powershell
Invoke-WebRequest -Uri "https://github.com/Jarned-rs/J-SYS" -OutFile main.ps1
```
or
``` Powershell
curl.exe -L -o main.ps1 https://github.com/Jarned-rs/J-SYS/blob/main/main.ps1
```
Then run ./main.ps1 and it should work!

# Output Files
The program makes 2 files. One JSON and one CSV file to be used as a part of another project.

<img width="273" height="1036" alt="Screenshot 2026-12-17 221203" src="https://github.com/user-attachments/assets/e80e0639-280a-4090-89f8-f4eef19a285d" />
<img width="484" height="1038" alt="Screenshot 2026-12-17 221158" src="https://github.com/user-attachments/assets/a90b4336-0e00-4477-b491-564905a731cf" />

# Limitations and Future Improvements
- The program is only for windows which is something I may want to change
- The program by itself outputs hard-to-use files (for a human to read)
- In the future, I would personally add more features and more data points

# Licence
This project is available to be used but usage should be creddited (MIT LICENCE)
