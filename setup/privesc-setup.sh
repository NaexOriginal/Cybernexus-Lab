#!/bin/bash
# =============================================================================
# Configuracion de Escalada de Privilegios (cadena de 2 pivotes)
# =============================================================================
# 
# CADENA COMPLETA:
#   ssh devops -> mateo -> root
#
# VECTOR 1: devops -> mateo
#   - sudo NOPASSWD para devops puede ejecutar /usr/bin/vim como usuario mateo
#   - Tecnica GTFOBins: sudo -u mateo vim -c ':!/bin/sh'
#
# VECTOR 2: mateo -> root
#   - Script Python SUID en /opt/backup_tool.py
#   - Owner: root (SUID activo, ejecuta como root)
#   - Pero los permisos del archivo permiten escritura al grupo,
#     y mateo pertenece a ese grupo (mal config de DevOps)
#   - Mateo modifica el script Python para ejecutar shell como root
#
# Nota importante sobre SUID en scripts:
#   Los kernels modernos de Linux IGNORAN el bit SUID en scripts (#!/...)
#   por seguridad. Por eso usamos un wrapper en C compilado que llama
#   al script Python con privilegios root mantenidos.
# =============================================================================

set -e

echo "[+] Configurando vectores de escalada de privilegios..."

# -----------------------------------------------------------------------------
# Crear el grupo "backup" al que pertenecera mateo
# Esto justifica narrativamente que mateo pueda escribir el script
# -----------------------------------------------------------------------------
groupadd -f backup_team
usermod -aG backup_team mateo

# -----------------------------------------------------------------------------
# VECTOR 1: devops -> mateo
# sudo NOPASSWD: vim como mateo
# -----------------------------------------------------------------------------
cat > /etc/sudoers.d/devops << 'EOF'
# DevOps puede usar vim como mateo para revisar codigo de backend
devops ALL=(mateo) NOPASSWD: /usr/bin/vim
EOF
chmod 440 /etc/sudoers.d/devops

# -----------------------------------------------------------------------------
# Pista en home de devops sobre el permiso sudo
# -----------------------------------------------------------------------------
cat > /home/devops/notes/todo.txt << 'EOF'
TODO List - DevOps
==================
[X] Configurar acceso SSH
[X] Pedir al admin permisos sudo para revisar codigo de Mateo
    (el admin me dio permiso para ejecutar vim como mateo)
[ ] Revisar logs de Apache
[ ] Actualizar scripts de backup
[ ] Coordinar con Mateo sobre el nuevo script en /opt

Recordar: el admin dijo que tengo permisos especiales con vim 
para abrir archivos del codigo de Mateo cuando sea necesario.
Comando: sudo -u mateo vim <archivo>
EOF
chown devops:devops /home/devops/notes/todo.txt

# -----------------------------------------------------------------------------
# VECTOR 2: mateo -> root
# Crear el script Python SUID en /opt
# 
# Como SUID en scripts no funciona, hacemos un wrapper en C:
#   /opt/backup_tool       -> binario C con SUID root (NO modificable)
#   /opt/backup_tool.py    -> script Python que el binario ejecuta
#                              (ESTE SI es modificable por mateo)
# -----------------------------------------------------------------------------

# Script Python original (legitimo)
cat > /opt/backup_tool.py << 'EOF'
#!/usr/bin/env python3
"""
CyberNexus Backup Tool
======================
Realiza backups de directorios criticos del sistema.
Mantenido por Mateo Ramirez (backup_team).
"""
import os
import sys
import shutil
from datetime import datetime

BACKUP_DIR = "/var/backups/cybernexus"

def backup_directory(src):
    """Copia un directorio al area de backups con timestamp."""
    if not os.path.exists(src):
        print(f"[!] Source does not exist: {src}")
        return False
    
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    dest_name = f"{os.path.basename(src.rstrip('/'))}_{timestamp}"
    dest = os.path.join(BACKUP_DIR, dest_name)
    
    os.makedirs(BACKUP_DIR, exist_ok=True)
    
    try:
        if os.path.isdir(src):
            shutil.copytree(src, dest)
        else:
            shutil.copy2(src, dest)
        print(f"[+] Backup created: {dest}")
        return True
    except Exception as e:
        print(f"[!] Backup failed: {e}")
        return False

def main():
    if len(sys.argv) < 2:
        print("Usage: backup_tool <directory>")
        print("Example: backup_tool /etc/apache2")
        sys.exit(1)
    
    print(f"[*] CyberNexus Backup Tool v1.2")
    print(f"[*] Running as UID: {os.getuid()}, EUID: {os.geteuid()}")
    
    backup_directory(sys.argv[1])

if __name__ == "__main__":
    main()
EOF

# Permisos del script Python:
#   - Owner: root
#   - Group: backup_team (al que pertenece mateo)
#   - Mode 664: rw para owner y grupo, r para otros
# Esto permite que mateo (miembro de backup_team) MODIFIQUE el script
chown root:backup_team /opt/backup_tool.py
chmod 664 /opt/backup_tool.py

# -----------------------------------------------------------------------------
# Wrapper en C que ejecuta el script Python (este SI tiene SUID)
# -----------------------------------------------------------------------------
cat > /tmp/backup_tool_wrapper.c << 'EOF'
/*
 * Backup Tool Wrapper
 * Ejecuta /opt/backup_tool.py manteniendo privilegios SUID.
 * Necesario porque Linux ignora SUID en scripts interpretados.
 */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>

int main(int argc, char *argv[]) {
    // Promover privilegios efectivos a reales (SUID)
    setuid(0);
    setgid(0);
    
    // Construir argv para el script Python
    char *new_argv[argc + 2];
    new_argv[0] = "/usr/bin/python3";
    new_argv[1] = "/opt/backup_tool.py";
    for (int i = 1; i < argc; i++) {
        new_argv[i + 1] = argv[i];
    }
    new_argv[argc + 1] = NULL;
    
    execv("/usr/bin/python3", new_argv);
    
    perror("execv failed");
    return 1;
}
EOF

# Compilar el wrapper
apt-get install -y --no-install-recommends gcc libc6-dev > /dev/null 2>&1 || true
gcc /tmp/backup_tool_wrapper.c -o /opt/backup_tool

# Permisos del binario wrapper:
#   - Owner: root (SUID activo)
#   - Mode 4755: SUID + ejecutable para todos
#   - NO escribible por nadie excepto root
chown root:root /opt/backup_tool
chmod 4755 /opt/backup_tool

# Limpiar fuente C
rm /tmp/backup_tool_wrapper.c

# -----------------------------------------------------------------------------
# README en /opt explicando el setup (pista visible)
# -----------------------------------------------------------------------------
cat > /opt/README.md << 'EOF'
# CyberNexus Backup System

This directory contains the internal backup tooling.

## Files

- `backup_tool`     - SUID wrapper binary (root-owned, do not modify)
- `backup_tool.py`  - Python backup logic (maintained by backup_team group)

## Permissions Policy

Members of `backup_team` can edit `backup_tool.py` to add new
backup strategies. The binary wrapper provides the necessary
privileges to read protected directories.

Maintainers: Mateo Ramirez <mateo@cybernexus.local>
EOF
chmod 644 /opt/README.md

# -----------------------------------------------------------------------------
# Notas para mateo sobre el script de backup
# -----------------------------------------------------------------------------
cat > /home/mateo/notes/backup_notes.txt << 'EOF'
Notas sobre /opt/backup_tool
============================

El admin me dio acceso para mantener el script Python en /opt/backup_tool.py
porque pertenezco al grupo backup_team.

El wrapper en C (/opt/backup_tool) tiene SUID root, asi que cuando lo
ejecutas, el script Python corre como root. Esto es necesario para que
pueda leer directorios protegidos como /etc/shadow durante los backups.

IMPORTANTE: Solo modificar logica de backup, no agregar nada raro.
El equipo de seguridad audita estos scripts mensualmente.

-- Mateo
EOF
chown mateo:mateo /home/mateo/notes/backup_notes.txt

# -----------------------------------------------------------------------------
# Bandera intermedia en /home/mateo (verificacion del segundo pivote)
# -----------------------------------------------------------------------------
cat > /home/mateo/.user_flag.txt << 'EOF'
=== USER FLAG (mateo) ===
Has logrado pivotear desde devops hasta mateo.
Ahora necesitas escalar a root.

Pista: Como miembro del grupo backup_team, tienes permiso para
modificar /opt/backup_tool.py. Pero el binario /opt/backup_tool
es SUID root y ejecuta ese script Python.

Que pasaria si el script Python hiciera algo... distinto?
EOF
chown mateo:mateo /home/mateo/.user_flag.txt
chmod 644 /home/mateo/.user_flag.txt

echo "[+] Escalada de privilegios configurada"
echo "    - devops -> mateo via sudo NOPASSWD: vim como mateo"
echo "    - mateo  -> root  via /opt/backup_tool.py escribible (SUID wrapper en C)"
