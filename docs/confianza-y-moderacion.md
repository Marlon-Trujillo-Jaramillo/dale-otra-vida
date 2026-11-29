# Confianza, seguridad y moderación

Propuesta (2026-11-29). Implementados: 1 (reportar y bloquear) y 6 (cuenta demo).

## Por qué

En un marketplace entre desconocidos, la confianza decide si alguien publica o se presenta a una
entrega. Hoy la app tiene chat en tiempo real, reservas con bloqueo de fila y ubicación redondeada,
pero no hay forma de saber si la otra persona es confiable ni de reportar un abuso.

## Propuesta, por orden

1. **Reportar y bloquear** (publicaciones y usuarios). Motivos fijos (estafa, contenido prohibido,
   acoso, no se presentó). Un usuario bloqueado no puede escribirte ni ver tus publicaciones.
   Varios reportes ocultan la publicación hasta revisión.
2. **Calificación después de cada entrega:** ambas partes califican (1–5 y comentario opcional) solo
   si hubo una reserva completada entre ellas. El perfil muestra promedio y número de entregas.
3. **Verificación por teléfono** (código por SMS o WhatsApp) para publicar o reservar: un distintivo
   "verificado" en el perfil.
4. **Moderación de imágenes antes de publicar:** un modelo de clasificación barato marca contenido
   prohibido; lo marcado queda pendiente de revisión, no se publica.
5. **Puntos de encuentro sugeridos** (lugares públicos cercanos) al acordar la entrega.
6. **Cuenta demo** de solo lectura para mostrar la app sin registrarse (portafolio, clientes).
   Implementada, ver "Cuenta demo" abajo.

## Diseño (Serverpod)

- Tablas `reporte`, `bloqueo`, `calificacion` con migraciones; índices por usuario.
- Los endpoints de chat y de listado filtran bloqueos en el servidor, nunca solo en la app.
- La calificación exige una reserva `completada` que relacione a ambos usuarios (validado en el
  servidor, con test).
- Tests de servidor para cada regla y tests de widget para los flujos de reportar y calificar.

## Cuenta demo (punto 6, implementada)

Pantalla de inicio de sesión → **Explorar la demo**: entra a la app sin registrarse y sin correo.

- **Sesión.** `demo.signIn()` (endpoint público, `lib/src/demo/`) crea la primera vez, de forma
  idempotente y con un bloqueo de PostgreSQL, el "mundo demo" y emite los mismos tokens JWT que el
  inicio de sesión normal. El perfil demo y sus dos vecinos tienen un usuario de autenticación
  interno sin cuenta de correo ni de Google: no hay otra forma de entrar a ellos.
- **Datos.** Inventados, en Medellín: 8 publicaciones de varias categorías (comida, ropa, libros,
  herramientas, muebles, juguetes, hogar), de la Vecina Demo y de dos vecinos, sin fotos. Cada
  `signIn` renueva la fecha de vencimiento de la comida demo para que no desaparezca del feed.
- **Aislamiento.** Bandera `isDemo` en `member_profile` y en `listing` (migración
  `20261129193439041`). Feed, mapa, detalle, perfiles públicos, solicitudes, reportes y estadísticas
  solo ven el mundo del que llama: el demo no ve publicaciones ni perfiles reales y los usuarios
  reales no ven los del demo.
- **Solo lectura, en el servidor.** `requireNotDemo(session)` (`lib/src/demo/demo_guard.dart`) lanza
  `DemoModeException` con "Estás en la demo: crea tu cuenta para hacer esto". Se llama primero en
  cada endpoint que escribe: publicaciones (fotos, crear, editar, estado, cerrar préstamo),
  solicitudes (crear, aceptar, rechazar, cancelar), chat (enviar), reseñas, reportes, bloqueos
  (bloquear y desbloquear), perfil (guardar, editar, aceptar política, foto), push (registrar y
  quitar), verificación de identidad y comentarios. Un endpoint nuevo que escriba debe llamarla.
  Quedan permitidos, por inocuos, marcar como leído (chat y avisos) y el indicador de escritura.
- **App.** Una franja fija arriba, "Estás en la demo · Crear cuenta", mientras la sesión sea la demo
  (se deduce de `profile.me().isDemo`, así sobrevive a reiniciar la app). "Crear cuenta" cierra la
  sesión demo y abre el registro. Si el servidor rechaza una escritura, las pantallas muestran el
  mensaje de la excepción en vez de un error genérico.
- **Tests.** `test/integration/demo_test.dart` (servidor) y `test/features/demo/demo_test.dart` (app).
