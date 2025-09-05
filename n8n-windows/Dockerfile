FROM debian:12

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    curl \
    gnupg \
    git \
    build-essential \
    python3 \
    libreoffice \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Instalar Node.js 18.x
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

# Instalar n8n globalmente
RUN npm install -g n8n

# Configurar zona horaria (puedes cambiarla según tu ubicación)
ENV TZ=America/Mexico_City

# Crear directorio de trabajo
WORKDIR /home/node

# Exponer puerto 5678
EXPOSE 5678

# Comando por defecto
CMD ["n8n", "start"]