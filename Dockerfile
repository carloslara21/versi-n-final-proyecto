# Multi-stage Dockerfile para app Vite + React
# Build con Node, servir con Nginx (SPA fallback)

FROM node:18-alpine AS builder
WORKDIR /app

# Instalar dependencias
COPY package.json package-lock.json* ./
RUN npm ci --silent

# Copiar el resto del código
COPY . .

# Argumentos para inyectar variables VITE_* en tiempo de build
ARG VITE_API_URL
ARG VITE_API_KEY

# Crear archivo .env.production con las variables necesarias para Vite
RUN echo "VITE_API_URL=${VITE_API_URL}" > .env.production \
  && echo "VITE_API_KEY=${VITE_API_KEY}" >> .env.production

# Construir la app (modo production por defecto)
RUN npm run build

FROM nginx:stable-alpine

# Copiar archivos estáticos construidos
COPY --from=builder /app/dist /usr/share/nginx/html

# Copiar configuración de nginx para SPA
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
