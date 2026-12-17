#main information hash table
$info = @()

#function to get System Information
function Get-SystemInformation {
    param (
        $info
    )
    $properties = @("CsName", "OsName", "WindowsVersion", "OsBuildNumber", "CsManufacturer", "CsModel", "CsProcessors", "CsSystemType", "OsUptime")
    $compinfo
    $results = foreach ($t in $properties) {
        $info += [PSCustomObject]@{Name = "$property"; Value = "$compinfo"}
    }
    return $results
}

$info += Get-SystemInformation -info $info

$info | Format-Table -AutoSize

#function to get CPU monitoring

#function to get RAM monitoring

#function to get Storage monitoring

#function for Network information

#function for Running processes

#function for System health

#function for Data handling & exports