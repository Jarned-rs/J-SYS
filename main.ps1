#main information array

$info = @()

#function to get System Information
function Get-SystemInformation {
    param (
        $info
    )
    $properties = @("CsName", "OsName", "WindowsVersion", "OsBuildNumber", "CsManufacturer", "CsModel", "CsProcessors", "CsSystemType", "OsUptime")
    $compinfo = Get-ComputerInfo | Select-Object -Property $properties
    $results = foreach ($t in $properties) {
        [PSCustomObject]@{Name = "$t"; Value = $compinfo.$t}
    }
    return $results
}

$info += Get-SystemInformation -info $info

#function to get CPU monitoring
function Get-CPUInformation {
    param (
        $info
    )
    $properties = @("LoadPercentage", "Name", "NumberOfLogicalProcessors", "NumberOfCores", "MaxClockSpeed")
    $cpuinfo = Get-CimInstance Win32_Processor
    $results = foreach ($p in $properties) {
        [PSCustomObject]@{Name = $p; Value = $cpuinfo.$p}
    }
    return $results
}

$info += Get-CPUInformation -info $info

#function to get RAM monitoring

function Get-RAMInformation {
    param (
        $info
    )
    $os = Get-CimInstance Win32_OperatingSystem
    $results = @(
        [PSCustomObject]@{Name = "Total RAM (MB)"; Value = [math]::Round($os.TotalVisibleMemorySize / 1KB, 2)}
        [PSCustomObject]@{Name = "Available RAM (MB)"; Value = [math]::Round($os.FreePhysicalMemory / 1KB, 2)}
        [PSCustomObject]@{Name = "Used Ram (MB)"; Value = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1KB, 2)}
        [PSCustomObject]@{Name = "RAM Usage %"; Value = [math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100, 2)}
    )
    return $results
}
$info += Get-RAMInformation -info $info

#function to get Storage monitoring

function Get-StorageInformation {
    param (
        $info
    )
    $volumes = Get-Volume | Where-Object {$_.DriveLetter}
    $results = @()

    foreach ($vol in $volumes) {
        $results += @(
            [PSCustomObject]@{Name = "Drive Letter"; Value = $vol.DriveLetter}
            [PSCustomObject]@{Name = "Total Capacity (GB)"; Value = [math]::Round($vol.Size / 1GB, 2)}
            [PSCustomObject]@{Name = "Used Storage (GB)"; Value = [math]::Round(($vol.Size - $vol.SizeRemaining) / 1GB, 2)}
            [PSCustomObject]@{Name = "Available Storage (GB)"; Value = [math]::Round($vol.SizeRemaining / 1GB, 2)}
            [PSCustomObject]@{Name = "Usage Percentage"; Value = [math]::Round((($vol.Size - $vol.SizeRemaining) / $vol.Size) * 100, 2)}
            [PSCustomObject]@{Name = "Drive Bus Type"; Value = (Get-Partition -DriveLetter $vol.DriveLetter | Get-Disk).BusType}
        )
    }
    return $results
}

$info += Get-StorageInformation -info $info

#function for Network information

function Get-NetworkInformation {
    param(
        $info
    )
    $nic = Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1
    $results = @(
        [PSCustomObject]@{Name = "Active Network Adapter"; Value = $nic.Name}
        [PSCustomObject]@{Name = "Connection Status"; Value = $nic.Status}
        [PSCustomObject]@{Name = "IPv4 Address"; Value = (Get-NetIPAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4).IPAddress}
        [PSCustomObject]@{Name = "Network Adapter Name"; Value = $nic.InterfaceDescription}
    )
    return $results
}

$info += Get-NetworkInformation -info $info

#function for Running processes

function Get-ActiveProcesses {
    param (
        $info
    )
    $results = @(
        foreach ($proc in (Get-Process)) {
            [PSCustomObject]@{ProcessName = $proc.ProcessName;ProcessID = $proc.Id; MemoryMB = [math]::Round($proc.WorkingSet64 / 1MB, 2)}
        }
    )
    return $results
}

#function for System health

function Get-SystemStatus {
    param (
        $info
    )
    $battery = Get-CimInstance -ClassName Win32_Battery
    $tempraw = Get-CimInstance -NameSpace "root/wmi" -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction SilentlyContinue
    $os = Get-CimInstance -ClassName Win32_OperatingSystem

    $chargingStatus = if ($battery) {
        switch ($battery.BatteryStatus) {
            1   {"Discharging"}
            2   {"Plugged in/Charging"}
            3   {"Fully Charged"}
            4   {"Low"}
            5   {"Critical"}
            6   {"Charging"}
            7   {"Charging and High"}
            8   {"Charging and Low"}
            9   {"Charging and Critical"}
            11  {"Partially Charged"}
            default {"Unknown ($($battery.BatteryStatus))"}
        }
    }
    else {
        "N/A"
    }

    $results = @(
        [PSCustomObject]@{Name = "Battery Percentage"; Value = if ($battery) { $battery.EstimatedChargeRemaining } else { "N/A" }}
        [PSCustomObject]@{Name = "Charging Status"; Value = $chargingStatus}
        [PSCustomObject]@{Name = "System Temperature (C)"; Value = if ($tempraw) { [math]::Round(($tempraw.CurrentTemperature / 10) - 273.15, 1) } else { "Not Supported" }}
        [PSCustomObject]@{Name = "Windows Last Boot Time"; Value = $os.LastBootUpTime}
    )
    return $results
}

$info += Get-SystemStatus -info $info

#json & CSV converting

if (-not(Test-Path -Path "data")) {
    New-Item -ItemType Directory -Path "data"
}

$info | ConvertTo-Json -Depth 5 | Set-Content -Path "data/system-info.json"

Get-ActiveProcesses | Sort-Object MemoryMB -Descending | Export-Csv -Path "data/processes.csv" -NoTypeInformation