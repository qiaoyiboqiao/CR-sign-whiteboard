param(
    [string]$DesktopPath = ''
)

$ErrorActionPreference = 'Stop'

try {
    if ([string]::IsNullOrWhiteSpace($DesktopPath)) {
        $DesktopPath = if ($env:TRACEBOARD_DESKTOP_PATH) {
            $env:TRACEBOARD_DESKTOP_PATH
        } else {
            [Environment]::GetFolderPath('Desktop')
        }
    }
    $appDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
    $indexPath = Join-Path $appDirectory 'index.html'
    $iconPath = Join-Path $appDirectory 'CR.ico'

    if (-not (Test-Path -LiteralPath $indexPath)) {
        throw 'index.html was not found. Extract the complete package first.'
    }
    if (-not (Test-Path -LiteralPath $iconPath)) {
        throw 'CR.ico was not found beside the application files.'
    }
    if (-not (Test-Path -LiteralPath $DesktopPath)) {
        New-Item -ItemType Directory -Force -Path $DesktopPath | Out-Null
    }

    $shortcutName = (-join ([char[]]@(0x8FF9, 0x8C61, 0x767D, 0x677F))) + '.lnk'
    $shortcutPath = Join-Path $DesktopPath $shortcutName
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = Join-Path $env:SystemRoot 'explorer.exe'
    $shortcut.Arguments = '"' + $indexPath + '"'
    $shortcut.WorkingDirectory = $appDirectory
    $shortcut.IconLocation = $iconPath + ',0'
    $shortcut.Description = 'Traceboard - PDF teaching whiteboard'
    $shortcut.WindowStyle = 1
    $shortcut.Save()

    [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut)
    [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shell)
    $refreshTool = Join-Path $env:SystemRoot 'System32\ie4uinit.exe'
    if (Test-Path -LiteralPath $refreshTool) {
        Start-Process -FilePath $refreshTool -ArgumentList '-show' -WindowStyle Hidden -Wait
    }

    Write-Host 'Traceboard shortcut with the CR logo was created successfully.' -ForegroundColor Green
    exit 0
}
catch {
    Write-Host ('Shortcut creation failed: ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
