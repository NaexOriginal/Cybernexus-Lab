# =============================================================================
# CyberNexus Corp - Laboratorio de Pentesting
# Parcial de Seguridad de la Información
# =============================================================================

FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Bogota

# -----------------------------------------------------------------------------
# Instalación de paquetes base
# -----------------------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    apache2 \
    php \
    php-mysql \
    php-gd \
    libapache2-mod-php \
    mariadb-server \
    openssh-server \
    sudo \
    curl \
    nano \
    vim \
    wget \
    net-tools \
    iputils-ping \
    supervisor \
    python3 \
    gcc \
    libc6-dev \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Configuración de Apache
# -----------------------------------------------------------------------------
RUN a2enmod rewrite headers
COPY config/apache-site.conf /etc/apache2/sites-available/000-default.conf

# -----------------------------------------------------------------------------
# Configuración de SSH (permitir password auth para el laboratorio)
# -----------------------------------------------------------------------------
RUN mkdir -p /var/run/sshd && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config

# -----------------------------------------------------------------------------
# Copiar archivos web
# -----------------------------------------------------------------------------
COPY web/ /var/www/html/
RUN chown -R www-data:www-data /var/www/html && \
    chmod -R 755 /var/www/html

# -----------------------------------------------------------------------------
# Copiar scripts de configuración
# -----------------------------------------------------------------------------
COPY setup/ /opt/setup/
COPY db/ /opt/db/
RUN chmod +x /opt/setup/*.sh

# -----------------------------------------------------------------------------
# Configuración de robots.txt con la primera bandera (reconocimiento)
# -----------------------------------------------------------------------------
RUN echo "User-agent: *" > /var/www/html/robots.txt && \
    echo "Disallow: /admin/" >> /var/www/html/robots.txt && \
    echo "Disallow: /backup/" >> /var/www/html/robots.txt && \
    echo "Disallow: /internal/" >> /var/www/html/robots.txt && \
    echo "" >> /var/www/html/robots.txt && \
    echo "# FLAG_1{r3c0n_1s_th3_k3y_t0_3v3ry_pwn}" >> /var/www/html/robots.txt

# -----------------------------------------------------------------------------
# Ejecutar setup completo
# -----------------------------------------------------------------------------
RUN /opt/setup/users.sh && \
    /opt/setup/privesc-setup.sh && \
    /opt/setup/flags.sh && \
    /opt/setup/stego-setup.sh

# -----------------------------------------------------------------------------
# Configuración de MariaDB
# -----------------------------------------------------------------------------
RUN service mariadb start && \
    sleep 3 && \
    mysql < /opt/db/init.sql && \
    service mariadb stop

# -----------------------------------------------------------------------------
# Supervisord para correr múltiples servicios
# -----------------------------------------------------------------------------
COPY config/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 80 22

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
