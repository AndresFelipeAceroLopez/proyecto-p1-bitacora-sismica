export function manejadorErrores(err, req, res, next) { // eslint-disable-line no-unused-vars
  console.error(err);

  if (err.code === 'P2002') {
    return res.status(409).json({ error: 'Conflicto de unicidad', detalle: err.meta });
  }

  res.status(500).json({ error: 'Error interno del servidor' });
}

export function rutaNoEncontrada(req, res) {
  res.status(404).json({ error: 'Ruta no encontrada' });
}
