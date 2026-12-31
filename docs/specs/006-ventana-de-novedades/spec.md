# 006 — Ventana de novedades al actualizar

**Estado:** Implementado (sin probar)
**Pedido por:** Lucas · **Fecha:** 2026-12-31

## Problema
Al actualizar, la app no cuenta qué cambió: lo único que reacciona a una versión nueva es el
pedido de reseña (`ReviewPromptService`). Las funciones nuevas, sobre todo las que vienen
apagadas (como "Ocultar el dock con un panel abierto"), pasan desapercibidas.

## Objetivo
La primera vez que la app arranca en una versión nueva (no en la primera instalación), muestra
una ventana con las novedades de esa versión, con un botón para activar cada función que lo admita.

## Requisitos
- R1 — Se muestra una sola vez por versión, solo al actualizar (no en la primera instalación) y solo si la versión tiene novedades cargadas.
- R2 — Si el usuario saltó versiones (1.0.17 → 1.0.19), muestra las novedades de todas las versiones intermedias, de la más nueva a la más vieja.
- R3 — Cada novedad tiene título, descripción y, opcionalmente, una acción ("Activar") que aplica el ajuste y queda como "Activado".
- R4 — No coincide con el pedido de reseña: si se muestran novedades, la reseña pasa al próximo arranque.
- R5 — No se muestra en la PC de Lucas: se suprime con la variable de entorno `QUICKPANEL_DEV=1`.
- R6 — Con `QUICKPANEL_DEBUG=1`, el menú de la bandeja suma "Mostrar novedades" para verla a demanda (también con `QUICKPANEL_DEV`).
- R7 — Textos por `Loc.T` en los 9 idiomas.
- R8 — Contenido de 1.0.19: "Ocultar el dock con un panel abierto", con acción "Activar" (solo en estilo Dock).

## Fuera de alcance
- Descargar las notas de internet (el contenido va compilado en la app).
- Aviso de actualización disponible para la instalación de GitHub (está en D-014 como candidata).

## Criterios de aceptación
- [ ] Actualizar de 1.0.18 a 1.0.19 muestra la ventana una vez; reiniciar no la vuelve a mostrar.
- [ ] Primera instalación: no se muestra.
- [ ] Con `QUICKPANEL_DEV=1`: no se muestra.
- [ ] "Activar" enciende `HideDockWithPanel` y el dock lo aplica en caliente.
- [ ] El pedido de reseña no aparece en el mismo arranque.
- [ ] `dotnet build` sin warnings nuevos.

## Preguntas abiertas
- ~~¿También a quienes actualizan desde la Store?~~ Sí: todos los que actualizan (Store y GitHub), menos Lucas (`QUICKPANEL_DEV`). Confirmado 2026-12-31.
