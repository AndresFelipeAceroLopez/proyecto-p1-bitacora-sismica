import { prisma } from '../prismaClient.js';

export async function registrarDispositivo(req, res, next) {
  try {
    const { identificador, modelo } = req.body;
    if (!identificador) {
      return res.status(400).json({ error: 'identificador es obligatorio' });
    }

    // upsert: si el equipo ya se registro antes, se devuelve el mismo id.
    const dispositivo = await prisma.dispositivo.upsert({
      where: { identificador },
      update: {},
      create: { identificador, modelo },
    });

    res.status(201).json({ id: dispositivo.id });
  } catch (e) {
    next(e);
  }
}
