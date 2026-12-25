# A saved output folder that no longer exists must not block other settings, and Start must refuse once.
Import-Module $env:VS_UI_MODULE -Force
$data = Initialize-VsProfile
$missing = Join-Path $data.Root 'removed drive folder'
@{ settings = @{ compression_mode = 'limit'; target_mb = 25; output_dir = $missing }; jobs = @() } | ConvertTo-Json | Set-Content -Encoding utf8 (Get-VsStatePath)
$clips = 1..2 | ForEach-Object { New-VsClip -Path (Join-Path $data.Media "sample$_.mp4") }

Start-Vs -Files $clips | Out-Null
Wait-VsJob -Status pending -Count 2 -TimeoutSeconds 60 | Out-Null
$buttons = (Get-VsWindow).FindAll([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)))
Write-Host "buttons: $(($buttons | ForEach-Object { "'$($_.Current.Name)'" }) -join ' ')"
$preset = Find-VsElement -Name '50 MB' -ControlType Button
Invoke-VsElement $preset
Start-Sleep -Seconds 2
Assert-Vs ((Get-VsSettings).target_mb -eq 50) 'size limit change saved while the output folder is missing'
Assert-Vs (-not (Test-VsElement -Like '*output folder is unavailable*')) 'no unavailable-folder error after the size change'
Save-VsScreenshot -Name 'size-limit-saved' | Out-Null

Find-VsElement -Name 'Start compressing' -ControlType Button | Invoke-VsElement
Assert-Vs (Test-VsElement -Like 'The output folder is unavailable*' -TimeoutSeconds 10) 'Start shows the unavailable-folder message'
Start-Sleep -Seconds 3
$jobs = Get-VsJobs
Assert-Vs (-not ($jobs | Where-Object { $_.status -ne 'pending' })) "queued files stay pending ($(($jobs.status) -join ', '))"
Save-VsScreenshot -Name 'start-refused' | Out-Null
Stop-Vs
