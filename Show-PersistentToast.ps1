<#
.SYNOPSIS
    Displays a persistent (reminder-scenario) Windows toast notification.

.DESCRIPTION
    Uses the Windows Runtime (WinRT) notification APIs to show a toast notification
    with the "reminder" scenario, which keeps the toast on screen until the user
    dismisses it, rather than disappearing automatically. Optionally displays an
    icon/image alongside the message.

    If -AppId is not supplied, the script looks for the Workspace ONE Intelligent
    Hub app and uses its AppID so the toast is attributed to Intelligent Hub;
    otherwise it falls back to a PowerShell AppID.

    Requires Windows 10/11.

.PARAMETER Title
    The bold header text shown at the top of the toast notification.

.PARAMETER Message
    The body text shown below the title.

.PARAMETER AppId
    The Application User Model ID (AUMID) the toast notification is shown under.
    Defaults to the `Workspace ONE Intelligent Hub` AppID if installed, otherwise
    to a PowerShell AppID.

.PARAMETER ImageSrc
    Optional path to an image file to display in the toast below the Message. Tested with PNG.

.PARAMETER Timeout
    Optional. Windows only supports two native durations for a toast: "Short" (~5 seconds)
    and "Long" (~25 seconds) - exact seconds cannot be specified. Windows ignores the
    duration attribute entirely on "reminder" scenario toasts, so specifying -Timeout
    switches the toast to the "default" scenario (native OS auto-dismiss) instead of
    "reminder" (persistent until user dismisses it). Omit -Timeout to keep the toast
    persistent.

.EXAMPLE
    .\Show-PersistentToast.ps1 -Title "Reboot Required" -Message "Please save your work and restart your device."

.EXAMPLE
    .\Show-PersistentToast.ps1 -Title "A popup notification" -Message "This is a message to tell the user to do something prior to doing something" -ImageSrc "C:\Program Files (x86)\Airwatch\AgentUI\Resources\hub_logo.png"

.EXAMPLE
    .\Show-PersistentToast.ps1 -Title "Heads Up" -Message "This will auto-dismiss." -Timeout Short
#>

param(
    [Parameter(Mandatory)]
    [string]$Title,

    [Parameter(Mandatory)]
    [string]$Message,

    [string]$AppId,

    [string]$ImageSrc,

    [ValidateSet('Short', 'Long')]
    [string]$Timeout
)

# Provide default values
if (-not $PSBoundParameters.ContainsKey('AppId')) {
    $hubApp = Get-StartApps | Where-Object { $_.Name -like "*Workspace ONE Intelligent Hub*" } | Select-Object -First 1
    $AppId = if ($hubApp) { $hubApp.AppID } else { "{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe" }
}

# Force PowerShell to load the WinRT types (bare [Type] syntax can't resolve WinMD types on its own)
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.UI.Notifications.ToastNotification, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime] | Out-Null

if (-not ([Windows.UI.Notifications.ToastNotificationManager] -is [type])) {
    throw "WinRT namespaces not available. Requires Windows 10/11."
}

# Use ::new() for WinRT types, NOT New-Object
$xmlDoc = [Windows.Data.Xml.Dom.XmlDocument]::new()

$toastAttributes = if ($PSBoundParameters.ContainsKey('Timeout')) {
  "duration=`"$($Timeout.ToLower())`""
} else {
  'scenario="reminder"'
}

$imageXml = ''
if ($PSBoundParameters.ContainsKey('ImageSrc')) {
  $image = (Get-Item -Path $ImageSrc).FullName
  $imageXml = "<image src=`"$image`" alt=`"AppIcon`"/>"
}

$xmlDoc.LoadXml(@"
<toast $toastAttributes>
  <visual>
    <binding template="ToastGeneric">
      <text>$Title</text>
      <text>$Message</text>
      $imageXml
    </binding>
  </visual>
  <actions>
    <action content="Dismiss" arguments="dismiss" activationType="background"/>
  </actions>
</toast>
"@)

$toaster = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId)
$toaster.Show($xmlDoc) | Out-Null
