$ErrorActionPreference='Stop'
$TaskRoot=[IO.Path]::GetFullPath((Split-Path (Split-Path $PSScriptRoot -Parent) -Parent))
$WorkRoot=Join-Path $TaskRoot 'work'
$StorageRoot='D:\dba-work\Ruzieva_DBA_20261207'
if($TaskRoot -ne 'C:\Users\Honor\Documents\Codex\2026-12-07\files-mentioned-by-the-user-dba'){throw 'Unexpected workspace'}
if([IO.Path]::GetFullPath($StorageRoot) -ne 'D:\dba-work\Ruzieva_DBA_20261207'){throw 'Unexpected destination'}
New-Item -ItemType Directory -Path $StorageRoot -Force | Out-Null
foreach($Name in @('backups','wal_archive')){New-Item -ItemType Directory -Path (Join-Path $StorageRoot $Name) -Force | Out-Null}
. (Join-Path $PSScriptRoot 'Local-Environment.ps1')
$ArchiveCommand='copy /Y "%p" "D:/dba-work/Ruzieva_DBA_20261207/wal_archive/%f"'
$Sql="ALTER SYSTEM SET archive_command = '$ArchiveCommand';"
$Sql | & 'D:\PostgreSQL\18\bin\psql.exe' -X -w -v ON_ERROR_STOP=1 -d postgres
if($LASTEXITCODE -ne 0){throw 'Could not change archive destination'}
& 'D:\PostgreSQL\18\bin\psql.exe' -X -w -v ON_ERROR_STOP=1 -d postgres -c 'SELECT pg_reload_conf();'
if($LASTEXITCODE -ne 0){throw 'Reload failed'}
Start-Sleep -Seconds 2
$Effective=(& 'D:\PostgreSQL\18\bin\psql.exe' -X -w -At -d postgres -c 'SHOW archive_command;') -join ''
if($Effective -ne $ArchiveCommand){throw 'New archive destination not effective'}
$Receipt=@()
foreach($Name in @('backups','wal_archive')){
    $Source=[IO.Path]::GetFullPath((Join-Path $WorkRoot $Name))
    $Dest=[IO.Path]::GetFullPath((Join-Path $StorageRoot $Name))
    if(!$Source.StartsWith($WorkRoot+'\') -or !$Dest.StartsWith($StorageRoot+'\')){throw 'Unsafe target'}
    if((Get-Item -LiteralPath $Source).LinkType){throw 'Source already linked; inspect before running again'}
    $Files=@(Get-ChildItem -LiteralPath $Source -Recurse -File)
    foreach($File in $Files){
        $Relative=$File.FullName.Substring($Source.Length+1)
        $Target=Join-Path $Dest $Relative
        New-Item -ItemType Directory -Path (Split-Path $Target -Parent) -Force | Out-Null
        Copy-Item -LiteralPath $File.FullName -Destination $Target -Force
        if((Get-FileHash -LiteralPath $File.FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $Target -Algorithm SHA256).Hash){throw "Hash mismatch: $Relative"}
    }
    if(@(Get-ChildItem -LiteralPath $Source -Recurse -File).Count -ne $Files.Count){throw 'Source changed during copy; repeat after inspection'}
    # All source files are preserved and SHA256-verified at the checked destination.
    Remove-Item -LiteralPath $Source -Recurse -Force
    New-Item -ItemType Junction -Path $Source -Target $Dest | Out-Null
    $Receipt+=[PSCustomObject]@{SourceAlias=$Source;PhysicalPath=$Dest;Files=$Files.Count;Bytes=($Files|Measure-Object -Property Length -Sum).Sum;SHA256Verified=$true}
}
$CompressedReceipt=Get-Content -LiteralPath (Join-Path $WorkRoot 'wal_compression_receipt.json') -Raw | ConvertFrom-Json
foreach($Entry in $CompressedReceipt){
    if($Entry.file -notmatch '^[0-9A-F]{24}$'){throw 'Invalid WAL filename'}
    $Compressed=Join-Path (Join-Path $StorageRoot 'wal_archive') ($Entry.file+'.gz')
    $Expanded=Join-Path (Join-Path $StorageRoot 'wal_archive') $Entry.file
    $InputStream=[IO.File]::OpenRead($Compressed)
    $GzipStream=New-Object IO.Compression.GZipStream($InputStream,[IO.Compression.CompressionMode]::Decompress)
    $OutputStream=[IO.File]::Create($Expanded)
    try{$GzipStream.CopyTo($OutputStream)}finally{$OutputStream.Dispose();$GzipStream.Dispose();$InputStream.Dispose()}
    if((Get-FileHash -LiteralPath $Expanded -Algorithm SHA256).Hash.ToLowerInvariant() -ne $Entry.sha256){throw 'Expanded WAL hash mismatch'}
    Remove-Item -LiteralPath $Compressed -Force
}
$Receipt|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $PSScriptRoot 'verification\storage_relocation.json') -Encoding UTF8
Write-Output 'BACKUPS AND WAL RELOCATED; PGDATA remains on C. All copies verified by SHA256.'
Get-PSDrive C,D|Select-Object Name,Free
