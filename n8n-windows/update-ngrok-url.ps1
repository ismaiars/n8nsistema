# Script para actualizar automáticamente la URL de ngrok y reiniciar n8n
# Autor: Asistente AI
# Fecha: $(Get-Date)

Write-Host "=== Actualizador automático de URL ngrok para n8n ===" -ForegroundColor Green

# Función para obtener la URL actual de ngrok
function Get-NgrokUrl {
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -Method Get
        if ($response.tunnels -and $response.tunnels.Count -gt 0) {
            return $response.tunnels[0].public_url
        }
        return $null
    }
    catch {
        Write-Host "Error al obtener la URL de ngrok: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Función para actualizar el archivo .env
function Update-EnvFile {
    param(
        [string]$newUrl
    )
    
    $envFile = ".env"
    
    if (Test-Path $envFile) {
        $content = "WEBHOOK_URL=$newUrl"
        Set-Content -Path $envFile -Value $content
        Write-Host "Archivo .env actualizado con: $newUrl" -ForegroundColor Yellow
        return $true
    }
    else {
        Write-Host "Error: No se encontró el archivo .env" -ForegroundColor Red
        return $false
    }
}

# Función para reiniciar el contenedor de Docker
function Restart-DockerContainer {
    try {
        Write-Host "Reiniciando contenedor de Docker..." -ForegroundColor Yellow
        docker-compose restart
        Write-Host "Contenedor reiniciado exitosamente" -ForegroundColor Green
        return $true
    }
    catch {
        Write-Host "Error al reiniciar el contenedor: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# Función para verificar que n8n esté funcionando
function Test-N8nStatus {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:5678" -Method Get -TimeoutSec 10
        if ($response.StatusCode -eq 200) {
            Write-Host "n8n está funcionando correctamente en localhost:5678" -ForegroundColor Green
            return $true
        }
        return $false
    }
    catch {
        Write-Host "n8n no está respondiendo en localhost:5678" -ForegroundColor Red
        return $false
    }
}

# Script principal
Write-Host "1. Obteniendo URL actual de ngrok..." -ForegroundColor Cyan
$currentUrl = Get-NgrokUrl

if ($currentUrl) {
    Write-Host "URL de ngrok encontrada: $currentUrl" -ForegroundColor Green
    
    Write-Host "2. Actualizando archivo .env..." -ForegroundColor Cyan
    if (Update-EnvFile -newUrl $currentUrl) {
        
        Write-Host "3. Reiniciando contenedor de Docker..." -ForegroundColor Cyan
        if (Restart-DockerContainer) {
            
            Write-Host "4. Verificando estado de n8n..." -ForegroundColor Cyan
            Start-Sleep -Seconds 5  # Esperar a que el contenedor se inicie
            
            if (Test-N8nStatus) {
                Write-Host "`n=== ACTUALIZACIÓN COMPLETADA EXITOSAMENTE ===" -ForegroundColor Green
                Write-Host "n8n está disponible en: $currentUrl" -ForegroundColor White
                Write-Host "Credenciales: admin / admin123" -ForegroundColor White
            }
            else {
                Write-Host "Advertencia: El contenedor se reinició pero n8n no responde" -ForegroundColor Yellow
            }
        }
    }
}
else {
    Write-Host "No se pudo obtener la URL de ngrok. Verifica que ngrok esté ejecutándose." -ForegroundColor Red
    Write-Host "Para iniciar ngrok manualmente: ..\ngrok.exe http 5678" -ForegroundColor Yellow
}

Write-Host "`nPresiona cualquier tecla para continuar..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")