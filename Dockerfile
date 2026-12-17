# 1. Imagen base oficial ligera de Node.js en Alpine Linux
FROM node:20-alpine

# 2. Directorio de trabajo dentro del contenedor
WORKDIR /app

# 3. Copiar descriptores de paquetes
COPY package*.json ./

# 4. Instalar dependencias (incluye devDependencies temporalmente para compilar)
RUN npm install --no-audit --no-fund

# 5. Copiar el código fuente del proyecto
COPY . .

# 6. Compilar el bundle de producción con esbuild y limpiar devDependencies
RUN npm run build && npm prune --omit=dev

# 7. Crear directorios para persistencia de archivos subidos y base de datos
RUN mkdir -p uploads/photos uploads/documents uploads/avatars src/data

# 8. Variables de entorno por defecto
ENV NODE_ENV=production
ENV PORT=8000

# 9. Exponer el puerto de la aplicación
EXPOSE 8000

# 10. Verificación automática de salud del contenedor
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 8000) + '/api/v1/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

# 11. Comando de ejecución
CMD ["node", "server.js"]
