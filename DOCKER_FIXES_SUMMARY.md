# Resumen de Cambios para Solucionar Problemas de Docker en Debian 12 y Google Compute Engine

## Archivos Creados y Modificados

1. **docker-compose.dev.yml** - Nuevo archivo creado para configuración de desarrollo
2. **DOCKER_INSTRUCTIONS.md** - Actualizado con instrucciones específicas para Debian 12 y GCE
3. **DOCKER_README.md** - Actualizado con información correcta de puertos y solución de problemas
4. **DOCKER_AUTH.md** - Actualizado con información correcta de puertos y solución de problemas

## Problemas Identificados y Soluciones Aplicadas

### 1. Archivo de Desarrollo Faltante
- **Problema**: El archivo `docker-compose.dev.yml` estaba referenciado en la documentación pero no existía
- **Solución**: Creamos un archivo `docker-compose.dev.yml` completo con configuraciones adecuadas para desarrollo

### 2. Información Incorrecta de Puertos
- **Problema**: La documentación mostraba puertos incorrectos para el acceso a la aplicación
- **Solución**: Actualizamos toda la documentación para reflejar los puertos reales:
  - Frontend desarrollo: http://localhost:5173
  - Frontend producción: http://localhost:8080
  - Backend API: http://localhost:8000

### 3. Problemas Específicos de Debian 12 y Google Compute Engine
- **Problema**: Error "container is unhealthy" común en estos entornos
- **Solución**: Añadimos secciones detalladas de solución de problemas:
  - Iniciar servicios en modo detach (`docker-compose up -d`)
  - Verificar estado de contenedores (`docker-compose ps`)
  - Aumentar tiempos de espera en healthchecks para entornos con recursos limitados
  - Verificar reglas de firewall en Google Compute Engine
  - Procedimiento para reiniciar servicios con eliminación de volúmenes si es necesario

### 4. Confusión entre Modos de Desarrollo y Producción
- **Problema**: Comandos incorrectos para iniciar en modo desarrollo
- **Solución**: Corregimos los comandos en la documentación:
  - Desarrollo: `docker-compose -f docker-compose.dev.yml up -d`
  - Producción: `docker-compose up -d`

## Recomendaciones para Ejecución en Google Compute Engine

1. **Antes de desplegar**:
   - Asegurarse de que los puertos 8080, 8443, 8000, 5432 y 6379 están abiertos en el firewall
   - Verificar que la instancia tiene suficientes recursos (mínimo 2 vCPU y 4GB RAM)

2. **Durante el despliegue**:
   - Usar siempre `docker-compose up -d` para iniciar en modo detach
   - Verificar el estado con `docker-compose ps` antes de intentar acceder a la aplicación

3. **Si se encuentra con problemas**:
   - Revisar logs con `docker-compose logs [servicio]`
   - Reiniciar servicios con `docker-compose down && docker-compose up -d`
   - En casos extremos, eliminar volúmenes con `docker-compose down -v` (¡cuidado con la pérdida de datos!)

## Verificación Final

Después de aplicar estos cambios, los usuarios de Debian 12 y Google Compute Engine deberían poder:
1. Iniciar todos los servicios sin errores de "container is unhealthy"
2. Acceder a la aplicación en los puertos correctos
3. Resolver problemas comunes siguiendo las instrucciones de solución de problemas