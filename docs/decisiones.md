# Decisiones técnicas — P1 Bitácora sísmica CEET

> Este es el archivo que más pesa en la nota (ver actividad, sección 1.3). Cada
> valor de esta tabla nace como una hipótesis razonada; el equipo debe
> reemplazar los `TODO` por evidencia real tomada en la semana 5 del
> cronograma (pruebas y calibración) antes de la sustentación.

## Umbral de impacto (`umbralImpactoPorDefecto = 15.0`)

- **Qué es**: magnitud mínima del vector acelerómetro sin gravedad
  (`sqrt(x²+y²+z²)`, en m/s²) para considerar que hubo un golpe.
- **Por qué 15.0 como punto de partida**: caminar y subir escaleras con el
  celular en el bolsillo genera picos típicos de 8–12 m/s²; un golpe contra
  una mesa o una caída corta supera fácilmente 20 m/s². 15.0 deja margen
  sobre el ruido de manipulación normal sin exigir un impacto severo.
- **TODO del equipo**: registrar en una tabla la magnitud pico de al menos
  10 eventos de "manipulación normal" (caminar, meter el celular al bolsillo,
  dejarlo sobre el escritorio) y 10 "impactos reales" (dejar caer una carpeta
  sobre la mesa donde está el equipo, un golpe controlado). El umbral final
  debe quedar entre el máximo de los primeros y el mínimo de los segundos.

## Tiempo de reposo (`reposoImpactoPorDefecto = 900 ms`)

- **Qué es**: ventana mínima entre dos eventos consecutivos para no contar
  el mismo golpe como varios (un impacto real genera varias oscilaciones que
  cruzan el umbral en milisegundos).
- **Por qué 900 ms como punto de partida**: es mayor que la duración típica
  de la vibración residual de un golpe seco sobre una superficie rígida
  (100–400 ms) y deja margen para golpes con rebote.
- **TODO del equipo**: contar cuántos eventos genera un solo golpe controlado
  con el reposo en 0 ms (deshabilitado) y ajustar el valor hasta que un golpe
  produzca exactamente un evento, en al menos 5 repeticiones.

## Umbrales de severidad (`calcularSeveridad`)

| Rango de magnitud | Severidad |
|---|---|
| `< 20` | leve |
| `20 – 34.99` | moderado |
| `>= 35` | fuerte |

- **TODO del equipo**: estos tres tramos son un punto de partida proporcional
  al umbral de detección (leve ≈ umbral, fuerte ≈ 2.3× el umbral). Ajustar
  con los mismos datos de calibración del umbral de impacto.

## GPS: `getLastKnownPosition()` antes que `getCurrentPosition()`

- **Por qué**: `getLastKnownPosition()` devuelve de inmediato la última
  posición cacheada por el sistema operativo, sin esperar una nueva
  fijación del GPS. Como el evento debe registrarse en el instante del
  impacto, es preferible una coordenada "casi" exacta e inmediata que
  bloquear el registro del evento esperando el GPS. El timeout de 4 s en
  `getCurrentPosition()` es el respaldo si no hay posición cacheada.
- **Riesgo declarado**: si el dispositivo no se ha movido de sitio, la
  posición cacheada puede tener minutos de antigüedad. Es aceptable para
  este proyecto porque el equipo de laboratorio permanece dentro del
  centro; no lo sería para un caso de uso con movimiento constante.

## Qué pasó al probar en un equipo de gama baja

- **TODO del equipo**: documentar aquí, con el modelo del equipo probado:
  - Si `userAccelerometerEventStream` con `SensorInterval.gameInterval`
    (~20 ms) produce eventos perdidos o con lag notable.
  - Si el umbral calibrado en un equipo gama alta sigue siendo válido
    (los acelerómetros baratos tienen más ruido de base).
  - Comportamiento observado con el GPS desactivado y con el permiso de
    ubicación denegado (debe seguir registrando el evento sin coordenada).

## Por qué la idempotencia se resuelve con `UNIQUE (dispositivo_id, clave_cliente)` + upsert

Si el celular reintenta el envío tras un corte de red, no se puede confiar en
que "si no hay respuesta, no se guardó": la petición pudo llegar y fallar solo
la respuesta. Generar el UUID en el cliente (`claveCliente`) y dejar que el
servidor haga `upsert` sobre la restricción única traslada la responsabilidad
de no duplicar al modelo de datos, no a la lógica de reintentos del cliente.
Es el mismo patrón que usan las pasarelas de pago con una "idempotency key".

## Por qué la sincronización es un lote (`POST /api/eventos/lote`) y no un evento por petición

Una cola offline puede acumular decenas de eventos mientras el equipo estuvo
en una zona sin señal. Subirlos uno por uno multiplica la latencia de red por
el número de eventos pendientes; el endpoint de lote hace una sola ida y
vuelta y devuelve un resultado por ítem (207 Multi-Status), de modo que un
evento inválido no bloquea la subida del resto de la cola.
