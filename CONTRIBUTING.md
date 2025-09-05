# 🤝 Guía de Contribución - n8n Workspace

¡Gracias por tu interés en contribuir al proyecto n8n Workspace! Esta guía te ayudará a entender cómo puedes colaborar efectivamente.

## 📋 Tabla de Contenidos

- [🚀 Primeros Pasos](#-primeros-pasos)
- [🔧 Configuración del Entorno de Desarrollo](#-configuración-del-entorno-de-desarrollo)
- [📝 Tipos de Contribuciones](#-tipos-de-contribuciones)
- [🌿 Flujo de Trabajo con Git](#-flujo-de-trabajo-con-git)
- [📏 Estándares de Código](#-estándares-de-código)
- [🧪 Testing](#-testing)
- [📖 Documentación](#-documentación)
- [🐛 Reportar Bugs](#-reportar-bugs)
- [💡 Solicitar Funcionalidades](#-solicitar-funcionalidades)
- [👥 Comunidad](#-comunidad)

## 🚀 Primeros Pasos

### Prerrequisitos
- Windows 10/11
- PowerShell 5.1 o superior
- Docker Desktop
- Git
- Cuenta de ngrok (gratuita)
- Editor de código (recomendado: VS Code)

### Configuración Inicial

1. **Fork del Repositorio**
   ```bash
   # Hacer fork en GitHub, luego clonar tu fork
   git clone https://github.com/TU-USUARIO/n8n-workspace.git
   cd n8n-workspace
   ```

2. **Configurar Upstream**
   ```bash
   git remote add upstream https://github.com/USUARIO-ORIGINAL/n8n-workspace.git
   git fetch upstream
   ```

3. **Instalación y Configuración**
   ```powershell
   # Ejecutar setup inicial
   .\setup.ps1 -NgrokToken "tu-token-aqui"
   
   # Verificar instalación
   .\check-dependencies.ps1 -Detailed
   ```

## 🔧 Configuración del Entorno de Desarrollo

### Estructura de Desarrollo
```
n8n-workspace/
├── 📁 .github/                    # Workflows de GitHub Actions
├── 📁 docs/                       # Documentación adicional
├── 📁 scripts/                    # Scripts de desarrollo
├── 📁 tests/                      # Tests automatizados
└── 📁 examples/                   # Ejemplos de workflows
```

### Variables de Entorno para Desarrollo
Crea un archivo `.env.dev` basado en `.env.example`:
```env
# Configuración de desarrollo
N8N_LOG_LEVEL=debug
N8N_LOG_OUTPUT=console,file
DEBUG_MODE=true
DEV_ENVIRONMENT=true
```

### Herramientas Recomendadas
- **VS Code** con extensiones:
  - PowerShell
  - Docker
  - GitLens
  - Markdown All in One
- **Windows Terminal** para mejor experiencia de línea de comandos
- **Docker Desktop** con WSL2 habilitado

## 📝 Tipos de Contribuciones

### 🐛 Corrección de Bugs
- Identifica y corrige errores en scripts
- Mejora manejo de errores
- Optimiza rendimiento
- Corrige problemas de compatibilidad

### ✨ Nuevas Funcionalidades
- Scripts adicionales de utilidad
- Mejoras en automatización
- Nuevas opciones de configuración
- Integraciones con otros servicios

### 📚 Documentación
- Mejoras en README.md
- Documentación técnica
- Ejemplos de uso
- Traducciones

### 🧪 Testing
- Tests automatizados
- Scripts de validación
- Casos de prueba
- Benchmarks de rendimiento

### 🎨 Mejoras de UX
- Interfaz de scripts más amigable
- Mensajes de error más claros
- Mejor feedback visual
- Simplificación de procesos

## 🌿 Flujo de Trabajo con Git

### 1. Crear Rama de Funcionalidad
```bash
# Actualizar main
git checkout main
git pull upstream main

# Crear nueva rama
git checkout -b feature/nombre-descriptivo
# o
git checkout -b fix/descripcion-del-bug
# o
git checkout -b docs/mejora-documentacion
```

### 2. Realizar Cambios
```bash
# Hacer commits frecuentes y descriptivos
git add .
git commit -m "feat: agregar validación de token ngrok"

# Seguir convención de commits
# feat: nueva funcionalidad
# fix: corrección de bug
# docs: cambios en documentación
# style: formato, espacios, etc.
# refactor: refactorización de código
# test: agregar o modificar tests
# chore: tareas de mantenimiento
```

### 3. Mantener Actualizado
```bash
# Regularmente sincronizar con upstream
git fetch upstream
git rebase upstream/main
```

### 4. Preparar Pull Request
```bash
# Push a tu fork
git push origin feature/nombre-descriptivo

# Crear Pull Request en GitHub
```

## 📏 Estándares de Código

### PowerShell
```powershell
# Usar PascalCase para funciones
function Get-NgrokStatus {
    # Usar camelCase para variables
    $ngrokProcess = Get-Process -Name "ngrok" -ErrorAction SilentlyContinue
    
    # Comentarios descriptivos
    # Verificar si ngrok está ejecutándose
    if ($ngrokProcess) {
        return $true
    }
    return $false
}

# Manejo de errores consistente
try {
    # Código que puede fallar
    $result = Invoke-SomeCommand
}
catch {
    Write-Error "Error específico: $($_.Exception.Message)"
    return $false
}
```

### Estructura de Scripts
```powershell
<#
.SYNOPSIS
Descripción breve del script

.DESCRIPTION
Descripción detallada de funcionalidad

.PARAMETER ParameterName
Descripción del parámetro

.EXAMPLE
Ejemplo de uso del script

.NOTES
Notas adicionales, autor, versión
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$RequiredParam,
    
    [Parameter(Mandatory=$false)]
    [switch]$OptionalSwitch
)

# Configuración inicial
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Funciones
function Write-ColoredOutput {
    param([string]$Message, [string]$Color = "White")
    Write-Host $Message -ForegroundColor $Color
}

# Lógica principal
try {
    # Código principal aquí
}
catch {
    Write-Error "Error: $($_.Exception.Message)"
    exit 1
}
```

### Docker y Compose
```yaml
# Usar versiones específicas
version: '3.8'

services:
  n8n:
    # Imagen con tag específico
    image: n8nio/n8n:latest
    
    # Variables de entorno organizadas
    environment:
      # Configuración básica
      - N8N_PORT=${N8N_PORT:-5678}
      - GENERIC_TIMEZONE=${TIMEZONE:-America/Mexico_City}
      
      # Configuración de base de datos
      - DB_TYPE=sqlite
      - DB_SQLITE_DATABASE=/home/node/.n8n/database.sqlite
    
    # Volúmenes con nombres descriptivos
    volumes:
      - n8n-data:/home/node/.n8n
      - ./custom-nodes:/home/node/.n8n/custom
    
    # Configuración de red
    ports:
      - "${N8N_PORT:-5678}:5678"
    
    # Healthcheck
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:5678/healthz"]
      interval: 30s
      timeout: 10s
      retries: 3

volumes:
  n8n-data:
    name: n8n-workspace-data
```

## 🧪 Testing

### Tests de Scripts
Crea tests en `tests/` usando Pester:

```powershell
# tests/Setup.Tests.ps1
Describe "Setup Script Tests" {
    Context "Parameter Validation" {
        It "Should require NgrokToken parameter" {
            { .\setup.ps1 } | Should -Throw
        }
        
        It "Should accept valid NgrokToken" {
            { .\setup.ps1 -NgrokToken "test-token" -WhatIf } | Should -Not -Throw
        }
    }
    
    Context "Docker Verification" {
        It "Should detect Docker installation" {
            # Mock Docker command
            Mock docker { return "Docker version 20.10.0" }
            
            $result = Test-DockerInstallation
            $result | Should -Be $true
        }
    }
}
```

### Ejecutar Tests
```powershell
# Instalar Pester si no está instalado
Install-Module -Name Pester -Force -SkipPublisherCheck

# Ejecutar todos los tests
Invoke-Pester -Path .\tests

# Ejecutar tests específicos
Invoke-Pester -Path .\tests\Setup.Tests.ps1
```

### Tests de Integración
```powershell
# tests/Integration.Tests.ps1
Describe "Integration Tests" {
    BeforeAll {
        # Setup test environment
        $testDir = "TestDrive:\n8n-test"
        New-Item -Path $testDir -ItemType Directory -Force
        Set-Location $testDir
    }
    
    It "Should complete full setup process" {
        # Test complete setup workflow
        $result = .\setup.ps1 -NgrokToken "test-token" -WhatIf
        $result.Success | Should -Be $true
    }
    
    AfterAll {
        # Cleanup
        Set-Location $PSScriptRoot
    }
}
```

## 📖 Documentación

### Estándares de Documentación

1. **README.md**: Información para usuarios finales
2. **ARCHITECTURE.md**: Documentación técnica detallada
3. **CONTRIBUTING.md**: Esta guía para contribuidores
4. **CHANGELOG.md**: Historial de cambios

### Formato de Documentación
```markdown
# Título Principal

## Sección

### Subsección

- Lista de elementos
- Otro elemento

```powershell
# Bloque de código con sintaxis
Write-Host "Ejemplo de código"
```

> **Nota**: Información importante

⚠️ **Advertencia**: Información crítica

✅ **Tip**: Consejo útil
```

### Comentarios en Código
```powershell
# Comentario de línea simple

<#
Comentario de bloque
para explicaciones extensas
#>

# TODO: Implementar validación adicional
# FIXME: Corregir manejo de errores
# NOTE: Esta función requiere Docker
```

## 🐛 Reportar Bugs

### Antes de Reportar
1. Busca en issues existentes
2. Ejecuta `check-dependencies.ps1 -Detailed`
3. Verifica logs de Docker y n8n
4. Prueba con configuración limpia

### Template de Bug Report
```markdown
## 🐛 Descripción del Bug
Descripción clara y concisa del problema.

## 🔄 Pasos para Reproducir
1. Ejecutar comando '...'
2. Hacer clic en '...'
3. Ver error

## ✅ Comportamiento Esperado
Qué debería haber pasado.

## 📱 Comportamiento Actual
Qué pasó realmente.

## 🖥️ Entorno
- OS: Windows 10/11
- PowerShell: [versión]
- Docker: [versión]
- ngrok: [versión]

## 📋 Logs
```
[Incluir logs relevantes]
```

## 📎 Información Adicional
Cualquier contexto adicional.
```

## 💡 Solicitar Funcionalidades

### Template de Feature Request
```markdown
## 🚀 Descripción de la Funcionalidad
Descripción clara de la funcionalidad solicitada.

## 🎯 Problema que Resuelve
¿Qué problema específico resuelve?

## 💭 Solución Propuesta
Descripción de cómo te gustaría que funcionara.

## 🔄 Alternativas Consideradas
Otras soluciones que has considerado.

## 📋 Criterios de Aceptación
- [ ] Criterio 1
- [ ] Criterio 2
- [ ] Criterio 3

## 🎨 Mockups/Ejemplos
[Si aplica, incluir ejemplos visuales]
```

## 👥 Comunidad

### Código de Conducta
- Sé respetuoso y profesional
- Ayuda a otros contribuidores
- Acepta feedback constructivo
- Mantén discusiones enfocadas en el proyecto

### Comunicación
- **Issues**: Para bugs y feature requests
- **Discussions**: Para preguntas generales
- **Pull Requests**: Para contribuciones de código
- **Wiki**: Para documentación colaborativa

### Reconocimientos
Todos los contribuidores serán reconocidos en:
- README.md (sección de contribuidores)
- CHANGELOG.md (por cada release)
- Comentarios en código (para contribuciones significativas)

## 🏆 Proceso de Review

### Checklist para Pull Requests
- [ ] Código sigue estándares establecidos
- [ ] Tests pasan correctamente
- [ ] Documentación actualizada
- [ ] Commits siguen convención
- [ ] No hay conflictos con main
- [ ] Funcionalidad probada manualmente

### Criterios de Aprobación
1. **Funcionalidad**: Cumple con los requisitos
2. **Calidad**: Código limpio y mantenible
3. **Tests**: Cobertura adecuada
4. **Documentación**: Actualizada y clara
5. **Compatibilidad**: No rompe funcionalidad existente

### Tiempo de Review
- **Bugs críticos**: 24-48 horas
- **Funcionalidades**: 3-7 días
- **Documentación**: 1-3 días
- **Refactoring**: 5-10 días

## 🎉 ¡Gracias por Contribuir!

Tu contribución hace que este proyecto sea mejor para toda la comunidad. Si tienes preguntas, no dudes en abrir un issue o iniciar una discusión.

---

**Última actualización**: [Fecha]
**Versión de esta guía**: 1.0