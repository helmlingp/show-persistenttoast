# Show-PersistentToast

A PowerShell script that displays a persistent Windows toast notification using the WinRT notification APIs. Unlike default toasts, notifications shown with the `reminder` scenario stay on screen until the user dismisses them.

## Requirements

- Windows 10/11
- PowerShell (Windows PowerShell or PowerShell 7+ on Windows)

## Usage

```powershell
.\Show-PersistentToast.ps1 -Title "Reboot Required" -Message "Please save your work and restart your device."
```

With an image:

```powershell
.\Show-PersistentToast.ps1 -Title "Update Available" -Message "A new app update is ready to install." -ImageSrc "C:\Images\icon.png"
```

With a custom AppId:

```powershell
.\Show-PersistentToast.ps1 -Title "Alert" -Message "Custom app context." -AppId "{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe"
```

## Parameters

| Parameter  | Required | Description |
|------------|----------|-------------|
| `-Title`   | Yes      | Bold header text at the top of the toast. |
| `-Message` | Yes      | Body text shown below the title. |
| `-AppId`   | No       | Application User Model ID (AUMID) the toast is shown under. Defaults to the Workspace ONE Intelligent Hub AppID if installed, otherwise a PowerShell AppID. |
| `-ImageSrc`| No       | Path to an image file to display in the toast. |

## Notes

- The toast uses the `reminder` scenario, so it persists in the notification area/Action Center until dismissed.
- If Workspace ONE Intelligent Hub is not installed and no `-AppId` is provided, the toast is shown under a PowerShell AppID.
