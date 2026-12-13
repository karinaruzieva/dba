$ErrorActionPreference='Stop'
$TaskRoot=[IO.Path]::GetFullPath((Split-Path (Split-Path $PSScriptRoot -Parent) -Parent))
$Source=Join-Path $TaskRoot 'work'
$Target='D:\dba-work\Ruzieva_DBA_20261207'
if($TaskRoot -ne 'C:\Users\Honor\Documents\Codex\2026-12-07\files-mentioned-by-the-user-dba' -or [IO.Path]::GetFullPath($Target) -ne 'D:\dba-work\Ruzieva_DBA_20261207'){throw 'Unexpected path'}
# Preserve all current permissions; add only the existing workspace sandbox identities.
$SourceAcl=Get-Acl -LiteralPath $Source
$TargetAcl=Get-Acl -LiteralPath $Target
$Added=0
foreach($Entry in $SourceAcl.Access){
    try{$Sid=$Entry.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value}catch{continue}
    if($Sid -notmatch '^S-1-5-21-' -or $Entry.IdentityReference.Value -notmatch '^S-1-5-21-'){continue}
    if($Entry.AccessControlType -ne 'Allow'){continue}
    $Identity=New-Object Security.Principal.SecurityIdentifier($Sid)
    $Rule=New-Object Security.AccessControl.FileSystemAccessRule($Identity,'Modify','ContainerInherit,ObjectInherit','None','Allow')
    $TargetAcl.AddAccessRule($Rule)
    $Added++
}
if($Added -lt 1){throw 'No existing workspace sandbox SID found'}
Set-Acl -LiteralPath $Target -AclObject $TargetAcl
Write-Output "STORAGE ACCESS UPDATED: $Added existing workspace sandbox identities added; ownership and other permissions preserved."
