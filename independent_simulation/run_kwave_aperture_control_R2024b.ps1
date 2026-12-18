param([switch]$TestsOnly)
$ErrorActionPreference='Stop'
$out=Join-Path $PSScriptRoot 'results/kwave_aperture_control_2026-10-23'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$expression='verify_aperture_control;'
if (-not $TestsOnly) { $expression+=' run_kwave_aperture_control;' }
$log=Join-Path $out ('run_'+(Get-Date -Format 'yyyyMMdd_HHmmss_fff')+'.log')
& 'C:/Program Files/MATLAB/R2024b/bin/matlab.exe' -wait -nosplash -sd $PSScriptRoot -batch $expression -logfile $log
if ($LASTEXITCODE -ne 0) { throw "Aperture control failed: $LASTEXITCODE" }
