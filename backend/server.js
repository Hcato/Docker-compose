const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
require('dotenv').config();

const app = express();
const port = process.env.PORT || 5000;

// Middleware
app.use(cors({
    origin: '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    allowedHeaders: ['Content-Type']
}));
app.use(express.json());

// Configuración de la base de datos
const pool = new Pool({
    user: process.env.DB_USER || 'alon_user',
    password: process.env.DB_PASSWORD || 'alon_password',
    host: process.env.DB_HOST || 'alon-postgres',
    port: process.env.DB_PORT || 5432,
    database: process.env.DB_NAME || 'alon_db'
});

// Logging de conexión
pool.on('error', (err) => {
    console.error('Error en el pool de conexiones:', err);
});

// Inicializar tabla si no existe
async function initializeDatabase() {
    try {
        await pool.query(`
            CREATE TABLE IF NOT EXISTS datos (
                id SERIAL PRIMARY KEY,
                nombre VARCHAR(255) NOT NULL,
                email VARCHAR(255) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);
        console.log('✅ Tabla "datos" inicializada correctamente');
    } catch (error) {
        console.error('❌ Error al inicializar tabla:', error);
    }
}

// Health check endpoint
app.get('/health', (req, res) => {
    res.json({ status: 'ok', message: 'API de cato funcionando correctamente' });
});

// Endpoint especial con apellido: /molina
app.get('/molina', (req, res) => {
    res.json({ 
        nombre_completo: 'Héctor Alonso Molina Jiménez',
        apellido: 'Molina Jiménez',
        base_de_datos: 'hector_db',
        api_version: '1.0.0'
    });
});

// GET todos los datos
app.get('/datos', async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM datos ORDER BY id DESC');
        res.json(result.rows);
    } catch (error) {
        console.error('Error al obtener datos:', error);
        res.status(500).json({ error: 'Error al obtener datos' });
    }
});

// GET un dato por ID
app.get('/datos/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const result = await pool.query('SELECT * FROM datos WHERE id = $1', [id]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Registro no encontrado' });
        }
        
        res.json(result.rows[0]);
    } catch (error) {
        console.error('Error al obtener dato:', error);
        res.status(500).json({ error: 'Error al obtener dato' });
    }
});

// POST agregar nuevo dato
app.post('/datos', async (req, res) => {
    try {
        const { nombre, email } = req.body;
        
        if (!nombre || !email) {
            return res.status(400).json({ error: 'Nombre y email son requeridos' });
        }
        
        const result = await pool.query(
            'INSERT INTO datos (nombre, email) VALUES ($1, $2) RETURNING *',
            [nombre, email]
        );
        
        res.status(201).json(result.rows[0]);
    } catch (error) {
        console.error('Error al agregar dato:', error);
        res.status(500).json({ error: 'Error al agregar dato' });
    }
});

// PUT actualizar dato
app.put('/datos/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const { nombre, email } = req.body;
        
        if (!nombre || !email) {
            return res.status(400).json({ error: 'Nombre y email son requeridos' });
        }
        
        const result = await pool.query(
            'UPDATE datos SET nombre = $1, email = $2 WHERE id = $3 RETURNING *',
            [nombre, email, id]
        );
        
        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Registro no encontrado' });
        }
        
        res.json(result.rows[0]);
    } catch (error) {
        console.error('Error al actualizar dato:', error);
        res.status(500).json({ error: 'Error al actualizar dato' });
    }
});

// DELETE eliminar dato
app.delete('/datos/:id', async (req, res) => {
    try {
        const { id } = req.params;
        
        const result = await pool.query(
            'DELETE FROM datos WHERE id = $1 RETURNING *',
            [id]
        );
        
        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Registro no encontrado' });
        }
        
        res.json({ message: 'Registro eliminado correctamente', data: result.rows[0] });
    } catch (error) {
        console.error('Error al eliminar dato:', error);
        res.status(500).json({ error: 'Error al eliminar dato' });
    }
});

// Estadísticas
app.get('/stats', async (req, res) => {
    try {
        const result = await pool.query('SELECT COUNT(*) as total FROM datos');
        res.json({ 
            total_registros: parseInt(result.rows[0].total),
            api_name: 'Alón Hernández API',
            database: 'alon_db'
        });
    } catch (error) {
        console.error('Error al obtener estadísticas:', error);
        res.status(500).json({ error: 'Error al obtener estadísticas' });
    }
});

// Ruta raíz
app.get('/', (req, res) => {
    res.json({ 
        mensaje: 'Bienvenido a la API de Héctor Alonso Molina Jiménez',
        endpoints: {
            health: '/health',
            nombre_completo: '/molina',
            datos: {
                get_all: 'GET /datos',
                get_one: 'GET /datos/:id',
                create: 'POST /datos',
                update: 'PUT /datos/:id',
                delete: 'DELETE /datos/:id'
            },
            stats: '/stats'
        }
    });
});

// Iniciar servidor
async function start() {
    try {
        await initializeDatabase();
        
        app.listen(port, '0.0.0.0', () => {
            console.log(`🚀 Servidor API de Héctor Alonso Molina Jiménez ejecutándose en puerto ${port}`);
            console.log(`   Endpoint especial: /molina`);
            console.log(`   Base de datos: ${process.env.DB_NAME || 'hector_db'}`);
            console.log(`   Host BD: ${process.env.DB_HOST || 'hector-postgres'}`);
        });
    } catch (error) {
        console.error('❌ Error al iniciar servidor:', error);
        process.exit(1);
    }
}

start();

// Manejo de señales de terminación
process.on('SIGTERM', () => {
    console.log('Cerrando servidor...');
    pool.end();
    process.exit(0);
});
