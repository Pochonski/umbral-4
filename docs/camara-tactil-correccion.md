# Corrección de captura táctil de cámara

El propietario reportó que en el teléfono no podía girar con el dedo derecho. La versión 15 tenía una cámara probada con ratón virtual, pero no con dedos físicos. Dependía de InputBegan sobre una capa de GUI de pantalla completa y del evento genérico InputChanged; esa ruta no acreditaba el caso de un dedo en el joystick y otro mirando. No hay traza física del dispositivo que permita atribuir una causa exacta del sistema operativo.

## Cambio

TouchLook utiliza TouchStarted, TouchMoved y TouchEnded. Solo un contacto que empieza fuera de controles puede adquirir la cámara. El contacto del joystick no ocupa ese permiso; un segundo dedo puede mirar mientras el primero sigue pulsado. Mover o levantar otros dedos no altera el contacto propietario. Si el dedo de cámara cruza sobre los números, el arrastre continúa hasta levantar ese mismo dedo. Menús y pérdida de foco liberan la captura.

La superficie Mirar pasa a ser pasiva (`Active=false`); los eventos táctiles no dependen de que esa GUI reciba InputBegan. El hit-test del inicio utiliza GetGuiObjectsAtPosition y rechaza botones, campos de texto y superficies activas, incluidos joystick y salto nativos, incluso si el evento se informa como no procesado. Se conserva una ruta separada de ratón para Studio y dispositivos híbridos. No se cambian distribución, sensibilidad, placa, servidor ni mapas.

## Verificación ejecutada

- Once regresiones de señales táctiles con dedos sintéticos: joystick mantenido y dedo derecho independiente, liberación del izquierdo, segundo dedo libre, botones, eventos procesados, cruce sobre botones, pérdida de foco, menús y prevención de aplicación doble de movimiento. Se ejecuta el módulo de producción con señales simuladas; no representa hardware real.
- Ocho comprobaciones en Studio, emulando iPhone 7 con VirtualInput de ratón: área libre, cifra, joystick, arrastre iniciado sobre cifra/salto, cruce de cifras, menú y sensibilidad. Giro libre de 22,139° y 25,027° al subir sensibilidad; arrastre iniciado en cifra, salto o joystick: 0°. Un arrastre de cámara que cruzó las cifras siguió girando 44,278°. Consola sin errores.
- 73 pruebas puras/de callbacks aprobadas; 58 archivos Luau compilados; seis módulos puros analizados. Compilaciones Rojo idénticas con 18 scripts, sin QA, tres mapas y previews completos.

SHA-256 del XML local reproducible: `b74993c07681b9e8bdbb590e00a3602e1a5e4aae6ab3b69a10c4780aa993560d`. [Resultados estructurados](evidence/camara-tactil-correccion.json). El dispositivo se devolvió a default con calidad Edit/Play 10 y calidad guardada 5; no se modificó el perfil de red 3G heredado.

## Confirmación pendiente

La repetición en teléfono físico y con dos personas sigue pendiente. Entrar a un servidor nuevo, mantener el izquierdo en el joystick y deslizar el derecho por una zona libre fuera de las teclas y del salto. Levantar el izquierdo sin levantar el derecho: la cámara debe seguir respondiendo. Repetir en orden inverso, tocar números y salto sin que giren la cámara y abrir/cerrar MENÚ. Un gesto iniciado sobre un número sigue siendo una pulsación de ese botón; para mirar se inicia fuera de los botones.

La corrección permanece en el PR #6 en borrador; no se fusionan ramas ni se cambian permisos de acceso. Los resultados anteriores de ratón virtual nunca se presentan como pruebas de dedos reales.

## Publicación

Roblox confirmó la **versión 16 publicada**, con teléfonos habilitados y visibilidad `PRIVATE`. Los 18 códigos fuente coincidían con el XML reproducible y no había QA antes de publicar. Commit del código: `40760af`. [CI aprobado](https://github.com/Pochonski/umbral-4/actions/runs/49968840940). [Evidencia remota](evidence/camara-tactil-publicacion.json). Ambos probadores deben abandonar el servidor anterior y entrar juntos a uno nuevo; una sesión ya abierta conserva la versión previa.
