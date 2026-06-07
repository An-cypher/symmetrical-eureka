<#
Dit script bereidt de reboot die nodig is om Windows feature voor containers te activeren.
Concreet:
- het installeert de containers feature
- registreert een scheduled task voor setup-part2
- herstart de VM

#>


# Opzoeken setup-part2.ps1 dat door Az custom script extension werd gedownload in deploy.ps1
$scriptPath = "C:\Packages\Plugins\Microsoft.Compute.CustomScriptExtension\*\Downloads\*\setup-part2.ps1"

# Neemt het eerst gevonden bestand
$realScript = Get-ChildItem $scriptPath | Select-Object -First 1

# Gaat na of het part2 script bestaat, zoniet, stop het en gooit het een exception
if (-not $realScript) {
    throw "setup-part2.ps1 werd niet gevonden."
}

# Installeert de Windows functionaliteit voor containers. Hierna is een reboot nodig.
Install-WindowsFeature -Name Containers

# Definitie Scheduled Task, nl setup-part2 uitvoeren
$action = New-ScheduledTaskAction `
  -Execute "powershell.exe" `
  -Argument "-ExecutionPolicy Bypass -File `"$($realScript.FullName)`""

# Wanneer de taak moet uitgevoerd worden (bij opstarten)
$trigger = New-ScheduledTaskTrigger -AtStartup

# Aanmaak/registratie van de taak. Uitgevoerd als admin, onder SYSTEM account. Vermijdt problemen met gebruikerssessies.
Register-ScheduledTask `
  -TaskName "ContinueDockerSetup" `
  -Action $action `
  -Trigger $trigger `
  -RunLevel Highest `
  -User "SYSTEM" `
  -Force

# Herstarten zodat containers feature actief wordt.
Restart-Computer -Force