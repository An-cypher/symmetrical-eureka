<# Dit script:
- download de docker zip
- pakt de zip uit
- registreert de docker service
- start de docker service
- pullt de image die we eerder publiceerden op docker
- start de container
#>

Start-Sleep -Seconds 60

$dockerUrl = "https://download.docker.com/win/static/stable/x86_64/docker-26.1.4.zip"
$dockerPath = "C:\Program Files\Docker"

# Docker zip downloaden
Invoke-WebRequest -UseBasicParsing -Uri $dockerUrl -OutFile "C:\docker.zip"

# zip uitpakken
Expand-Archive -Path "C:\docker.zip" -DestinationPath "C:\Program Files" -Force

# Voeg docker toe aan omgevingsvariabele PATH
$currentPath = [Environment]::GetEnvironmentVariable(
    "Path",
    [EnvironmentVariableTarget]::Machine
)

[Environment]::SetEnvironmentVariable(
    "Path",
    $currentPath + ";$dockerPath",
    [EnvironmentVariableTarget]::Machine
)

# registreert de docker service
& "C:\Program Files\Docker\dockerd.exe" --register-service

# start de service
Start-Service docker

Start-Sleep -Seconds 20

# haalt de zelf gemaakte image van de eigen registry op docker
& "C:\Program Files\Docker\docker.exe" pull mydocker20220611/iis-site-windows:v1.0

# runt de container
& "C:\Program Files\Docker\docker.exe" run -d -p 80:80 --name iis-site mydocker20220611/iis-site-windows:v1.0

# 
Unregister-ScheduledTask -TaskName "ContinueDockerSetup" -Confirm:$false