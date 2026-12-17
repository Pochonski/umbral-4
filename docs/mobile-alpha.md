# Umbral 4 — adaptación a teléfono, alfa

> Informe histórico de la primera adaptación. Para los controles editables, sensibilidad táctil y placa frontal actuales, ver [la actualización de controles](controles-y-placa.md).

Informe para el propietario y ChatGPT, 16 de diciembre de 2026 en Costa Rica.

La adaptación está publicada como **versión 7** y los teléfonos están habilitados. Tras la nueva autorización del propietario, el permiso `universe:write` se aplicó y Roblox confirmó `mobileEnabled=true`. El acceso permanece privado; no se fusionaron los PR apilados. La versión 5 queda en el historial como recuperación. **El playtest con teléfono físico sigue pendiente.**

## Diseño e implementación

El teléfono utiliza el joystick, salto y cámara nativos de Roblox, en horizontal (`LandscapeSensor`). Un panel de doce botones permite introducir 0–9, **BOR** para corregir y **×** para limpiar; el cuarto dígito envía el ataque. No se usa TextBox ni se abre el teclado del sistema. El panel deja espacio para el salto en la esquina inferior derecha y el joystick a la izquierda. **MENÚ** abre Ajustes.

`CombatBindings` utiliza InputContext/InputAction/InputBinding para compartir las acciones del teclado físico y de los botones. `PreferredInput` selecciona la presentación y responde al cambio de dispositivo. La misma función de entrada mantiene las comprobaciones de fase, participación, vida, protección, menú de Roblox y foco de texto. El contexto se desactiva mientras un TextBox tiene foco o está abierto el menú de Roblox; así no consume teclas del chat. No hay autoapuntado, autocompletado ni ampliación de las reglas de visibilidad.

`TouchControls` crea exclusivamente interfaz local. Menú, práctica, ajustes y votación tienen composiciones compactas; se respetan CoreUISafeInsets, los recortes de pantalla y los cambios de tamaño del área segura. Se conservaron los diseños de PC. En teléfono se muestra la indicación de arrastrar para mirar; se ocultan los botones de sensibilidad del ratón, que no modifican la cámara táctil nativa. Los tres mapas, coberturas, placas físicas y todo el código de servidor y compartido permanecen iguales.

## Resultados comprobados

| Verificación | Resultado y alcance |
| --- | --- |
| Compilación Luau | 46 archivos, sin errores de compilación |
| Análisis estático | InputBuffer, Config, Rules y MapVote; no equivale a analizar todas las APIs del motor |
| Reglas, buffer, votación y callback de voto | 24 pruebas existentes aprobadas |
| Callback compartido móvil/teclado | 10 regresiones nuevas aprobadas: cero inicial, envío único, borrado, práctica sin envío, menú, foco, ajustes, espera, muerte, espectador y protección |
| iPhone 17 Pro | Cinco comprobaciones de interfaz e interacción; viewport observado 750 × 382, área segura 750 × 324 |
| Galaxy A06 | Cinco comprobaciones; viewport 706 × 339, área segura 706 × 281 |
| iPhone 7 | Cinco comprobaciones; viewport 667 × 375, área segura 667 × 317 |
| PC 720p | Seis comprobaciones: navegación, cola, códigos con VirtualInput, Retroceso, ajustes/M/cámara de vestíbulo y foco de texto |
| Compilación Rojo | Dos construcciones idénticas; 14 scripts de producción; sin QA; tres mapas y tres previews completos |
| Geometría y activos | Verificadores aprobados; regeneración reproducible; ningún cambio en `map/` |

Las cinco comprobaciones por teléfono cubren botones de al menos 44 píxeles dentro de la zona segura, práctica con borrado/cero inicial/código correcto e incorrecto, ajustes y retorno, cola por botones de producción y tamaño de botones de votación. La votación de esta prueba visual utiliza un fixture de interfaz; no acredita una votación multijugador nueva.

El Galaxy A06 permitió reproducir botones de menú y voto de aproximadamente 42 píxeles. Se compactó el menú y se ampliaron los botones de voto hasta superar el mínimo verificado. El símbolo de borrado no tenía glifo en la fuente; se sustituyó por **BOR**. La entrada virtual en pantallas con recortes necesitó compensar los márgenes horizontales del emulador; esa compensación está únicamente en QA.

## HUD y rendimiento

Una ronda local con un solo cliente y `MinPlayers=1` **solo en la copia de prueba** llegó al estado vivo, con cámara LockFirstPerson y panel habilitado después de la protección. En iPhone 7 el panel ocupó `(495,29) / 160×188`; el salto nativo `(572,227) / 70×70`: no se solapan. La compilación entregada restaura MinPlayers=2 y todos los tiempos de producción.

Una muestra del vestíbulo en el emulador de iPhone 17 Pro registró 180 cuadros durante tres segundos: mediana 16,68 ms y p95 17,79 ms, viewport 750×382. **Es una medición del PC anfitrión en Studio**, no de un iPhone ni a 1080p. No existe una muestra móvil anterior comparable ni se afirma una mejora de FPS. No se aumentó geometría ni iluminación.

## Pruebas pendientes y límites

Se intentó una sesión de dos clientes y servidor en procesos independientes. La memoria libre descendió hasta 292.448 KiB, aproximadamente 286 MiB. El test no completó la primera ronda; los logs indicaron que los clientes arrancaron sin emulación de teléfono. El servidor de QA terminó normalmente por timeout. No se forzó otra sesión; los tres procesos de prueba finalizaron y se recuperó memoria. Un intento de limpieza con IDs verificados no ejecutó Stop-Process porque esos procesos ya habían terminado.

El fixture se corrigió para esperar hasta 60 segundos a que **cada** cliente sea configurado como iPhone 7; el servidor exige además el informe táctil y al menos veinte pulsaciones numéricas del atacante. **Esa corrección del fixture no volvió a ejecutarse con dos clientes** por el límite de memoria.

Para reproducirlo en un equipo con memoria suficiente:

```powershell
python tests/build_studio_qa.py (Get-Command rojo).Source Umbral4-Mobile-QA.rbxlx --mobile
```

Abrir esa copia y lanzar StudioTestService.ExecuteMultiplayerTestAsync con dos clientes. En los primeros sesenta segundos, configurar iPhone 7 en **cada ventana cliente**, por interfaz o desde su conexión MCP, no solamente en el Studio anfitrión. La prueba recorre Relevo → Puerto → Invernadero → Relevo, atacando mediante los botones numéricos. El archivo QA nunca debe publicarse.

Todas las interacciones aprobadas emplearon VirtualInput sobre botones, no dedos ni jugadores humanos. Un arrastre virtual de ratón no movió la cámara táctil; no demuestra que el arrastre de un dedo falle. Se intentó comprobarlo mediante automatización nativa de Studio, pero la herramienta respondió `Computer Use was not approved to use Roblox Studio`. Por eso quedan pendientes el arrastre táctil real, joystick y teclado simultáneos, comodidad con dos pulgares, lectura de placas sobre rivales reales, batería, temperatura y rendimiento móvil. Tampoco se realizaron pruebas con ocho clientes ni tablets.

Al terminar se volvió al dispositivo por defecto y a escala FitToWindow. Graphics Manual 10, niveles Edit/Play 10, calidad guardada 5 y memoria no simulada coinciden con el registro previo; no se cambió orientación. El perfil 3G de Studio que venía de una sesión anterior sigue pendiente de la preferencia consultada y no forma parte de la experiencia publicada.

## Evidencias reales

Las capturas proceden de Roblox Studio, sin imágenes generadas. Menú y práctica son producción local; HUD es la ronda de un cliente descrita; voto es el fixture visual.

![Menú compacto en iPhone simulado](images/mobile-menu.jpg)
![Práctica y teclado numérico](images/mobile-practice.jpg)
![HUD de la ronda local de un cliente](images/mobile-hud.jpg)
![Voto compacto en iPhone 7 simulado](images/mobile-vote.jpg)

Los resultados sin procesar están en [mobile-alpha.json](evidence/mobile-alpha.json). El manifiesto de compilación y estado del PR/CI se registra junto a esta entrega. GitHub Actions ejecuta las diez regresiones nuevas además de los verificadores existentes; las pruebas de Studio no se ejecutan en Actions.

## Playtest real con la versión 7

Usar un teléfono y otra computadora/cuenta, o dos teléfonos, dentro de la misma experiencia limitada. Cerrar las sesiones antiguas y entrar a un servidor de la versión nueva. Ambos pulsan Jugar. Mantener el teléfono en horizontal.

Durante diez minutos: mover el joystick mientras se escriben códigos; alternar giro de cámara y números; corregir con BOR y limpiar con ×; asomarse en esquinas; comparar sombras y sol; morir y reaparecer; abrir/cerrar MENÚ; cambiar voto y comprobar los tres mapas. Registrar dispositivo, versión de sistema, orientación, zona, acción, resultado esperado/observado y repeticiones. Un bloqueo de edad, región o controles parentales se registra aparte del soporte de dispositivo.

**Recomendación:** candidata para revisión y playtest privado móvil. No declararla perfecta ni validada en hardware real. La publicación y la habilitación de teléfonos están verificadas. Se conservó la audiencia privada y el acceso existente del amigo.


## Activación verificada para probar

Roblox confirmó la versión 7 publicada, teléfonos y PC habilitados, tablets deshabilitadas y capacidad de ocho jugadores. El modelo abierto del lugar publicado contiene 14 scripts, ningún script QA, `MinPlayers=2`, orientación horizontal y ambos módulos móviles. Los 14 códigos fuente coincidían con la compilación canónica antes de publicarla. Evidencia: [mobile-publication.json](evidence/mobile-publication.json). La comprobación de acceso al lugar no equivale a una prueba física del teléfono.

Ambas personas deben salir de servidores anteriores y volver a entrar desde https://www.roblox.com/games/108621602473142 con sus cuentas autorizadas. Entrar al mismo servidor mediante Unirse al amigo y pulsar Jugar. En teléfono, mantener horizontal y usar joystick, teclado numérico, BOR, × y MENÚ. La ficha todavía utiliza el nombre anterior del lugar.
