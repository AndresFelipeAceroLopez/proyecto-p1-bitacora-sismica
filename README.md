# P1 · Bitácora sísmica CEET

Registro y sincronización de eventos de vibración detectados por el propio
equipo. Proyecto del banco de miniproyectos "Desarrollo móvil full-stack con
Flutter, Dart, API REST, base de datos y sensores del dispositivo" (SENA,
Actividad No. 5) — Nivel 1, ~18 horas.

Hardware obligatorio: acelerómetro de usuario · GNSS · motor de vibración ·
estado de conectividad.

## Estructura

```
app/    Flutter — interfaz, VigiaImpactos, cola SQLite, cliente HTTP
api/    Node.js + Express + Prisma — API REST e idempotencia
docs/   Modelo de datos, contrato de API y decisiones.md
```

## Backend (`api/`)

Requisitos: Node.js 20+, PostgreSQL 16 en ejecución.

```bash
cd api
cp .env.example .env      # editar DATABASE_URL con las credenciales locales
npm install
npm run prisma:generate
npm run prisma:deploy     # aplica prisma/migrations/0001_init
npm run dev                # http://localhost:3000
```

Probar el contrato con `api/bitacora-sismica.http` (extensión REST Client de
VS Code) o importándolo en Insomnia/Postman.

Pruebas automatizadas (requieren la base de datos migrada y accesible):

```bash
npm test
```

## App móvil (`app/`)

Este directorio contiene el código Dart de la capa `lib/` y `test/`. Como se
generó fuera de `flutter create`, antes de compilar hay que generar el
andamiaje nativo de plataforma:

```bash
cd app
flutter create . --project-name bitacora_sismica --org com.ceet.sena
flutter pub get
```

`flutter create .` no sobrescribe `lib/` ni `test/` (ya existen), solo agrega
`android/`, `ios/`, etc. Después:

1. En `android/app/src/main/AndroidManifest.xml`, agregar dentro de
   `<manifest>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   <uses-permission android:name="android.permission.VIBRATE" />
   <uses-permission android:name="android.permission.HIGH_SAMPLING_RATE_SENSORS" />
   ```
2. `minSdkVersion` 21 o superior en `android/app/build.gradle`.
3. Con un dispositivo Android físico conectado por USB (el emulador no
   acredita el requisito de hardware del banco):
   ```bash
   flutter run --dart-define=URL_BASE_API=http://10.0.2.2:3000
   ```
   Con dispositivo físico en la misma red que el backend, reemplazar
   `10.0.2.2` por la IP LAN del computador que corre `api/`.

Pruebas que corren sin dispositivo:

```bash
flutter test
```

## Verificación de criterios bloqueantes

- [ ] La app registra el evento con el equipo en modo avión y lo sincroniza
      después (`VigiaImpactos._registrar` encola local antes de llamar a la
      red; `estadoRedProvider` reintenta al recuperar conexión).
- [ ] Reenviar el mismo evento dos veces no crea dos filas
      (`UNIQUE (dispositivo_id, clave_cliente)` + `upsert`, cubierto por
      `api/tests/eventos.test.js`).
- [ ] El umbral y el tiempo de reposo son constantes con nombre, justificadas
      en `docs/decisiones.md`.
- [ ] Las suscripciones al acelerómetro se cancelan al salir de la pantalla
      (`vigiaImpactosProvider` es `Provider.autoDispose` con `ref.onDispose`).

## Pendiente por completar (fuera del alcance de este andamiaje)

- Tomar los datos reales de calibración en `docs/decisiones.md` (semana 5
  del cronograma) y exportar `docs/modelo-datos.png` desde
  `docs/modelo-datos.md`.
- Generar `android/` e `ios/` con `flutter create .` (ver arriba).
- Probar en al menos dos equipos físicos con versiones distintas de Android.
- Completar el informe técnico de 3 páginas y preparar la sustentación.
