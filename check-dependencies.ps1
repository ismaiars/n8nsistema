# ========================================
# 🔍 n8n Workspace - Verificador de Dependencias
# ========================================
# Script para verificar que todas las dependencias estén correctamente instaladas
# Autor: n8n-workspace
# Versión: 1.0
# ========================================

param(
    [switch]$Detailed = $false,
    [switch]$Fix = $false
)

# Configuración de colores
$Host.UI.RawUI.WindowTitle = "n8n Workspace - Dependency Checker"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Write-Header {
    param([string]$Message)
    Write-ColorOutput "\n🔍 $Message" "Cyan"
    Write-ColorOutput ("=" * ($Message.Length + 3)) "Cyan"
}

function Write-Success {
    param([string]$Message)
    Write-ColorOutput "✅ $Message" "Green"
}

function Write-Warning {
    param([string]$Message)
    Write-ColorOutput "⚠️  $Message" "Yellow"
}

function Write-Error-Custom {
    param([string]$Message)
    Write-ColorOutput "❌ $Message" "Red"
}

function Write-Info {
    param([string]$Message)
    Write-ColorOutput "ℹ️  $Message" "Blue"
}

function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-PowerShellVersion {
    Write-Header "Verificando PowerShell"
    
    $version = $PSVersionTable.PSVersion
    Write-Info "Versión de PowerShell: $version"
    
    if ($version.Major -ge 5) {
        Write-Success "PowerShell versión compatible encontrada"
        return $true
    } else {
        Write-Error-Custom "PowerShell versión $version no es compatible (se requiere 5.0+)"
        return $false
    }
}

function Test-DockerInstallation {
    Write-Header "Verificando Docker"
    
    try {
        $dockerVersion = docker --version 2>$null
        if ($dockerVersion) {
            Write-Success "Docker encontrado: $dockerVersion"
            
            # Verificar si Docker está ejecutándose
            try {
                $dockerInfo = docker info 2>$null
                Write-Success "Docker está ejecutándose correctamente"
                
                if ($Detailed) {
                    Write-Info "Información de Docker:"
                    docker info --format "table {{.ServerVersion}}\t{{.OSType}}\t{{.Architecture}}" 2>$null
                }
                
                return $true
            } catch {
                Write-Warning "Docker está instalado pero no está ejecutándose"
                Write-Info "Intenta iniciar Docker Desktop manualmente"
                return $false
            }
        }
    } catch {
        Write-Error-Custom "Docker no está instalado o no está en el PATH"
        Write-Info "Descarga Docker Desktop desde: https://www.docker.com/products/docker-desktop/"
        return $false
    }
}

function Test-NgrokInstallation {
    Write-Header "Verificando ngrok"
    
    $ngrokPath = Join-Path $PWD "ngrok.exe"
    
    if (Test-Path $ngrokPath) {
        Write-Success "ngrok.exe encontrado en el directorio del proyecto"
        
        try {
            $ngrokVersion = & $ngrokPath version 2>$null
            Write-Info "Versión de ngrok: $ngrokVersion"
            
            # Verificar si ngrok está autenticado
            try {
                $configPath = Join-Path $env:USERPROFILE ".ngrok2\ngrok.yml"
                if (Test-Path $configPath) {
                    Write-Success "ngrok está configurado con authtoken"
                } else {
                    Write-Warning "ngrok no tiene authtoken configurado"
                    Write-Info "Configura tu token con: .\ngrok.exe authtoken TU_TOKEN"
                }
            } catch {
                Write-Warning "No se pudo verificar la configuración de ngrok"
            }
            
            return $true
        } catch {
            Write-Error-Custom "ngrok.exe existe pero no es ejecutable"
            return $false
        }
    } else {
        Write-Error-Custom "ngrok.exe no encontrado en el directorio del proyecto"
        Write-Info "Ejecuta el script setup.ps1 para descargarlo automáticamente"
        Write-Info "O descárgalo manualmente desde: https://ngrok.com/download"
        return $false
    }
}

function Test-ProjectStructure {
    Write-Header "Verificando Estructura del Proyecto"
    
    $requiredFiles = @{
        "README.md" = "Documentación principal"
        "setup.ps1" = "Script de instalación"
        "n8n-windows/docker-compose.yml" = "Configuración de Docker"
        "n8n-windows/Dockerfile" = "Imagen de Docker personalizada"
        "n8n-windows/.env.example" = "Plantilla de variables de entorno"
        "n8n-windows/restart-ngrok-and-update.ps1" = "Script principal de inicio"
    }
    
    $allFilesExist = $true
    
    foreach ($file in $requiredFiles.Keys) {
        $filePath = Join-Path $PWD $file
        $description = $requiredFiles[$file]
        
        if (Test-Path $filePath) {
            Write-Success "$file - $description"
        } else {
            Write-Error-Custom "$file - FALTANTE - $description"
            $allFilesExist = $false
        }
    }
    
    # Verificar directorio de datos
    $dataDir = Join-Path $PWD "n8n-windows\n8n-data"
    if (Test-Path $dataDir) {
        Write-Success "Directorio de datos n8n-data existe"
        
        if ($Detailed) {
            $dbPath = Join-Path $dataDir "database.sqlite"
            if (Test-Path $dbPath) {
                $dbSize = (Get-Item $dbPath).Length
                Write-Info "Base de datos: $([math]::Round($dbSize/1KB, 2)) KB"
            }
        }
    } else {
        Write-Warning "Directorio n8n-data no existe (se creará automáticamente)"
    }
    
    return $allFilesExist
}

function Test-EnvironmentFile {
    Write-Header "Verificando Archivo de Configuración"
    
    $envPath = Join-Path $PWD "n8n-windows\.env"
    $envExamplePath = Join-Path $PWD "n8n-windows\.env.example"
    
    if (Test-Path $envPath) {
        Write-Success "Archivo .env existe"
        
        if ($Detailed) {
            try {
                $envContent = Get-Content $envPath -ErrorAction SilentlyContinue
                $webhookLine = $envContent | Where-Object { $_ -like "WEBHOOK_URL=*" }
                
                if ($webhookLine) {
                    $webhookUrl = $webhookLine.Split('=')[1]
                    Write-Info "URL de webhook configurada: $webhookUrl"
                } else {
                    Write-Warning "WEBHOOK_URL no encontrada en .env"
                }
            } catch {
                Write-Warning "No se pudo leer el contenido del archivo .env"
            }
        }
        
        return $true
    } else {
        Write-Warning "Archivo .env no existe"
        
        if (Test-Path $envExamplePath) {
            Write-Info "Archivo .env.example disponible como plantilla"
            
            if ($Fix) {
                try {
                    Copy-Item $envExamplePath $envPath
                    Write-Success "Archivo .env creado desde plantilla"
                    return $true
                } catch {
                    Write-Error-Custom "Error creando archivo .env: $($_.Exception.Message)"
                    return $false
                }
            } else {
                Write-Info "Usa -Fix para crear automáticamente desde la plantilla"
            }
        } else {
            Write-Error-Custom "Archivo .env.example tampoco existe"
        }
        
        return $false
    }
}

function Test-NetworkConnectivity {
    Write-Header "Verificando Conectividad de Red"
    
    $testUrls = @(
        @{ Url = "https://www.google.com"; Description = "Conectividad general a Internet" },
        @{ Url = "https://hub.docker.com"; Description = "Docker Hub" },
        @{ Url = "https://api.ngrok.com"; Description = "Servicio ngrok" }
    )
    
    $allConnected = $true
    
    foreach ($test in $testUrls) {
        try {
            $response = Invoke-WebRequest -Uri $test.Url -Method Head -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
            Write-Success "$($test.Description) - Conectado"
        } catch {
            Write-Warning "$($test.Description) - No accesible"
            $allConnected = $false
        }
    }
    
    return $allConnected
}

function Test-PortAvailability {
    Write-Header "Verificando Puertos"
    
    $ports = @(
        @{ Port = 5678; Description = "Puerto de n8n" },
        @{ Port = 4040; Description = "Puerto de ngrok (interfaz web)" }
    )
    
    $allPortsAvailable = $true
    
    foreach ($portTest in $ports) {
        try {
            $connection = Test-NetConnection -ComputerName "localhost" -Port $portTest.Port -WarningAction SilentlyContinue
            
            if ($connection.TcpTestSucceeded) {
                Write-Warning "$($portTest.Description) (puerto $($portTest.Port)) - EN USO"
                
                if ($Detailed) {
                    try {
                        $process = Get-NetTCPConnection -LocalPort $portTest.Port -ErrorAction SilentlyContinue | Select-Object -First 1
                        if ($process) {
                            $processInfo = Get-Process -Id $process.OwningProcess -ErrorAction SilentlyContinue
                            Write-Info "Usado por: $($processInfo.ProcessName) (PID: $($process.OwningProcess))"
                        }
                    } catch {
                        Write-Info "No se pudo identificar el proceso que usa el puerto"
                    }
                }
                
                $allPortsAvailable = $false
            } else {
                Write-Success "$($portTest.Description) (puerto $($portTest.Port)) - DISPONIBLE"
            }
        } catch {
            Write-Success "$($portTest.Description) (puerto $($portTest.Port)) - DISPONIBLE"
        }
    }
    
    return $allPortsAvailable
}

function Show-Summary {
    param(
        [bool]$PowerShellOk,
        [bool]$DockerOk,
        [bool]$NgrokOk,
        [bool]$StructureOk,
        [bool]$EnvOk,
        [bool]$NetworkOk,
        [bool]$PortsOk
    )
    
    Write-Header "Resumen de Verificación"
    
    $checks = @(
        @{ Name = "PowerShell"; Status = $PowerShellOk },
        @{ Name = "Docker"; Status = $DockerOk },
        @{ Name = "ngrok"; Status = $NgrokOk },
        @{ Name = "Estructura del Proyecto"; Status = $StructureOk },
        @{ Name = "Archivo de Configuración"; Status = $EnvOk },
        @{ Name = "Conectividad de Red"; Status = $NetworkOk },
        @{ Name = "Disponibilidad de Puertos"; Status = $PortsOk }
    )
    
    $passedChecks = 0
    $totalChecks = $checks.Count
    
    foreach ($check in $checks) {
        if ($check.Status) {
            Write-Success "$($check.Name)"
            $passedChecks++
        } else {
            Write-Error-Custom "$($check.Name)"
        }
    }
    
    Write-ColorOutput "" "White"
    
    if ($passedChecks -eq $totalChecks) {
        Write-ColorOutput "🎉 ¡Todas las verificaciones pasaron! ($passedChecks/$totalChecks)" "Green"
        Write-ColorOutput "Tu entorno está listo para ejecutar n8n." "Green"
        Write-ColorOutput "" "White"
        Write-ColorOutput "🚀 Próximos pasos:" "Cyan"
        Write-ColorOutput "1. cd n8n-windows" "White"
        Write-ColorOutput "2. .\restart-ngrok-and-update.ps1" "White"
    } else {
        Write-ColorOutput "⚠️  Verificaciones completadas: $passedChecks/$totalChecks" "Yellow"
        Write-ColorOutput "Revisa los errores arriba y corrígelos antes de continuar." "Yellow"
        
        if (-not $DockerOk) {
            Write-ColorOutput "" "White"
            Write-ColorOutput "💡 Para instalar Docker:" "Cyan"
            Write-ColorOutput "1. Ve a https://www.docker.com/products/docker-desktop/" "White"
            Write-ColorOutput "2. Descarga e instala Docker Desktop" "White"
            Write-ColorOutput "3. Reinicia tu computadora" "White"
        }
        
        if (-not $NgrokOk) {
            Write-ColorOutput "" "White"
            Write-ColorOutput "💡 Para configurar ngrok:" "Cyan"
            Write-ColorOutput "1. Ejecuta: .\setup.ps1 -NgrokToken 'tu-token'" "White"
            Write-ColorOutput "2. O descarga manualmente desde https://ngrok.com/download" "White"
        }
    }
    
    Write-ColorOutput "" "White"
}

# ========================================
# SCRIPT PRINCIPAL
# ========================================

Write-ColorOutput "" "White"
Write-ColorOutput "🔍 n8n Workspace - Verificador de Dependencias" "Cyan"
Write-ColorOutput "================================================" "Cyan"
Write-ColorOutput "" "White"

if (Test-Administrator) {
    Write-Info "Ejecutándose como Administrador"
} else {
    Write-Info "Ejecutándose como usuario normal"
}

if ($Detailed) {
    Write-Info "Modo detallado activado"
}

if ($Fix) {
    Write-Info "Modo de corrección automática activado"
}

Write-ColorOutput "" "White"

# Ejecutar todas las verificaciones
$powershellOk = Test-PowerShellVersion
$dockerOk = Test-DockerInstallation
$ngrokOk = Test-NgrokInstallation
$structureOk = Test-ProjectStructure
$envOk = Test-EnvironmentFile
$networkOk = Test-NetworkConnectivity
$portsOk = Test-PortAvailability

# Mostrar resumen
Show-Summary -PowerShellOk $powershellOk -DockerOk $dockerOk -NgrokOk $ngrokOk -StructureOk $structureOk -EnvOk $envOk -NetworkOk $networkOk -PortsOk $portsOk

# Código de salida
if ($powershellOk -and $dockerOk -and $ngrokOk -and $structureOk -and $envOk) {
    exit 0
} else {
    exit 1
}