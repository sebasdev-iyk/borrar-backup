# Usar una imagen base de Node.js
FROM node:20-alpine

# Establecer el directorio de trabajo
WORKDIR /app

# Variables de entorno
ENV NODE_ENV=development

# Instalar dependencias del sistema necesarias
RUN apk add --no-cache bash

# Copiar package.json y package-lock.json (si existe)
COPY package*.json ./

# Instalar dependencias (incluyendo dependencias de desarrollo para Vite)
# Usar npm install en lugar de npm ci para evitar problemas de red
RUN npm install && npm cache clean --force

# Crear directorio para node_modules
RUN mkdir -p node_modules/.bin

# Crear usuario no root para seguridad
RUN addgroup -g 1001 -S nodejs
RUN adduser -S nextjs -u 1001

# Copiar el código de la aplicación
COPY . .

# Cambiar el propietario de los archivos al usuario no root
RUN chown -R nextjs:nodejs /app
USER nextjs

# Exponer el puerto que utilizará la aplicación
EXPOSE 5173

# Comando para ejecutar la aplicación
CMD ["npm", "run", "dev"]