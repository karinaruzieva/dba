param([ValidateSet('postgres','analyst_ivanova','app_backend','analyst_petrov','repl_user','pgbouncer_admin')][string]$User='postgres')
$TaskRoot='D:\dba-work\Ruzieva_DBA_20261207'
$PrivateFile=Join-Path $TaskRoot 'work\private\credentials.json'
if(!(Test-Path -LiteralPath $PrivateFile)){throw 'Private credentials are local to the original task folder; use a secure local password source on another machine.'}
$LocalCredentials=Get-Content -LiteralPath $PrivateFile -Raw | ConvertFrom-Json
$env:PGHOST='127.0.0.1'
$env:PGPORT=if($User -eq 'pgbouncer_admin'){'6432'}else{'55432'}
$env:PGUSER=$User
$env:PGPASSWORD=$LocalCredentials.$User
$env:PGCLIENTENCODING='UTF8'
$env:LANG='C'
$env:LC_ALL='C'
$env:PGCONNECT_TIMEOUT='5'
$env:FLYWAY_PASSWORD=$LocalCredentials.postgres
$env:PATH='D:\dba-work\Ruzieva_DBA_20261207\tools\PostgreSQL18\bin;D:\dba-work\Ruzieva_DBA_20261207\tools\Flyway\flyway-10.22.0;'+$env:PATH
Write-Output "Local environment loaded: user=$User, port=$env:PGPORT. Secrets not printed."
