import express from 'express';
import cors from 'cors';
import rutasDispositivos from './rutas/dispositivos.js';
import rutasEventos from './rutas/eventos.js';
import { manejadorErrores, rutaNoEncontrada } from './middlewares/errores.js';

export const app = express();

app.use(cors());
app.use(express.json({ limit: '2mb' })); // 2mb: deja margen para fotoBase64 en lotes futuros

app.get('/api/salud', (req, res) => res.json({ estado: 'ok' }));

app.use('/api/dispositivos', rutasDispositivos);
app.use('/api/eventos', rutasEventos);

app.use(rutaNoEncontrada);
app.use(manejadorErrores);
