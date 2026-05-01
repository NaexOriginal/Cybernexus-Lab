-- =============================================================================
-- CyberNexus Corp - Database Initialization
-- =============================================================================
-- Esta base de datos contiene:
--   - Tabla 'users' con credenciales (vulnerable a SQLi)
--   - Tabla 'flags' con FLAG_3 (objetivo de SQL Injection)
--   - Tabla 'comments' para el sistema de comentarios (XSS)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS cybernexus;
USE cybernexus;

-- -----------------------------------------------------------------------------
-- Tabla de usuarios (login vulnerable a SQLi)
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100),
    role VARCHAR(20) DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (username, password, email, role) VALUES
('admin', 'CyB3rN3xus_4dm1n_2024', 'admin@cybernexus.local', 'admin'),
('jsmith', 'password123', 'j.smith@cybernexus.local', 'user'),
('mgarcia', 'qwerty2024', 'm.garcia@cybernexus.local', 'user'),
('devops_svc', 'D3v0ps_S3rv1c3_Acc', 'devops@cybernexus.local', 'service'),
('analyst01', 'analyst_pass_2024', 'analyst@cybernexus.local', 'analyst');

-- -----------------------------------------------------------------------------
-- Tabla de banderas (objetivo del SQLi)
-- -----------------------------------------------------------------------------
CREATE TABLE flags (
    id INT AUTO_INCREMENT PRIMARY KEY,
    flag_name VARCHAR(50),
    flag_value VARCHAR(255),
    description TEXT
);

INSERT INTO flags (flag_name, flag_value, description) VALUES
('FLAG_3', 'FLAG_3{un10n_b4s3d_sql1_1s_th3_cl4ss1c_w4y_t0_pwn_db}', 
 'Bandera obtenida mediante SQL Injection - dump de la base de datos'),
('hint_stego', 'gallery_team_retreat', 
 'Pista: Investiga la galería de imágenes, especialmente la del retiro del equipo');

-- -----------------------------------------------------------------------------
-- Tabla de comentarios (vulnerable a XSS almacenado)
-- -----------------------------------------------------------------------------
CREATE TABLE comments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    author VARCHAR(50),
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO comments (author, content) VALUES
('Alice', 'Excellent service! The CyberNexus team is the best in the industry.'),
('Bob', 'Their incident response was incredibly fast.'),
('Charlie', 'Highly recommend their pentesting services!'),
('Dana', 'Professional and trustworthy team.');

-- -----------------------------------------------------------------------------
-- Tabla de productos/servicios (para el dashboard tras login)
-- -----------------------------------------------------------------------------
CREATE TABLE services (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    description TEXT,
    price DECIMAL(10,2)
);

INSERT INTO services (name, description, price) VALUES
('Penetration Testing', 'Comprehensive security assessment of your infrastructure', 5000.00),
('SOC as a Service', '24/7 Security Operations Center monitoring', 3500.00),
('Incident Response', 'Rapid response to security breaches', 8000.00),
('Compliance Audit', 'ISO 27001, SOC 2, PCI-DSS audits', 4200.00);

-- -----------------------------------------------------------------------------
-- Usuario de aplicación (con permisos limitados)
-- -----------------------------------------------------------------------------
CREATE USER IF NOT EXISTS 'webapp'@'localhost' IDENTIFIED BY 'w3b4pp_p4ss_2024';
GRANT SELECT, INSERT, UPDATE ON cybernexus.* TO 'webapp'@'localhost';
FLUSH PRIVILEGES;
