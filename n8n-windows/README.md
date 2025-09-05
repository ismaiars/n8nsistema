# 🚀 Instalación de n8n con Docker y ngrok en Windows

Este proyecto te permite instalar y ejecutar n8n en Windows usando Docker y ngrok para webhooks HTTPS, basado en el tutorial original para Debian pero adaptado completamente para Windows.

## 📋 Requisitos previos

- ✅ **Docker Desktop** instalado y funcionando
- ✅ **ngrok.exe** (ya tienes el archivo en la carpeta padre)
- ✅ **PowerShell** (incluido en Windows)
- ✅ **Cuenta de ngrok** con authtoken configurado

## 🛠️ Configuración inicial

### Paso 1: Configurar ngrok

1. **Crear cuenta en ngrok:**
   - Ve a [https://ngrok.com](https://ngrok.com) y crea una cuenta gratuita
   - Activa la verificación en dos pasos (2FA) desde [https://dashboard.ngrok.com/settings/security](https://dashboard.ngrok.com/settings/security)
   - Escanea el código QR con Google Authenticator o Authy
   - Valida el código temporal para activar 2FA

2. **Obtener y configurar authtoken:**
   - Copia tu authtoken desde [https://dashboard.ngrok.com/get-started/your-authtoken](https://dashboard.ngrok.com/get-started/your-authtoken)
   - Abre PowerShell como administrador y ejecuta:
   ```powershell
   # Navega a la carpeta donde está ngrok.exe
   cd "C:\Users\ACER-1\Documents\n8n-workspace"
   
   # Configura tu authtoken (reemplaza TU_AUTHTOKEN con tu token real)
   .\ngrok.exe config add-authtoken TU_AUTHTOKEN
   ```

### Paso 2: Verificar Docker

Asegúrate de que Docker Desktop esté ejecutándose:

```powershell
docker --version
docker-compose --version
```

## 🚀 Instalación y ejecución

### Opción 1: Ejecución automática (Recomendada)

1. **Navegar al directorio del proyecto:**
   ```powershell
   cd "C:\Users\ACER-1\Documents\n8n-workspace\n8n-windows"
   ```

2. **Ejecutar el script de inicio:**
   ```powershell
   # Permitir ejecución de scripts (solo la primera vez)
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   
   # Ejecutar el script
   .\start-n8n.ps1
   ```

   El script automáticamente:
   - 🔄 Detiene sesiones previas de ngrok
   - 🚀 Inicia ngrok en segundo plano
   - ⏳ Espera a que ngrok esté listo
   - 📝 Crea el archivo `.env` con la URL de webhook
   - 🐳 Construye e inicia los contenedores de Docker
   - ✅ Muestra la información de acceso

### Opción 2: Ejecución manual

Si prefieres ejecutar paso a paso:

1. **Iniciar ngrok manualmente:**
   ```powershell
   # Desde la carpeta padre donde está ngrok.exe
   cd ..
   .\ngrok.exe http http://localhost:5678
   ```

2. **En otra ventana de PowerShell, obtener la URL:**
   ```powershell
   # Obtener la URL de ngrok
   $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels"
   $ngrokUrl = ($response.tunnels | Where-Object { $_.public_url -like "https://*" }).public_url
   Write-Host "URL de ngrok: $ngrokUrl"
   ```

3. **Crear archivo .env:**
   ```powershell
   cd n8n-windows
   "WEBHOOK_URL=$ngrokUrl" | Out-File -FilePath ".env" -Encoding UTF8
   ```

4. **Iniciar Docker:**
   ```powershell
   docker-compose up -d
   ```

## 🌐 Acceso a n8n

Una vez que todo esté funcionando:

1. **Abrir navegador** y acceder a la URL que ngrok generó (ejemplo: `https://abc123.ngrok-free.app`)
2. **Iniciar sesión** con las credenciales:
   - **Usuario:** `admin`
   - **Contraseña:** `admin123`

## 📋 Scripts de automatización disponibles

### 1. Actualización simple de URL (update-ngrok-url.ps1)
Para actualizar solo la URL cuando ngrok ya está ejecutándose:
```powershell
.\update-ngrok-url.ps1
```

### 2. Reinicio completo (restart-ngrok-and-update.ps1) - **RECOMENDADO**
Para reiniciar ngrok completamente y actualizar todo automáticamente:
```powershell
.\restart-ngrok-and-update.ps1
```

Este script:
- ✅ Termina procesos de ngrok existentes
- ✅ Inicia un nuevo túnel ngrok
- ✅ Obtiene la nueva URL automáticamente
- ✅ Prueba que la URL funcione (detecta límites de HTTP requests)
- ✅ Actualiza el archivo .env automáticamente
- ✅ Reinicia el contenedor Docker
- ✅ Verifica que n8n esté funcionando

### Solución para límites de HTTP requests

Si ves el error "HTTP Requests exceeded", tienes estas opciones:

#### Opción 1: Crear cuenta gratuita de ngrok (RECOMENDADO)
1. Ve a [ngrok.com](https://ngrok.com) y crea una cuenta gratuita
2. Obtén tu token de autenticación
3. Ejecuta: `..\ngrok.exe authtoken <tu-token>`
4. Esto aumentará significativamente tus límites

#### Opción 2: Usar el script de reinicio
Ejecuta `restart-ngrok-and-update.ps1` que automáticamente:
- Reinicia ngrok para obtener una nueva URL
- Actualiza toda la configuración

## 🛑 Detener los servicios

Para detener n8n y ngrok:

```powershell
# Detener contenedores de Docker
docker-compose down

# Detener ngrok
Get-Process -Name "ngrok" | Stop-Process -Force
```

## 🔧 Comandos útiles

### Ver logs de n8n
```powershell
docker-compose logs -f n8n
```

### Reiniciar solo n8n
```powershell
docker-compose restart n8n
```

### Ver estado de los contenedores
```powershell
docker-compose ps
```

### Acceder al contenedor de n8n
```powershell
docker-compose exec n8n bash
```

## 📁 Estructura del proyecto

```
n8n-windows/
├── 📄 Dockerfile              # Imagen personalizada de n8n
├── 📄 docker-compose.yml      # Configuración de servicios
├── 📄 start-n8n.ps1          # Script de inicio automático
├── 📄 .env.example           # Ejemplo de variables de entorno
├── 📄 .env                   # Variables de entorno (generado automáticamente)
├── 📄 README.md              # Este archivo
└── 📁 n8n-data/              # Datos persistentes de n8n
```

## 🔒 Configuración de seguridad

### Cambiar credenciales por defecto

Edita el archivo `docker-compose.yml` y modifica:

```yaml
environment:
  - N8N_BASIC_AUTH_USER=tu_usuario
  - N8N_BASIC_AUTH_PASSWORD=tu_contraseña_segura
```

### Configurar zona horaria

Cambia la zona horaria en `docker-compose.yml`:

```yaml
environment:
  - GENERIC_TIMEZONE=America/Mexico_City  # Cambia según tu ubicación
```

## 🐛 Solución de problemas

### Error: "ngrok not found"
- Verifica que `ngrok.exe` esté en la carpeta padre
- O agrega ngrok a tu PATH de Windows

### Error: "Docker daemon not running"
- Asegúrate de que Docker Desktop esté iniciado
- Reinicia Docker Desktop si es necesario

### Error: "Port 5678 already in use"
- Detén cualquier proceso que use el puerto 5678:
  ```powershell
  netstat -ano | findstr :5678
  taskkill /PID <PID_NUMBER> /F
  ```

### Error de authtoken en ngrok
- Verifica que hayas configurado correctamente tu authtoken:
  ```powershell
  .\ngrok.exe config check
  ```

### n8n no es accesible desde la URL de ngrok
- Verifica que el contenedor esté ejecutándose: `docker-compose ps`
- Revisa los logs: `docker-compose logs n8n`
- Asegúrate de que ngrok esté apuntando al puerto correcto (5678)

## 📚 Recursos adicionales

- [Documentación oficial de n8n](https://docs.n8n.io/)
- [Documentación de ngrok](https://ngrok.com/docs)
- [Tutorial original para Debian](https://enguillem.es/tutorial/como-instalar-n8n-en-debian-12-usando-docker-compose-y-una-imagen-debian/)

## 🤝 Contribuciones

Si encuentras algún problema o tienes sugerencias de mejora, no dudes en crear un issue o pull request.

---

**¡Disfruta automatizando con n8n en Windows! 🎉**