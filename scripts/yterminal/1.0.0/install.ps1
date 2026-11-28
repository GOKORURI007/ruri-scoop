param(
    [Parameter(Mandatory)]
    [string] $InstallDir
)

$ErrorActionPreference = 'Stop'
$profileName = 'yterminal-s3'
$endpoint = aws configure get endpoint_url --profile $profileName
if ($LASTEXITCODE -ne 0 -or -not $endpoint) {
    throw "Configure endpoint_url in AWS CLI profile '$profileName' before installing."
}

$key = 'yterminal/1.0.0/install.ps1'
$scriptPath = Join-Path ([IO.Path]::GetTempPath()) ("yterminal-install-{0}.ps1" -f [guid]::NewGuid())
try {
    aws s3api get-object --profile $profileName --endpoint-url $endpoint --bucket apps --key $key --no-cli-pager $scriptPath | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Could not download '$key' using AWS CLI profile '$profileName'."
    }

    $expectedHash = '1d40bf7452548e92732779098e48e8bde99352262a2ca3a2cdcd0588d180ac19'
    if ((Get-FileHash -LiteralPath $scriptPath -Algorithm SHA256).Hash -ne $expectedHash) {
        throw 'The S3 installation script did not match the expected SHA-256.'
    }

    & $scriptPath -InstallDir $InstallDir
} finally {
    if (Test-Path -LiteralPath $scriptPath) {
        Remove-Item -LiteralPath $scriptPath -Force
    }
}
