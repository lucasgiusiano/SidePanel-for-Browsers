# QuickPanel — Historial de implementaciones

Bitácora de lo que se implementó, de lo más nuevo a lo más viejo. Sirve para entender el
estado actual sin leer todo el `git log`. Una entrada por spec o por cambio suelto
relevante. Las 5 entradas más recientes van completas; las anteriores se condensan en
*Anteriores* (una línea cada una).

**Formato de cada entrada:**

```markdown
## AAAA-MM-DD — Título corto
- **Spec:** docs/specs/NNN-slug/ (o "sin spec")
- **Commits:** hashes, o "sin commit" si todavía no se commiteó
- **Qué cambió:** 2–5 viñetas con el efecto visible o técnico
- **Piezas nuevas:** archivos, servicios, settings y claves de Translations
- **Pendiente:** IDs de ISSUES.md y prueba manual pendiente
```

---

## 2026-12-31 — Ventana de novedades al actualizar
- **Spec:** docs/specs/006-ventana-de-novedades/
- **Commits:** ver la entrada de la publicación 1.0.19
- **Qué cambió:**
  - La primera vez que la app arranca en una versión nueva (Store y GitHub, nunca en la primera instalación), a los 8 s se abre una ventana con las novedades de las versiones salteadas. Cada novedad puede tener un botón "Activar" (en 1.0.19: ocultar el dock con un panel abierto, solo en estilo Dock).
  - Si se muestran novedades, el pedido de reseña pasa al arranque siguiente. Si la app se cierra antes de mostrarlas, se reintenta.
  - `QUICKPANEL_DEV=1` la suprime (puesta en la PC de Lucas con `setx`). Con `QUICKPANEL_DEBUG=1`, la bandeja suma "Mostrar novedades".
- **Piezas nuevas:** `Services/WhatsNew.cs` (catálogo: una entrada por versión, D-023), `Settings/WhatsNewWindow.xaml(.cs)`; `ReviewPending`, `NewsPendingFor` y `NewsFrom` en `review.json`; claves `WhatsNew_*` y `Tray_ShowWhatsNew`.
- **Pendiente:** prueba manual (checklist en `tasks.md`); QP-068 a QP-071.

## 2026-12-31 — El dock se oculta con un panel abierto
- **Spec:** docs/specs/005-dock-se-oculta-con-panel/
- **Commits:** `30b147d`
- **Qué cambió:**
  - Switch nuevo en Configuración → Dock (apagado por defecto, se sincroniza): al abrir una app, el dock se colapsa en el mismo clic y el panel abre directo a ~20 DIP del borde visible, sin tapar la pestaña.
  - El dock vuelve al llevar el cursor al borde, quedándose unos 180 ms, o con clic en la pestaña. Tras abrir un panel, el redespliegue queda bloqueado 500 ms y hasta que el cursor salga del borde. No cambia de estado con un botón del mouse apretado ni durante la animación de apertura. Con un panel abierto se vuelve a colapsar tras 700 ms con el cursor afuera.
  - Bordes laterales: el panel se desliza junto con la barra, con la misma duración y curva (mueve la ventana cuadro a cuadro). Arriba y abajo: el panel cambia de alto de un salto. Con `PanelAnimation = Off`: salto.
  - Con el switch apagado, el comportamiento es el de antes. Material queda fuera (D-022).
- **Piezas nuevas:** `HideDockWithPanel`; `DockBarWindow.PanelsAtEdge` / `CollapseForPanel` / `EdgeGap`; `OverlayManager.IsRevealing` / `OnPanelsAtEdgeChanged` y ancla virtual en `AnchorRectFor`; `AppHostWindow.SlideTo`; `PanelGeometry.AnchorMargin`; `Win32.GetAsyncKeyState`. Claves `Settings_HideDockWithPanel(Desc)`.
- **Pendiente:** prueba manual (checklist en `tasks.md`); QP-065 a QP-067.

## 2026-12-23 — Imágenes de la ficha de la Store rehechas con Windows 11 (QP-061)
- **Spec:** sin spec
- **Commits:** sin commit
- **Qué cambió:**
  - La *Submission 9* (1.0.18.0) había vuelto con "Attention needed" por la política 10.1.1.3: los 2 primeros mockups de capturas tenían el marco de ventana de macOS (botones rojo, amarillo y verde) y el arte de superhéroe 16:9, ventanas con los tres puntos a la izquierda. Los 9 idiomas usaban las mismas imágenes.
  - Se rehicieron como ilustraciones de Windows 11 (Edge oscuro, controles de ventana a la derecha, barra de tareas, contenido ficticio "Contoso" en inglés, íconos genéricos sin marcas de terceros) y se reemplazaron en su lugar en los 9 idiomas. Las 4 capturas reales y los logos no se tocaron: cada idioma queda con 6 capturas.
  - Reenviada a certificación el 2026-12-23 sin tocar el paquete.
- **Piezas nuevas:** `docs/store/mockups-win11/` (`mock.html` como fuente, y `dock.png`, `panel.png` y `hero.png` en 3840×2160). Se regeneran con Edge headless: `msedge --headless=new --force-device-scale-factor=2 --window-size=1920,1080 --screenshot=<salida> "file:///…/mock.html?mode=dock|panel|hero"`.
- **Pendiente:** resultado de la certificación (QP-061).

## 2026-12-17 — Publicación 1.0.18 y proceso estándar `/release`
- **Spec:** sin spec
- **Commits:** `7936f42` (tag `v1.0.18`), `6b15f03` (scripts, skill y docs de publicación)
- **Qué cambió:**
  - GitHub Release `v1.0.18` con instalador, ZIP portable y notas escritas a mano (todo lo nuevo desde `v1.0.12`).
  - Store: borrador *Submission 9* con las fichas de los 9 idiomas actualizadas por CSV (descripción, notas de la versión y 20 características; portugués puesto al día) y el paquete `1.0.18.0` armado sin Visual Studio. Lucas lo subió (Partner Center lo aceptó) y envió la *Submission 9* a certificación el 2026-12-17; se publica sola al aprobarse.
  - Proceso estandarizado en la skill `/release` (D-021): versión → GitHub → paquete → textos → Partner Center.
- **Piezas nuevas:** `store/bump-version.ps1`, `store/build-msix.ps1`, `store/update-listing.ps1`, `store/listing-1.0.18.json`, `.claude/skills/release/SKILL.md`. `Package.appxmanifest` en 1.0.18.0.
- **Pendiente:** resultado de la certificación (QP-061); QP-062 a QP-064.

## 2026-12-17 — Nombre visible "SidePanel for Browsers"
- **Spec:** sin spec
- **Commits:** `8276068` (links del repo), `01df25e` (texto visible, instalador y versión 1.0.18)
- **Qué cambió:**
  - El repo de GitHub pasó a `SidePanel-for-Browsers` y el de la landing a `SidePanel-for-Browsers-Page` (GitHub redirige las URLs viejas).
  - Todo texto visible de la app dice "SidePanel for Browsers": títulos de ventana, MessageBox, tooltip de la bandeja, versión en Configuración, exportar configuración y los 9 idiomas de `Translations.cs`.
  - El instalador se llama "SidePanel for Browsers" (antes "SidePanel for Edge") y borra los accesos directos con el nombre viejo al actualizar.
  - El código, el `.exe`, las rutas de datos (`%AppData%\QuickPanel`) y los identificadores siguen como QuickPanel (D-020).
  - Versión 1.0.18 publicada en GitHub Releases (el anterior era `v1.0.12`); la Store sigue en 1.0.17.0.
- **Piezas nuevas:** `[InstallDelete]` en `installer.iss`. Sin settings ni claves nuevas.
- **Pendiente:** prueba manual: textos en Configuración, bandeja y diálogos; actualizar con el instalador sobre una versión previa y ver que no queden accesos directos duplicados.

## Anteriores
- **Spec 004 (2026-12-05, `41ad634`)** — Íconos correctos: todo pasa por `IconCache`, solo respuestas que son imagen, ícono declarado por la página si el host no tiene `favicon.ico` (D-019). Pendiente: QP-057 a QP-060.
- **Spec 003 (2026-12-05, `404658f`)** — Enrutado de links unificado: mismo dominio base o login → panel, resto → navegador (D-018); `Core/LinkClassifier.cs`. Pendiente: QP-054 a QP-056.
- **Logins en ventana nueva (2026-12-05, `c7c713b`)** — Links `_blank` a proveedores de login quedan en el panel; popups OAuth en `AuthPopupWindow` con el mismo perfil; `AuthHosts` compara por dominio exacto o subdominio. Pendiente: QP-053.
- **Spec 002 (2026-11-29, `5e697b0`)** — Preview nítida con escalado (QP-011), precarga deshabilitada con Lite (QP-025), escritura atómica de `settings.json` (QP-047), entorno de WebView2 descartado si su navegador muere (QP-020). Pendiente: QP-052.
- **Spec 001 (2026-11-29, `c2a0792`)** — Realtime sube lo pendiente al salir (QP-005), preview cortada al minimizar (QP-022), `history.json` corrupto apartado (QP-014), caché negativa de íconos locales (QP-007). Pendiente: QP-046 a QP-048, QP-050.
- **Iteración 3 (nov 2026, `705d040`)** — Toast propio, descargas al navegador por rebote en `127.0.0.1`, proxy global con reinicio. Pendiente: QP-029 a QP-045.
- **Iteración 2 (nov 2026, `eb2f039`…`cd09eb3`)** — Precalentamiento de WebView2, precarga al pasar el mouse (`PreloadPanels`), fundido de la preview. Pendiente: QP-018 a QP-028; D-016.
- **Iteración 1 (nov 2026, `496a713`)** — IconCache sin bloquear la UI, `SaveSoon`, `history.json`, capturas de preview cada 30 s, reposo ligero (`LowMemoryWhenHidden`), `DebugLog`/`PerfLog`. Pendiente: QP-001 a QP-017.
- **1.0.17** — Modo escritorio con dock en 4 bordes y overlays por monitor; asa movible; sección Dock en Configuración; tamaño del dock (Normal / Mediano / Delgado); animación de apertura (Quick / Fancy / Off); sync por equipo (`PreserveDeviceLocal`); switches MD3; editar app; dock solo con clic; ocultar asa y ocultar en pantalla completa; reordenar arrastrando.
- **1.0.16** — Pedido de reseña tras una actualización (la versión 1.0.16.0 quedó quemada en Partner Center por un rechazo; se publicó como 1.0.17.0).
