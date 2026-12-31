# The hosted shell bootstraps the job-local, checksum-pinned runtime.
$ErrorActionPreference = 'Stop'
$version = '7.7.0'
if ($PSVersionTable.PSVersion.ToString() -eq $version) {
    $directory = $PSHOME
} else {
    $root = New-Item -ItemType Directory -Path (Join-Path $env:RUNNER_TEMP ([guid]::NewGuid().ToString('N')))
    $archive = Join-Path $root.FullName 'pwsh.zip'
    $directory = Join-Path $root.FullName 'pwsh'
    Invoke-WebRequest -Uri "https://github.com/PowerShell/PowerShell/releases/download/v$version/PowerShell-$version-win-x64.zip" -OutFile $archive
    if ((Get-FileHash -LiteralPath $archive).Hash -ne '7c74e03b20a75b59715847439d046a6214b1863ee79b187872980f139bb4a05f') {
        throw 'Unexpected PowerShell archive digest.'
    }
    Expand-Archive -LiteralPath $archive -DestinationPath $directory
}
$executable = Join-Path $directory 'pwsh.exe'
if (!(Test-Path -LiteralPath (Join-Path $directory 'LICENSE.txt') -PathType Leaf)) { throw 'Missing PowerShell license.' }
$actual = & $executable -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()'
if ($LASTEXITCODE -ne 0 -or $actual -cne $version) { throw 'Unexpected PowerShell runtime.' }
$directory | Out-File -LiteralPath $env:GITHUB_PATH -Encoding utf8 -Append
"CI_PWSH=$executable" | Out-File -LiteralPath $env:GITHUB_ENV -Encoding utf8 -Append
Write-Host "Selected PowerShell $actual at $executable"
