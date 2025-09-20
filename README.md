# 🚀 PsiChatV2 - Guía de Instalación Completa

## 📋 Requisitos del Sistema

### Software Necesario:
- **Docker** y **Docker Compose**

### Sistema Operativo:
- ✅ **Windows 10/11**
- ✅ **macOS 10.15+**
- ✅ **Ubuntu 20.04+ / Debian 11+**

## 🎯 Instalación con Docker (Recomendado)

### 1. Clonar el repositorio
```bash
git clone <url_del_repositorio>
cd PSICHAT-FINAL
```

### 2. Configurar variables de entorno
```bash
# Copiar archivo de ejemplo para backend
cp backend/.env.example backend/.env

# Editar configuración (opcional)
nano backend/.env  # o notepad .env en Windows
```

**Importante:** Debes obtener una clave API de Gemini y agregarla en el archivo `backend/.env`:
```
GEMINI_API_KEY=tu_clave_api_de_gemini_aqui
```

### 3. Iniciar la aplicación
```bash
# Para entorno de desarrollo
docker-compose up -d

# Para entorno de producción
docker-compose -f docker-compose.prod.yml up -d
```

### 4. Acceso a la Aplicación
- **Aplicación**: http://localhost:8080
- **Backend API**: http://localhost:8000
- **Documentación API**: http://localhost:8000/docs

## 👥 Usuarios de Prueba

Se crean automáticamente estos usuarios:

| Rol | Email | Contraseña |
|-----|-------|------------|
| Tutor | tutor.pedro@academia.edu.bo | 12345678 |
| Estudiante | anthonycondori860@gmail.com | acuerdatepes1 |

## 🔧 Configuración Avanzada

### Variables de Entorno (backend/.env)

```bash
# Entorno
ENVIRONMENT=production
DEBUG=false

# Seguridad
SECRET_KEY=tu_clave_secreta_aqui_cambiala_en_produccion

# Base de datos
DATABASE_URL=postgresql://psichat_user:psichat_password@database:5432/psichat

# Gemini AI (requerido)
GEMINI_API_KEY=tu_clave_api_de_gemini

# Logging
LOG_LEVEL=INFO
```

## 🐛 Solución de Problemas

### Error: "Puerto en uso"
- Asegúrate de que no haya otros servicios usando los puertos 8080, 8443, 3000, 8000
- Puedes cambiar los puertos en los archivos docker-compose.yml o docker-compose.prod.yml

### Error: "Permisos denegados en init_backend.sh"
```bash
# En Linux/macOS, dar permisos de ejecución:
chmod +x backend/init_backend.sh
```

### Error: "Contenedores no inician"
```bash
# Ver logs de un contenedor específico:
docker logs nombre_del_contenedor

# Reiniciar todos los contenedores:
docker-compose down
docker-compose up -d
```

## 📞 Soporte

Si encuentras problemas:

1. **Verificar logs**: `docker logs nombre_del_contenedor`
2. **Revisar configuración**: archivo `backend/.env`
3. **Verificar puertos**: 8080 (nginx), 3000 (frontend), 8000 (backend)
4. **Reconstruir contenedores**: `docker-compose build --no-cache`

## 🎉 ¡Listo!

Tu aplicación PsiChatV2 está lista para usar con Docker.

**Recuerda:**
- La aplicación es completamente funcional con PostgreSQL
- Puedes personalizar la configuración según tus necesidades
- Para producción, asegúrate de cambiar las claves secretas