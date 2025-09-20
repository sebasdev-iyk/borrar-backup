# Usar una imagen base de Node.js
FROM node:20-alpine as build

# Establecer el directorio de trabajo
WORKDIR /app

# Variables de entorno
ENV NODE_ENV=production
ENV VITE_API_URL=http://localhost/api

# Instalar dependencias del sistema necesarias
RUN apk add --no-cache bash

# Copiar package.json y package-lock.json (si existe)
COPY package*.json ./

# Instalar dependencias
RUN npm install && npm cache clean --force

# Copiar archivos de configuración primero
COPY .env* ./

# Copiar el código de la aplicación
COPY . .

# Construir la aplicación
RUN npm run build

# Etapa de producción
FROM nginx:alpine

# Copiar los archivos construidos
COPY --from=build /app/dist /usr/share/nginx/html

# Copiar configuración personalizada de nginx si existe
COPY --from=build /app/nginx.conf /etc/nginx/nginx.conf

# Exponer el puerto
EXPOSE 80

# Iniciar nginx
CMD ["nginx", "-g", "daemon off;"]