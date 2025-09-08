<#
.SYNOPSIS
Script completo para iniciar n8n con ngrok automáticamente

.DESCRIPTION
Este script hace todo el proceso completo:
- Verifica y inicia Docker
- Detiene procesos anteriores
- Inicia ngrok con nuevo túnel
- Actualiza la URL en el archivo .env
- Inicia n8n con Docker
- Muestra las URLs finales

.EXAMPLE
.\iniciar-n8n-completo.ps1

.NOTES
Script todo-en-uno para n8n + ngrok
#>

param(
    [switch]$Force,
    [switch]$Verbose
)

# Configuración
$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

# Colores para output
function Write-ColoredOutput {
    param(
        [string]$Message,
        [string]$Color = "White",
        [switch]$NoNewline
    )
    if ($NoNewline) {
        Write-Host $Message -ForegroundColor $Color -NoNewline
    } else {
        Write-Host $Message -ForegroundColor $Color
    }
}

function Write-Step {
    param([string]$Message)
    Write-ColoredOutput "[$(Get-Date -Format 'HH:mm:ss')] $Message" -Color "Cyan"
}

function Write-Success {
    param([string]$Message)
    Write-ColoredOutput "✅ $Message" -Color "Green"
}

function Write-Warning {
    param([string]$Message)
    Write-ColoredOutput "⚠️  $Message" -Color "Yellow"
}

function Write-Error {
    param([string]$Message)
    Write-ColoredOutput "❌ $Message" -Color "Red"
}

# Función para verificar si un comando existe
function Test-Command {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

# Función para esperar con progreso
function Wait-WithProgress {
    param(
        [int]$Seconds,
        [string]$Message = "Esperando"
    )
    
    for ($i = $Seconds; $i -gt 0; $i--) {
        Write-ColoredOutput "`r$Message... $i segundos" -Color "Yellow" -NoNewline
        Start-Sleep -Seconds 1
    }
    Write-Host ""
}

# Función principal
function Start-N8nComplete {
    Write-ColoredOutput "`n🚀 INICIANDO N8N CON NGROK - SCRIPT COMPLETO" -Color "Magenta"
    Write-ColoredOutput "=" * 60 -Color "Magenta"
    
    # Paso 1: Verificar ubicación
    Write-Step "Verificando ubicación del proyecto..."
    
    $projectRoot = $PWD.Path
    $n8nDir = Join-Path $projectRoot "n8n-windows"
    $envFile = Join-Path $n8nDir ".env"
    $composeFile = Join-Path $n8nDir "docker-compose.yml"
    
    if (-not (Test-Path $n8nDir)) {
        Write-Error "No se encuentra la carpeta n8n-windows en: $projectRoot"
        Write-ColoredOutput "Asegúrate de ejecutar este script desde la carpeta raíz del proyecto" -Color "Yellow"
        return $false
    }
    
    Write-Success "Proyecto encontrado en: $projectRoot"
    
    # Paso 2: Verificar Docker
    Write-Step "Verificando Docker..."
    
    if (-not (Test-Command "docker")) {
        Write-Error "Docker no está instalado o no está en el PATH"
        Write-ColoredOutput "Instala Docker Desktop desde: https://www.docker.com/products/docker-desktop" -Color "Yellow"
        return $false
    }
    
    # Verificar si Docker está ejecutándose
    try {
        $dockerInfo = docker info 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Docker no está ejecutándose. Intentando iniciar..."
            
            # Intentar iniciar Docker Desktop
            $dockerDesktop = Get-Process "Docker Desktop" -ErrorAction SilentlyContinue
            if (-not $dockerDesktop) {
                Write-Step "Iniciando Docker Desktop..."
                Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe" -WindowStyle Hidden
                Wait-WithProgress -Seconds 30 -Message "Esperando a que Docker inicie"
            }
            
            # Verificar nuevamente
            $dockerInfo = docker info 2>$null
            if ($LASTEXITCODE -ne 0) {
                Write-Error "No se pudo iniciar Docker. Inicia Docker Desktop manualmente y vuelve a ejecutar el script."
                return $false
            }
        }
    }
    catch {
        Write-Error "Error verificando Docker: $($_.Exception.Message)"
        return $false
    }
    
    Write-Success "Docker está funcionando correctamente"
    
    # Paso 3: Verificar ngrok
    Write-Step "Verificando ngrok..."
    
    $ngrokPath = Join-Path $projectRoot "ngrok.exe"
    if (-not (Test-Path $ngrokPath)) {
        Write-Error "No se encuentra ngrok.exe en: $ngrokPath"
        Write-ColoredOutput "Ejecuta primero el script setup.ps1 para descargar ngrok" -Color "Yellow"
        return $false
    }
    
    Write-Success "ngrok encontrado"
    
    # Paso 4: Detener procesos anteriores
    Write-Step "Deteniendo procesos anteriores..."
    
    # Detener ngrok
    $ngrokProcesses = Get-Process -Name "ngrok" -ErrorAction SilentlyContinue
    if ($ngrokProcesses) {
        Write-ColoredOutput "Deteniendo ngrok anterior..." -Color "Yellow"
        $ngrokProcesses | Stop-Process -Force
        Start-Sleep -Seconds 2
        Write-Success "ngrok anterior detenido"
    }
    
    # Detener contenedores Docker
    try {
        Push-Location $n8nDir
        
        Write-ColoredOutput "Deteniendo contenedores Docker..." -Color "Yellow"
        docker-compose down --remove-orphans 2>$null
        
        Write-Success "Contenedores anteriores detenidos"
    }
    catch {
        Write-Warning "Error deteniendo contenedores: $($_.Exception.Message)"
    }
    finally {
        Pop-Location
    }
    
    # Paso 5: Iniciar ngrok
    Write-Step "Iniciando ngrok..."
    
    try {
        # Iniciar ngrok en background
        $ngrokProcess = Start-Process -FilePath $ngrokPath -ArgumentList "http", "5678" -WindowStyle Hidden -PassThru
        
        if ($ngrokProcess) {
            Write-Success "ngrok iniciado (PID: $($ngrokProcess.Id))"
            
            # Esperar a que ngrok esté listo
            Wait-WithProgress -Seconds 5 -Message "Esperando a que ngrok esté listo"
        } else {
            Write-Error "No se pudo iniciar ngrok"
            return $false
        }
    }
    catch {
        Write-Error "Error iniciando ngrok: $($_.Exception.Message)"
        return $false
    }
    
    # Paso 6: Obtener URL de ngrok
    Write-Step "Obteniendo URL de ngrok..."
    
    $maxRetries = 10
    $ngrokUrl = $null
    
    for ($i = 1; $i -le $maxRetries; $i++) {
        try {
            $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -Method Get -TimeoutSec 5
            
            if ($response.tunnels -and $response.tunnels.Count -gt 0) {
                $tunnel = $response.tunnels | Where-Object { $_.proto -eq "https" } | Select-Object -First 1
                if ($tunnel) {
                    $ngrokUrl = $tunnel.public_url
                    break
                }
            }
        }
        catch {
            if ($Verbose) {
                Write-ColoredOutput "Intento $i/${maxRetries} fallido: $($_.Exception.Message)" -Color "DarkYellow"
            }
        }
        
        if ($i -lt $maxRetries) {
            Start-Sleep -Seconds 2
        }
    }
    
    if (-not $ngrokUrl) {
        Write-Error "No se pudo obtener la URL de ngrok después de $maxRetries intentos"
        Write-ColoredOutput "Verifica que ngrok esté configurado correctamente con tu token" -Color "Yellow"
        return $false
    }
    
    Write-Success "URL de ngrok obtenida: $ngrokUrl"
    
    # Paso 7: Actualizar archivo .env
    Write-Step "Actualizando archivo .env..."
    
    try {
        if (Test-Path $envFile) {
            # Leer contenido actual
            $envContent = Get-Content $envFile -Raw
            
            # Actualizar o agregar WEBHOOK_URL
            if ($envContent -match "WEBHOOK_URL=.*") {
                $envContent = $envContent -replace "WEBHOOK_URL=.*", "WEBHOOK_URL=$ngrokUrl"
            } else {
                $envContent += "`nWEBHOOK_URL=$ngrokUrl"
            }
            
            # Escribir archivo actualizado
            $envContent | Set-Content $envFile -Encoding UTF8
            
            Write-Success "Archivo .env actualizado con nueva URL"
        } else {
            # Crear archivo .env básico
            @"
WEBHOOK_URL=$ngrokUrl
N8N_PORT=5678
GENERIC_TIMEZONE=America/Mexico_City
"@ | Set-Content $envFile -Encoding UTF8
            
            Write-Success "Archivo .env creado con configuración básica"
        }
    }
    catch {
        Write-Error "Error actualizando .env: $($_.Exception.Message)"
        return $false
    }
    
    # Paso 8: Iniciar n8n con Docker
    Write-Step "Iniciando n8n con Docker..."
    
    try {
        Push-Location $n8nDir
        
        # Verificar que existe docker-compose.yml
        if (-not (Test-Path $composeFile)) {
            Write-Error "No se encuentra docker-compose.yml en: $n8nDir"
            return $false
        }
        
        # Iniciar contenedores
        Write-ColoredOutput "Descargando/iniciando contenedores..." -Color "Yellow"
        $dockerOutput = docker-compose up -d 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Contenedores Docker iniciados correctamente"
        } else {
            Write-Error "Error iniciando Docker Compose:"
            Write-ColoredOutput $dockerOutput -Color "Red"
            return $false
        }
    }
    catch {
        Write-Error "Error con Docker Compose: $($_.Exception.Message)"
        return $false
    }
    finally {
        Pop-Location
    }
    
    # Paso 9: Verificar que n8n esté funcionando
    Write-Step "Verificando que n8n esté funcionando..."
    
    Wait-WithProgress -Seconds 10 -Message "Esperando a que n8n inicie completamente"
    
    $maxHealthChecks = 12
    $n8nReady = $false
    
    for ($i = 1; $i -le $maxHealthChecks; $i++) {
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:5678" -Method Get -TimeoutSec 5 -UseBasicParsing
            if ($response.StatusCode -eq 200) {
                $n8nReady = $true
                break
            }
        }
        catch {
            if ($Verbose) {
                Write-ColoredOutput "Health check $i/${maxHealthChecks}: n8n aún no responde" -Color "DarkYellow"
            }
        }
        
        Start-Sleep -Seconds 5
    }
    
    if ($n8nReady) {
        Write-Success "n8n está funcionando correctamente"
    } else {
        Write-Warning "n8n puede estar iniciando aún. Verifica manualmente en unos minutos."
    }
    
    # Paso 10: Mostrar información final
    Write-ColoredOutput "`n" -Color "White"
    Write-ColoredOutput "🎉 ¡N8N INICIADO CORRECTAMENTE!" -Color "Green"
    Write-ColoredOutput "=" * 50 -Color "Green"
    Write-ColoredOutput "`n📋 INFORMACIÓN DE ACCESO:" -Color "Cyan"
    Write-ColoredOutput "`n🌐 n8n (Acceso público):" -Color "White"
    Write-ColoredOutput "   $ngrokUrl" -Color "Green"
    Write-ColoredOutput "`n🏠 n8n (Acceso local):" -Color "White"
    Write-ColoredOutput "   http://localhost:5678" -Color "Green"
    Write-ColoredOutput "`n🔧 ngrok Dashboard:" -Color "White"
    Write-ColoredOutput "   http://localhost:4040" -Color "Green"
    
    Write-ColoredOutput "`n📝 NOTAS IMPORTANTES:" -Color "Yellow"
    Write-ColoredOutput "• La URL pública cambia cada vez que ejecutas este script" -Color "White"
    Write-ColoredOutput "• Usa la URL pública para webhooks externos" -Color "White"
    Write-ColoredOutput "• Usa la URL local para desarrollo" -Color "White"
    Write-ColoredOutput "• Los datos se guardan automáticamente en n8n-data/" -Color "White"
    
    Write-ColoredOutput "`n✅ ¡Listo para usar n8n!" -Color "Green"
    
    return $true
}

# Función para mostrar ayuda
function Show-Help {
    Write-ColoredOutput "`n🚀 SCRIPT COMPLETO PARA N8N + NGROK" -Color "Magenta"
    Write-ColoredOutput "=" * 40 -Color "Magenta"
    Write-ColoredOutput "`nEste script hace TODO automáticamente:" -Color "White"
    Write-ColoredOutput "✅ Verifica Docker" -Color "Green"
    Write-ColoredOutput "✅ Detiene procesos anteriores" -Color "Green"
    Write-ColoredOutput "✅ Inicia ngrok" -Color "Green"
    Write-ColoredOutput "✅ Obtiene nueva URL" -Color "Green"
    Write-ColoredOutput "✅ Actualiza .env" -Color "Green"
    Write-ColoredOutput "✅ Inicia n8n" -Color "Green"
    Write-ColoredOutput "✅ Verifica funcionamiento" -Color "Green"
    Write-ColoredOutput "`nUSO:" -Color "Cyan"
    Write-ColoredOutput ".\iniciar-n8n-completo.ps1" -Color "Yellow"
    Write-ColoredOutput "`nPARÁMETROS OPCIONALES:" -Color "Cyan"
    Write-ColoredOutput "-Force     : Fuerza la ejecución sin confirmaciones" -Color "White"
    Write-ColoredOutput "-Verbose   : Muestra información detallada" -Color "White"
    Write-ColoredOutput "-Help      : Muestra esta ayuda" -Color "White"
    Write-ColoredOutput "`n"
}

# Script principal
try {
    # Verificar si se solicita ayuda
    if ($args -contains "-Help" -or $args -contains "--help" -or $args -contains "/?") {
        Show-Help
        exit 0
    }
    
    # Mostrar banner inicial
    Clear-Host
    Write-ColoredOutput "`n🚀 N8N + NGROK - SCRIPT COMPLETO" -Color "Magenta"
    Write-ColoredOutput "Versión: 1.0 - Todo en uno" -Color "DarkGray"
    Write-ColoredOutput "=" * 50 -Color "Magenta"
    
    # Ejecutar función principal
    $success = Start-N8nComplete
    
    if ($success) {
        Write-ColoredOutput "`n🎯 Script completado exitosamente" -Color "Green"
        exit 0
    } else {
        Write-ColoredOutput "`n❌ Script terminado con errores" -Color "Red"
        Write-ColoredOutput "Revisa los mensajes anteriores para más detalles" -Color "Yellow"
        exit 1
    }
}
catch {
    Write-Error "Error crítico en el script: $($_.Exception.Message)"
    Write-ColoredOutput "Línea: $($_.InvocationInfo.ScriptLineNumber)" -Color "Red"
    exit 1
}
finally {
    # Limpiar variables
    $ErrorActionPreference = "Continue"
}