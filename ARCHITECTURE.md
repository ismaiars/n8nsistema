# 🏗️ Arquitectura del Proyecto n8n Workspace

Este documento describe la arquitectura, estructura y componentes del proyecto n8n Workspace.

## 📁 Estructura del Proyecto

```
n8n-workspace/
├── 📄 README.md                    # Documentación principal del proyecto
├── 🏗️ ARCHITECTURE.md             # Este archivo - Documentación de arquitectura
├── 🚀 setup.ps1                   # Script de instalación automática
├── 🔍 check-dependencies.ps1      # Script de verificación de dependencias
├── 🚫 .gitignore                  # Archivos a excluir del control de versiones
├── 📦 ngrok.exe                   # Ejecutable de ngrok (descargado automáticamente)
└── 📂 n8n-windows/               # Directorio principal de n8n
    ├── ⚙️ docker-compose.yml      # Configuración de contenedores Docker
    ├── 🐳 Dockerfile              # Imagen personalizada de n8n
    ├── 🔧 .env                    # Variables de entorno (NO subir a Git)
    ├── 📋 .env.example            # Plantilla de variables de entorno
    ├── 🔄 restart-ngrok-and-update.ps1  # Script principal de gestión
    ├── ▶️ start-n8n.ps1           # Script básico de inicio
    ├── 🔗 update-ngrok-url.ps1    # Script de actualización de URL
    └── 📂 n8n-data/              # Datos persistentes de n8n
        ├── 🗄️ database.sqlite     # Base de datos de workflows
        ├── 📁 binaryData/         # Archivos subidos por workflows
        ├── ⚙️ config/             # Configuraciones de n8n
        ├── 🔑 ssh/                # Claves SSH generadas
        ├── 📊 git/                # Repositorios clonados
        └── 📝 *.log               # Archivos de log
```

## 🔧 Componentes Principales

### 1. Scripts de Gestión

#### `setup.ps1` - Instalación Automática
- **Propósito**: Configuración inicial completa del entorno
- **Funciones**:
  - Verifica dependencias (Docker, PowerShell)
  - Descarga ngrok automáticamente
  - Configura token de ngrok
  - Crea archivo `.env` desde plantilla
  - Inicia n8n por primera vez
- **Parámetros**:
  - `-NgrokToken`: Token de autenticación de ngrok
  - `-SkipNgrokDownload`: Omite descarga de ngrok
  - `-Force`: Sobrescribe archivos existentes

#### `check-dependencies.ps1` - Verificación de Sistema
- **Propósito**: Diagnóstico completo del entorno
- **Verificaciones**:
  - Versión de PowerShell
  - Instalación y estado de Docker
  - Presencia y configuración de ngrok
  - Estructura del proyecto
  - Archivo de configuración
  - Conectividad de red
  - Disponibilidad de puertos
- **Parámetros**:
  - `-Detailed`: Información detallada
  - `-Fix`: Corrección automática de problemas

#### `restart-ngrok-and-update.ps1` - Gestión Principal
- **Propósito**: Operación diaria de n8n con ngrok
- **Proceso**:
  1. Detiene ngrok existente
  2. Inicia nuevo túnel ngrok
  3. Obtiene nueva URL pública
  4. Actualiza archivo `.env`
  5. Reinicia contenedor Docker
  6. Verifica funcionamiento
- **Características**:
  - Completamente automático
  - Sin pausas manuales
  - Verificación de estado
  - Manejo de errores

### 2. Configuración Docker

#### `docker-compose.yml` - Orquestación de Contenedores
- **Versión**: 3.8
- **Servicios**:
  - `n8n`: Contenedor principal de n8n
- **Características**:
  - Variables de entorno configurables
  - Volúmenes persistentes
  - Red personalizada
  - Healthcheck integrado
  - Límites de recursos
  - Política de reinicio

#### `Dockerfile` - Imagen Personalizada
- **Base**: `n8nio/n8n:latest`
- **Personalizaciones**:
  - Configuraciones específicas
  - Dependencias adicionales
  - Optimizaciones de rendimiento

### 3. Configuración de Variables

#### `.env` - Variables de Entorno Activas
- **Contenido**: Configuración actual del sistema
- **Variables principales**:
  - `WEBHOOK_URL`: URL pública de ngrok (auto-actualizada)
  - `N8N_PORT`: Puerto local de n8n
  - `N8N_BASIC_AUTH_*`: Configuración de autenticación
  - `TIMEZONE`: Zona horaria del sistema
  - Variables de base de datos, logs, workflows, etc.
- **Seguridad**: Excluido de Git (contiene información sensible)

#### `.env.example` - Plantilla de Configuración
- **Propósito**: Plantilla documentada para nuevas instalaciones
- **Contenido**: Todas las variables disponibles con documentación
- **Uso**: Copiado a `.env` durante la instalación

### 4. Datos Persistentes

#### `n8n-data/` - Directorio de Datos
- **database.sqlite**: Base de datos principal con workflows
- **binaryData/**: Archivos subidos y generados
- **config/**: Configuraciones específicas del usuario
- **ssh/**: Claves SSH para integraciones Git
- **git/**: Repositorios clonados por workflows
- **logs/**: Archivos de registro y diagnóstico

## 🔄 Flujo de Trabajo

### Instalación Inicial
```mermaid
graph TD
    A[Clonar Repositorio] --> B[Ejecutar setup.ps1]
    B --> C[Verificar Docker]
    C --> D[Descargar ngrok]
    D --> E[Configurar Token]
    E --> F[Crear .env]
    F --> G[Iniciar n8n]
    G --> H[Verificar Funcionamiento]
```

### Uso Diario
```mermaid
graph TD
    A[Ejecutar restart-ngrok-and-update.ps1] --> B[Detener ngrok]
    B --> C[Iniciar nuevo túnel]
    C --> D[Obtener URL]
    D --> E[Actualizar .env]
    E --> F[Reiniciar Docker]
    F --> G[Verificar n8n]
    G --> H[Mostrar URLs de acceso]
```

### Verificación de Sistema
```mermaid
graph TD
    A[Ejecutar check-dependencies.ps1] --> B[Verificar PowerShell]
    B --> C[Verificar Docker]
    C --> D[Verificar ngrok]
    D --> E[Verificar Estructura]
    E --> F[Verificar Configuración]
    F --> G[Verificar Red]
    G --> H[Verificar Puertos]
    H --> I[Mostrar Resumen]
```

## 🔒 Seguridad y Mejores Prácticas

### Archivos Sensibles
- **`.env`**: Contiene tokens y configuraciones - NUNCA subir a Git
- **`database.sqlite`**: Contiene workflows - Decidir si sincronizar
- **`ssh/`**: Claves privadas - Excluir de Git
- **`config/`**: Configuraciones personales - Excluir de Git

### Variables de Entorno Críticas
- **`WEBHOOK_URL`**: Auto-gestionada, no editar manualmente
- **`N8N_BASIC_AUTH_PASSWORD`**: Usar contraseñas seguras
- **Tokens de ngrok**: Mantener privados y seguros

### Configuración de Red
- **Puerto 5678**: n8n (configurable)
- **Puerto 4040**: ngrok web interface
- **Firewall**: Permitir Docker y ngrok

## 🚀 Optimizaciones para GitHub

### Control de Versiones
- **`.gitignore`**: Configurado para excluir archivos sensibles
- **Estructura modular**: Fácil clonación y configuración
- **Scripts portables**: Funcionan en cualquier Windows

### Portabilidad
- **Rutas relativas**: No dependencias de ubicación específica
- **Detección automática**: Scripts adaptativos al entorno
- **Configuración por defecto**: Valores seguros y funcionales

### Documentación
- **README.md**: Guía completa de usuario
- **ARCHITECTURE.md**: Documentación técnica
- **Comentarios en código**: Scripts auto-documentados
- **Variables documentadas**: `.env.example` explicativo

## 🔧 Personalización y Extensión

### Agregar Nodos Personalizados
1. Crear directorio `n8n-windows/custom-nodes/`
2. Agregar volumen en `docker-compose.yml`:
   ```yaml
   - ./custom-nodes:/home/node/.n8n/custom
   ```
3. Reiniciar contenedor

### Cambiar Puerto de n8n
1. Editar `.env`:
   ```env
   N8N_PORT=8080
   ```
2. Actualizar `docker-compose.yml` si es necesario
3. Reiniciar con `restart-ngrok-and-update.ps1`

### Configurar Autenticación
1. Editar `.env`:
   ```env
   N8N_BASIC_AUTH_ACTIVE=true
   N8N_BASIC_AUTH_USER=tu-usuario
   N8N_BASIC_AUTH_PASSWORD=tu-password-seguro
   ```
2. Reiniciar contenedor

### Configurar Base de Datos Externa
1. Agregar variables en `.env`:
   ```env
   DB_TYPE=postgres
   DB_POSTGRESDB_HOST=tu-host
   DB_POSTGRESDB_PORT=5432
   DB_POSTGRESDB_DATABASE=n8n
   DB_POSTGRESDB_USER=usuario
   DB_POSTGRESDB_PASSWORD=password
   ```
2. Actualizar `docker-compose.yml`
3. Migrar datos existentes si es necesario

## 🐛 Solución de Problemas Comunes

### Docker no inicia
- Verificar que Docker Desktop esté instalado
- Reiniciar Docker Desktop
- Verificar recursos del sistema (RAM, CPU)
- Ejecutar `check-dependencies.ps1 -Detailed`

### ngrok no funciona
- Verificar token de autenticación
- Comprobar conectividad a internet
- Revisar límites de cuenta ngrok
- Ejecutar `check-dependencies.ps1 -Fix`

### n8n no responde
- Verificar logs: `docker logs n8n-container`
- Comprobar puerto disponible
- Reiniciar completamente: `docker-compose down && docker-compose up -d`
- Verificar archivo `.env`

### URL no se actualiza
- Verificar permisos de escritura en `.env`
- Comprobar formato del archivo `.env`
- Ejecutar script manualmente paso a paso
- Revisar logs de PowerShell

## 📊 Monitoreo y Logs

### Logs de n8n
- **Ubicación**: `n8n-data/*.log`
- **Tipos**: Eventos, errores, ejecuciones
- **Configuración**: Variable `N8N_LOG_LEVEL`

### Logs de Docker
- **Comando**: `docker logs n8n-container`
- **Tiempo real**: `docker logs -f n8n-container`
- **Filtros**: `docker logs --since=1h n8n-container`

### Monitoreo de ngrok
- **Web Interface**: http://localhost:4040
- **Estadísticas**: Requests, respuestas, errores
- **Configuración**: Túneles activos

## 🔄 Actualizaciones y Mantenimiento

### Actualizar n8n
1. Detener contenedor: `docker-compose down`
2. Actualizar imagen: `docker-compose pull`
3. Reiniciar: `docker-compose up -d`
4. Verificar funcionamiento

### Actualizar ngrok
1. Descargar nueva versión
2. Reemplazar `ngrok.exe`
3. Verificar compatibilidad
4. Probar funcionamiento

### Backup de Datos
1. Detener n8n: `docker-compose down`
2. Copiar `n8n-data/` completo
3. Comprimir y almacenar seguramente
4. Reiniciar: `docker-compose up -d`

### Migración a Nueva Computadora
1. Hacer backup completo
2. Clonar repositorio en nueva máquina
3. Ejecutar `setup.ps1`
4. Restaurar `n8n-data/`
5. Configurar token ngrok
6. Ejecutar `restart-ngrok-and-update.ps1`

---

**Nota**: Esta documentación se actualiza junto con el proyecto. Para la versión más reciente, consulta el repositorio en GitHub.