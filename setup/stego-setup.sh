#!/bin/bash
# =============================================================================
# Configuración de Esteganografía (Doble Capa)
# =============================================================================
# 
# CAPA 1 (steghide / LSB):
#   - Imagen: office_view.jpg
#   - Contiene un .txt embebido con una pista que apunta a team_retreat.jpg
#   - Sin passphrase: steghide extract -sf office_view.jpg -p ""
#
# CAPA 2 (concatenación ZIP):
#   - Imagen: team_retreat.jpg
#   - Contiene un ZIP concatenado con FLAG_4 + credenciales SSH de devops
#   - Detectable con: binwalk, foremost, file, xxd, strings, unzip
#
# Flujo del estudiante:
#   1. Descarga todas las imágenes de la galería
#   2. Prueba steghide en cada una → encuentra pista en office_view.jpg
#   3. La pista lo lleva a investigar team_retreat.jpg
#   4. Usa binwalk/strings/unzip → obtiene FLAG_4 + creds SSH
# =============================================================================

set -e

echo "[+] Configurando esteganografía de doble capa..."

GALLERY_DIR="/var/www/html/assets/images/gallery"
mkdir -p "$GALLERY_DIR"

# -----------------------------------------------------------------------------
# Instalar herramientas necesarias (steghide para LSB)
# -----------------------------------------------------------------------------
apt-get update && apt-get install -y --no-install-recommends \
    imagemagick \
    zip \
    steghide \
    python3-pil && \
    rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Generar todas las imágenes base (JPG legítimas)
# -----------------------------------------------------------------------------
python3 << 'PYEOF'
from PIL import Image, ImageDraw, ImageFont
import random

random.seed(42)  # reproducible

def make_image(filename, title, subtitle, palette):
    """Genera una imagen JPG decorativa."""
    bg, accent, line_color = palette
    img = Image.new('RGB', (800, 600), color=bg)
    draw = ImageDraw.Draw(img)

    # Cuadrícula sutil
    for i in range(0, 800, 40):
        draw.line([(i, 0), (i, 600)], fill=line_color, width=1)
    for i in range(0, 600, 40):
        draw.line([(0, i), (800, i)], fill=line_color, width=1)

    # Círculos decorativos
    for _ in range(15):
        x = random.randint(0, 800)
        y = random.randint(0, 600)
        r = random.randint(20, 80)
        draw.ellipse([x-r, y-r, x+r, y+r], outline=accent, width=2)

    try:
        font_large = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 48)
        font_small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 20)
    except:
        font_large = ImageFont.load_default()
        font_small = ImageFont.load_default()

    draw.text((200, 240), title, fill=accent, font=font_large)
    draw.text((250, 320), subtitle, fill=(150, 200, 220), font=font_small)

    img.save(filename, 'JPEG', quality=85)
    print(f"  -> {filename}")

# Imagenes con datos ocultos (las protagonistas)
make_image('/tmp/office_view.jpg',  'CyberNexus HQ',     'Headquarters Office View', 
           ((20, 30, 50), (100, 200, 255), (30, 45, 70)))
make_image('/tmp/team_retreat.jpg_base', 'CyberNexus Team', 'Annual Retreat 2024',
           ((13, 17, 23), (0, 230, 255), (20, 30, 45)))

# Imagenes senuelo (decoys) - sin datos ocultos
make_image('/tmp/server_room.jpg',  'Datacenter',         'Server Room Tour',
           ((20, 40, 60), (180, 100, 255), (30, 50, 75)))
make_image('/tmp/conference.jpg',   'CyberCon 2024',      'Industry Conference',
           ((60, 30, 70), (255, 150, 200), (75, 40, 85)))
make_image('/tmp/hackathon.jpg',    'Internal Hackathon', 'Capture The Flag',
           ((30, 60, 50), (100, 255, 150), (40, 75, 60)))

print("[+] Imagenes base generadas")
PYEOF

# -----------------------------------------------------------------------------
# CAPA 1: steghide en office_view.jpg
# Embebemos una "pista" que apunta a team_retreat.jpg
# -----------------------------------------------------------------------------
cat > /tmp/hint.txt << 'EOF'
============================================================
   STEGANOGRAPHY HINT - Layer 1 of 2
============================================================

Has encontrado el primer mensaje oculto usando steghide
(tecnica LSB / Least Significant Bit).

Pero esta imagen no contiene la flag completa, solo una pista:

  -> Investiga la imagen del retiro anual del equipo.
  -> El archivo se llama "team_retreat.jpg".
  -> Esa imagen usa una tecnica DIFERENTE de esteganografia.
  -> Pista: no todo lo que se esconde se hace en los pixeles.
     A veces basta con concatenar archivos.

Herramientas que pueden ayudarte en la siguiente capa:
  - binwalk
  - foremost
  - file
  - xxd / strings
  - unzip

Sigue adelante!
-- IT Department
============================================================
EOF

# steghide embed sin passphrase (-p "")
echo "[+] Embebiendo pista en office_view.jpg con steghide (LSB)..."
steghide embed -cf /tmp/office_view.jpg -ef /tmp/hint.txt -p "" -q

# Mover la imagen al directorio de la galeria
mv /tmp/office_view.jpg "$GALLERY_DIR/office_view.jpg"

# -----------------------------------------------------------------------------
# CAPA 2: concatenacion ZIP en team_retreat.jpg
# Contiene FLAG_4 y credenciales SSH
# -----------------------------------------------------------------------------
mkdir -p /tmp/stego_payload
cat > /tmp/stego_payload/credentials.txt << 'EOF'
============================================================
   CONFIDENTIAL - INTERNAL NOTE
============================================================

FLAG_4{st3g0_d0ubl3_l4y3r_lsb_4nd_c0nc4t_pwn3d}

Internal Reminder:
------------------
The 'devops' user account password has been set to:
   Sup3rS3cr3t_D3v0ps_2024!

Please use this for SSH access on port 22.

This password should only be shared with authorized 
team members. The user 'devops' has limited sudo 
privileges for system maintenance.

-- IT Department
============================================================
EOF

# Comprimir en ZIP
cd /tmp/stego_payload && zip -q /tmp/secret.zip credentials.txt

# Concatenar ZIP al final del JPG base
cat /tmp/team_retreat.jpg_base /tmp/secret.zip > "$GALLERY_DIR/team_retreat.jpg"

# -----------------------------------------------------------------------------
# Mover imagenes senuelo al directorio de la galeria
# -----------------------------------------------------------------------------
mv /tmp/server_room.jpg "$GALLERY_DIR/server_room.jpg"
mv /tmp/conference.jpg "$GALLERY_DIR/conference.jpg"
mv /tmp/hackathon.jpg "$GALLERY_DIR/hackathon.jpg"

# -----------------------------------------------------------------------------
# Limpiar archivos temporales
# -----------------------------------------------------------------------------
rm -rf /tmp/stego_payload /tmp/secret.zip /tmp/hint.txt /tmp/team_retreat.jpg_base

# -----------------------------------------------------------------------------
# Permisos correctos
# -----------------------------------------------------------------------------
chown -R www-data:www-data /var/www/html/assets/images/gallery
chmod -R 644 /var/www/html/assets/images/gallery/*.jpg

echo "[+] Esteganografia de doble capa configurada"
echo "    CAPA 1 -> office_view.jpg  (steghide / LSB, sin passphrase)"
echo "    CAPA 2 -> team_retreat.jpg (ZIP concatenado al JPG)"
echo "    Decoys -> server_room.jpg, conference.jpg, hackathon.jpg"
