# Umbral 4

**Lee el código rival. Escríbelo antes de que te encuentren.**

Umbral 4 es un juego competitivo de Roblox para PC y teléfonos en horizontal (soporte táctil en alfa). Entre dos y ocho jugadores buscan rivales entre rampas, pasarelas y coberturas. El modo Números utiliza cuatro dígitos; el modo Símbolos utiliza tres signos de un conjunto de cinco. Consigues una baja al teclear el código de un rival que hayas descubierto en tu vida actual, incluso después de esconderte.

[Descargar v0.1.0 histórica](https://github.com/Pochonski/umbral-4/releases/download/v0.1.0/Umbral4.rbxlx) · [Ver versiones](https://github.com/Pochonski/umbral-4/releases)

![Terminal industrial de Umbral 4 en Roblox Studio a 1080p](docs/images/terminal-despues-1080.jpg)

La [adaptación móvil](docs/mobile-alpha.md) añade el panel numérico. La [actualización de controles y placa frontal](docs/controles-y-placa.md) permite personalizar cada botón y la sensibilidad táctil; mantiene los códigos recordados para atacar desde cobertura.

Esta rama añade **Puerto de Carga**, **Invernadero de Protocolo** y votación entre rondas, sobre el menú Terminal industrial y Estación de Relevo. Es una candidata en revisión; el enlace de descarga anterior sigue siendo **v0.1.0**. Para obtener los tres mapas, compila esta rama con Rojo. Consulta el [informe de mapas, pruebas y rendimiento](docs/mapas-y-votacion.md) y el [playtest de 15 minutos](docs/playtest-tres-mapas.md).

El [refinamiento del PR #4](docs/refinamiento-tres-mapas.md) mejora las miniaturas y su carga tardía. La [candidata de alfa privada](docs/alfa-privada-informe.md) corrige el voto mientras cargan, el nombre del mapa en resultados y las instrucciones de compilación. Su recorrido de combate y transición pasó con dos clientes bajo tres perfiles de red. El playtest humano, ocho participantes y hardware modesto siguen pendientes.

![Puerto de Carga: torre de transferencia y contenedores](docs/images/puerto-primera-persona.jpg)

![Invernadero de Protocolo: núcleo de cultivo y galerías](docs/images/invernadero-primera-persona.jpg)

## Jugar en Roblox Studio

1. Abre la compilación de la candidata de tres mapas en [Roblox Studio](https://create.roblox.com/docs/studio/setup), o compílala siguiendo los pasos de abajo. La descarga v0.1.0 es anterior a estos cambios.
2. En el selector de pruebas, elige **Servidor y clientes**, selecciona **2 clientes** y comienza la prueba.
3. Pulsa **Jugar** en las dos ventanas cliente. La ronda comienza después de una cuenta regresiva de 10 segundos.
4. Busca una placa rival y escribe sus cuatro dígitos o tres símbolos, según el modo. El último envía el ataque automáticamente.

En teléfono se conservan el joystick fijo y el salto nativos. La cámara táctil de primera persona tiene sensibilidad regulable. Toca el panel numérico para atacar: el cuarto dígito envía; **BOR** corrige y **×** limpia. **MENÚ** abre Ajustes. En **Ajustes → Editar controles** puedes arrastrar y redimensionar números, joystick, salto y MENÚ, modificar transparencia, guardar o restablecer. Los cambios duran esta sesión y no se guardan entre conexiones. No se abre el teclado del sistema. La comodidad con dos pulgares, la cámara y la lectura de placas requieren el [playtest en teléfono real](docs/mobile-alpha.md); el emulador no acredita rendimiento de hardware móvil.

Puedes abrir **Cómo jugar** en una sesión de un solo cliente para practicar con `0917` en Números o `!@#` en Símbolos.

| Control | Acción |
| --- | --- |
| WASD, ratón y Espacio | Moverte, mirar y saltar |
| Fila numérica o teclado numérico | Cuatro dígitos, o teclas 1–5 para tres símbolos |
| Retroceso | Borrar el último dígito |
| Esc | Limpiar la entrada y abrir el menú de Roblox |
| M | Abrir Ajustes durante la ronda |
| Joystick, arrastre y salto táctiles | Movimiento y cámara nativos en teléfono |
| Panel de números o símbolos, BOR y × | Introducir, corregir y limpiar el código en teléfono |

## Reglas de la arena

Antes de empezar y durante la votación de mapas puedes elegir **Números** o **Símbolos**. El servidor decide un modo común por mayoría de los jugadores listos y resuelve empates al azar. En Símbolos se usan **! @ # $ %**, con combinaciones de tres que pueden repetir signos. En PC las teclas **1–5** seleccionan esos signos, sin necesitar Shift; en móvil se pulsan los signos. [Informe de modos y códigos](docs/modos-y-codigos.md).

- **Lee, recuerda y escóndete.** Las placas son paneles sólidos sobre la frente y solo se leen desde el sector frontal, a un máximo de 45 studs y sin paredes de por medio. Después de descubrir un código puedes escribirlo desde cobertura o mirando a otra parte. El conocimiento termina si tú o el rival mueren, si el rival consigue una baja y renueva su código, si se desconectan o acaba la ronda; no se muestran placas a través de paredes.
- **Cada eliminación renueva tu código.** Deben descubrir de nuevo tu placa; los códigos de otros rivales que conocías siguen siendo válidos mientras no cambien. Tras morir reapareces en seis segundos con otro código. Durante los primeros 2,5 segundos no puedes atacar ni recibir ataques.
- **La meta depende del tamaño de la ronda.** Se juega a 10 bajas con 2–3 jugadores, 15 con 4–5 y 25 con 6–8. A los dos minutos gana quien vaya en cabeza, con victoria compartida si hay empate. Quien llegue en mitad de la partida entra en la ronda siguiente.
- **Elige el siguiente destino.** Después de los resultados tienes diez segundos para votar entre los otros dos mapas. Puedes cambiar tu voto. El servidor resuelve los empates y la abstención; salir de la cola retira tu voto. El servidor comienza en Estación de Relevo.

## Código y mapa

Necesitas **Roblox Studio** y **[Rojo 7.7.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1)** para compilar el lugar desde el código fuente. El archivo de la versión se abre directamente en Studio.

```powershell
git clone --branch gameplay/short-rounds-symbols https://github.com/Pochonski/umbral-4.git
cd umbral-4
git switch gameplay/short-rounds-symbols
git rev-parse HEAD
rojo build default.project.json -o Umbral4.rbxlx
Get-FileHash Umbral4.rbxlx -Algorithm SHA256
```

`main` y la descarga **v0.1.0** no contienen esta candidata completa. Si ya tienes un clon, comprueba que no haya cambios propios pendientes antes de cambiar de rama. Para reconstruir una entrega exacta, usa el commit registrado en su manifiesto, no solo el nombre de la rama. El commit de código y SHA-256 de la alfa se registran en `docs/evidence/alpha-build.json`; la guía de acceso está en [Alfa privada](docs/alfa-privada.md).

| Ruta | Contenido |
| --- | --- |
| [`src/server`](src/server) | Rondas, apariciones, visibilidad y validación de ataques |
| [`src/shared`](src/shared) | Configuración, geometría de las placas y reglas |
| [`src/client`](src/client) | Cámara, teclado, menús, interfaz de combate y efectos |
| [`map`](map) | Arena y vestíbulo editables en Studio |
| [`tests`](tests) | Pruebas de reglas e integración multijugador |

El servidor descubre códigos con alcance, ángulo de observación y línea de visión válidos, comprobando que se observa el frente de la placa. Guarda cada descubrimiento durante las vidas de ambos y la ronda. Al recibir un código valida ese permiso, vida, ronda, protección y límite de intentos; no exige seguir mirando. El cliente oculta visualmente las placas fuera de vista y no puede declarar descubrimientos.

**Migración obligatoria de esta candidata:** compila y abre una vez el lugar completo. Actualizar solo scripts sobre una copia anterior no instala las plantillas ni las miniaturas de los nuevos mapas.

Después puedes iterar con `rojo serve sync.project.json`, que sincroniza únicamente scripts. Relevo se conserva en `map/EstacionDeRelevo.rbxmx`; los dos mapas nuevos están en archivos independientes de `map/`. Los generadores gratuitos `tools/build_maps.py` y `tools/build_previews.py` permiten reproducirlos. Consulta el [procedimiento para editar y versionar mapas](docs/mapas-y-votacion.md#edición-y-mantenimiento).

## Pruebas

Con [Luau CLI 0.747](https://github.com/luau-lang/luau/releases/tag/0.747) y Rojo disponibles:

```powershell
luau tests/rules.luau
luau tests/input_buffer.luau
luau tests/map_vote.luau
python tests/client_vote_regression.py (Get-Command luau).Source
python tests/mobile_input_regression.py (Get-Command luau).Source
python tests/verify_new_maps.py
python tests/verify_preview_assets.py
python tests/build_studio_qa.py (Get-Command rojo).Source Umbral4-QA.rbxlx
python tests/build_studio_qa.py (Get-Command rojo).Source Umbral4-Mapas-QA.rbxlx --maps
```

Abre el lugar QA con **Servidor y clientes** y **2 clientes**. Busca `[UMBRAL QA COMPLETE] PASS` en la salida del servidor. La copia QA acelera las rondas y contiene el canal de pruebas. El lugar descargable usa los tiempos de juego normales.

La copia `--maps` es otra prueba: busca **`[MAP QA COMPLETE] true`** en su servidor. Recorre tres rondas, combate, reapariciones, votación y una desconexión. Los guiones QA nunca se incluyen en la compilación de producción. GitHub Actions comprueba reglas, compilación, activos y reproducibilidad.

Consulta la [guía de validación de v0.2.0](docs/pruebas-v0.2.0.md) para ejecutar la matriz automatizada y repetir las pruebas con personas.
El [informe de cierre técnico](docs/cierre-v0.2.0.md) recoge la evidencia y los casos pendientes.

### Actualizar una copia de v0.1.0

Compila el lugar con el manifiesto completo para obtener el mapa actualizado junto con los scripts. Si trabajas sobre un mapa editado, replica el marcador `PlayableBounds` dentro del modelo de la arena. Debe estar anclado, sin colisión ni consulta, y contener todos los puntos de aparición. Su posición, tamaño y orientación definen el volumen jugable.

## Estado

**Candidata de tres mapas · PC y teléfono (alfa).** La integración automatizada con dos clientes y las reglas de votación tienen evidencia en el [informe](docs/mapas-y-votacion.md). Las pruebas con dos personas en computadoras distintas, ocho clientes y hardware modesto siguen pendientes. La puntuación y los ajustes duran la sesión. Esta rama no publica ni fusiona ninguna versión.
