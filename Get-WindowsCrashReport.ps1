[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $env:TEMP ("WindowsCrashReport-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmss')))
)

# Collect diagnostic details only. Review the report for sensitive information before sharing.
$ErrorActionPreference = 'Stop'

function Get-ReportSection {
    param([string]$Title, [scriptblock]$Collect)

    "=== $Title ==="
    try {
        $result = & $Collect
        if ($null -eq $result) {
            'No matching data found.'
        } else {
            $result | Format-List | Out-String -Width 240
        }
    } catch {
        "Could not collect this section: $($_.Exception.Message)"
    }
    ''
}

$sections = @(
    "Windows crash diagnostics - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    ''
    Get-ReportSection 'Restart and shutdown events' {
        Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 41,1074,6005,6006,6008,1001 } -MaxEvents 50 -ErrorAction Stop |
            Select-Object TimeCreated, Id, ProviderName, Message
    }
    Get-ReportSection 'Bugcheck events' {
        Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 1001 } -MaxEvents 20 -ErrorAction Stop |
            Select-Object TimeCreated, Id, ProviderName, Message
    }
    Get-ReportSection 'Minidump files' {
        Get-ChildItem -Path "$env:SystemRoot\Minidump" -File -ErrorAction Stop |
            Select-Object Name, LastWriteTime, Length
    }
    Get-ReportSection 'Recent installed updates' {
        Get-HotFix -ErrorAction Stop |
            Sort-Object InstalledOn -Descending |
            Select-Object -First 15 Description, HotFixID, InstalledOn
    }
    Get-ReportSection 'Application installer events' {
        Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'MsiInstaller' } -MaxEvents 30 -ErrorAction Stop |
            Select-Object TimeCreated, Id, Message
    }
)

$sections | Out-File -FilePath $OutputPath -Encoding utf8 -ErrorAction Stop
Write-Host "Report saved to $OutputPath"
Write-Host 'Review the report for sensitive information before sharing.'
