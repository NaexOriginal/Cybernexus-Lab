#!/bin/bash
# =============================================================================
# Creacion de usuarios para el laboratorio
# =============================================================================
# www-data -> ya existe (Apache)
# devops    -> primer pivote, accede via SSH con credenciales obtenidas (stego)
# mateo     -> segundo pivote (devops -> mateo via sudo vim)
# root      -> objetivo final (mateo -> root via SUID python en /opt)
# =============================================================================

set -e

echo "[+] Creando usuarios del laboratorio..."

# Usuario devops (primer pivote tras esteganografia)
useradd -m -s /bin/bash -c "DevOps Engineer" devops
echo 'devops:Sup3rS3cr3t_D3v0ps_2024!' | chpasswd

# Usuario mateo (segundo pivote)
useradd -m -s /bin/bash -c "Mateo Ramirez - Backend Dev" mateo
echo 'mateo:M4t30_R4m1r3z_2024' | chpasswd

# Cambiar contrasena de root (no se usa para login pero por consistencia)
echo 'root:N3v3rGu3ssM3_R00t_9999' | chpasswd

# Crear directorio home estructurado para devops
mkdir -p /home/devops/notes /home/devops/scripts /home/devops/backups
chown -R devops:devops /home/devops

# Crear directorio home estructurado para mateo
mkdir -p /home/mateo/projects /home/mateo/notes
chown -R mateo:mateo /home/mateo

# Permitir que www-data tenga shell para la fase post-RCE
usermod -s /bin/bash www-data

echo "[+] Usuarios creados correctamente"
echo "    - devops (primer pivote SSH)"
echo "    - mateo  (segundo pivote)"
echo "    - root   (objetivo final)"
