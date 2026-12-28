# Build Tabletop for Windows x64 using NSIS 3, without modifying a user's game data.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$makensis = (Get-Command makensis.exe -ErrorAction SilentlyContinue).Source
if (!$makensis) {
    $makensis = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'NSIS\makensis.exe'
}
if (!(Test-Path -LiteralPath $makensis)) { throw 'Install NSIS 3 and put makensis.exe on PATH.' }
$name = 'nwjs-v0.100.1-win-x64'
$sha = '57cc7f061ea1f2b4b8ac008b54b4fd7e7605e22bea8a424665cc86cf7b86443b'
$work = Join-Path ([IO.Path]::GetTempPath()) ('tabletop-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    $zip = Join-Path $PSScriptRoot "$name.zip"
    if (!(Test-Path -LiteralPath $zip)) {
        Invoke-WebRequest "https://dl.nwjs.io/v0.100.1/$name.zip" -UseBasicParsing -OutFile $zip
    }
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $sha) { throw 'NW.js ZIP checksum mismatch.' }
    Expand-Archive -LiteralPath $zip -DestinationPath $work
    Rename-Item -LiteralPath (Join-Path $work $name) -NewName 'runtime'
    $runtime = Join-Path $work 'runtime'
    Get-ChildItem -LiteralPath (Join-Path $runtime 'locales') -Filter '*.info' | Remove-Item
    Copy-Item -Path 'package.json','index.html','table.png' -Destination $runtime
    Copy-Item -Path 'Tabletop.nsi','table.ico' -Destination $work
    & $makensis (Join-Path $work 'Tabletop.nsi')
    if ($LASTEXITCODE -ne 0) { throw 'NSIS build failed.' }
    Copy-Item -LiteralPath (Join-Path $work 'Tabletop.exe') -Destination $PSScriptRoot
    Get-FileHash -LiteralPath '.\Tabletop.exe' -Algorithm SHA256
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
