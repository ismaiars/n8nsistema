# ========================================
# 🚀 n8n Workspace - Script de Instalación Automática
# ========================================
# Este script configura automáticamente todo el entorno de n8n
# Autor: n8n-workspace
# Versión: 1.0
# ========================================

param(
    [string]$NgrokToken = "",
    [switch]$SkipNgrokDownload = $false,
    [switch]$Force = $false
)

# Configuración de colores para output
$Host.UI.RawUI.WindowTitle = "n8n Workspace Setup"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Write-Step {
    param([string]$Message)
    Write-ColorOutput "\n🔧 $Message" "Cyan"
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

function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-DockerInstalled {
    try {
        $dockerVersion = docker --version 2>$null
        if ($dockerVersion) {
            Write-Success "Docker encontrado: $dockerVersion"
            return $true
        }
    } catch {
        return $false
    }
    return $false
}

function Test-DockerRunning {
    try {
        docker ps 2>$null | Out-Null
        return $true
    } catch {
        return $false
    }
}

function Download-Ngrok {
    if ($SkipNgrokDownload) {
        Write-Warning "Saltando descarga de ngrok (parámetro -SkipNgrokDownload)"
        return
    }

    $ngrokPath = Join-Path $PWD "ngrok.exe"
    
    if ((Test-Path $ngrokPath) -and -not $Force) {
        Write-Success "ngrok.exe ya existe en el directorio"
        return
    }

    Write-Step "Descargando ngrok..."
    
    try {
        $ngrokUrl = "https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-windows-amd64.zip"
        $zipPath = Join-Path $PWD "ngrok.zip"
        
        Write-ColorOutput "Descargando desde: $ngrokUrl" "Gray"
        Invoke-WebRequest -Uri $ngrokUrl -OutFile $zipPath -UseBasicParsing
        
        Write-ColorOutput "Extrayendo ngrok..." "Gray"
        Expand-Archive -Path $zipPath -DestinationPath $PWD -Force
        
        Remove-Item $zipPath -Force
        
        if (Test-Path $ngrokPath) {
            Write-Success "ngrok descargado correctamente"
        } else {
            throw "No se pudo extraer ngrok.exe"
        }
    } catch {
        Write-Error-Custom "Error descargando ngrok: $($_.Exception.Message)"
        Write-ColorOutput "Por favor, descarga ngrok manualmente desde: https://ngrok.com/download" "Yellow"
        return $false
    }
    
    return $true
}

function Set-NgrokToken {
    param([string]$Token)
    
    if (-not $Token) {
        Write-Warning "No se proporcionó token de ngrok"
        Write-ColorOutput "Para obtener tu token:" "Yellow"
        Write-ColorOutput "1. Ve a https://ngrok.com/" "Yellow"
        Write-ColorOutput "2. Crea una cuenta gratuita" "Yellow"
        Write-ColorOutput "3. Ve a 'Your Authtoken' en el dashboard" "Yellow"
        Write-ColorOutput "4. Ejecuta este script nuevamente con: .\setup.ps1 -NgrokToken 'tu-token-aqui'" "Yellow"
        return $false
    }
    
    Write-Step "Configurando token de ngrok..."
    
    $ngrokPath = Join-Path $PWD "ngrok.exe"
    
    if (-not (Test-Path $ngrokPath)) {
        Write-Error-Custom "ngrok.exe no encontrado. Ejecuta primero la descarga."
        return $false
    }
    
    try {
        & $ngrokPath authtoken $Token
        Write-Success "Token de ngrok configurado correctamente"
        return $true
    } catch {
        Write-Error-Custom "Error configurando token de ngrok: $($_.Exception.Message)"
        return $false
    }
}

function Initialize-EnvFile {
    Write-Step "Configurando archivo de variables de entorno..."
    
    $envExamplePath = Join-Path $PWD "n8n-windows\.env.example"
    $envPath = Join-Path $PWD "n8n-windows\.env"
    
    if (-not (Test-Path $envExamplePath)) {
        Write-Error-Custom "Archivo .env.example no encontrado en n8n-windows/"
        return $false
    }
    
    if ((Test-Path $envPath) -and -not $Force) {
        Write-Success "Archivo .env ya existe"
        return $true
    }
    
    try {
        Copy-Item $envExamplePath $envPath -Force
        Write-Success "Archivo .env creado desde plantilla"
        return $true
    } catch {
        Write-Error-Custom "Error creando archivo .env: $($_.Exception.Message)"
        return $false
    }
}

function Test-N8nDirectory {
    $n8nDir = Join-Path $PWD "n8n-windows"
    
    if (-not (Test-Path $n8nDir)) {
        Write-Error-Custom "Directorio 'n8n-windows' no encontrado"
        Write-ColorOutput "Asegúrate de ejecutar este script desde la raíz del proyecto" "Yellow"
        return $false
    }
    
    $requiredFiles = @(
        "docker-compose.yml",
        "Dockerfile",
        ".env.example",
        "restart-ngrok-and-update.ps1"
    )
    
    foreach ($file in $requiredFiles) {
        $filePath = Join-Path $n8nDir $file
        if (-not (Test-Path $filePath)) {
            Write-Error-Custom "Archivo requerido no encontrado: $file"
            return $false
        }
    }
    
    Write-Success "Estructura del proyecto verificada"
    return $true
}

function Start-N8nFirstTime {
    Write-Step "Iniciando n8n por primera vez..."
    
    $n8nDir = Join-Path $PWD "n8n-windows"
    
    try {
        Push-Location $n8nDir
        
        Write-ColorOutput "Ejecutando script de inicio..." "Gray"
        & ".\restart-ngrok-and-update.ps1"
        
        Write-Success "n8n iniciado correctamente"
        
        # Mostrar información de acceso
        Write-ColorOutput "\n" "White"
        Write-ColorOutput "🎉 ¡Instalación completada!" "Green"
        Write-ColorOutput "" "White"
        Write-ColorOutput "📍 Accesos a n8n:" "Cyan"
        Write-ColorOutput "   • Local:   http://localhost:5678" "White"
        Write-ColorOutput "   • Público: La URL se mostró arriba" "White"
        Write-ColorOutput "" "White"
        Write-ColorOutput "🔄 Para reiniciar n8n en el futuro:" "Cyan"
        Write-ColorOutput "   cd n8n-windows" "Gray"
        Write-ColorOutput "   .\restart-ngrok-and-update.ps1" "Gray"
        Write-ColorOutput "" "White"
        
        return $true
    } catch {
        Write-Error-Custom "Error iniciando n8n: $($_.Exception.Message)"
        return $false
    } finally {
        Pop-Location
    }
}

# ========================================
# SCRIPT PRINCIPAL
# ========================================

Write-ColorOutput "" "White"
Write-ColorOutput "🚀 n8n Workspace - Instalación Automática" "Cyan"
Write-ColorOutput "=========================================" "Cyan"
Write-ColorOutput "" "White"

# Verificar si se ejecuta como administrador
if (-not (Test-Administrator)) {
    Write-Warning "Se recomienda ejecutar como Administrador para mejor compatibilidad"
    Write-ColorOutput "Continuando con permisos de usuario normal..." "Gray"
}

# Verificar estructura del proyecto
if (-not (Test-N8nDirectory)) {
    Write-Error-Custom "Verificación del proyecto falló"
    exit 1
}

# Verificar Docker
Write-Step "Verificando Docker..."
if (-not (Test-DockerInstalled)) {
    Write-Error-Custom "Docker no está instalado"
    Write-ColorOutput "Por favor instala Docker Desktop desde: https://www.docker.com/products/docker-desktop/" "Yellow"
    exit 1
}

if (-not (Test-DockerRunning)) {
    Write-Warning "Docker no está ejecutándose"
    Write-ColorOutput "Iniciando Docker Desktop..." "Gray"
    
    try {
        Start-Process "Docker Desktop" -ErrorAction SilentlyContinue
        Write-ColorOutput "Esperando a que Docker inicie..." "Gray"
        
        $timeout = 60
        $elapsed = 0
        
        while (-not (Test-DockerRunning) -and $elapsed -lt $timeout) {
            Start-Sleep -Seconds 2
            $elapsed += 2
            Write-Host "." -NoNewline
        }
        
        Write-Host ""
        
        if (-not (Test-DockerRunning)) {
            Write-Error-Custom "Docker no pudo iniciarse automáticamente"
            Write-ColorOutput "Por favor inicia Docker Desktop manualmente y ejecuta este script nuevamente" "Yellow"
            exit 1
        }
        
        Write-Success "Docker iniciado correctamente"
    } catch {
        Write-Error-Custom "Error iniciando Docker: $($_.Exception.Message)"
        exit 1
    }
}

# Descargar ngrok
if (-not (Download-Ngrok)) {
    Write-Warning "Continuando sin ngrok. Podrás descargarlo manualmente después."
}

# Configurar token de ngrok
if ($NgrokToken) {
    if (-not (Set-NgrokToken -Token $NgrokToken)) {
        Write-Warning "Continuando sin configurar token de ngrok"
    }
} else {
    Write-Warning "Token de ngrok no proporcionado"
    Write-ColorOutput "Podrás configurarlo después con: .\ngrok.exe authtoken TU_TOKEN" "Yellow"
}

# Inicializar archivo .env
if (-not (Initialize-EnvFile)) {
    Write-Error-Custom "Error configurando variables de entorno"
    exit 1
}

# Preguntar si iniciar n8n ahora
Write-ColorOutput "" "White"
$startNow = Read-Host "¿Deseas iniciar n8n ahora? (s/N)"

if ($startNow -eq "s" -or $startNow -eq "S" -or $startNow -eq "y" -or $startNow -eq "Y") {
    if ($NgrokToken) {
        Start-N8nFirstTime
    } else {
        Write-Warning "Se necesita el token de ngrok para iniciar n8n con URL pública"
        Write-ColorOutput "Configura tu token primero: .\ngrok.exe authtoken TU_TOKEN" "Yellow"
        Write-ColorOutput "Luego ejecuta: cd n8n-windows && .\restart-ngrok-and-update.ps1" "Yellow"
    }
} else {
    Write-ColorOutput "" "White"
    Write-ColorOutput "✅ Instalación base completada" "Green"
    Write-ColorOutput "" "White"
    Write-ColorOutput "📝 Próximos pasos:" "Cyan"
    Write-ColorOutput "1. Configurar token de ngrok: .\ngrok.exe authtoken TU_TOKEN" "White"
    Write-ColorOutput "2. Iniciar n8n: cd n8n-windows && .\restart-ngrok-and-update.ps1" "White"
    Write-ColorOutput "" "White"
}

Write-ColorOutput "🎉 ¡Setup completado! Revisa el README.md para más información." "Green"
Write-ColorOutput "" "White"