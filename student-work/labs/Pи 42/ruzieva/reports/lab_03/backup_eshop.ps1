param([int]$RetainDays=14, [switch]$ExactFindSemantics)
$ErrorActionPreference='Stop'
$ProjectRoot=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$TaskRoot=Split-Path (Split-Path $ProjectRoot -Parent) -Parent
$BackupDir=Join-Path $TaskRoot 'work\backups'
$ResolvedBackup=[IO.Path]::GetFullPath($BackupDir)
$ExpectedBackup=[IO.Path]::GetFullPath((Join-Path $TaskRoot 'work\backups'))
if($ResolvedBackup -ne $ExpectedBackup -or !(Test-Path -LiteralPath $ResolvedBackup -PathType Container)){throw 'Invalid backup directory'}
$Credentials=Get-Content -LiteralPath (Join-Path $TaskRoot 'work\private\credentials.json') -Raw | ConvertFrom-Json
$env:PGPASSWORD=$Credentials.postgres
$Date=Get-Date -Format 'yyyyMMdd_HHmm'
$DumpFile=Join-Path $ResolvedBackup "eshop_$Date.dump"
try {
    & 'D:\dba-work\Ruzieva_DBA_20261207\tools\PostgreSQL18\bin\pg_dump.exe' -w -h 127.0.0.1 -p 55432 -U postgres -Fc -d eshop -f $DumpFile
    if($LASTEXITCODE -ne 0){throw "pg_dump exit $LASTEXITCODE"}
    if((Get-Item -LiteralPath $DumpFile).Length -eq 0){throw 'Empty dump'}
    $Now=Get-Date
    Get-ChildItem -LiteralPath $ResolvedBackup -File -Filter 'eshop_*.dump' | Where-Object { $_.Name -match '^eshop_\d{8}(?:_\d{4})?\.dump$' } | Where-Object {
        if($ExactFindSemantics){ [math]::Floor(($Now-$_.LastWriteTime).TotalDays) -gt $RetainDays }
        else { $_.LastWriteTime -lt $Now.AddDays(-$RetainDays) }
    } | ForEach-Object {
        $Candidate=[IO.Path]::GetFullPath($_.FullName)
        if([IO.Path]::GetDirectoryName($Candidate) -ne $ExpectedBackup){throw 'Unsafe cleanup target'}
        Remove-Item -LiteralPath $Candidate
    }
    Write-Output "Created $DumpFile"
    Write-Output "Retention=$RetainDays; exact_find_semantics=$ExactFindSemantics"
} finally { Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue }
