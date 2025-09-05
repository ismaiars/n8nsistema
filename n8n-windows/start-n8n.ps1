# Script de PowerShell para iniciar n8n con ngrok en Windows
# Asegúrate de tener ngrok.exe en tu PATH o en la carpeta padre

Write-Host "🔁 Deteniendo cualquier sesión activa de ngrok..." -ForegroundColor Yellow

# Detener procesos de ngrok existentes
Get-Process -Name "ngrok" -ErrorAction SilentlyContinue | Stop-Process -Force

# Esperar un momento para que se liberen los puertos
Start-Sleep -Seconds 2

Write-Host "🚀 Iniciando ngrok..." -ForegroundColor Green

# Buscar ngrok.exe en la carpeta padre o en PATH
$ngrokPath = ""
if (Test-Path "..\ngrok.exe") {
    $ngrokPath = "..\ngrok.exe"
} elseif (Get-Command "ngrok" -ErrorAction SilentlyContinue) {
    $ngrokPath = "ngrok"
} else {
    Write-Host "❌ No se encontró ngrok.exe. Asegúrate de que esté en la carpeta padre o en tu PATH." -ForegroundColor Red
    exit 1
}

# Iniciar ngrok en segundo plano
Start-Process -FilePath $ngrokPath -ArgumentList "http", "http://localhost:5678" -WindowStyle Hidden

Write-Host "⏳ Esperando a que ngrok esté listo..." -ForegroundColor Yellow

# Esperar a que ngrok esté disponible
$ngrokUrl = ""
$maxAttempts = 15
$attempt = 0

do {
    Start-Sleep -Seconds 2
    $attempt++
    
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -ErrorAction SilentlyContinue
        if ($response.tunnels -and $response.tunnels.Count -gt 0) {
            $httpsUrl = $response.tunnels | Where-Object { $_.public_url -like "https://*" } | Select-Object -First 1
            if ($httpsUrl) {
                $ngrokUrl = $httpsUrl.public_url
                break
            }
        }
    }
    catch {
        # Continuar intentando
    }
    
    Write-Host "Intento $attempt de $maxAttempts..." -ForegroundColor Gray
} while ($attempt -lt $maxAttempts)

if (-not $ngrokUrl) {
    Write-Host "❌ No se ha podido obtener la URL de ngrok después de $maxAttempts intentos." -ForegroundColor Red
    Write-Host "Verifica que ngrok esté configurado correctamente con tu authtoken." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Ngrok está activo en: $ngrokUrl" -ForegroundColor Green

# Crear archivo .env con la URL de webhook
"WEBHOOK_URL=$ngrokUrl" | Out-File -FilePath ".env" -Encoding UTF8

Write-Host "🐳 Iniciando contenedores de Docker..." -ForegroundColor Blue

# Iniciar Docker Compose
docker-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host "" 
    Write-Host "🎉 ¡n8n está funcionando!" -ForegroundColor Green
    Write-Host "📱 URL de acceso: $ngrokUrl" -ForegroundColor Cyan
    Write-Host "👤 Usuario: admin" -ForegroundColor White
    Write-Host "🔑 Contraseña: admin123" -ForegroundColor White
    Write-Host ""
    Write-Host "Para detener los servicios, ejecuta: docker-compose down" -ForegroundColor Yellow
} else {
    Write-Host "❌ Error al iniciar los contenedores de Docker." -ForegroundColor Red
    exit 1
}