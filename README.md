# Windows Crash Diagnostics

A PowerShell tool for collecting information that can help investigate Windows crashes and unexpected restarts.

## What it collects

- Recent restart and shutdown events from the Windows System log.
- Recent bugcheck events and Windows minidump file names.
- Recently installed Windows updates and application installer events.

The script reads diagnostic information and writes a report. It does not change update settings, uninstall software, or restart the computer.

## Requirements and use

Run on Windows in PowerShell 5.1 or later. Open PowerShell as administrator so event logs can be read, then run:

```powershell
.\Get-WindowsCrashReport.ps1
```

By default, the report is saved to a timestamped file in your temporary folder. To choose a location:

```powershell
.\Get-WindowsCrashReport.ps1 -OutputPath "C:\Temp\CrashReport.txt"
```

The destination folder must already exist. Some sections can be empty if no events exist or access is limited.

## Before sharing the report

Event messages and file paths can contain computer names, user names, software details, and other sensitive information. Review and remove sensitive data before posting or sending the report.

This is a starting point for troubleshooting, not a diagnosis. Test in your environment before using it broadly.
