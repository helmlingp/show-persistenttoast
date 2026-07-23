

param(
    [Parameter(Mandatory)]
    [string]$Title,

    [Parameter(Mandatory)]
    [string]$Message,

    [string]$AppId,

    [string]$ImageSrc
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

if (-not $PSBoundParameters.ContainsKey('ImageSrc')) {
  $xmlDoc.LoadXml(@"
<toast scenario="reminder">
  <visual>
    <binding template="ToastGeneric">
      <text>$Title</text>
      <text>$Message</text>
    </binding>
  </visual>
  <actions>
    <action content="Dismiss" arguments="dismiss" activationType="background"/>
  </actions>
</toast>
"@)
} else {      
  $image = (Get-Item -Path $ImageSrc).FullName
  $xmlDoc.LoadXml(@"
<toast scenario="reminder">
  <visual>
    <binding template="ToastGeneric">
      <text>$Title</text>
      <text>$Message</text>
      <image src="$image" alt="AppIcon"/>
    </binding>
  </visual>
  <actions>
    <action content="Dismiss" arguments="dismiss" activationType="background"/>
  </actions>
</toast>
"@)
}

$toaster = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId)
$toaster.Show($xmlDoc) | Out-Null
