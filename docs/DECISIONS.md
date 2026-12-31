# QuickPanel — Decisiones

Registro de decisiones de producto y de arquitectura: qué se decidió, por qué y qué se
descartó. Sirve para no volver a discutir lo ya resuelto y para entender por qué el código
es como es. Una decisión nueva que contradiga una anterior no la borra: marca la anterior
como `Reemplazada por D-NNN`.

**Formato:** `D-NNN` · fecha · estado (`Vigente`, `Pendiente`, `Reemplazada por D-NNN`)
· decisión · por qué · descartado. Lo que decide Lucas se anota como suyo; lo que propone
un agente queda `Pendiente` hasta que Lucas lo confirme.

## Índice

| ID | Estado | Tema |
|---|---|---|
| D-001 | Vigente | WebView2 nativo en lugar de extensión |
| D-002 | Vigente | Un perfil de WebView2 por app, entorno compartido |
| D-003 | Vigente | Modo navegador y modo escritorio, excluyentes |
| D-004 | Vigente | Campos propios del equipo fuera de Cloud Sync |
| D-005 | Vigente | Pedido de reseña dentro de la app |
| D-006 | Vigente | Animación de apertura Quick / Fancy / Off |
| D-007 | Vigente | Historial fuera de `settings.json` |
| D-008 | Vigente | Reposo ligero sin Modo Lite |
| D-009 | Vigente | Precarga al pasar el mouse, switch propio |
| D-010 | Vigente | Descargas al navegador por rebote local |
| D-011 | Vigente | Toast propio en lugar de notificaciones de Windows |
| D-012 | Vigente | Proxy global con reinicio, sin autenticación |
| D-013 | Vigente | Versionado MSIX sin reutilizar números |
| D-014 | Vigente | Hoja de ruta de funciones |
| D-015 | Vigente | Funciones descartadas |
| D-016 | Pendiente | Una sola instancia por app entre ventanas |
| D-017 | Vigente | Trabajo con agentes y `docs/` como memoria |
| D-018 | Vigente | Un solo clasificador de links: dominio base o login → panel |
| D-019 | Vigente | Ícono declarado por la página cuando el host no tiene `favicon.ico` propio |
| D-020 | Vigente | Nombre visible "SidePanel for Browsers", nombre interno QuickPanel |
| D-021 | Vigente | Publicación estándar con la skill `/release` (GitHub + Store) |
| D-022 | Vigente | El dock se oculta con un panel abierto (opcional); Material queda fuera |
| D-023 | Vigente | Ventana de novedades una vez por versión al actualizar |

## Decisiones

### D-001 — WebView2 nativo en lugar de extensión
- **Estado:** Vigente · **Fecha:** 2026 (origen del proyecto)
- **Decisión:** app nativa con WebView2 anclada al navegador.
- **Por qué:** Gmail y WhatsApp bloquean el embebido en iframes, así que una extensión no sirve.
- **Descartado:** extensión con iframes.

### D-002 — Un perfil de WebView2 por app, entorno compartido
- **Estado:** Vigente
- **Decisión:** cada app usa su propio `CoreWebView2Profile` dentro de un único `CoreWebView2Environment`.
- **Por qué:** sesiones aisladas por app con un solo proceso de navegador.

### D-003 — Modo navegador y modo escritorio, excluyentes
- **Estado:** Vigente · **Fecha:** 2026 (versión 1.0.17)
- **Decisión (Lucas):** el dock se ancla al navegador o al escritorio, nunca a los dos. En escritorio: monitor principal por defecto, o secundario, o ambos; posición del asa recordada por monitor; borde superior solo en escritorio; apps globales; paneles del tamaño del área de trabajo.

### D-004 — Campos propios del equipo fuera de Cloud Sync
- **Estado:** Vigente
- **Decisión:** lo que depende del hardware, la red o la cuenta no viaja entre PCs (`SyncMerger.PreserveDeviceLocal`).
- **Por qué:** el Modo Lite se propagaba entre equipos incluso con sync manual.

### D-005 — Pedido de reseña dentro de la app
- **Estado:** Vigente · **Fecha:** 2026 (versión 1.0.16)
- **Decisión (Lucas):** diálogo propio tras detectar una actualización; al abrir la reseña se asume reseñado y no se vuelve a pedir. Solo enlaza a la Store.
- **Por qué:** se ve más premium. La reseña dentro de la app (`RequestRateAndReviewAppAsync`) solo funciona con la instalación de la Store; no hay forma de saber si el usuario realmente reseñó.

### D-006 — Animación de apertura Quick / Fancy / Off
- **Estado:** Vigente
- **Decisión (Lucas):** tres modos, Quick por defecto. El panel es usable antes de que termine la animación. La preview se funde al final (no desaparece de golpe).

### D-007 — Historial fuera de `settings.json`
- **Estado:** Vigente · **Fecha:** nov 2026 (iteración 1)
- **Decisión:** `HistoryStore` guarda el historial en `history.json`, local, con escritura diferida.
- **Por qué:** cada navegación dentro de un panel reescribía `settings.json` y, en sync en tiempo real, disparaba una subida a la nube.

### D-008 — Reposo ligero sin Modo Lite
- **Estado:** Vigente · **Fecha:** nov 2026 (iteración 1)
- **Decisión:** los paneles ocultos bajan `MemoryUsageTargetLevel` sin suspenderse (switch, encendido por defecto).
- **Por qué:** menos RAM sin cortar notificaciones ni contadores de no leídos. El Modo Lite sigue aparte.

### D-009 — Precarga al pasar el mouse, switch propio
- **Estado:** Vigente · **Fecha:** nov 2026 (iteración 2)
- **Decisión (Lucas):** "Precargar paneles" es una opción separada del Modo Lite. Encendida por defecto (propuesta del agente, sin objeción).
- **Por qué:** la lentitud de apertura es el arranque de la SPA; precargar al acercar el mouse la esconde.

### D-010 — Descargas al navegador por rebote local
- **Estado:** Vigente · **Fecha:** nov 2026 (iteración 3)
- **Decisión (Lucas):** switch "Enviar descargas al navegador", encendido por defecto y solo en modo navegador. WebView2 baja el archivo con la sesión del panel y se le entrega al navegador anfitrión desde `127.0.0.1`. Si falla, va a Descargas con toast.
- **Por qué:** pasar la URL no sirve para descargas con sesión, `blob:`, `data:` o POST; el rebote sí. Validado con `probar_rebote.py` en Edge.
- **Pendiente:** validar en Chrome, Brave y Opera; perfil de destino con varios perfiles (QP-033).

### D-011 — Toast propio en lugar de notificaciones de Windows
- **Estado:** Vigente · **Fecha:** nov 2026 (iteración 3)
- **Decisión (Lucas):** notificación propia; el tiempo restante se ve como una línea que rodea la tarjeta y se va consumiendo.

### D-012 — Proxy global con reinicio, sin autenticación
- **Estado:** Vigente · **Fecha:** nov 2026 (iteración 3)
- **Decisión:** proxy por `--proxy-server` en el entorno compartido (global, no por app), con reinicio de la app. Sin usuario y contraseña por ahora (QP-034).
- **Origen:** pedido en una reseña de la Store.

### D-013 — Versionado MSIX sin reutilizar números
- **Estado:** Vigente
- **Decisión:** el 4.º dígito es 0 y no se reutiliza un número enviado a Partner Center. La 1.0.16.0 quedó usada; la siguiente fue la 1.0.17.0.

### D-014 — Hoja de ruta de funciones
- **Estado:** Vigente · **Fecha:** nov 2026
- **Decisión (Lucas):** orden: 1) notificaciones nativas por app, 2) paleta de comandos global con buscador y búsqueda en Google, 3) espacios de trabajo, 4) vista dividida / panel desacoplado. Candidatas sin orden: tests automáticos y CI, botón "Reportar problema" (sin backend), aviso de actualización para la instalación de GitHub. Tutorial de primer uso: pospuesto.
- **Abierto:** en la paleta, si Google abre en un panel fijo o temporal.

### D-015 — Funciones descartadas
- **Estado:** Vigente · **Fecha:** nov 2026
- **Decisión (Lucas):** no se hacen: varias cuentas por app, personalización por app (user agent, CSS), extensión complementaria, mini reproductor flotante (Windows ya ofrece los controles multimedia).

### D-016 — Una sola instancia por app entre ventanas
- **Estado:** Pendiente
- **Propuesta:** un único `AppHostWindow` por app re-anclado a la ventana activa, en lugar de uno por ancla.
- **Por qué se considera:** con varias ventanas del navegador o "ambos monitores" se duplican WebViews (RAM ×N, recarga al cambiar de ventana).
- **Bloqueo:** el panel muere con su owner; requiere un owner "sombra". Solo se hace si Lucas usa varias ventanas.

### D-017 — Trabajo con agentes y `docs/` como memoria
- **Estado:** Vigente · **Fecha:** nov 2026
- **Decisión (Lucas):** orquestador (Opus) diagnostica y planifica, implementador (Sonnet) escribe código, revisor (Opus) revisa. El contexto del proyecto vive en `docs/` (CONTEXT, HISTORY, DECISIONS, ISSUES, specs) y graphify guía la navegación del código.

### D-018 — Un solo clasificador de links: dominio base o login → panel
- **Estado:** Vigente · **Fecha:** 2026-12-05 (spec 003)
- **Decisión (Lucas):** navegaciones y ventanas nuevas usan la misma regla (`Core/LinkClassifier.cs`). Interno = mismo dominio registrable que la app (con dominios de país como `com.uy`) o página de login conocida → queda en el panel; un popup con tamaño va a `AuthPopupWindow`. Externo → navegador.
- **Por qué:** con dos reglas distintas, el cambio de cuenta de Gmail (ventana nueva al mismo dominio) salía al navegador. Es el modelo de Nativefier; Ferdium confirma que los popups OAuth necesitan ventana hija con `window.opener`.
- **Descartado:** regla `/u/N` solo para Google; comparar por host exacto (rompe apps con varios subdominios como Slack); lista completa de sufijos públicos; reglas por app estilo Rambox/Wavebox (posible mejora futura).
- **Consecuencia aceptada:** links `_blank` del mismo dominio base (Meet desde Calendar, Docs desde Gmail) reemplazan el contenido del panel en vez de abrir el navegador.

### D-019 — Ícono declarado por la página cuando el host no tiene `favicon.ico` propio
- **Estado:** Vigente · **Fecha:** 2026-12-05 (spec 004)
- **Decisión (Lucas):** si el `favicon.ico` del host de la app no es una imagen válida, al cargar el panel se adopta el favicon que declara la página (URL que informa WebView2, descargada en tamaño original), una vez por app y por sesión y solo en el host exacto de la app. Los presets pueden traer una URL de ícono explícita (Calendar). Todos los consumidores pasan por `IconCache`.
- **Por qué:** DuckDuckGo y Google s2 devuelven el ícono del dominio padre para subdominios de Google (Calendar mostraba la "G"); solo la página con sesión declara el ícono real. Reemplaza en parte la decisión no registrada de no usar el favicon de WebView2: se descartó por calidad porque se usaba la imagen reducida de `GetFaviconAsync`; acá se descarga la URL original.
- **Descartado:** íconos empaquetados (marcas dentro del paquete de Store); `GetFaviconAsync`; adoptar siempre el ícono de la página (rompe apps con `favicon.ico` propio y captura badges).
- **Consecuencia aceptada:** favicons dinámicos (fecha de Calendar, punto de no leídos) quedan como estaban al primer panel de la sesión.

### D-020 — Nombre visible "SidePanel for Browsers", nombre interno QuickPanel
- **Estado:** Vigente · **Fecha:** 2026-12-17
- **Decisión (Lucas):** el producto se llama "SidePanel for Browsers" en todo lo que ve el usuario (textos de la app, instalador, README) y en los repos de GitHub (`SidePanel-for-Browsers`, `SidePanel-for-Browsers-Page`). El código, el `.exe`, las rutas de datos, los identificadores (mutex, `StartupTaskId`, entrada `Run`, `AppId` del instalador, `AppName` de sync, archivo remoto de sync) y los docs internos (`docs/`, agentes) siguen como QuickPanel.
- **Por qué:** cambiar rutas e identificadores haría perder configuración, sesiones de WebView2 y sync a los usuarios, y rompería el inicio automático y la actualización del instalador, sin beneficio visible.
- **Descartado:** renombrar namespaces, proyecto y `.exe`; migrar `%AppData%\QuickPanel`.
- **Consecuencia:** la política de privacidad de la landing sigue citando `%AppData%\QuickPanel`, que es la carpeta real.

### D-021 — Publicación estándar con la skill `/release` (GitHub + Store)
- **Estado:** Vigente · **Fecha:** 2026-12-17
- **Decisión (Lucas):** cada versión se publica en los dos canales con un solo pedido ("publicá la versión" o `/release [X.Y.Z]`), siguiendo `.claude/skills/release/SKILL.md` y los scripts de `store/`. Los textos de la Store de cada versión se guardan en `store/listing-X.Y.Z.json` y se cargan por exportar/importar CSV, nunca idioma por idioma.
- **Por qué:** el circuito tiene muchos pasos fáciles de olvidar (versión en tres archivos, notas, 9 idiomas, límites de la Store) y no hay Visual Studio con empaquetado MSIX en esta PC.
- **Cómo:** el paquete se arma con `store/build-msix.ps1` (SDK de Windows); Partner Center se opera en una pestaña en segundo plano sin capturas; Lucas sube el `.appxbundle` a mano (la herramienta del navegador sube hasta 10 MB) y confirma el envío a certificación.
- **Descartado:** instalar Visual Studio solo para empaquetar; editar las fichas campo por campo; publicar a la Store sin confirmación de Lucas.

### D-022 — El dock se oculta con un panel abierto (opcional); Material queda fuera
- **Estado:** Vigente · **Fecha:** 2026-12-31
- **Decisión (Lucas):** switch `HideDockWithPanel` (apagado por defecto). Con un panel abierto, el dock se colapsa al alejar el cursor y el panel se corre hasta quedar a una separación fija del borde; al volver al borde, el dock reaparece y el panel se corre de vuelta. En los bordes laterales el panel se desliza (se mueve con `SetWindowPos` frame a frame); en arriba/abajo cambia de alto de un salto. Al abrir una app desde el dock, el dock se colapsa en el mismo clic y el panel abre directo pegado al borde; el redespliegue queda bloqueado hasta que el cursor salga del borde. Spec: docs/specs/005-dock-se-oculta-con-panel/.
- **Por qué:** se gana espacio horizontal sin perder el dock.
- **Descartado:** animar con transformaciones WPF (por airspace); animar el redimensionado (la página rehace el layout en cada frame); ensanchar el panel; equivalente en Material (el botón no está pegado a un borde y no hay una dirección natural para esconderlo).

### D-023 — Ventana de novedades una vez por versión al actualizar
- **Estado:** Vigente · **Fecha:** 2026-12-31
- **Decisión (Lucas):** al arrancar por primera vez en una versión nueva (Store y GitHub; nunca en la primera instalación) se muestra una ventana con las novedades, con botón "Activar" en las funciones que lo admiten. El contenido va compilado en `Services/WhatsNew.cs`. La variable de entorno `QUICKPANEL_DEV=1` la suprime (PC de Lucas). Si aparece, el pedido de reseña pasa al arranque siguiente. Spec: docs/specs/006-ventana-de-novedades/.
- **Por qué:** las funciones nuevas, sobre todo las que vienen apagadas, pasaban desapercibidas: casi nadie lee las notas de la Store.
- **Cómo:** en cada publicación (`/release`) se agrega la entrada de la versión a `WhatsNew.cs` con sus claves en los 9 idiomas.
- **Descartado:** toast (menos espacio para varias novedades); bajar las notas de GitHub al arrancar (red, sin conexión no hay nada, la Store no expone sus notas); estado "ya visto" sincronizado (cada PC se actualiza en momentos distintos).
