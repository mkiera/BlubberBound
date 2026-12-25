# Closing during a compression must keep the running file queued for the next start, as the close prompt says.
Import-Module $env:VS_UI_MODULE -Force
$data = Initialize-VsProfile
@{ settings = @{ compression_mode = 'limit'; target_mb = 1; encoder = 'software' }; jobs = @() } | ConvertTo-Json | Set-Content -Encoding utf8 (Get-VsStatePath)
$clip = New-VsClip -Path (Join-Path $data.Media 'long.mp4') -Seconds 90 -Size '1920x1080'

$proc = Start-Vs -Files $clip
Wait-VsJob -Status pending -TimeoutSeconds 60 | Out-Null
Find-VsElement -Name 'Start compressing' -ControlType Button | Invoke-VsElement
Wait-VsJob -Status running -TimeoutSeconds 60 | Out-Null
Start-Sleep -Seconds 3
Save-VsScreenshot -Name 'compressing' | Out-Null

(Get-Process vacuumseal | Where-Object MainWindowTitle -eq 'VacuumSeal' | Select-Object -First 1).CloseMainWindow() | Out-Null
$prompt = Get-VsWindow -Title 'Stop compression?' -TimeoutSeconds 15
Save-VsDesktopScreenshot -Name 'close-prompt' | Out-Null
$buttons = foreach ($e in $prompt.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
    Write-Host "prompt element: $($e.Current.ControlType.ProgrammaticName) '$($e.Current.Name)' patterns=$(($e.GetSupportedPatterns() | ForEach-Object ProgrammaticName) -join ',')"
    if ($e.Current.Name -eq 'OK') { $e }
}
Assert-Vs (@($buttons).Count -gt 0) 'close prompt has an OK control'
$invoked = $false
foreach ($b in $buttons) { try { $b | Invoke-VsElement; $invoked = $true; break } catch { } }
if (-not $invoked) {
    # OK is the prompt's default button.
    [VsWin32]::SetForegroundWindow([IntPtr]$prompt.Current.NativeWindowHandle) | Out-Null
    Start-Sleep -Milliseconds 400
    [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
}
Assert-Vs ($proc.WaitForExit(30000)) 'app exited after confirming the close prompt'

$jobs = Get-VsJobs
Assert-Vs ($jobs[0].status -eq 'pending') "running file saved as pending (status $($jobs[0].status), stage '$($jobs[0].stage)')"
Assert-Vs (-not (Get-ChildItem -Force $data.Media -Filter '.vacuumseal-*')) 'no temp folder left beside the source'

Start-Vs | Out-Null
Assert-Vs (Test-VsElement -Like '*Ready to retry after restart*' -TimeoutSeconds 10) 'after restart the file shows Ready to retry after restart'
Save-VsScreenshot -Name 'after-restart' | Out-Null
Stop-Vs
