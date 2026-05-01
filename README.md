# 🎯 Parcial Práctico — Seguridad de la Información

## Penetration Testing Lab: CyberNexus Corp

---

## 📋 Briefing del Escenario

Has sido contratado como **pentester externo** por *CyberNexus Corp*, una empresa que ofrece servicios de ciberseguridad. La gerencia sospecha que su propia infraestructura podría ser vulnerable y te ha autorizado a realizar una prueba de penetración completa.

**Alcance autorizado:**
- Servidor web en `http://localhost:8080`
- Servicio SSH expuesto en puerto `2222`
- IP del contenedor: el que asigne Docker

**Objetivo:** Comprometer completamente el sistema y obtener **5 banderas (flags)** que demuestren los distintos niveles de acceso logrados.

---

## 🚀 Cómo desplegar el laboratorio

```bash
# Levantar el laboratorio
docker-compose up -d --build

# Verificar que está corriendo
docker ps

# Detener cuando termines
docker-compose down
```

**URL del sitio:** http://localhost:8080
**SSH:** `ssh <usuario>@localhost -p 2222`

---

## 🚩 Banderas a obtener

| # | Categoría | Pista |
|---|-----------|-------|
| 1 | Reconocimiento | "Antes de atacar, enumera." |
| 2 | XSS | "Los comentarios no son seguros..." |
| 3 | SQL Injection | "La base de datos esconde más de lo que muestra." |
| 4 | Esteganografía | "Una imagen vale más que mil palabras... y a veces esconde más." |
| 5 | Privilege Escalation | "El root es solo dos pasos más allá." |

Cada bandera tiene el formato: `FLAG_N{texto_descriptivo}`

---

## 📝 Entregables

Debes entregar un **informe técnico de pentesting** que incluya:

### 1. Resumen Ejecutivo
- Descripción general técnica del laboratorio 

### 2. Metodología
- Herramientas utilizadas

### 3. Hallazgos detallados (por cada vulnerabilidad)
Para cada una de las 5 vulnerabilidades documenta:
- **Nombre y categoría** (OWASP Top 10 si aplica)
- **Severidad CVSS** (calculada)
- **Descripción técnica**
- **Evidencias** (screenshots, comandos, payloads)
- **La bandera obtenida**
- **Pasos de explotación reproducibles**

### 4. Conclusiones
- Riesgos críticos identificados

---

## ⚠️ Reglas del Parcial

1. **No ataques otros sistemas.** Solo el contenedor del laboratorio.
2. **No compartas banderas** con otros estudiantes.
3. **Documenta cada paso.** Si no está en el informe, no cuenta.
4. **El informe es individual.** Cada estudiante debe entregar el suyo.

---

## 🛠️ Herramientas Recomendadas

- `nmap` — escaneo de puertos
- `gobuster` / `dirb` / `ffuf` — fuzzing de directorios
- `curl` / `wget` — interacción HTTP
- Burp Suite / OWASP ZAP — proxy interceptor
- `sqlmap` — automatización de SQLi (úsalo con criterio)
- `binwalk` / `foremost` / `steghide` / `exiftool` — análisis forense de archivos
- `linpeas.sh` / `linenum.sh` — enumeración post-explotación

---

## 💡 Tips Generales

- **Empieza por reconocimiento.** El 50% de un buen pentest es enumeración.
- **Lee el código fuente** de las páginas web (Ctrl+U en el navegador).
- **Inspecciona los headers HTTP** y los archivos como `robots.txt`, `sitemap.xml`.
- **No subestimes las imágenes** — pueden contener mucho más de lo que ves.
- **Cuando pivotes a otro usuario, enumera de nuevo:** `sudo -l`, SUID, capabilities, cron jobs.

## 🎓 Buena suerte

Recuerda: en pentesting, la persistencia y el método importan más que el conocimiento previo. Si te trabas, regresa a enumeración.

> *"There is no patch for human curiosity."* — Anonymous
