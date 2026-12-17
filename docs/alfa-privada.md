# Alfa privada — jugar en dos computadoras

Esta guía prepara el primer playtest humano. No acredita que se haya ejecutado. La candidata incluye Relevo, Puerto e Invernadero; no debe confundirse con la descarga v0.1.0.

## Ruta recomendada

Usar la aplicación Roblox en ambos equipos y el acceso restringido **Early testers**, cuando esté disponible para las cuentas y región. No hace falta abrir el juego a todo el público ni conceder edición a un amigo. Roblox permite hasta diez invitados de prueba temprana; exige comprobación de edad y limita quién aparece como elegible. La invitación es gratuita. [Requisitos actuales de Roblox](https://en.help.roblox.com/hc/en-us/articles/203313890-How-to-Publish-Games-on-Roblox).

Si esa opción no está disponible, revisar la elegibilidad y el acceso Playtest que ofrece Creator Hub antes de cambiar nada. No asumir que añadir un permiso Playtest basta en cualquier modo de audiencia. Team Test es una alternativa para colaboradores ya autorizados en Studio; requiere acceso de colaboración y no conviene conceder Edit solo para que un amigo juegue. [Pruebas colaborativas](https://create.roblox.com/docs/studio/testing-modes).

## Preparación del propietario

Estas acciones no se han ejecutado en esta entrega y necesitan aprobación expresa:

1. Confirmar el destino existente: universo **10777463487**, lugar **108621602473142**, y guardar su versión anterior como recuperación. Verificar su estado actual en Creator Hub; los registros de noviembre no lo acreditan hoy.
2. Comprobar **máximo ocho jugadores** en la configuración del lugar. Si es mayor, aprobar el ajuste a ocho antes de convocar a más participantes. Config.MaxPlayers limita la ronda, no las conexiones de Roblox; con nueve inscritos persistentes el último puede quedarse sin turno.
3. Abrir la compilación normal entregada y verificar su SHA-256 contra el manifiesto. Autorizar la subida de esa versión exacta al lugar de prueba. Subir una versión al almacenamiento de Roblox y abrirla al público son acciones diferentes; esta entrega no realiza ninguna.
4. En Studio, usar **Collaborate → Early testers**, añadir al amigo elegible, guardar y copiar el enlace. Creator Hub también ofrece gestión de acceso en **Publish settings → Manage Audience → Manage access**, pestaña Playtest, según la interfaz de la cuenta. Autorizar esta invitación; no habilitar Public/Friends por defecto. [Audiencia y almacenamiento en Roblox](https://create.roblox.com/docs/production/publishing/publish-games-and-places).
5. Si Roblox solicita edad o restricciones de contenido, cada propietario de cuenta completa su propio proceso. No compartir contraseñas ni pagar servicios para este ensayo. Si no aparece el amigo, comprobar elegibilidad, relación de amistad y restricciones regionales.

F4 permanece sin confirmar mientras Open Cloud no permita una lectura autorizada. Para esa consulta basta el ámbito **universe.place:read** en Assistant → Settings → MCP Permissions. Esta entrega no cambia permisos MCP ni solicita escritura. El propietario también puede leer la capacidad en Creator Hub y comunicar el valor, identificando claramente esa evidencia como manual.

## Iniciar la partida

1. Ambos instalan/abren Roblox en su propio PC con teclado y ratón, e inician sesión en cuentas distintas.
2. El propietario entra usando el enlace restringido. El amigo usa ese mismo enlace y se une al servidor del propietario desde su perfil/conexión cuando Roblox lo permita. Si entran en servidores diferentes, reunirse antes de pulsar Jugar. La invitación de acceso no garantiza por sí sola que Roblox los coloque juntos.
3. Ambos deben ver el menú industrial y Relevo, y al entrar en cola debe empezar la cuenta regresiva con dos jugadores.
4. Pulsar Jugar en ambos. Probar la premisa: localizar, leer cuatro dígitos y escribir mientras se mueven. El cuarto dígito envía automáticamente.
5. Entre rondas, votar Puerto e Invernadero. Se conserva un voto por jugador, modificable hasta el cierre.

Si aparece una pantalla anterior o no hay votación, detener el ensayo y comprobar la versión subida. Sincronizar solo scripts sobre una copia vieja no instala los modelos de los mapas.

## Quince minutos y registro

- Minutos 0–3: correr, ratón y escritura; ceros iniciales, código incorrecto y Retroceso. Comprobar movimiento continuo y foco.
- Minutos 3–6: asomarse, girar y esconderse alternadamente; registrar cualquier baja o rechazo que parezca incoherente con la cobertura.
- Minutos 6–9: reapariciones y salidas naturales de Spawn 03/09 cuando ocurran. En 09 la baliza puede bloquear una dirección; no interpretar MoveTo automatizado como aprobación humana.
- Minutos 9–13: votación y recorridos en los otros mapas; lectura en galerías, sombras y sol, sin placas antiguas.
- Minutos 13–15: repetir el peor caso y valorar lectura, escritura, cámara y rechazos de 1 a 5.

Ajustar los minutos a las rondas normales, sin cambiar Config para acelerar el playtest. Registrar en CSV o documento: `id,jugador,commit,mapa,zona,minuto,accion,esperado,observado,repeticiones,evidencia,gravedad`. Basta que uno tome notas de ambos.

Dos sesiones Play independientes sobre archivos locales no crean una partida por internet. La opción Server & Clients de Studio utiliza un solo equipo y tampoco sustituye este ensayo. Ocho participantes, hardware modesto y pruebas prolongadas permanecen pendientes.
