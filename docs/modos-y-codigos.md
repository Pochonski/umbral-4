# Rondas cortas, renovación de códigos y modo Símbolos

Informe para el propietario y ChatGPT. Esta candidata se desarrolla en `gameplay/short-rounds-symbols`, apilada sobre `fix/read-and-hide`, preservando el trabajo de los PR anteriores. Se interpretó «por cada kilo» como cada kill: el jugador que consigue la baja recibe un código nuevo. Para esta prueba se adoptaron rondas de hasta dos minutos y cinco signos ASCII: **! @ # $ %**.

## Reglas y experiencia

El límite activo baja de 240 a 120 segundos. Las metas de 10/15/25 bajas según participantes y los tiempos de cuenta atrás, resultados, votación, reaparición y protección se conservan. Alcanzar la meta puede terminar la ronda antes del límite.

Al eliminar a otro jugador se renueva el código del ganador sin cambiar su vida, posición, salud o protección. Los rivales pierden el permiso asociado al código anterior y deben leer la nueva placa de frente. El ganador conserva los códigos que había descubierto de otros rivales mientras estos sigan siendo válidos. La baja que finaliza la ronda pasa a resultados y cancela los códigos. Morir continúa invalidando el código y genera otro al reaparecer.

Hay dos modos comunes para todos los participantes de cada ronda:

- **Números:** cuatro dígitos, incluidos ceros iniciales.
- **Símbolos:** tres signos elegidos de !, @, #, $ y %. Se permiten repeticiones; existen 125 combinaciones. En PC las teclas 1–5 corresponden a esos cinco signos, sin exigir Shift; también se admite el teclado numérico. En teléfono aparecen cinco botones de símbolos, BOR y ×.

Los selectores están en el menú y en el pie de la votación de mapas. Cada jugador elige su preferencia; cuentan los jugadores listos. Al empezar la ronda el servidor elige el modo con más votos y resuelve empates al azar. Un participante no puede cambiar el modo de una ronda iniciada. Las preferencias de los jugadores se conservan en esa sesión. Para probar Símbolos con un amigo, ambos deben seleccionarlo y pulsar Jugar.

## Implementación y seguridad

`Modes` contiene el catálogo, longitudes, alfabeto, formato visible, teclas, ejemplos y selección por votos. Los símbolos usan tokens internos ASCII A–E y se dibujan como los cinco signos; la entrada y el protocolo no dependen de contar bytes Unicode. `InputBuffer` acepta longitud 3 o 4 y descarta prefijos al cambiar de modo. La práctica, las casillas del HUD, los botones y el editor usan el modo correspondiente. Las disposiciones editadas se conservan por modo durante la sesión.

Cada código tiene una revisión monotónica independiente de la vida. El servidor comprueba ronda, vida del observador y vida/revisión del objetivo. Renovar una placa revoca todos los descubrimientos de esa revisión. El personaje replica únicamente la revisión, no el código globalmente. El cliente no muestra un código cuya revisión no coincida con el personaje y descarta adiciones o retiradas antiguas que pudieran reemplazar una placa renovada. La autoridad del servidor, visión frontal al descubrir, códigos recordados desde cobertura, protección y límites de frecuencia/espacio se conservan.

La asignación evita códigos simultáneos duplicados. Primero recorre todas las combinaciones; al agotarlas recicla exclusivamente cadenas retiradas, conservando las activas. Esto evita bloquear una partida de símbolos por consumir 125 códigos en eliminaciones y reapariciones. El ganador obtiene el siguiente código antes de retirar el suyo, garantizando que la renovación lo cambie.

No se añaden mapas, servicios de pago, persistencia, progresión ni nuevos RemoteEvents: la selección usa el canal Request existente.

## Verificación ejecutada

- **89 pruebas de lógica/callback** aprobadas: nueve de modos/asignación, cinco regresiones nuevas de combate/selección y dos de entrada de símbolos, además de las anteriores. Incluyen ocho códigos activos distintos a través de 1.000 renovaciones; esa prueba es del asignador, no de ocho clientes.
- **65 archivos Luau** compilados y siete módulos puros analizados.
- **17 comprobaciones del motor** sobre placa, oclusión y generaciones, incluido formato !@# en la superficie, ocultación de una revisión vieja e ignorar paquetes antiguos.
- **Galaxy A06 simulado:** cuatro comprobaciones nuevas de selección, tres signos, borrado y editor por modo; cinco regresiones anteriores de números, menú, práctica, cola y votación. Muestra final: viewport 706 × 339, zona segura 706 × 281. Botones de modo medidos en unos 46 px de altura.
- **PC 1280 × 720:** seis regresiones previas y cinco de símbolos/teclado. VirtualInput bloqueó la tecla principal One por su reserva a CoreGUI; se usó KeypadOne. No se atribuye a esa inyección una prueba humana de todas las teclas de la fila principal.
- **Ciclo real de un cliente en Studio:** eligió Símbolos, inició una ronda, envió el tercer signo por el RemoteEvent real y recibió rechazo válido al no existir otro rival, sufrió una muerte controlada, reapareció con nueva vida/código, eligió Números durante la votación y comenzó la segunda ronda en Puerto de Carga con controles numéricos. El monitor del servidor registró dos códigos de longitud 3 distintos y otro de longitud 4, con capacidades 125 y 10.000.

Ese ciclo utilizó una configuración temporal de QA: un participante mínimo, rondas de 14 s, cuenta atrás de 2 s, resultados de 1 s, voto de 4 s y reaparición de 1 s. **No fue una prueba de dos personas ni de eliminaciones entre clientes.** La rotación por kill se comprobó con los callbacks de producción y roster/transporte simulados. La configuración y el script de monitorización se retiraron: la candidata restaura mínimo 2 y límite 120 s.

Se detectaron y corrigieron dos problemas de interfaz durante estas pruebas: salir de la práctica podía devolver el editor al modo de la ronda anterior en lugar de la preferencia del vestíbulo; y las etiquetas podían conservarse brevemente al llegar el primer estado vivo. Ahora se usa el contexto correcto y las etiquetas cambian inmediatamente.

Dos compilaciones Rojo idénticas contienen **20 scripts de producción, sin QA**, los tres mapas y las miniaturas completas. Mapas y previews se regeneran sin diferencias. SHA-256 local: `6a22223099573cc31be67281081680b06a39624a63fa46c691344434fa6934e9`. [Evidencia estructurada](evidence/modos-y-codigos.json).

## Evidencias visuales reales

![Selector de modos en teléfono simulado](images/modos-menu-movil.jpg)
![Cinco botones y práctica de tres símbolos](images/simbolos-movil.jpg)
![Entrada de símbolos en PC 720p](images/simbolos-pc.jpg)

Las capturas proceden de Studio. No son imágenes generadas ni mediciones de FPS de un teléfono físico.

## Reproducción y pendientes

Las pruebas CLI están en el workflow QA y en `tests/modes.luau`, `tests/mobile_input_regression.py` y `tests/combat_memory_regression.py`. En Play Client, `tests/mobile/modes_client.luau` cubre teléfono y `tests/modes_desktop_client.luau` cubre PC. El ciclo corto usa `tests/modes_single_server.luau` instalado como Script temporal de servidor, más `tests/mobile/modes_single_client.luau`, con los valores de QA anteriores; detener Play y restaurar Config/retirar el monitor antes de cualquier publicación.

Quedan pendientes la prueba con dos jugadores reales, lectura de símbolos durante movimiento, eliminaciones simultáneas con renovación inmediata y latencia entre dos rivales. La renovación puede invalidar un código que alguien estaba escribiendo justo cuando el objetivo consigue otra baja: es parte de la regla nueva y necesita evaluación de comodidad. No se forzaron dos procesos cliente con aproximadamente 4,7 GiB libres, dada la presión de memoria registrada antes. Ocho clientes y hardware modesto siguen pendientes. No hay mediciones comparables de FPS antes/después que permitan afirmar mejoras.

El dispositivo y las calidades se restauraron; el perfil 3G heredado de Studio no se modificó y no se incluye en la experiencia. El playtest publicado debe empezar en un servidor nuevo.

## Publicación privada y revisión

La versión **21** se publicó el 16 de diciembre de 2026 a las 23:05 de Costa Rica (17 de diciembre, 05:05 UTC), conservando la visibilidad privada y el acceso móvil. El historial de Roblox devuelve `isPublished=true` y `publishStatus=1`. No se cambiaron permisos ni se fusionaron ramas. La versión publicada anterior era la 16.

Código: `918a349b29ee849162b8f596a1dae75f875f45c2`. Antes de publicar se compararon los 20 Sources del lugar con la compilación canónica; se verificó que no hubiera QA y que Config conservara mínimo 2 y duración 120. El SHA-256 anterior corresponde al archivo local reproducible, no a una descarga de la versión alojada por Roblox.

[PR #7 en borrador](https://github.com/Pochonski/umbral-4/pull/7), apilado sobre `fix/read-and-hide`. [GitHub Actions aprobado](https://github.com/Pochonski/umbral-4/actions/runs/49980705346). [Evidencia de publicación](evidence/modos-publicacion.json).

Para jugar, ambos deben salir de los servidores anteriores y volver a entrar a [Umbral 4](https://www.roblox.com/games/108621602473142). Elegir el mismo modo antes de Jugar. Comprobar que una eliminación renueve el código del atacante, que el código retirado deje de servir y que el modo Símbolos acepte el tercer signo. Registrar dispositivo, modo, mapa y lo observado si ocurre un error. Esta validación humana sigue pendiente.
