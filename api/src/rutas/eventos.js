import { Router } from 'express';
import { crearEvento, crearLote, listarEventos, resumenEventos } from '../controladores/eventos.js';

const router = Router();

router.post('/', crearEvento);
router.post('/lote', crearLote);
router.get('/resumen', resumenEventos);
router.get('/', listarEventos);

export default router;
