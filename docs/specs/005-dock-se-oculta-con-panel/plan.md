# 005 — Plan

## Diagnóstico
- `DockBarWindow` ya tiene estado colapsado (pestaña) y desplegado (barra), con animación `Expand` / `Collapse` (`TranslateTransform` de 220 / 200 ms, `CubicEase`). La decisión la toma únicamente `UpdateProximity` (timer de 180 ms, geométrico, con histéresis de 2 ticks). En la rama desplegada, `_manager.IsAnyPanelOpen` la mantiene abierta: eso es lo que hay que condicionar.
- La geometría del panel no se guarda, se recalcula: `OverlayManager.CreatePanel` le pasa a `AppHostWindow` `computeBounds` y `maxWidth`, que llaman a `PanelGeometry.Compute(Anchor.BoundsDip, Placement, CurrentSideFor(id), w, AnchorRectFor(id))`. `AnchorRectFor` usa `_dock.BarRect()`. Cambiando lo que devuelve `AnchorRectFor` cuando el dock está colapsado, todas las rutas (abrir, `ShowAndFocus`, `ShowCloaked`, `Reveal`, `Reanchor` al mover el navegador, `TargetRect` de la animación de apertura) toman la posición nueva sin tocarlas una por una.
- `AppHostWindow.AnchorToEdge` asigna `Width/Height/Left/Top` de una vez; `Reanchor` no toca paneles ocultos (`_hidden`), que se reubican al mostrarse.
- `PanelGeometry.Horizontal` (Beside): el panel termina en `anchor.Left - Margin` (10 DIP). Bordes arriba/abajo (`Above` / `Below`): el alto del panel llega hasta la barra; ahí el dock colapsado no mueve el panel, lo agranda.
- Pestaña: `TabShort` = max(14, 18·escala) DIP, pegada al borde visible (`EdgeOverflow`: 7 DIP en navegador, 0 en escritorio). Franja que despliega: `HotZoneInner` = 16 DIP desde el borde exterior de la ventana del dock.
- Z-order: dock y paneles son ventanas con dueño (el navegador); el panel activo queda encima del dock. Si el panel se superpone con la pestaña, la tapa: la separación tiene que ser mayor que la pestaña.
- Material (`FloatingButtonWindow`): el panel va al costado del botón, que puede estar en cualquier punto de la ventana; `AutoHide` solo atenúa la opacidad del botón, no lo mueve.

## Diseño
1. **Setting** `HideDockWithPanel` (bool, false). Se sincroniza entre PCs como `DockClickToOpen` y `HideDockHandle` (es preferencia, no depende del equipo).
2. **`DockBarWindow`**
   - Propiedad pública `PanelsAtEdge` = setting encendido y dock colapsado (o colapsándose). Se fija al **inicio** de `Collapse` y se baja al inicio de `Expand`, así la geometría ya apunta al destino durante la animación.
   - En `UpdateProximity` (rama desplegada): con el setting encendido, `IsAnyPanelOpen` deja de mantener la barra abierta. La histéresis sube a ~4 ticks (~700 ms) solo en ese caso, para que ir del dock al panel no la cierre de inmediato.
   - No colapsar ni desplegar mientras el botón izquierdo está apretado (redimensionar el panel con el grip, seleccionar texto) ni mientras corre la animación de apertura del panel (la preview tiene destino fijo; ver QP-027).
   - `Expand` / `Collapse` avisan a `OverlayManager` (`OnDockSlide(durationMs, easeOut)`).
3. **`OverlayManager`**
   - `AnchorRectFor`: si `_dock.PanelsAtEdge`, devuelve un rect virtual de ancho 0 sobre el borde, calculado para que el panel quede a `EdgeGap` del borde visible. `EdgeGap` = max(16, `TabShort` + 6): no tapa la pestaña y coincide con la separación de arriba/abajo (`VGap`). Dock horizontal: el rect virtual conserva el desplazamiento del ícono (`_iconOffsets`), así el panel no se corre de costado.
   - `OnDockSlide`: para cada panel visible y no precargando, llama a `AppHostWindow.SlideTo(destino, duración)`.
4. **`AppHostWindow.SlideTo`**
   - Bordes izquierdo y derecho (solo cambia `Left`): animación por frame con `CompositionTarget.Rendering` y `SetWindowPos(SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE)`, misma curva que la barra. Mover una ventana con WebView2 no hace relayout de la página: es barato.
   - Bordes superior e inferior (cambia el alto): un solo `AnchorToEdge` sin animación. Al colapsar, al final de la animación de la barra (la barra se va y el panel se estira hacia el hueco); al desplegar, al principio (el panel se achica y la barra entra).
   - Con `PanelAnimation = Off`: salto instantáneo en todos los bordes.
   - Una animación nueva cancela la anterior; `AnchorToEdge` / `HidePanel` / cierre también la cancelan.

### Revisión 1 (2026-12-31, tras preguntas de Lucas)
- **Abrir un panel desde el dock con el switch encendido:** el dock se colapsa en el mismo clic y el panel abre directo en la posición pegada al borde; nunca se mueve después de abrir. En `OverlayManager.OpenApp`, antes de calcular el destino: `_dock.CollapseForPanel()` (fija `PanelsAtEdge` y arranca `Collapse`). La preview de Quick (180 ms) o Fancy (420 ms) crece desde el ícono (su rect se toma antes de colapsar) hacia el destino final mientras la barra sale (200 ms). Con Off, el panel aparece en el borde y la barra sale. Si el panel ya era visible (re-clic), mismo camino.
- **Bloqueo del redespliegue** tras `CollapseForPanel`: el dock no vuelve a desplegarse hasta que se cumplan las tres condiciones: (a) terminó la animación de apertura, (b) pasaron ≥ 500 ms, (c) el cursor salió de la franja de activación al menos una vez (se rearma). Evita el ciclo cerrar → cursor todavía en el borde → abrir.
- **Franja de activación con el panel en el borde:** solo el hueco entre el borde visible y el panel, menos 4 DIP de margen: nunca queda sobre el panel. Además pide permanencia (~200 ms: timer a 90 ms y 2 lecturas seguidas) para que un pase rápido hacia la barra de desplazamiento del panel no despliegue el dock. Sin cambios con el botón izquierdo apretado.
- **Separación** `EdgeGap` = max(20, `TabShort` + 6) desde el borde visible, para que la franja tenga ancho útil (~16 DIP) y la pestaña no quede bajo el panel.
- El deslizamiento del panel (`SlideTo`) queda solo para el despliegue y el colapso manuales (el usuario fue al borde y después se va): ahí el panel se corre, a pedido.

### Revisión 2 (implementación)
- `PanelsAtEdge` = `HideDockWithPanel && !_expanded` (propiedad calculada; cambia al inicio de `Expand` / `Collapse`). El dock avisa a `OverlayManager.OnPanelsAtEdgeChanged(duración, expandiendo)` cuando el valor cambia: bordes laterales al inicio de la animación; arriba/abajo, al desplegar al inicio y al colapsar al final.
- `SlideTo` asigna `Left` (y `Top`) cuadro a cuadro con `CompositionTarget.Rendering`: WPF ya hace el `SetWindowPos` y queda en DIP, sin conversiones de DPI.
- La franja de activación no cambia de ancho (`HotZoneInner` = 16): con `EdgeGap` ≥ 20 desde el borde visible, el panel empieza como mínimo 4 DIP después de la franja.
- Botón apretado: `GetAsyncKeyState` (izquierdo o derecho).

**Alternativas descartadas**
- Animar el panel con transformaciones WPF: imposible por airspace (el HWND del WebView2 las ignora).
- Animar el redimensionado en bordes arriba/abajo: cada frame obliga a la página a rehacer el layout; tirones visibles en Gmail/Notion.
- Ensanchar el panel en vez de moverlo (bordes laterales): no es lo pedido y cambiaría el ancho guardado por app.
- Superponer la barra sobre el panel sin moverlo: taparía el contenido (el panel activo además queda encima del dock).

**Material:** se recomienda no hacerlo. El botón flotante no está pegado a un borde: puede estar en cualquier lugar y el panel se abre hacia el lado contrario, así que "esconder hacia el borde" no tiene una dirección natural y el panel no siempre ganaría espacio. La variante con sentido (si el botón está pegado a un borde lateral, se esconde como una pestaña y el panel se corre) termina siendo el dock con otra forma, con el doble de casos (posición libre, lado calculado, auto-ocultar con opacidad). Si Lucas lo quiere, va como spec aparte.

## Archivos
| Archivo | Cambio |
|---|---|
| `Models/QuickPanelSettings.cs` | `HideDockWithPanel` |
| `Overlay/DockBarWindow.xaml.cs` | `PanelsAtEdge`, condición en `UpdateProximity`, aviso en `Expand` / `Collapse`, `TabShort` accesible para la separación |
| `Core/OverlayManager.cs` | `AnchorRectFor` con rect virtual, `OnDockSlide`, consulta de "animación de apertura en curso" |
| `AppWindow/AppHostWindow.xaml.cs` | `SlideTo` y cancelación |
| `Core/Win32.cs` | `SetWindowPos` / flags si faltan; `GetAsyncKeyState` si falta |
| `Settings/SettingsWindow.xaml(.cs)` | Switch `Md3Switch` en la sección Dock, con descripción |
| `Services/Translations.cs` | 2 claves × 9 idiomas |

## Settings y textos
- `HideDockWithPanel` (bool, false). Sincronizado: no va en `SyncMerger.PreserveDeviceLocal`.
- `Settings_HideDockWithPanel`, `Settings_HideDockWithPanelDesc`.

## Riesgos y zonas de revisión
- Rebote abrir/cerrar en el límite de la zona: histéresis más larga y el panel que se mueve bajo el cursor quieto. Probar entrando y saliendo del dock varias veces.
- `SetWindowPos` por frame en el hilo de UI con WebView2: si en alguna PC tironea, se cae a salto instantáneo.
- Carrera con `RevealAsync`: el destino de la preview se calcula una vez; no hay que cambiar el estado del dock durante la apertura.
- Reubicaciones que llegan durante el deslizamiento (`Reanchor` al mover el navegador) tienen que cancelar el deslizamiento y saltar al destino.
- Monitores de DPI distinto: el rect virtual se calcula en DIP sobre `Anchor.BoundsDip`, igual que hoy.
- Modo "solo clic" + switch: el dock solo vuelve con clic en la pestaña. Esperable, pero va en la descripción.
- Pantalla completa con pestaña oculta: el dock no vuelve con la pestaña, sí por proximidad (igual que hoy).

## Decisiones
- D-022 (Pendiente): el dock se oculta con un panel abierto, opcional; Material queda fuera.
