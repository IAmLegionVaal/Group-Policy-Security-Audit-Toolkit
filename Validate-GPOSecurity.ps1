#requires -Version 5.1
<# Created by Dewald Pretorius. Read-only Group Policy inventory and security-state validator. #>
[CmdletBinding()]param([string]$OutputPath=(Join-Path ([Environment]::GetFolderPath('Desktop')) 'GPO_Security_Validation'))
$ErrorActionPreference='Stop';New-Item -ItemType Directory $OutputPath -Force|Out-Null;$s=Get-Date -Format yyyyMMdd_HHmmss
try{Import-Module GroupPolicy -ErrorAction Stop;$gpos=@(Get-GPO -All|Select-Object DisplayName,Id,GpoStatus,Owner,CreationTime,ModificationTime);$disabled=@($gpos|Where-Object GpoStatus -eq 'AllSettingsDisabled');$unknownOwner=@($gpos|Where-Object{-not$_.Owner});[ordered]@{Generated=(Get-Date);GpoCount=$gpos.Count;DisabledCount=$disabled.Count;UnknownOwnerCount=$unknownOwner.Count;Gpos=$gpos;Disabled=$disabled;UnknownOwner=$unknownOwner}|ConvertTo-Json -Depth 6|Set-Content (Join-Path $OutputPath "gpo_security_$s.json");if($disabled.Count-or$unknownOwner.Count){exit 1};exit 0}catch{Write-Error $_;exit 5}
