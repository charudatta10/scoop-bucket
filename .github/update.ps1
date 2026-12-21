param(
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*$')][string]$Owner,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*$')][string]$Repo,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$app = $Repo.ToLowerInvariant()
$path = "bucket/$app.json"
$homepage = "https://github.com/$Owner/$Repo"
$api = "https://api.github.com/repos/$Owner/$Repo"
if (Test-Path $path) {
    $manifest = Get-Content $path -Raw | ConvertFrom-Json -AsHashtable
    if ($manifest.homepage -ne $homepage) { throw 'Existing manifest belongs to another repository' }
} else {
    $info = Invoke-RestMethod $api
    $manifest = [ordered]@{
        description = $info.description ?? $Repo
        homepage = $homepage
        license = $info.license.spdx_id ?? 'Unknown'
    }
}
$release = Invoke-RestMethod "$api/releases/latest"
$tag = $release.tag_name
if ($tag -notmatch '^v?[0-9]+(\.[0-9]+)*$') { throw "Unsupported version $tag" }
$version = $tag -replace '^v',''
$assets = @($release.assets | Where-Object {
    $_.name -match '(windows|win64|win[-_])' -and $_.name -match '(win64|x64|amd64|x86_64)' -and
    $_.name -match '\.zip$' -and $_.name -notmatch 'arm64|aarch64|symbols|debug'
})
if ($assets.Count -ne 1) { throw 'Expected exactly one Windows x64 ZIP' }
$asset = $assets[0]
$url = $asset.browser_download_url
$temp = New-TemporaryFile
try {
    Invoke-WebRequest $url -OutFile $temp.FullName
    $hash = 'sha256:' + (Get-FileHash $temp.FullName).Hash.ToLowerInvariant()
    if ($asset.digest -and $hash -ne $asset.digest) { throw 'Release digest mismatch' }
    $zip = [IO.Compression.ZipFile]::OpenRead($temp.FullName)
    try {
        $exe = @($zip.Entries.FullName | Where-Object { $_ -match '^[a-zA-Z0-9._-]+\.exe$' })
        if ($exe.Count -ne 1) { throw 'Expected one executable at the ZIP root' }
    } finally { $zip.Dispose() }
} finally { Remove-Item -LiteralPath $temp.FullName }
$manifest.version = $version
$manifest.bin = $exe[0]
$manifest.architecture = @{'64bit' = [ordered]@{url=$url; hash=$hash}}
$manifest.checkver = @{github=$homepage}
$template = $url.Replace("/download/$tag/", '/download/' + $tag.Replace($version,'$version') + '/')
$template = $template.Replace('/' + $asset.name, '/' + $asset.name.Replace($version,'$version'))
$manifest.autoupdate = @{architecture=@{'64bit'=@{url=$template}}}
if ($template.Replace('$version',$version) -cne $url) { throw 'Invalid update template' }
Write-Host "$app $version $($manifest.bin) $hash"
if (!$CheckOnly) { $manifest | ConvertTo-Json -Depth 10 | Set-Content $path }
