$ErrorActionPreference='Stop'
$TaskRoot='D:\dba-work\Ruzieva_DBA_20261207'
$PgData=Join-Path $TaskRoot 'storage\review_20261209\pgdata'
$PgBin='D:\dba-work\Ruzieva_DBA_20261207\tools\PostgreSQL18\bin'
& "$PgBin\pg_isready.exe" -h 127.0.0.1 -p 55432
if($LASTEXITCODE -ne 0){
    Start-Process -FilePath "$PgBin\postgres.exe" -ArgumentList @('-D',$PgData) -WindowStyle Hidden -RedirectStandardOutput (Join-Path $TaskRoot 'work\postgres_stdout.log') -RedirectStandardError (Join-Path $TaskRoot 'work\postgres_stderr.log') | Out-Null
    for($Attempt=0;$Attempt -lt 20;$Attempt++){
        Start-Sleep -Seconds 1
        & "$PgBin\pg_isready.exe" -h 127.0.0.1 -p 55432
        if($LASTEXITCODE -eq 0){break}
    }
    if($LASTEXITCODE -ne 0){throw 'PostgreSQL did not become ready; inspect work/pgdata/log'}
}
. (Join-Path $PSScriptRoot 'Local-Environment.ps1') -User pgbouncer_admin
& "$PgBin\psql.exe" -X -w -d pgbouncer -c 'SHOW VERSION;'
if($LASTEXITCODE -ne 0){
    $PoolConfig=Join-Path $TaskRoot 'work\pgbouncer\pgbouncer.ini'
    Start-Process -FilePath 'D:\dba-work\Ruzieva_DBA_20261207\tools\PgBouncer\pgbouncer.exe' -ArgumentList @($PoolConfig) -WindowStyle Hidden | Out-Null
}
Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
Remove-Item Env:FLYWAY_PASSWORD -ErrorAction SilentlyContinue
Write-Output 'Lab start requested. Run Verify.ps1 to verify the exact instance and pool.'
