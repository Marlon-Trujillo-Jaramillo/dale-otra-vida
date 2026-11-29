# Confianza, seguridad y moderación

Propuesta (2026-11-29), sin implementar.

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

## Diseño (Serverpod)

- Tablas `reporte`, `bloqueo`, `calificacion` con migraciones; índices por usuario.
- Los endpoints de chat y de listado filtran bloqueos en el servidor, nunca solo en la app.
- La calificación exige una reserva `completada` que relacione a ambos usuarios (validado en el
  servidor, con test).
- Tests de servidor para cada regla y tests de widget para los flujos de reportar y calificar.
