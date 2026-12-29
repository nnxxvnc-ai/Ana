$ErrorActionPreference = 'Stop'
$project = $PSScriptRoot
$desktop = [Environment]::GetFolderPath('Desktop')
$godot = Join-Path $desktop 'Godot_v4.8-stable_win64.exe'
if (!(Test-Path -LiteralPath $godot)) { $godot = (Get-Command godot.exe -ErrorAction Stop).Source }
if (!(Test-Path -LiteralPath (Join-Path $project 'project.godot'))) { throw 'Extract all files first.' }
$web = Join-Path $desktop ('AnaInBrussels_Web_09_' + (Get-Date -Format yyyyMMdd_HHmmss))
$null = New-Item -ItemType Directory -Path $web
$index = Join-Path $web 'index.html'
function Run-Godot([string]$options) {
    $proc = Start-Process -FilePath $godot -ArgumentList ('--headless --path "' + $project + '" ' + $options) -Wait -PassThru -NoNewWindow
    if ($proc.ExitCode -ne 0) { throw 'Check Godot output and matching export templates.' }
}
Run-Godot '--import'
Run-Godot ('--export-release "Web" "' + $index + '"')
foreach ($ext in 'html','js','wasm','pck') {
    if (!(Test-Path -LiteralPath (Join-Path $web ('index.'+$ext)))) { throw ('Missing Web export: index.'+$ext) }
}
Write-Host ('Exported to ' + $web)
$py = Get-Command py.exe -ErrorAction SilentlyContinue
if (!$py) { $py = Get-Command python.exe -ErrorAction Stop }
$server = Start-Process -FilePath $py.Source -WorkingDirectory $web -ArgumentList '-m http.server 8000 --bind 127.0.0.1' -PassThru
Start-Sleep -Seconds 2
if ($server.HasExited) { throw 'Local server failed. Check Python 3 and port 8000.' }
Start-Process 'http://127.0.0.1:8000/'
Write-Host 'Keep the Python window open while playing. Stop with Ctrl+C in that window.'
