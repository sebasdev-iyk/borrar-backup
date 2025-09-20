# Usar una imagen base de Python
FROM python:3.9-slim

# Establecer el directorio de trabajo
WORKDIR /app

# Variables de entorno
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Instalar dependencias del sistema necesarias
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        gcc \
        postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Copiar archivos de requerimientos
COPY requirements.txt .

# Instalar dependencias de Python
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

# Crear directorios necesarios
RUN mkdir -p logs ml_models/emotion_detection ml_models/style_classification uploads temp

# Copiar el código de la aplicación
COPY . .

# Crear usuario no root para seguridad
RUN adduser --disabled-password --gecos '' appuser \
    && chown -R appuser:appuser /app
USER appuser

# Establecer PYTHONPATH para resolver importaciones
ENV PYTHONPATH=/app

# Exponer el puerto que utilizará la aplicación
EXPOSE 8000

# Comando para ejecutar la aplicación (será sobreescrito por docker-compose)
CMD ["/app/init_backend.sh"]