#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('dotnet', 'elixir', 'foundry', 'python', 'rust')]
    [string]$Stack
)

$ErrorActionPreference = 'Stop'

$Repo   = 'axler8r/Workbench'
$Branch = 'stable'

$projectRoot     = Get-Location
$devcontainerDir = Join-Path $projectRoot '.devcontainer'

if (Test-Path $devcontainerDir) {
    Write-Warning '.devcontainer/ already exists — files will be overwritten'
}

New-Item -ItemType Directory -Force -Path $devcontainerDir | Out-Null

$tmpZip = Join-Path ([System.IO.Path]::GetTempPath()) "$([System.IO.Path]::GetRandomFileName()).zip"
$tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())

Write-Host "Fetching $Stack template..."

try {
    Invoke-WebRequest `
        -Uri     "https://github.com/$Repo/archive/refs/heads/$Branch.zip" `
        -OutFile $tmpZip `
        -UseBasicParsing

    Expand-Archive -Path $tmpZip -DestinationPath $tmpDir -Force

    $repoRoot = Get-ChildItem -Path $tmpDir -Directory | Select-Object -First 1
    $src      = Join-Path $repoRoot.FullName "templates\$Stack"

    Copy-Item (Join-Path $src 'Dockerfile')        $devcontainerDir
    Copy-Item (Join-Path $src 'devcontainer.json') $devcontainerDir
    Copy-Item (Join-Path $src 'README.md')         $devcontainerDir
    Copy-Item (Join-Path $src 'Makefile')          $projectRoot
}
finally {
    Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
    Remove-Item -Force          $tmpZip -ErrorAction SilentlyContinue
}

Write-Host 'Done.'
Write-Host ''
Write-Host '  code .'
Write-Host '  F1 -> Dev Containers: Reopen in Container'
