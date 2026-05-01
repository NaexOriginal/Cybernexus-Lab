#!/bin/bash
# =============================================================================
# Colocacion de Banderas (Flags) del Laboratorio
# =============================================================================
# FLAG_1: Reconocimiento -> robots.txt (ya colocada en Dockerfile)
# FLAG_2: XSS             -> PHPSESSID con prefix FLAG_2 (en includes/header.php)
# FLAG_3: SQL Injection   -> tabla 'flags' en MySQL (en init.sql)
# FLAG_4: Esteganografia  -> oculta en imagenes (en stego-setup.sh)
# FLAG_5: Root            -> /root/flag.txt (este script)
#
# Tambien colocamos banderas intermedias para verificar pivotes:
#   - /home/devops/.user_flag.txt  (primer pivote: SSH)
#   - /home/mateo/.user_flag.txt   (segundo pivote: lo coloca privesc-setup.sh)
# =============================================================================

set -e

echo "[+] Colocando banderas en el sistema..."

# -----------------------------------------------------------------------------
# FLAG_5: Bandera final en /root
# -----------------------------------------------------------------------------
cat > /root/flag.txt << 'EOF'
============================================================
   ____      _               _   _                     
  / ___|   _| |__   ___ _ __| \ | | _____  ___   _ ___ 
 | |  | | | | '_ \ / _ \ '__|  \| |/ _ \ \/ / | | / __|
 | |__| |_| | |_) |  __/ |  | |\  |  __/>  <| |_| \__ \
  \____\__, |_.__/ \___|_|  |_| \_|\___/_/\_\\__,_|___/
       |___/                                            
============================================================

  Felicidades! Has comprometido completamente el sistema.

  FLAG_5{r00t_pwn3d_y0u_4r3_th3_n3w_4dm1n_0f_cyb3rn3xus}

  Cadena de explotacion completada:
  [X] Reconocimiento
  [X] XSS almacenado
  [X] SQL Injection
  [X] Esteganografia (doble capa)
  [X] Privilege Escalation: SSH devops -> mateo -> root

  Ahora documenta todo en tu informe.
============================================================
EOF
chmod 600 /root/flag.txt
chown root:root /root/flag.txt

# -----------------------------------------------------------------------------
# Bandera intermedia en /home/devops (verifica primer pivote SSH)
# -----------------------------------------------------------------------------
cat > /home/devops/.user_flag.txt << 'EOF'
=== USER FLAG (devops) ===
Has logrado acceso SSH como devops gracias a las credenciales
encontradas en la imagen mediante esteganografia.

El siguiente paso es pivotar a otro usuario.

Pista: Revisa que permisos sudo tienes en este usuario.
Comando util: sudo -l

Y recuerda revisar tu directorio de notas.
EOF
chown devops:devops /home/devops/.user_flag.txt
chmod 644 /home/devops/.user_flag.txt

# Nota: la bandera intermedia de mateo se crea en privesc-setup.sh
# para mantener juntas la logica de privesc y sus pistas.

echo "[+] Banderas colocadas correctamente"
