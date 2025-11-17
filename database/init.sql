-- Script de inicialización de la base de datos de Héctor Alonso Molina Jiménez

-- Crear tabla de datos si no existe
CREATE TABLE IF NOT EXISTS datos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Crear índice en email para búsquedas rápidas
CREATE INDEX IF NOT EXISTS idx_datos_email ON datos(email);

-- Insertar datos iniciales de demostración
INSERT INTO datos (nombre, email) VALUES 
    ('Héctor Alonso Molina Jiménez', 'hector.molina@example.com'),
    ('Juan García', 'juan.garcia@example.com'),
    ('María López', 'maria.lopez@example.com');

-- Mostrar información de la tabla
SELECT 'Base de datos de Héctor Alonso Molina Jiménez inicializada correctamente' AS mensaje;
