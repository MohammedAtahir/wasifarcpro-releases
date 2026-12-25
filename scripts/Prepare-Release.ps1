[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^\d+\.\d+\.\d+$')]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
    [string]$AddinPath,

    [string]$OutputDirectory = (Join-Path (Split-Path -Parent $PSScriptRoot) "dist")
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$source = Get-Item -LiteralPath $AddinPath
if ($source.Extension -ine ".esriAddInX") {
    throw "Expected an ArcGIS Pro .esriAddInX package. Received: $($source.Name)"
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null

$packageName = "WasifArcGISPro-$Version.esriAddInX"
$checksumName = "WasifArcGISPro-$Version.sha256"
$packagePath = Join-Path $OutputDirectory $packageName
$checksumPath = Join-Path $OutputDirectory $checksumName

Copy-Item -LiteralPath $source.FullName -Destination $packagePath -Force

$hash = (Get-FileHash -LiteralPath $packagePath -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  $packageName" | Set-Content -LiteralPath $checksumPath -Encoding ASCII

Write-Host ""
Write-Host "Release package prepared:" -ForegroundColor Green
Write-Host "  Package : $packagePath"
Write-Host "  SHA-256 : $checksumPath"
Write-Host "  Digest  : $hash"
Write-Host ""
Write-Host "Upload both files to GitHub Release tag v$Version."
