import { prisma } from '../prismaClient.js';

const SEVERIDADES_VALIDAS = ['leve', 'moderado', 'fuerte'];

function validarEvento(body) {
  const { claveCliente, magnitud, severidad, ocurridoEn, dispositivoId } = body;
  if (!dispositivoId || !claveCliente || magnitud == null || !ocurridoEn) {
    return 'Faltan campos obligatorios';
  }
  if (!SEVERIDADES_VALIDAS.includes(severidad)) {
    return 'severidad debe ser leve, moderado o fuerte';
  }
  if (Number.isNaN(Number(magnitud)) || Number(magnitud) < 0) {
    return 'magnitud invalida';
  }
  if (new Date(ocurridoEn) > new Date(Date.now() + 60000)) {
    return 'Marca de tiempo en el futuro';
  }
  return null;
}

async function upsertEvento(body) {
  const { dispositivoId, claveCliente, magnitud, severidad,
    latitud, longitud, precisionM, ocurridoEn } = body;

  // upsert = idempotencia. Un reintento del mismo evento devuelve el mismo registro.
  return prisma.eventoImpacto.upsert({
    where: { dispositivoId_claveCliente: { dispositivoId, claveCliente } },
    update: {},
    create: {
      dispositivoId, claveCliente, magnitud, severidad,
      latitud, longitud, precisionM,
      ocurridoEn: new Date(ocurridoEn),
    },
  });
}

export async function crearEvento(req, res, next) {
  try {
    const error = validarEvento(req.body);
    if (error) return res.status(error.includes('futuro') ? 422 : 400).json({ error });

    const existente = await prisma.eventoImpacto.findUnique({
      where: {
        dispositivoId_claveCliente: {
          dispositivoId: req.body.dispositivoId,
          claveCliente: req.body.claveCliente,
        },
      },
    });

    const evento = await upsertEvento(req.body);
    res.status(existente ? 200 : 201).json(evento);
  } catch (e) {
    next(e);
  }
}

export async function crearLote(req, res, next) {
  try {
    const { eventos } = req.body;
    if (!Array.isArray(eventos) || eventos.length === 0) {
      return res.status(400).json({ error: 'eventos debe ser un arreglo no vacio' });
    }

    // 207 Multi-Status: cada item de la cola offline se resuelve por separado,
    // un evento invalido no debe tumbar el resto del lote.
    const resultado = [];
    for (const item of eventos) {
      const error = validarEvento(item);
      if (error) {
        resultado.push({ claveCliente: item.claveCliente ?? null, estado: 'rechazado', error });
        continue;
      }
      try {
        const existente = await prisma.eventoImpacto.findUnique({
          where: {
            dispositivoId_claveCliente: {
              dispositivoId: item.dispositivoId,
              claveCliente: item.claveCliente,
            },
          },
        });
        const evento = await upsertEvento(item);
        resultado.push({
          claveCliente: item.claveCliente,
          estado: existente ? 'ya_existia' : 'creado',
          id: evento.id,
        });
      } catch (e) {
        resultado.push({ claveCliente: item.claveCliente, estado: 'error', error: e.message });
      }
    }

    res.status(207).json({ resultado });
  } catch (e) {
    next(e);
  }
}

export async function listarEventos(req, res, next) {
  try {
    const { desde, hasta, severidad, pagina = '1', tamano = '20' } = req.query;

    const where = {};
    if (severidad) {
      if (!SEVERIDADES_VALIDAS.includes(severidad)) {
        return res.status(400).json({ error: 'severidad invalida' });
      }
      where.severidad = severidad;
    }
    if (desde || hasta) {
      where.ocurridoEn = {};
      if (desde) where.ocurridoEn.gte = new Date(desde);
      if (hasta) where.ocurridoEn.lte = new Date(hasta);
    }

    const numeroPagina = Math.max(1, parseInt(pagina, 10) || 1);
    const porPagina = Math.min(100, Math.max(1, parseInt(tamano, 10) || 20));

    const [datos, total] = await Promise.all([
      prisma.eventoImpacto.findMany({
        where,
        orderBy: { ocurridoEn: 'desc' },
        skip: (numeroPagina - 1) * porPagina,
        take: porPagina,
      }),
      prisma.eventoImpacto.count({ where }),
    ]);

    res.status(200).json({ datos, total, pagina: numeroPagina, tamano: porPagina });
  } catch (e) {
    next(e);
  }
}

export async function resumenEventos(req, res, next) {
  try {
    // Conteo por severidad y por dia, calculado en el servidor.
    const filas = await prisma.$queryRaw`
      SELECT date_trunc('day', ocurrido_en) AS dia,
             severidad,
             COUNT(*)::int AS total
      FROM evento_impacto
      GROUP BY dia, severidad
      ORDER BY dia DESC`;

    res.status(200).json(filas);
  } catch (e) {
    next(e);
  }
}
