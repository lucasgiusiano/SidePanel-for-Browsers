# 006 — Plan

## Diagnóstico
- `Services/ReviewPromptService.cs` → `CheckOnStartup` (llamado desde `App.OnStartup`): guarda en `%AppData%\QuickPanel\review.json` `LastSeenVersion` y `Reviewed`; si la versión cambió y no reseñó, abre `Settings/ReviewPromptWindow` a los 45 s. Estado propio del equipo (fuera de Cloud Sync). La versión sale de `StartupService.AppVersionString` (paquete MSIX o ensamblado): funciona igual en Store y GitHub.
- `ReviewPromptWindow`: ventana MD3 sin bordes (`Md3Surface`, `Md3FilledButton`, `Md3TextButton`), `Topmost`, centrada. Es el modelo visual.
- No existe ninguna ventana de novedades ni catálogo de cambios en la app.

## Diseño
1. **Catálogo** `Services/WhatsNew.cs`: lista estática de versiones con sus novedades (`Version`, `TitleKey`, `BodyKey`, acción opcional: `Func<bool> CanApply`, `Action Apply`, `Func<bool> IsApplied`). `For(previous, current)` devuelve las de las versiones > previa y ≤ actual, de la más nueva a la más vieja. Una versión nueva = sumar una entrada y sus claves.
2. **Ventana** `Settings/WhatsNewWindow.xaml(.cs)`: mismo estilo que `ReviewPromptWindow`, ~420 de ancho y alto máximo con scroll. Título "Novedades de SidePanel for Browsers {versión}", tarjetas por novedad y botón "Activar" → "Activado ✓" (deshabilitado). Botón "Cerrar". Se abre a los ~8 s del arranque para no competir con el inicio.
3. **Coordinación** en `ReviewPromptService.CheckOnStartup`: con la versión previa ya leída, si es actualización y `WhatsNew.For(...)` no está vacío y no hay `QUICKPANEL_DEV=1` → programa la ventana de novedades y, si correspondía pedir reseña, marca `ReviewPending = true` (campo nuevo en `review.json`) en vez de pedirla. En el arranque siguiente, `ReviewPending` → pide la reseña y lo baja.
4. **Supresión para Lucas:** `QUICKPANEL_DEV=1` (variable de entorno del usuario). Se puede dejar puesta con `setx QUICKPANEL_DEV 1` (requiere reiniciar la app desde un Explorer nuevo).
5. **Bandeja:** con `QUICKPANEL_DEBUG=1`, entrada "Mostrar novedades" (como las pruebas de toasts) que abre la ventana con las novedades de la versión actual.
6. **Acción de 1.0.19:** `CanApply` = `MenuMode == Dock`; `Apply` = `HideDockWithPanel = true` + `SettingsService.Save()` (el dock lo toma en el próximo tick); `IsApplied` = `HideDockWithPanel`. En estilo Material la tarjeta no muestra el botón y su texto aclara que es del estilo Dock.

**Descartado:** toast (Lucas eligió ventana); bajar las notas de GitHub (red al arrancar, sin conexión no hay nada, y la Store no tiene API pública para sus notas); un setting sincronizado para "ya vista" (cada PC se actualiza en momentos distintos, como en `review.json`).

## Archivos
| Archivo | Cambio |
|---|---|
| `Services/WhatsNew.cs` | Nuevo: catálogo |
| `Settings/WhatsNewWindow.xaml(.cs)` | Nuevo: ventana |
| `Services/ReviewPromptService.cs` | Coordinación, `ReviewPending`, `QUICKPANEL_DEV` |
| `App.xaml.cs` | Entrada de bandeja con `QUICKPANEL_DEBUG` |
| `Services/Translations.cs` | Claves × 9 idiomas |

## Settings y textos
- Sin settings nuevos en `settings.json`. Campo `ReviewPending` en `review.json` (local).
- Claves: `WhatsNew_Title`, `WhatsNew_Close`, `WhatsNew_Enable`, `WhatsNew_Enabled`, `WhatsNew_DockOnly`, `WhatsNew_1019_DockHide_Title`, `WhatsNew_1019_DockHide_Body`, `Tray_ShowWhatsNew`.

## Riesgos y zonas de revisión
- `review.json` viejo sin `ReviewPending`: deserializa con el valor por defecto.
- Versión previa no parseable (`System.Version`): no mostrar nada.
- Ventana `Topmost` sobre un video a pantalla completa: se abre solo si el ancla no está en pantalla completa, o se acepta (es una sola vez).
- Hilo de UI: la ventana se crea desde un `DispatcherTimer`.

## Decisiones
- D-023 (Vigente): ventana de novedades una vez por versión al actualizar, catálogo compilado, `QUICKPANEL_DEV` la suprime.
