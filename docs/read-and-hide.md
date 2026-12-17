# Placas desde cualquier lado y códigos recordados

> Informe histórico de la versión 10. La orientación de la placa fue sustituida después del siguiente playtest: ver [placa frontal y controles](controles-y-placa.md). Se conserva la memoria de códigos.

Informe para el propietario y ChatGPT. El primer playtest humano privado del propietario y su amigo detectó placas intermitentes y ataques rechazados al esconderse. La revisión confirmó tres condiciones anteriores: placa orientada al frente, ángulo obligatorio del objetivo y eliminación del permiso al perder visión. No eran fallos del teclado; contradecían la interacción solicitada después del playtest.

## Comportamiento corregido

La placa usa BillboardGui, gira hacia la cámara y queda por encima de la cabeza según su altura. No atraviesa paredes (`AlwaysOnTop=false`) y el cliente comprueba visibilidad desde la cámara. El objetivo puede mirar hacia cualquier lado. Se conserva alcance de descubrimiento de 45 studs, ángulo del observador y raycasts a cabeza y placa. Un avistamiento válido del servidor basta; el muestreo continúa cada 0,1 segundos y la entrega depende de la red, por lo que no se promete aparición instantánea.

Después de descubrir un código, puedes esconderte, girar o alejarte y escribirlo. No hay caducidad por tiempo o distancia después del descubrimiento. El permiso pertenece a la ronda y a las vidas de observador y objetivo. Muertes, reapariciones, desconexiones y fin de ronda lo invalidan. El servidor conserva estado, protección, límites de frecuencia y límites del mapa; un cliente no declara avistamientos ni posiciones autoritativas. Un código correcto nunca descubierto se rechaza. Se añade `UmbralLifeId` al personaje para impedir dibujar un código antiguo sobre un personaje nuevo durante la replicación.

Este cambio modifica deliberadamente la regla de combate anterior. Las pruebas de integración que exigían rechazar todo ataque desde cobertura se actualizaron; sus resultados históricos corresponden a la regla antigua.

## Validación

- 50 pruebas de lógica/callback: 34 existentes y 16 nuevas (seis de permisos por vida/ronda y diez con los callbacks reales de descubrimiento, sync, envío y muerte). El transporte y las poses de esas diez son simulados.
- Compilación de 50 archivos Luau y análisis estático de InputBuffer, Config, Rules y MapVote aprobados. No equivale a análisis de todas las APIs del motor.
- Diez comprobaciones en Studio con constructor y renderizador reales: cuatro orientaciones del objetivo, ocultación por pared, retorno a visión, personaje nuevo, revisión de mapa, distancia y descubrimiento por raycasts. Los jugadores son fixtures; cámara, modelos, GUI y raycasts son del motor.
- Arranque real de un cliente: menú, HUD, contexto, personaje y remotos presentes; consola vacía. Sin combate multijugador en esta prueba. El último ajuste de separación de placa se verificó con el fixture del motor después de ese arranque.
- Dos compilaciones Rojo idénticas, 14 scripts de producción, sin QA, tres mapas y miniaturas completos. Sin cambios en archivos de mapas.

SHA-256 del XML reproducible: `550c23a134499f5363e6edf336240420c59a5f0abd119d041b127e44e5ca3787`. Identifica el archivo local, no el binario que genere Roblox al publicar. Evidencia: [read-and-hide.json](evidence/read-and-hide.json).

## Límites y prueba siguiente

No se repitió una sesión de dos clientes: la anterior agotó prácticamente la memoria disponible. No se atribuye a esta corrección una validación humana, móvil física ni una medición nueva de rendimiento. Se conservó el perfil 3G heredado de Studio (entrada 150 ms/70 ms/0,5%; salida 180 ms/90 ms/0,5%); no está guardado en la experiencia y este arranque no acredita combate bajo latencia.

Los permisos de códigos siguen dependiendo de poses replicadas; esto no constituye protección completa contra manipulación del movimiento o automatización de lectura. La memoria no revela rivales nunca observados y crece como máximo con los oponentes de la ronda. Memorizar códigos y atacar desde cobertura es ahora una capacidad deliberada.

Repetir con las dos personas: entrar en un servidor nuevo, leer la misma placa al rodear al rival, memorizarla, esconderse tras una pared y escribir. Debe eliminar si ambos siguen vivos sin protección. Tras reaparecer, el código antiguo debe fallar y el nuevo exigir un descubrimiento. Confirmar que la placa desaparece visualmente tras la pared, aunque el código recordado siga siendo válido. Repetir una vez en PC y otra en teléfono.

La rama `fix/read-and-hide` se apila sobre `input/mobile-alpha`, conservando los PR previos en borrador y sin fusionarlos. El [PR #6](https://github.com/Pochonski/umbral-4/pull/6) permanece abierto en borrador.

## Publicación privada confirmada

Roblox confirmó la **versión 10 publicada** del lugar `108621602473142` (universo `10777463487`). Teléfonos y PC siguen habilitados, tablets deshabilitadas y visibilidad `PRIVATE`. No se modificaron permisos de jugadores ni audiencia. Antes de publicar, los 14 códigos fuente del modelo de Studio coincidían con el XML canónico y no había objetos QA. Evidencia: [read-and-hide-publication.json](evidence/read-and-hide-publication.json).

Commit del código: `f001bfce6dacc8697c751b34ebed7320e01a255b`. [GitHub Actions aprobado](https://github.com/Pochonski/umbral-4/actions/runs/49960595202). Las dos personas deben salir de servidores anteriores y entrar juntas a uno nuevo. La corrección tiene pruebas automáticas y del motor; sigue pendiente el segundo playtest humano con estas reglas.
