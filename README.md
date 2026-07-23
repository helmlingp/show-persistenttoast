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

Auto-dismissing after a short/long native duration instead of staying persistent:

```powershell
.\Show-PersistentToast.ps1 -Title "Heads Up" -Message "This will auto-dismiss." -Timeout Short
```

## Parameters

| Parameter  | Required | Description |
|------------|----------|-------------|
| `-Title`   | Yes      | Bold header text at the top of the toast. |
| `-Message` | Yes      | Body text shown below the title. |
| `-AppId`   | No       | Application User Model ID (AUMID) the toast is shown under. Defaults to the Workspace ONE Intelligent Hub AppID if installed, otherwise a PowerShell AppID. |
| `-ImageSrc`| No       | Path to an image file to display in the toast. |
| `-Timeout` | No       | `Short` (~5s) or `Long` (~25s). Windows only supports these two native durations, not exact seconds. Setting this switches the toast from the persistent `reminder` scenario to the `default` scenario so the OS auto-dismisses it. Omit to keep the toast persistent. |

## Notes

- By default (no `-Timeout`) the toast uses the `reminder` scenario, so it persists in the notification area/Action Center until dismissed.
- Windows ignores duration entirely on `reminder` scenario toasts — that's why `-Timeout` switches to the `default` scenario instead.
- If Workspace ONE Intelligent Hub is not installed and no `-AppId` is provided, the toast is shown under a PowerShell AppID.
