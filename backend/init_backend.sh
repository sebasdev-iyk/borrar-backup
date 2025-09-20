#!/bin/bash
# init_backend.sh - Script para inicializar el backend con las variables de entorno correctas

# Crear directorios necesarios
mkdir -p logs ml_models/emotion_detection ml_models/style_classification uploads temp

# Inicializar base de datos
echo "Inicializando base de datos..."
python init_db.py

# Crear usuarios de prueba
echo "Creando usuarios de prueba..."
python app/create_test_users.py

# Iniciar servidor
echo "Iniciando servidor..."
exec uvicorn app.main:app --host 0.0.0.0 --port 8000