# Script completo para reiniciar ngrok y actualizar n8n automáticamente
# Incluye detección de límites de HTTP requests y reinicio automático
# Autor: Asistente AI
# Fecha: $(Get-Date)

Write-Host "=== Script completo de gestión ngrok + n8n ===" -ForegroundColor Green

# Función para terminar procesos de ngrok
function Stop-NgrokProcesses {
    try {
        $ngrokProcesses = Get-Process -Name "ngrok" -ErrorAction SilentlyContinue
        if ($ngrokProcesses) {
            Write-Host "Terminando procesos de ngrok existentes..." -ForegroundColor Yellow
            $ngrokProcesses | Stop-Process -Force
            Start-Sleep -Seconds 2
            Write-Host "Procesos de ngrok terminados" -ForegroundColor Green
        }
        else {
            Write-Host "No se encontraron procesos de ngrok ejecutándose" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "Error al terminar procesos de ngrok: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Función para iniciar ngrok
function Start-NgrokTunnel {
    try {
        Write-Host "Iniciando nuevo túnel ngrok..." -ForegroundColor Yellow
        
        # Verificar que ngrok.exe existe
        $ngrokPath = "..\ngrok.exe"
        if (-not (Test-Path $ngrokPath)) {
            Write-Host "Error: No se encontró ngrok.exe en $ngrokPath" -ForegroundColor Red
            return $false
        }
        
        # Iniciar ngrok en segundo plano
        Start-Process -FilePath $ngrokPath -ArgumentList "http", "5678" -WindowStyle Hidden
        
        # Esperar a que ngrok se inicie
        Write-Host "Esperando a que ngrok se inicie..." -ForegroundColor Gray
        Start-Sleep -Seconds 5
        
        # Verificar que ngrok esté funcionando
        for ($i = 1; $i -le 10; $i++) {
            try {
                $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -Method Get -TimeoutSec 5
                if ($response.tunnels -and $response.tunnels.Count -gt 0) {
                    Write-Host "ngrok iniciado exitosamente" -ForegroundColor Green
                    return $true
                }
            }
            catch {
                Write-Host "Intento $i/10: Esperando a ngrok..." -ForegroundColor Gray
                Start-Sleep -Seconds 2
            }
        }
        
        Write-Host "Error: ngrok no se inició correctamente" -ForegroundColor Red
        return $false
    }
    catch {
        Write-Host "Error al iniciar ngrok: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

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
        docker-compose down
        Start-Sleep -Seconds 3
        docker-compose up -d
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

# Función para probar la URL de ngrok
function Test-NgrokUrl {
    param(
        [string]$url
    )
    
    try {
        Write-Host "Probando URL de ngrok: $url" -ForegroundColor Gray
        $response = Invoke-WebRequest -Uri $url -Method Get -TimeoutSec 15
        
        # Verificar si hay error de límite de HTTP requests
        if ($response.Content -like "*HTTP Requests exceeded*" -or $response.Content -like "*http requests limit*") {
            Write-Host "Detectado límite de HTTP requests en ngrok" -ForegroundColor Red
            return $false
        }
        
        if ($response.StatusCode -eq 200) {
            Write-Host "URL de ngrok funcionando correctamente" -ForegroundColor Green
            return $true
        }
        
        return $false
    }
    catch {
        Write-Host "Error al probar la URL de ngrok: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# Script principal
Write-Host "Iniciando proceso completo de actualización..." -ForegroundColor Cyan

# Paso 1: Terminar ngrok existente
Write-Host "`n1. Terminando procesos de ngrok existentes..." -ForegroundColor Cyan
Stop-NgrokProcesses

# Paso 2: Iniciar nuevo túnel ngrok
Write-Host "`n2. Iniciando nuevo túnel ngrok..." -ForegroundColor Cyan
if (Start-NgrokTunnel) {
    
    # Paso 3: Obtener nueva URL
    Write-Host "`n3. Obteniendo nueva URL de ngrok..." -ForegroundColor Cyan
    $newUrl = Get-NgrokUrl
    
    if ($newUrl) {
        Write-Host "Nueva URL obtenida: $newUrl" -ForegroundColor Green
        
        # Paso 4: Probar la URL
        Write-Host "`n4. Probando la nueva URL..." -ForegroundColor Cyan
        if (Test-NgrokUrl -url $newUrl) {
            
            # Paso 5: Actualizar .env
            Write-Host "`n5. Actualizando archivo .env..." -ForegroundColor Cyan
            if (Update-EnvFile -newUrl $newUrl) {
                
                # Paso 6: Reiniciar Docker
                Write-Host "`n6. Reiniciando contenedor de Docker..." -ForegroundColor Cyan
                if (Restart-DockerContainer) {
                    
                    # Paso 7: Verificar n8n
                    Write-Host "`n7. Verificando estado de n8n..." -ForegroundColor Cyan
                    Write-Host "Esperando a que n8n se inicie completamente..." -ForegroundColor Gray
                    Start-Sleep -Seconds 15
                    
                    if (Test-N8nStatus) {
                        Write-Host "`n=== ✅ PROCESO COMPLETADO EXITOSAMENTE ===" -ForegroundColor Green
                        Write-Host "🌐 n8n disponible en: $newUrl" -ForegroundColor White
                        Write-Host "🔑 Credenciales: admin / admin123" -ForegroundColor White
                        Write-Host "📝 Archivo .env actualizado automáticamente" -ForegroundColor White
                        Write-Host "🐳 Contenedor Docker reiniciado" -ForegroundColor White
                    }
                    else {
                        Write-Host "⚠️  Advertencia: El proceso se completó pero n8n no responde" -ForegroundColor Yellow
                    }
                }
            }
        }
        else {
            Write-Host "❌ La nueva URL de ngrok tiene problemas (posible límite de requests)" -ForegroundColor Red
            Write-Host "💡 Sugerencia: Considera crear una nueva cuenta de ngrok o usar ngrok con autenticación" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "❌ No se pudo obtener la nueva URL de ngrok" -ForegroundColor Red
    }
}
else {
    Write-Host "❌ No se pudo iniciar ngrok" -ForegroundColor Red
}

Write-Host "`n📋 Información adicional:" -ForegroundColor Cyan
Write-Host "• Para evitar límites de HTTP requests, considera:" -ForegroundColor Gray
Write-Host "  1. Crear una cuenta gratuita en ngrok.com" -ForegroundColor Gray
Write-Host "  2. Autenticar ngrok con: ngrok authtoken <tu-token>" -ForegroundColor Gray
Write-Host "  3. Usar un plan de pago de ngrok para límites más altos" -ForegroundColor Gray

Write-Host "`n=== Script completado automáticamente ===" -ForegroundColor Green