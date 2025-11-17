FROM node:18-alpine

WORKDIR /app

# Instalar servidor HTTP simple
RUN npm install --global http-server

# Copiar archivos del frontend
COPY index.html .
COPY . .

# Exponer puerto 80
EXPOSE 80

# Servir archivos estáticos en puerto 80
CMD ["http-server", "-p", "80", "--gzip", "-c-1"]
