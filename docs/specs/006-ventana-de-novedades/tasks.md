# 006 — Tareas

| # | Tarea | Revisión | Estado | Resultado |
|---|---|---|---|---|
| T1 | Catálogo `WhatsNew`, `WhatsNewWindow`, coordinación en `ReviewPromptService`, entrada de bandeja, claves × 9 idiomas | Sí (más de un archivo, ventana nueva) | Hecha | Build OK, 0 warnings; revisor: APROBADO CON MENORES → 3 menores + novedades pendientes si se cierra antes de 8 s, corregidos |
| T2 | Publicación 1.0.19 con `/release` (GitHub + Partner Center) | — | Pendiente | |

## Notas por tarea
### T1
- Encargo: catálogo `Services/WhatsNew.cs` (1.0.19: ocultar el dock, acción solo en estilo Dock), `Settings/WhatsNewWindow`, coordinación en `ReviewPromptService.CheckOnStartup` (`ReviewPending`), `QUICKPANEL_DEV`, entrada de bandeja con `QUICKPANEL_DEBUG`, 8 claves × 9 idiomas.
- Desvíos y hallazgos: tarjetas con `Md3SurfaceContainer`; `WhatsNew.TryParse` público. Corregido tras la revisión: `WhatsNew_DockOnly` con el nombre real del estilo (`MenuMode_Dock`); fila `*` y `MaxHeight` según el área de trabajo; título correcto en `ShowWhatsNewNow`; `NewsPendingFor` / `NewsFrom` en `review.json` para no perder las novedades si la app se cierra antes de los 8 s (acumula versiones intermedias).
- IDs de ISSUES generados: QP-068 a QP-071.

## Prueba manual
- [ ] Editar `%AppData%\QuickPanel\review.json` con `"LastSeenVersion":"1.0.18"` y arrancar 1.0.19 sin `QUICKPANEL_DEV`: a los ~8 s aparece la ventana; reiniciar: no vuelve.
- [ ] Mismo caso con `QUICKPANEL_DEV=1`: no aparece.
- [ ] Borrar `review.json` (primera instalación): no aparece.
- [ ] "Activar" en estilo Dock: el switch queda encendido en Configuración y el dock se comporta como la spec 005.
- [ ] Estilo Material: la tarjeta no tiene botón.
- [ ] Arranque siguiente a la ventana: aparece el pedido de reseña (si no se había reseñado).
- [ ] `QUICKPANEL_DEBUG=1`: "Mostrar novedades" en la bandeja la abre.
