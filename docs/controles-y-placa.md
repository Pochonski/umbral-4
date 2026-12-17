# Placa frontal y controles móviles personalizables

> El playtest físico posterior detectó un problema con el dedo derecho. Ver la [corrección de captura táctil](camara-tactil-correccion.md); la validación con ratón virtual de este informe no equivale a multitouch físico.

Informe para el propietario y ChatGPT. Se conserva el PR #6 en borrador sobre #5. El propietario y su amigo probaron la versión 10 y aclararon la dirección final: placa material sobre la frente, legible solo desde delante, manteniendo la posibilidad de memorizar el código y escribirlo después de esconderse. Además solicitaron botones más transparentes, números mayores, joystick elevado y edición de tamaño, posición y sensibilidad táctil.

## Cambios

La placa es una pieza local sólida de 2,25 × 0,75 × 0,12 studs, con marco industrial, cuatro remaches de interfaz y fondo ámbar con números oscuros. Se coloca respecto al CFrame, altura y profundidad de la cabeza. SurfaceGui imprime el código exclusivamente en la cara frontal; no gira hacia la cámara. El sector de lectura tiene un semiancho de 55°. De perfil o por detrás se ocultan los números; la tabla conserva volumen. Colisión, consulta y contacto están desactivados y no afecta los raycasts ni las coberturas.

El servidor exige ver el frente al descubrir un código; no vuelve a exigir visión al enviarlo. La memoria continúa ligada a las vidas de ambos y a la ronda. Las comprobaciones de vida, protección, límites espaciales y frecuencia siguen vigentes. Los tres mapas no cambian.

En móvil los fondos tienen un 80 % de transparencia inicial, cifras de 28 px frente a 23 y teclas base de 56 × 46 frente a 50 × 44. El joystick fijo de Roblox sube unos 30 px frente a su posición anterior. Joystick y salto nativos se conservan; su interfaz se adapta a posición, escala y transparencia del perfil.

**Ajustes → Editar controles** abre un editor que permite seleccionar y arrastrar individualmente los doce botones numéricos/de corrección, MENÚ, joystick y salto. Los botones de tamaño amplían o reducen el seleccionado; transparencia afecta al conjunto. Guardar valida que no se superpongan controles; Cancelar descarta el borrador; Restablecer recupera el diseño original. Ocultar panel permite acceder a controles detrás de la barra. Los blancos táctiles conservan al menos 44 px y se restringen al área segura.

Las preferencias son personales y se conservan durante la sesión, incluyendo reapariciones. No existe persistencia entre conexiones ni se añadió DataStore. Si cambia el formato de pantalla y el diseño normalizado deja controles superpuestos, se recupera un diseño seguro conservando transparencia. La práctica utiliza una distribución independiente para dejar libre la explicación.

La sensibilidad táctil se ajusta entre 25 % y 200 %. Se implementó una cámara de primera persona local para táctil: un gesto en el área libre cambia yaw/pitch, con límite vertical de 80°, sin capturar los botones ni las regiones de joystick/salto. Se mantiene el movimiento nativo; el personaje sigue la orientación horizontal de la cámara. Al abrir menús, cambiar a ratón o abandonar la ronda se restauran AutoRotate y transparencia local. La sensibilidad del ratón permanece separada. No se modifican preferencias globales de Roblox ni se usan internos de PlayerModule.

## Resultados verificados

- 62 pruebas puras/de callbacks aprobadas, incluyendo once de layout/cámara y el bloqueo de ataques mientras se edita; 56 archivos Luau compilados y cinco módulos puros analizados.
- Dos builds Rojo idénticos; 17 scripts de producción, sin QA; mapas y previews reproducibles sin diferencias.
- Catorce comprobaciones de placa en el motor: ángulos frontal, parcial, perfil y trasero; tabla opaca; colocación y giro con la cabeza; paredes; vida, mapa y distancia. Usa modelos y jugadores simulados, raycasts y GUI reales.
- Cinco comprobaciones del editor por teléfono simulado (iPhone 7 y Galaxy A06): arrastre real con UIDragDetector/VirtualInput, tamaño, transparencia, guardar, cancelar, restaurar y aplicación de escala a joystick/salto nativos.
- Cinco regresiones existentes de interfaz por teléfono: práctica con InputBindings, borrado y cero inicial, ajustes, cola y voto. Galaxy A06: viewport 705 × 338 y zona segura 705 × 280. iPhone 7: viewport 666 × 374 y zona segura 666 × 316.
- Seis regresiones de PC a 1280 × 720 aprobadas, incluyendo teclado, foco, menús y sensibilidad del ratón.
- El gesto virtual de 40 px rotó 22,139° al 115 % y 25,027° al 130 %. La región del joystick produjo 0° de giro de cámara y pulsar una cifra no movió la cámara. Abrir Ajustes restauró AutoRotate. Es entrada virtual de ratón en el emulador, no dedos ni prueba multitáctil.
- Repetición con el código final: 19,251° al 100 % y 22,139° al 115 %, otra vez sin giro desde el joystick. Reemplazar el personaje real de la sesión conservó la cámara; una pieza añadida posteriormente quedó oculta en primera persona y volver al vestíbulo restauró AutoRotate y las transparencias locales.

Para reproducir las pruebas: abrir la compilación en Studio, emular iPhone 7 o Galaxy A06 y ejecutar `tests/mobile/editor_client.luau` en Play Client desde un inicio limpio. Ejecutar después `tests/mobile/layout_client.luau`. El test de cámara está en `tests/mobile/camera_client.luau`; requiere enviar por Update una instantánea de UI `playing` con el mapId/mapRevision del Arena activo, el único jugador participando y protección terminada, manteniendo el servidor en espera. Tras la prueba, Request `sync` restaura su estado real; detener Play descarta la instantánea. Las pruebas de escritorio se ejecutan con `tests/mobile/desktop_client.luau`. Estos scripts pertenecen a QA y no a la compilación publicada.

El HUD y la cámara se probaron con una instantánea de interfaz de partida, manteniendo el servidor real en espera. No se atribuyen eliminaciones ni una ronda multijugador a esa prueba. No se repitieron dos clientes por el riesgo de memoria registrado anteriormente. El dispositivo se devolvió a default, calidades Edit/Play 10 y calidad guardada 5; el perfil 3G heredado no se modificó y no forma parte de la experiencia.

SHA-256 reproducible: `6be495400827ddcd9385bb2636914eb1c4d8b88adc7e6b43026cc70d937e5a72`. [Resultados estructurados](evidence/controles-y-placa.json).

## Capturas reales

La placa se presenta en un rig R6 de prueba creado con el motor en el mapa; no es un jugador humano. Los controles y el editor son capturas de Studio en emulación de teléfono. No acreditan rendimiento de hardware móvil.

![Placa material sobre la frente](images/placa-frontal.jpg)
![HUD transparente con números grandes](images/controles-transparentes.jpg)
![Editor de posición y tamaño](images/editor-controles.jpg)

## Prueba humana pendiente

Entrar ambos en un servidor nuevo. Ver el frente de la placa, rodear al rival y comprobar que no se lee lateralmente; esconderse y escribir el código memorizado. En teléfono abrir Ajustes, cambiar sensibilidad y editar un número, joystick y salto; guardar y volver a correr, mirar, saltar y escribir simultáneamente. Repetir después de morir. Registrar cualquier giro involuntario al tocar controles o pérdida de movimiento.

La adaptación de UI nativa depende de los nombres actuales ThumbstickFrame y JumpButton; si Roblox los cambia habrá que revisar el adaptador. La escala del joystick mantiene el movimiento nativo, pero su comodidad y respuesta analógica requieren dedos reales. Avatares con accesorios grandes pueden tapar físicamente la placa y requieren una política visual posterior. La nueva cámara debe validarse con dos personas en hardware real antes de considerarla estabilizada. No se afirma que funcione perfectamente en todos los teléfonos.

## Publicación privada

Roblox confirmó la **versión 15 publicada** del lugar `108621602473142`, universo `10777463487`. Teléfonos y PC siguen habilitados, tablets deshabilitadas y visibilidad `PRIVATE`. Los 17 códigos fuente del modelo de Studio coincidían con la compilación canónica antes de publicar, sin objetos QA. No se cambiaron permisos ni audiencia y no se fusionó ningún PR. [Evidencia de publicación](evidence/controles-publicacion.json).

Commit del código: `773c78d2138e81aa0106a9e304cc00bdf2dcec03`. [GitHub Actions aprobado](https://github.com/Pochonski/umbral-4/actions/runs/49966589291). [PR #6 en borrador](https://github.com/Pochonski/umbral-4/pull/6). Las dos personas deben salir de sus servidores antiguos y entrar juntas en uno nuevo para cargar esta versión.
