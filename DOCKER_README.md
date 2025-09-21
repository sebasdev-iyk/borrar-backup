# PsiChatV2 - Dockerización

## Descripción

Este proyecto incluye archivos de Docker y Docker Compose para ejecutar PsiChatV2 en contenedores. Hay configuraciones separadas para desarrollo y producción.

## Archivos Docker

### Backend
- `backend/Dockerfile`: Configuración para desarrollo
- `backend/Dockerfile.prod`: Configuración optimizada para producción

### Frontend
- `frontend/Dockerfile`: Configuración para desarrollo
- `frontend/Dockerfile.prod`: Configuración para producción (con construcción de assets)

## Archivos Docker Compose

- `docker-compose.yml`: Configuración principal para producción
- `docker-compose.dev.yml`: Configuración para desarrollo con volúmenes y hot-reloading

## Variables de Entorno

Crea un archivo `.env` en el directorio raíz con las siguientes variables:

```bash
# Clave API de Gemini (obligatoria)
GEMINI_API_KEY=tu_clave_api_de_gemini_aqui

# Clave secreta para JWT (cambia en producción)
SECRET_KEY=your_production_secret_key_here_change_it

# Entorno
ENVIRONMENT=production
```

## Instrucciones de Uso

### Desarrollo

1. Crear archivo `.env` con las variables de entorno
2. Ejecutar:
   ```bash
   docker-compose -f docker-compose.dev.yml up --build
   ```

### Producción

1. Crear archivo `.env` con las variables de entorno
2. Ejecutar:
   ```bash
   docker-compose up --build
   ```

## Servicios Incluidos

- **Frontend**: React con Vite en el puerto 5173 (desarrollo) o 3000 (producción)
- **Backend**: FastAPI en el puerto 8000
- **Base de datos**: PostgreSQL en el puerto 5432
- **Redis**: Para cache y sesiones en el puerto 6379
- **Nginx**: Proxy reverso en los puertos 8080 y 8443 (producción)

## Configuración de SSL (Producción)

Para habilitar HTTPS:
1. Colocar certificados en el directorio `certs/`:
   - `certs/cert.pem`: Certificado SSL
   - `certs/key.pem`: Clave privada
2. Descomentar la sección HTTPS en `nginx.conf`
3. Recrear los contenedores

## Acceso a la Aplicación

- **Frontend (desarrollo)**: http://localhost:5173
- **Frontend (producción)**: http://localhost:8080
- **Backend API**: http://localhost:8000
- **Documentación API**: http://localhost:8000/docs

> **Nota para Google Compute Engine**: Reemplaza `localhost` con la IP pública de tu instancia.

## Usuarios de Prueba

Se crean automáticamente estos usuarios:

| Rol | Email | Contraseña |
|-----|-------|------------|
| Estudiante | estudiante@test.com | password123 |
| Tutor | tutor@test.com | password123 |
| Admin | admin@test.com | password123 |

## Solución de Problemas en Debian 12 y Google Compute Engine

### Error: "Container is unhealthy"

Este error puede ocurrir en ciertos entornos debido a problemas de recursos o configuración:

1. **Verifica el estado de los contenedores**:
   ```bash
   docker-compose ps
   ```

2. **Reinicia los servicios en modo detach**:
   ```bash
   docker-compose down
   docker-compose up -d
   ```

3. **Verifica los logs del contenedor problemático**:
   ```bash
   docker-compose logs database
   ```

4. **En entornos con recursos limitados**, aumenta el tiempo de espera del healthcheck en `docker-compose.yml`:
   ```yaml
   healthcheck:
     test: ["CMD-SHELL", "pg_isready -U psichat_user -d psichat"]
     interval: 30s    # Aumentado de 10s
     timeout: 10s     # Aumentado de 5s
     retries: 10      # Aumentado de 5
   ```

5. **Para entornos Google Compute Engine**, asegúrate de que los puertos requeridos están abiertos en el firewall.