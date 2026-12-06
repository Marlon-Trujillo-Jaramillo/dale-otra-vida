# Spec 001 — Migrar el hosting de Serverpod Cloud a Neon + Render (gratis)

Fecha: 2026-12-05. Estado: código listo; faltan las cuentas (Neon, Render, Brevo) y el primer despliegue.

## 1. Por qué

`scloud project show` dice: **Status: suspended (billing setup incomplete)**. La prueba de Serverpod Cloud terminó el 2026-12-05 a las 19:00. A las ~22:30 la app aún respondía (web y API con 200), pero puede apagarse en cualquier momento. La regla es usar solo infraestructura gratis.

## 2. Qué hay hoy y qué lo reemplaza

| Pieza | Hoy (Serverpod Cloud) | Después |
|---|---|---|
| API (puerto 8080) | Podlet de 256 MB en Europa | **Render web service gratis** (Docker, región Virginia), puerto `$PORT` |
| Web Flutter (puerto 8082) | Servidor web de Serverpod | **Render static site gratis** (CDN, no se duerme). Regla SPA `/* → /index.html` |
| Insights (8081) | Público | No se expone |
| PostgreSQL | Neon de la plataforma (eu-central-1, `default`) | **Neon gratis propio** (AWS us-east-1, cerca de Render y de Colombia), endpoint directo (sin pooler) |
| Fotos (bucket público y privado) | Bucket GCP de la plataforma | `DatabaseCloudStorage` (el `fallback` que ya está en `server.dart`), dentro de Neon. Ver decisión D2 |
| Correo de códigos | `ServerpodCloudEmailIdpConfig` + `scloudAuthEmailKey` (deja de existir) | `EmailIdpConfigFromPasswords` con envío por **API HTTP de Brevo** (Render gratis bloquea SMTP). Ver D1 |
| Secretos | `scloud password` | Variables de entorno en Render: `SERVERPOD_PASSWORD_<nombre>` |
| Configuración | `config/production.yaml` | Variables `SERVERPOD_*` en Render (todas soportadas por `serverpod_shared` 4.1.2) |

## 3. Decisiones (Marlon)

- **D1. Correo:** Brevo (300 correos/día gratis, basta verificar un remitente, sin dominio) — recomendado. Alternativa: Resend (pide dominio propio).
- **D2. Fotos:** en la base de datos (cero cuentas nuevas; Neon gratis da 0,5 GB). Si las fotos pasan de ~300 MB, mover a Cloudflare R2 (`serverpod_cloud_storage_s3_compat`, 10 GB gratis). Se decide con el tamaño real del volcado.
- **D3. Contraseñas de correo:** el pepper `emailSecretHashPepper` lo generó la plataforma y `scloud` no permite leerlo. Con un pepper nuevo, **las cuentas con correo y contraseña no podrán entrar** hasta usar "¿Olvidaste tu contraseña?". Quienes entran con Google no se ven afectados. Las sesiones abiertas se cierran (cambia la llave JWT). Hay que avisar a los usuarios.
- **D4. Siempre despierto:** Render gratis se duerme a los 15 min (despertar ~30–80 s, como pasó en Lavadero). Ping cada 10 min desde cron-job.org a la raíz de la API (no toca la base). Ojo: las 750 h/mes de Render se comparten con el demo de Lavadero; los dos despiertos todo el mes no caben.

## 4. Cambios en el código

1. `lib/server.dart`
   - Correo: `EmailIdpConfigFromPasswords` (o la config base) con `sendRegistrationVerificationCode`, `sendPasswordResetVerificationCode` y `sendOtpLoginVerificationCode` que llaman a Brevo (`POST https://api.brevo.com/v3/smtp/email`, cabecera `api-key`) con el paquete `http` que ya está. Si falla el envío: registrar y no propagar (igual que hoy). En development/test, solo log.
   - Health checks: `healthCheckInterval = Duration.zero` para que la base de Neon pueda dormirse (si no, Serverpod escribe cada minuto y se gastan las 100 CU-h del plan gratis). Futuras llamadas: `SERVERPOD_FUTURE_CALL_ENABLED=false` (el código no las usa).
   - Quitar `FlutterRoute` solo si el web server se apaga; si no, dejarlo (no estorba).
2. `Dockerfile`: `ENTRYPOINT` que pase `SERVERPOD_API_SERVER_PORT=$PORT`; aplicar migraciones al arrancar (`--apply-migrations`).
3. `render.yaml` (Blueprint) en la raíz: el web service (Docker) y el static site (`flutter build web --dart-define=SERVER_URL=https://<api>.onrender.com/`). El build de Flutter en Render no tiene SDK: se compila en GitHub Actions y se publica la carpeta, o se usa el script de build del static site con FVM. Se decide al implementar; preferir Actions.
4. URLs: `legal.dart`, `web/index.html` (og:url), `pubspec.yaml` (script `flutter_build`), README y `docs/arquitectura-tecnica.md`.
5. `scloud.yaml` y `.scloudignore` borrados (el proyecto de Serverpod Cloud ya no sirve).

## 5. Datos: se empieza vacío

Decisión de Marlon (2026-12-05): **no se conservan datos**. Con el proyecto suspendido, `scloud db user create` responde "Project dale-otra-vida is suspended" y los respaldos solo vienen en el plan Growth, así que no hay copia gratis. Neon arranca vacío, `--apply-migrations` crea el esquema y la demo se siembra sola en el primer uso. Fotos: en la base (D2). Correo: Brevo (D1). Los pasos de abajo quedan como referencia por si algún día hay que mover datos.

### Pasos (referencia)

1. **Ya (antes de que apaguen):** `scloud db user create --username migracion`, y `pg_dump -Fc --no-owner --no-acl` contra el host de `scloud db connection`. Guardar el volcado fuera del repo.
2. Contar filas y tamaño: usuarios, publicaciones, fotos (`serverpod_cloud_storage` y las URLs guardadas en las publicaciones).
3. Descargar las fotos públicas del bucket actual (URLs del volcado) y subirlas a `DatabaseCloudStorage`, reescribiendo las URLs guardadas. Las privadas (si hay) solo se pueden bajar mientras la API responda.
4. `pg_restore` en Neon nuevo. Verificar conteos iguales.

## 6. Casos borde

- La API se apaga antes del volcado: preguntar en soporte de Serverpod por el respaldo (`scloud db backup list`).
- URLs absolutas de fotos con el dominio viejo guardadas en la base.
- Google OAuth: agregar los orígenes `https://<web>.onrender.com` en Google Cloud (cliente web "Servidor Serverpod").
- Apps Android ya instaladas apuntan a la API vieja: hay que recompilar el APK.
- CORS: la web y la API quedan en dominios distintos; Serverpod responde CORS abierto por defecto (no se usa `authCookie`).

## 7. Cómo se verifica

- `dart analyze` en 0 y `dart test` en verde en el servidor.
- En producción: abrir la web a 1920 y 390 px, entrar a la demo, ver fotos, registrar una cuenta (llega el correo), resetear una contraseña, entrar con Google, publicar con foto, chat.
- Medir el primer arranque en frío y el tiempo de respuesta comparado con hoy (0,4–0,9 s desde Europa).
