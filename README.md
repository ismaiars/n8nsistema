# 🚀 n8n Automation Workspace

Un entorno completo de automatización con n8n, Docker y ngrok para crear workflows accesibles desde cualquier lugar.

## 📋 Características

- ✅ **n8n** ejecutándose en Docker
- ✅ **ngrok** para túneles públicos automáticos
- ✅ **Scripts automatizados** para gestión de URLs
- ✅ **Configuración portable** entre computadoras
- ✅ **Base de datos persistente** con SQLite

## 🛠️ Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:

### Windows
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (v4.0+)
- [PowerShell](https://docs.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows) (incluido en Windows)
- [Git](https://git-scm.com/download/win) (para clonar el repositorio)

### Cuenta de ngrok
- Crear cuenta gratuita en [ngrok.com](https://ngrok.com/)
- Obtener tu **authtoken** desde el dashboard

## 🚀 Instalación Rápida

### 1. Clonar el Repositorio
```bash
git clone https://github.com/tu-usuario/n8n-workspace.git
cd n8n-workspace
```

### 2. Ejecutar Instalación Automática
```powershell
# Ejecutar como Administrador (recomendado)
.\setup.ps1
```

Este script:
- ✅ Verifica dependencias (Docker, PowerShell)
- ✅ Descarga ngrok automáticamente
- ✅ Configura tu token de ngrok
- ✅ Crea archivos de configuración
- ✅ Inicia n8n por primera vez

### 3. Configuración Manual (Alternativa)

Si prefieres configurar manualmente:

#### Paso 1: Descargar ngrok
```powershell
# Descargar ngrok en la raíz del proyecto
Invoke-WebRequest -Uri "https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-windows-amd64.zip" -OutFile "ngrok.zip"
Expand-Archive -Path "ngrok.zip" -DestinationPath "."
Remove-Item "ngrok.zip"
```

#### Paso 2: Configurar ngrok
```powershell
# Reemplaza TU_TOKEN_AQUI con tu token real
.\ngrok.exe authtoken TU_TOKEN_AQUI
```

#### Paso 3: Configurar variables de entorno
```powershell
# Copiar archivo de ejemplo
cp n8n-windows\.env.example n8n-windows\.env

# Editar .env con tu configuración
notepad n8n-windows\.env
```

#### Paso 4: Iniciar n8n
```powershell
cd n8n-windows
.\restart-ngrok-and-update.ps1
```

## 🎯 Uso Diario

### Iniciar n8n con URL Actualizada
```powershell
cd n8n-windows
.\restart-ngrok-and-update.ps1
```

Este comando:
1. 🔄 Reinicia ngrok con nueva URL
2. 📝 Actualiza automáticamente el archivo `.env`
3. 🐳 Reinicia el contenedor Docker
4. ⏱️ Espera a que n8n esté listo
5. ✅ Confirma que todo funciona

### Acceder a n8n
- **Local**: http://localhost:5678
- **Público**: La URL se muestra al ejecutar el script

### Detener n8n
```powershell
cd n8n-windows
docker-compose down
```

## 📁 Estructura del Proyecto

```
n8n-workspace/
├── README.md                    # Este archivo
├── setup.ps1                   # Script de instalación automática
├── ngrok.exe                   # Ejecutable de ngrok
└── n8n-windows/
    ├── .env                    # Variables de entorno (no subir a Git)
    ├── .env.example           # Plantilla de variables
    ├── docker-compose.yml     # Configuración de Docker
    ├── Dockerfile            # Imagen personalizada de n8n
    ├── restart-ngrok-and-update.ps1  # Script principal
    ├── start-n8n.ps1         # Script básico de inicio
    ├── update-ngrok-url.ps1  # Script de actualización de URL
    └── n8n-data/             # Datos persistentes de n8n
        ├── database.sqlite   # Base de datos de workflows
        ├── binaryData/      # Archivos subidos
        └── config/          # Configuraciones
```

## 🔧 Configuración Avanzada

### Variables de Entorno (.env)

```env
# URL del webhook (se actualiza automáticamente)
WEBHOOK_URL=https://tu-url.ngrok-free.app

# Configuración de n8n
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http

# Base de datos
DB_TYPE=sqlite
DB_SQLITE_DATABASE=/home/node/.n8n/database.sqlite

# Configuración de seguridad
N8N_BASIC_AUTH_ACTIVE=false
N8N_SECURE_COOKIE=false
```

### Personalizar Puerto

Para cambiar el puerto de n8n:

1. Editar `docker-compose.yml`:
```yaml
ports:
  - "8080:5678"  # Cambiar 5678 por tu puerto preferido
```

2. Actualizar `.env`:
```env
N8N_PORT=8080
```

## 🐛 Solución de Problemas

### Docker no está ejecutándose
```powershell
# Verificar estado de Docker
docker --version
docker ps

# Iniciar Docker Desktop si no está ejecutándose
```

### ngrok no funciona
```powershell
# Verificar token
.\ngrok.exe authtoken --log=stdout TU_TOKEN

# Probar conexión manual
.\ngrok.exe http 5678
```

### n8n no responde
```powershell
# Verificar logs del contenedor
docker logs n8n-container

# Reiniciar completamente
docker-compose down
docker-compose up -d
```

### Puerto ocupado
```powershell
# Encontrar proceso usando el puerto
netstat -ano | findstr :5678

# Terminar proceso (reemplazar PID)
taskkill /PID 1234 /F
```

## 🔄 Migración Entre Computadoras

### Exportar Configuración
1. Hacer commit de todos los cambios
2. Asegurar que `n8n-data/` esté incluido
3. Push al repositorio

### Importar en Nueva Computadora
1. Clonar repositorio
2. Ejecutar `setup.ps1`
3. Configurar token de ngrok
4. Ejecutar `restart-ngrok-and-update.ps1`

**¡Todos tus workflows se mantendrán!** 🎉

## 📚 Recursos Adicionales

- [Documentación oficial de n8n](https://docs.n8n.io/)
- [Guía de Docker Compose](https://docs.docker.com/compose/)
- [Documentación de ngrok](https://ngrok.com/docs)
- [PowerShell para principiantes](https://docs.microsoft.com/en-us/powershell/scripting/learn/ps101/00-introduction)

## 🤝 Contribuir

1. Fork el proyecto
2. Crear rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

## ⭐ ¿Te Gusta el Proyecto?

¡Dale una estrella en GitHub! ⭐

---

**¿Problemas o preguntas?** Abre un [issue](https://github.com/tu-usuario/n8n-workspace/issues) y te ayudaremos. 🚀