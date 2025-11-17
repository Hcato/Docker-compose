FROM node:18-alpine

WORKDIR /app

# Instalar servidor HTTP simple
RUN npm install --global http-server

# Copiar archivos del frontend
COPY index.html .
COPY . .

# Exponer puerto 8080 (puerto no privilegiado)
EXPOSE 8080

# Servir archivos estáticos en puerto 8080
CMD ["http-server", "-p", "8080", "--gzip", "-c-1"]
