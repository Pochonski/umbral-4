# Umbral 4 — candidata para alfa privada

Informe para el propietario y ChatGPT. **16 de diciembre de 2026.**

## Dictamen

**F1, F2 y F3 corregidos y verificados. Candidata local preparada para organizar la primera alfa de dos personas.** La integración con dos clientes ya pasó bajo tres perfiles de red. No es una validación humana ni una aprobación de publicación pública.

**Mantener los cuatro PR en borrador.** Antes de habilitar la partida remota faltan confirmar capacidad y destino en Roblox, autorizar la actualización exacta del lugar e invitar al segundo usuario con acceso restringido. F4 sigue bloqueado por un permiso de lectura. No se cambiaron configuraciones remotas, permisos o visibilidad, no se publicó en Roblox y no se fusionó ningún PR.

## Cambios pequeños sobre la rama existente

Trabajo en `maps/puerto-invernadero`, sobre ac26f24, conservando los PR apilados. El código de las correcciones es [1d122ce49c3bfb6c95a0fc930a46a69bbf9d1b91](https://github.com/Pochonski/umbral-4/commit/1d122ce49c3bfb6c95a0fc930a46a69bbf9d1b91). Los commits posteriores de esta entrega registran documentación y evidencias; no cambian los scripts compilados.

| Hallazgo | Corrección / resultado |
| --- | --- |
| F1 | Main envía `card.requestedId`, identidad de la opción, en vez de `card.mapId`, identidad de la miniatura cargada. El servidor sigue validando voto, fase, plazo, jugador e identificador |
| F2 | Interface conserva una referencia `NombreMapa` y la actualiza desde el catálogo compartido Maps. Se elimina el encabezado fijo y se comprueban las tres arenas |
| F3 | README clona/selecciona explícitamente la rama de mapas, diferencia v0.1.0 y candidata, y muestra cómo registrar commit y SHA-256 |
| F4 | GET autorizado de solo lectura intentado; el token no tiene `universe.place:read`. Capacidad actual desconocida; no se modificó y no se añadió una cola |

No hay cambios respecto a ac26f24 en `src/server`, `src/shared` ni `map`. Se conservan coberturas, marcadores, Bounds, identidad visual, autoridad del servidor y reglas de combate. Las únicas fuentes de producción modificadas son Main.client e Interface. No se incorporaron dependencias ni sistemas nuevos.

## Regresiones de F1 y F2

`tests/client_vote_regression.py` ejecuta el callback de producción con las reglas reales MapVote. Pasa siete comportamientos: ausencia de carpeta, modelo parcial, estado preparando, cambio de voto, independencia frente a una miniatura anterior, estados que no deben enviar y rechazo del servidor a generación/opción inválida. Son pruebas de callback y reglas; no simulan una red o un ratón físico.

La misma prueba falla contra el callback original ac26f24 con `Preview loading prevented vote`. Esa comprobación negativa evita declarar una regresión que nunca habría detectado el defecto anterior. Evidencia: `evidence/alpha-vote-baseline-failure.json`.

La integración de Studio pulsa **los botones de la interfaz de producción mediante VirtualInput** en dos clientes. Antes de la votación, una fixture local retira la carpeta de previews o la sustituye por modelos que contienen solamente su contador. Se verifica que las tarjetas siguen mostrando Preparando vista y aceptan el voto en el servidor. Cambiar la opción mueve los dos votos, sin acumularlos. Después se restauran los activos. Es una reproducción determinista de ausencia/replicación parcial; no se atribuye a una descarga espontáneamente fragmentada.

Los resultados de Relevo, Puerto e Invernadero se observaron en las rondas de ambos clientes. Además, `tests/maps/results_catalog.luau` comprobó los tres estados de presentación de forma aislada. No contiene nuevos nombres fijos.

## Validación ejecutada

- **42 archivos Luau** compilan con CLI 0.747. Análisis estático de los cuatro módulos puros existente: correcto.
- **24 pruebas de lógica/callback** pasan: 17 existentes y siete regresiones nuevas.
- Integridad de mapas y previews, regeneración sin cambios, conservación de Relevo y compilación QA de transición: correctas.
- Dos builds de Rojo 7.7.1 byte a byte idénticos; verificación de plantillas, previews, sourcemap solo de scripts y **12 scripts de producción sin QA**: correcta.
- Tres corridas con **dos clientes y un servidor en procesos separados**: cero artificial, 4G y 3G. **20 comprobaciones por corrida, 60 en total**. Ninguna cancelada por memoria.
- Cada corrida recorrió Relevo → Puerto → Invernadero → Relevo, con cuatro rondas y tres cambios de mapa. Ambos clientes vieron una arena coherente, nuevos personajes dentro de Bounds y retirada de los anteriores.
- **Cinco eliminaciones por corrida, 15 en total**, confirmadas por el servidor, con reapariciones y códigos renovados. En Relevo se realizó una baja cerca del límite de tiempo que dejó su reaparición pendiente más allá del final; el siguiente ciclo pasó sin un personaje de arena antiguo persistente.
- Se rechazaron solicitudes de ataque de rondas anteriores aunque llevaban un código actual. Los paquetes de placas obsoletos inyectados no crearon placas; no se habilitaron placas de otra generación ni fuera de un estado coherente. Ambos clientes renderizaron placas rivales naturales en cada corrida.

**Límite del método:** los ataques de esta batería se envían por RemoteEvent después de la revelación legítima del código; las poses se fijan para hacer las condiciones reproducibles. No se ha probado aquí lectura humana, velocidad física de escritura, movimiento simultáneo con ratón y teclado ni comodidad al asomarse a cobertura. VirtualInput se usó para clics de votación, no como evidencia de personas reales.

Se corrigió también el observador del harness: al reenviar sus observaciones al servidor QA ahora filtra paquetes por ronda/vida y estado vivo. Antes habría confundido el paquete obsoleto que el propio ensayo inyecta con una autorización real de combate. Este cambio es solo de pruebas; no modifica la lógica de producción.

## Red: configurado frente a observado

Las seis propiedades de Network estaban inicialmente en cero. Se registró su lectura antes de comenzar. Las pérdidas siguientes son porcentajes: **0,5 significa 0,5%, no 50%**. No se simuló ancho de banda.

- **Sin demora artificial:** latencia, jitter y pérdidas cero. Cinco tiempos observados desde envío de código hasta feedback de baja: **32,9–34,5 ms**, mediana 33,7 ms. No se recogió NetworkPing del motor para esta corrida.
- **4G:** entrada 45 ms + jitter 20 ms + pérdida 0,4%; salida 55 ms + jitter 30 ms + pérdida 0,5%. NetworkPing del cliente, cinco muestras, media **124,5 ms**, rango **119,3–129,3 ms**. Código→feedback: **167,0–184,2 ms**, mediana 167,7 ms.
- **3G:** entrada 150 ms + jitter 70 ms + pérdida 0,5%; salida 180 ms + jitter 90 ms + pérdida 0,5%. NetworkPing del cliente, cinco muestras, media aproximada **399,2 ms**, rango **381,0–406,5 ms**. Código→feedback: **435,0–883,8 ms**, mediana 484,0 ms.

NetworkPing se leyó mediante MCP Client en `Stats.PerformanceStats.Ping`; no se sustituyó por una suma de valores configurados. Código→feedback usa el reloj de un mismo cliente y recorre el ataque real, la decisión del servidor y su confirmación; excluye la orden previa del controlador QA y la escritura de los cuatro dígitos. El eco del harness se conserva en el JSON, pero sus muestras de arranque tienen valores altos y no se usan como prueba de latencia estable.

Son muestras pequeñas, sin una comparación estadística entre personas o adversarios en movimiento. El valor alto de 3G no tiene una causa individual demostrada; no se atribuye automáticamente a pérdida de paquetes ni a un defecto del juego. Las autorizaciones, raycasts y protecciones del servidor se conservaron.

Al terminar se retiraron los scripts QA y los atributos temporales del lugar de auditoría, se restauró Config de producción y Studio quedó en Edit. La preferencia para restaurar las seis propiedades globales de red se consultó al propietario: **mientras no responda, permanece aplicado 3G en Studio**. La skill de simulación exige: “Until the user answers, leave the knobs as they are”. Es una preferencia local de Studio; no forma parte de la compilación ni configura el cliente Roblox de los amigos. El manifiesto final registra cualquier respuesta y cambio posterior.

## Spawn 03 y Spawn 09

Nueva prueba con Humanoid:MoveTo, un cliente y Config normal, conservando el perfil de Studio entonces aplicado. El avatar salió hacia el centro **4,19 studs desde 03** y **4,23 desde 09**, de un destino a cinco studs. Desde 09 salió por −Z unos 4,27 studs; +X chocó con la baliza y avanzó aproximadamente 0,88 studs. La envolvente conservadora sigue intersectando las balizas.

No se movieron marcadores ni se alteraron balizas o coberturas. La salida natural con teclado/ratón permanece pendiente del playtest humano. MoveTo demuestra una ruta automática practicable y reproduce la dirección bloqueada; no acredita que la aparición resulte cómoda o justa para una persona.

## Rendimiento y memoria

Equipo: Ryzen 5 5600G, RTX 5060, aproximadamente 15,9 GiB de RAM visible; Studio 0.751.0.7511587. Los mínimos libres observados fueron aproximadamente **1,93 GiB** sin demora artificial, **1,85 GiB** con 4G y **1,87 GiB** con 3G, por encima del umbral de vigilancia de 1,25 GiB. Se cerraron las sesiones mediante el ciclo normal de StudioTestService; no se forzó una prueba de ocho clientes ni se cerraron aplicaciones del propietario.

Los visores de los clientes de prueba eran **689×623**. Las capturas y los tiempos de cuadro que conserva el harness no se presentan como rendimiento a 720p/1080p. No hay una nueva comparación de FPS, hardware modesto o sesión prolongada. La información de CPU/raycast de las rondas es diagnóstico de esta carga limitada, no una certificación de ocho jugadores.

## Compilación y GitHub

Compilación: **Umbral4-Alfa-Privada.rbxlx**, lugar normal editable, tres mapas, temporizadores de producción, MinPlayers=2, sin herramientas de QA.

SHA-256: `f55ce9d786dc0e300dd5d385c76df8a5ab5b78257316f595cc16f2ef1e910176`.

El manifiesto [alpha-build.json](evidence/alpha-build.json) fija el commit de código, versiones y hash. Las revisiones de documentación posteriores no cambian ese archivo compilado. Para repetir los tests: comandos del README, `python tests/client_vote_regression.py ruta_a_luau` y `python tests/build_studio_qa.py ruta_a_rojo Umbral4-Alfa-QA.rbxlx --transitions`. Esta última copia usa tiempos acelerados y una votación de 14 segundos para permitir clics bajo latencia; nunca debe subirse como producción.

GitHub Actions [49937521819](https://github.com/Pochonski/umbral-4/actions/runs/49937521819) pasó para 469519c, incluyendo las regresiones nuevas. La documentación final vuelve a disparar CI; el estado de la cabeza definitiva se registra en el manifiesto externo de entrega y en [PR #4](https://github.com/Pochonski/umbral-4/pull/4). No se modificaron las cabezas de #1, #2 o #3.

## Acceso remoto: acciones aún necesarias

1. **Lectura F4:** habilitar o proporcionar una lectura autorizada de la capacidad actual. El GET al lugar 108621602473142 del universo 10777463487 falló antes de acceder al recurso por falta de `universe.place:read`. El valor 50 pertenece a noviembre y no se presenta como actual.
2. Si la capacidad supera ocho, **aprobar por separado** el ajuste a ocho. La selección por readyAt puede excluir reiteradamente al noveno; no se implementó un sistema de colas alternativo.
3. Confirmar destino y versión de recuperación y **autorizar subir esta compilación exacta**. La candidata todavía no está disponible por internet por el hecho de haberse compilado o subido código a GitHub.
4. **Autorizar el acceso restringido del amigo** mediante Early testers/Playtest según la elegibilidad y el panel actual de Roblox. No conceder Edit ni seleccionar Public por defecto. La ruta actual y sus fuentes oficiales están en [la guía sencilla](alfa-privada.md).
5. Entrar ambos al mismo servidor desde sus equipos y realizar el [playtest de quince minutos](alfa-privada.md#quince-minutos-y-registro).

La subida de versión, la invitación y una eventual corrección de capacidad son decisiones diferentes de esta preparación. Ninguna se ejecutó de forma implícita. No hace falta completar ocho clientes para convocar el ensayo de dos personas, pero ocho, hardware modesto y sesiones largas siguen en la lista de validación posterior.

## Capturas y evidencias

![Resultados antes](images/alpha-results-puerto-before.jpg)

![Resultados después](images/alpha-results-puerto-after.jpg)

Comparación real de Studio con el mismo estado sintético de resultados de Puerto sobre Relevo, para aislar el encabezado. La victoria y puntuación son una fixture, no una partida humana.

![Votación de dos clientes bajo 4G](images/alpha-vote-two-clients-4g.jpg)

Captura de un cliente real de la batería, con dos votos confirmados; no es una imagen generada ni una prueba de FPS.

Los JSON `evidence/alpha-*` contienen los resultados por cliente, votos, placas, cabeceras, tiempos de feedback, reglas, hash de build, memoria, lectura denegada y prueba de aparición. El paquete incluye además la compilación normal y el código exacto para revisión.

**Recomendación:** aprobar las correcciones pequeñas como candidata técnica de alfa; mantener el PR en borrador y habilitar el acceso remoto solo después de confirmar F4 y autorizar actualización e invitación. La siguiente actividad de desarrollo debe partir de lo que ocurra cuando jueguen dos personas.
