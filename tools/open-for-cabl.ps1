<#
.SYNOPSIS
    Opens every ABL file under a folder in VS Code, so that the CABL extension (SonarLint for ABL) analyses it.
.DESCRIPTION
    CABL only analyses files that are open in the editor, so the Problems panel never shows the whole repository.
    This script opens the files in batches through the code command line. When it ends, read the findings of all
    of them at once (Problems panel, or the getDiagnostics tool of the Claude Code extension, called without a file).
    A file with no finding is either clean or not analysed yet, so give the extension a minute or two to catch up
    after the last batch before trusting an empty answer.

    The list of files it opened is written to build/cabl-open-list.txt, to compare with the files that report.

    This takes over the window: it brings VS Code to the front and leaves one tab per file. Close them afterwards
    with Ctrl+K W (close all editors). Warn whoever is using the editor before running it.
.PARAMETER Path
    Folder to scan, relative to the repository root. Default src.
.PARAMETER Include
    File patterns. Default *.cls.
.PARAMETER BatchSize
    Files handed to VS Code per call. Default 20 (a Windows command line is limited to about 8000 characters).
.PARAMETER DelaySeconds
    Pause between batches so the extension is not flooded. Default 4.
.PARAMETER DryRun
    List what would be opened and open nothing.
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/open-for-cabl.ps1 -Path src/ProGriddle/Games/Snake
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/open-for-cabl.ps1 -Path tests -DryRun
#>
param(
    [string]$Path = 'src',
    [string[]]$Include = @('*.cls'),
    [int]$BatchSize = 20,
    [int]$DelaySeconds = 4,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$target = Join-Path $root $Path
if (-not (Test-Path $target)) { throw "No such folder: $Path" }

$files = @(Get-ChildItem $target -Recurse -File -Include $Include | Sort-Object FullName)
if ($files.Count -eq 0) { Write-Host "No files matching $($Include -join ', ') under $Path"; exit 0 }

New-Item -ItemType Directory -Force (Join-Path $root 'build') | Out-Null
$listFile = Join-Path $root 'build/cabl-open-list.txt'
$names = @($files | ForEach-Object { $_.FullName.Substring($root.Length + 1).Replace('\', '/') })
[System.IO.File]::WriteAllLines($listFile, $names, (New-Object System.Text.UTF8Encoding($false)))

$batches = [math]::Ceiling($files.Count / $BatchSize)
Write-Host "$($files.Count) files under $Path, in $batches batches of up to $BatchSize. List: build/cabl-open-list.txt"
if ($DryRun) { Write-Host 'Dry run: nothing opened.'; exit 0 }

$code = Get-Command code -ErrorAction SilentlyContinue
if (-not $code) { throw 'The code command is not on the PATH (VS Code: Shell Command: Install code command in PATH).' }

for ($b = 0; $b -lt $batches; $b++) {
    $batch = @($files | Select-Object -Skip ($b * $BatchSize) -First $BatchSize | ForEach-Object { $_.FullName })
    Write-Host ("batch {0} of {1}: {2} files" -f ($b + 1), $batches, $batch.Count)
    & $code.Source -r @batch
    Start-Sleep -Seconds $DelaySeconds
}
Write-Host 'All files opened. Wait a minute or two for the analysis, then read the Problems panel.'
