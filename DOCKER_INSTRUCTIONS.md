# PsiChatV2 - Instrucciones de Dockerización

## Prerrequisitos

Antes de ejecutar PsiChatV2 en contenedores, asegúrate de tener instalado:

- Docker Engine 20.10+
- Docker Compose 1.29+ o Docker Desktop

### Para sistemas Debian 12 (Bookworm) y Google Compute Engine

Si estás ejecutando en Debian 12 o en Google Compute Engine, es posible que necesites realizar configuraciones adicionales:

1. Asegúrate de que tu usuario tenga permisos para ejecutar Docker:
   ```bash
   sudo usermod -aG docker $USER
   # Cierra sesión y vuelve a iniciar para que los cambios surtan efecto
   ```

2. En algunos sistemas Debian, puede ser necesario aumentar los límites del sistema:
   ```bash
   echo 'vm.overcommit_memory = 1' | sudo tee -a /etc/sysctl.conf
   sudo sysctl vm.overcommit_memory=1
   ```

## Estructura de Archivos Creados

Se han creado los siguientes archivos para la dockerización:

```
.
├── docker-compose.yml          # Configuración para producción
├── docker-compose.dev.yml      # Configuración para desarrollo
├── docker-compose.prod.yml     # Configuración para producción (alternativa)
├── DOCKER_README.md            # Este archivo
├── .env.example                # Variables de entorno de ejemplo
├── backend/
│   ├── Dockerfile             # Dockerfile para desarrollo
│   ├── Dockerfile.prod        # Dockerfile optimizado para producción
│   └── .env.prod.example      # Variables de entorno para producción
├── frontend/
│   ├── Dockerfile             # Dockerfile para desarrollo
│   └── Dockerfile.prod        # Dockerfile para producción
└── certs/                     # Directorio para certificados SSL (vacío)
```

## Configuración Inicial

### 1. Variables de Entorno

Crea un archivo `.env` en el directorio raíz del proyecto:

```bash
cp .env.example .env
```

Edita el archivo `.env` y asegúrate de configurar al menos estas variables:

```bash
# Clave API de Gemini (obligatoria)
GEMINI_API_KEY=tu_clave_api_de_gemini_aqui

# Clave secreta para JWT (cambia en producción)
SECRET_KEY=your_production_secret_key_here_change_it
```

### 2. Modelos de Machine Learning

Los modelos de ML deben ser entrenados antes de ejecutar la aplicación. Esto se hace automáticamente en el script de instalación, pero en Docker se puede hacer con:

```bash
# Para entrenar los modelos (desde fuera de los contenedores)
cd backend
python -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
pip install -r requirements.txt
cd ml_models/emotion_detection
python train.py
cd ../style_classification
python train.py
```

O puedes copiar los modelos ya entrenados al directorio correspondiente antes de construir las imágenes.

## Ejecución con Docker Compose

### Desarrollo

Para ejecutar PsiChatV2 en modo desarrollo con hot-reloading:

```bash
docker-compose -f docker-compose.dev.yml up --build
```

Este comando:
- Construye las imágenes de los servicios
- Crea y ejecuta los contenedores
- Monta volúmenes para desarrollo (código fuente, logs)
- Expone los puertos necesarios (5173 para frontend, 8000 para backend)

### Producción

Para ejecutar PsiChatV2 en modo producción:

```bash
docker-compose up --build
```

Este comando:
- Construye las imágenes optimizadas para producción
- Crea y ejecuta los contenedores
- Configura Nginx como proxy reverso
- Expone los puertos 8080 y 8443

> **Nota para Debian 12 y Google Compute Engine**: Si experimentas problemas con contenedores "unhealthy", intenta ejecutar primero `docker-compose up -d` para iniciar los servicios en segundo plano y luego verificar su estado con `docker-compose ps`.

## Servicios Incluidos

1. **Frontend (React + Vite)**:
   - Puerto: 5173 (desarrollo) / 8080, 8443 (producción)
   - Basado en la imagen node:18-alpine

2. **Backend (FastAPI)**:
   - Puerto: 8000
   - Basado en la imagen python:3.9-slim
   - Incluye todas las dependencias del requirements.txt

3. **Base de Datos (PostgreSQL)**:
   - Puerto: 5432
   - Basado en la imagen postgres:15-alpine
   - Datos almacenados en volumen dockerizado

4. **Redis**:
   - Puerto: 6379
   - Basado en la imagen redis:7-alpine
   - Datos almacenados en volumen dockerizado

5. **Nginx (Producción)**:
   - Puertos: 8080, 8443
   - Actúa como proxy reverso y servidor web

## Configuración de SSL (Producción)

Para habilitar HTTPS:

1. Coloca tus certificados SSL en el directorio `certs/`:
   ```
   certs/
   ├── cert.pem    # Certificado
   └── key.pem     # Clave privada
   ```

2. Descomenta la sección HTTPS en `nginx.conf`:
   ```nginx
   # HTTPS server (uncomment and configure SSL certificates)
   server {
       listen 443 ssl http2;
       server_name your-domain.com;
   
       ssl_certificate /etc/nginx/ssl/cert.pem;
       ssl_certificate_key /etc/nginx/ssl/key.pem;
       # ... resto de la configuración
   }
   ```

3. Reconstruye los contenedores:
   ```bash
   docker-compose up --build
   ```

## Usuarios de Prueba

Se crean automáticamente estos usuarios:

| Rol | Email | Contraseña |
|-----|-------|------------|
| Estudiante | estudiante@test.com | password123 |
| Tutor | tutor@test.com | password123 |
| Admin | admin@test.com | password123 |

## Comandos Útiles

### Ver logs de los contenedores

```bash
# Todos los logs
docker-compose logs

# Logs de un servicio específico
docker-compose logs backend

# Logs en tiempo real
docker-compose logs -f
```

### Acceder a un contenedor en ejecución

```bash
# Acceder al contenedor del backend
docker-compose exec backend sh

# Acceder al contenedor de la base de datos
docker-compose exec database sh
```

### Detener y eliminar contenedores

```bash
# Detener contenedores
docker-compose down

# Detener y eliminar volúmenes (¡cuidado! perderás los datos)
docker-compose down -v
```

## Solución de Problemas

### Error: "Port already in use"

Si ves errores de puertos en uso:
1. Verifica qué procesos están usando los puertos:
   ```bash
   lsof -i :8000
   lsof -i :5173
   ```
2. Detén los procesos conflictivos o cambia los puertos en los archivos docker-compose.

### Error: "Permission denied" al crear archivos

En sistemas Linux, puede haber problemas de permisos con volúmenes montados:
1. Asegúrate de que los directorios tienen los permisos correctos:
   ```bash
   sudo chown -R $USER:$USER backend/logs
   sudo chown -R $USER:$USER backend/uploads
   ```

### Error: "Model not found" en ML

Si los modelos de ML no se encuentran:
1. Asegúrate de haber entrenado los modelos antes de construir las imágenes
2. Verifica que los archivos `.joblib` existen en los directorios correctos:
   - `backend/ml_models/emotion_detection/emotion_model.joblib`
   - `backend/ml_models/style_classification/style_model.joblib`

### Error: "Container is unhealthy" en Debian 12 o Google Compute Engine

Este error puede ocurrir en ciertos entornos debido a problemas de recursos, configuración o el modo en que se inician los servicios:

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

5. **Para entornos Google Compute Engine**, asegúrate de que:
   - Los puertos requeridos están abiertos en el firewall de la instancia
   - Tienes suficientes recursos (CPU, memoria) asignados a tu VM
   - Estás usando el comando correcto para iniciar los servicios:
     ```bash
     # En lugar de ejecutar directamente docker-compose up, usa:
     docker-compose up -d  # Para iniciar en segundo plano
     ```

6. **Si el problema persiste**, prueba a eliminar los volúmenes y reiniciar (¡cuidado! perderás los datos):
   ```bash
   docker-compose down -v
   docker-compose up -d
   ```

## Personalización

Puedes personalizar la configuración modificando los siguientes archivos:

- `docker-compose.yml`: Configuración de servicios para producción
- `docker-compose.dev.yml`: Configuración de servicios para desarrollo
- `nginx.conf`: Configuración del servidor web
- `backend/Dockerfile.prod`: Optimización de la imagen de producción
- Variables de entorno en `.env`

## Notas de Seguridad

1. **Cambia las claves por defecto** en producción:
   - `SECRET_KEY` en `.env`
   - Credenciales de la base de datos
   - Clave API de Gemini

2. **No expongas puertos innecesarios** a la red pública

3. **Mantén actualizadas las imágenes base** de Docker

4. **Usa HTTPS en producción** configurando certificados SSL válidos