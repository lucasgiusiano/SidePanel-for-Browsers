# 005 — Tareas

| # | Tarea | Revisión | Estado | Resultado |
|---|---|---|---|---|
| T1 | Setting `HideDockWithPanel` + switch en Configuración → Dock + 2 claves × 9 idiomas | No (control rápido) | Hecha | Build OK, 0 warnings |
| T2 | `DockBarWindow` (`PanelsAtEdge`, `CollapseForPanel`, bloqueo, permanencia, histéresis) + `OverlayManager` (rect virtual, `IsRevealing`, `OnPanelsAtEdgeChanged` con salto) + `Win32.GetAsyncKeyState` | Sí (timers, estado, geometría) | Hecha | Build OK, 0 warnings; revisor: APROBADO CON MENORES → 4 menores corregidos |
| T3 | `AppHostWindow.SlideTo` (animación lateral, salto si cambia el tamaño, cancelación) y su uso en `OnPanelsAtEdgeChanged` | Sí (ciclo de vida de ventanas, WebView2) | Hecha | Build OK, 0 warnings; revisor: APROBADO CON MENORES → 2 menores corregidos |

## Notas por tarea
### T1
- Encargo: `HideDockWithPanel` (sincronizado), switch `ChkHideWithPanel` en la sección Dock, `Settings_HideDockWithPanel(Desc)` en 9 idiomas.
- Desvíos y hallazgos: ninguno; el término "pestaña" coincide con `Settings_HideDockHandle` en todos los idiomas.
- IDs de ISSUES generados: ninguno.

### T2
- Encargo: `PanelsAtEdge`, `CollapseForPanel` (bloqueo 500 ms + salir de la franja), permanencia 180 ms, colapso tras 700 ms afuera con panel, timer 90 ms, `IsRevealing`, rect virtual en `AnchorRectFor`, `OnPanelsAtEdgeChanged` (salto), `GetAsyncKeyState`, `AnchorMargin`.
- Desvíos y hallazgos: guarda en el `Completed` de `Expand` (un `Collapse` que lo interrumpe no queda con `_animating` en false antes de tiempo). Menores del revisor corregidos: `Tab_Up` no despliega durante la apertura; timer a 90 ms solo con panel abierto; `CollapseForPanel` después de ocultar los otros paneles; `maxWidth` con la barra real (`AnchorRectFor(ignoreEdge: true)`).
- IDs de ISSUES generados: ninguno.

### T3
- Encargo: `AppHostWindow.SlideTo` / `StopSlide` con `CompositionTarget.Rendering` (solo `Left`/`Top`); salta si cambia el tamaño, si está encubierto o con `PanelAnimation = Off`; se corta en `AnchorToEdge`, `HidePanel`, `Apply` y al cerrar. `OnPanelsAtEdgeChanged` lo usa.
- Desvíos y hallazgos: retorna también si `IsClosed` o el ancla murió. Menores del revisor corregidos: el grip arranca desde el destino si se aprieta durante el deslizamiento; `OnPanelsAtEdgeChanged` no mueve paneles con el navegador minimizado.
- IDs de ISSUES generados: QP-065, QP-066, QP-067.

## Prueba manual
- [ ] Switch apagado: el dock se comporta como hoy con un panel abierto.
- [ ] Switch encendido, borde derecho, navegador maximizado y sin maximizar: el panel se corre al colapsar y vuelve al desplegar; la pestaña queda visible y clickeable.
- [ ] Borde izquierdo: lo mismo, espejado.
- [ ] Bordes inferior (navegador y escritorio) y superior (escritorio): el panel cambia de alto sin tapar la barra.
- [ ] Ir y venir entre el dock y el panel: sin rebotes.
- [ ] Redimensionar el panel con el grip: no se mueve a mitad del arrastre.
- [ ] Abrir un panel con atajo con el dock colapsado: abre pegado al borde.
- [ ] Animación de apertura Quick / Fancy: la preview coincide con el panel real.
- [ ] `PanelAnimation = Off`: salto sin animación.
- [ ] Mover o redimensionar el navegador con el panel abierto y el dock colapsado.
- [ ] Modo "solo clic" + switch: la pestaña despliega el dock y el panel se corre.
- [ ] Clic en un ícono con el cursor pegado al borde: el dock se va y no vuelve hasta salir del borde y regresar.
- [ ] Pasar rápido por el borde hacia la barra de desplazamiento del panel: el dock no aparece.
- [ ] Apretar el grip justo cuando la barra empieza a colapsar: el panel queda bien ubicado.
- [ ] Minimizar el navegador con el dock desplegado y un panel abierto; restaurar: el panel queda bien ubicado.
- [ ] Cambiar de app desde el dock con un panel abierto: el panel viejo no se ve saltar.
