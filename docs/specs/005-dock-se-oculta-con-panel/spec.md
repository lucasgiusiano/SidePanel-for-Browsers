# 005 — El dock se oculta con un panel abierto

**Estado:** Implementado (sin probar)
**Pedido por:** Lucas · **Fecha:** 2026-12-31

## Problema
Con un panel abierto el dock queda desplegado todo el tiempo (`DockBarWindow.UpdateProximity`
no colapsa mientras `OverlayManager.IsAnyPanelOpen`). La barra ocupa ~90 DIP entre el panel y
el borde aunque no se esté usando.

## Objetivo
Con la opción activada, al abrir un panel y alejar el cursor del dock, el dock se esconde
deslizándose hacia su borde y el panel se corre hasta quedar a una separación chica del
borde del navegador o del monitor. Al volver con el cursor al borde, el dock reaparece y el
panel vuelve a correrse para dejarle lugar.

## Requisitos
- R1 — Switch nuevo en Configuración → Dock: "Ocultar el dock con un panel abierto". Apagado por defecto: con el switch apagado, todo queda como hoy.
- R2 — Con el switch encendido y un panel abierto, el dock se colapsa cuando el cursor sale de su zona (con más demora que hoy, para que no rebote).
- R3 — Al colapsarse, el panel visible se desliza hacia el borde, con la misma duración y la misma curva que la barra, y queda a una separación fija del borde visible, sin tapar la pestaña.
- R4 — Al acercar el cursor al borde (o al hacer clic en la pestaña en modo "solo clic"), el dock se despliega y el panel vuelve a su lugar junto a la barra.
- R5 — Un panel abierto con atajo de teclado mientras el dock está colapsado ya abre en la posición pegada al borde.
- R6 — Funciona en los 4 bordes y en modo navegador y modo escritorio. Bordes arriba y abajo: ver plan (cambia el alto del panel, no su posición).

## Fuera de alcance
- Equivalente en el estilo Material (ver plan: se recomienda no hacerlo).
- Cambiar el ancho del panel para que ocupe el espacio que libera la barra (solo se mueve).

## Criterios de aceptación
- [ ] Con el switch apagado no cambia nada respecto de hoy.
- [ ] Con el switch encendido, borde derecho: el panel abierto se corre a la derecha al colapsarse la barra y vuelve al desplegarla, sin parpadeo de abrir/cerrar.
- [ ] La pestaña se sigue viendo y se puede clickear con el panel pegado al borde.
- [ ] Ir del dock al panel no hace que la barra rebote varias veces.
- [ ] Redimensionar el panel con el grip no lo mueve a mitad del arrastre.
- [ ] `dotnet build` sin warnings nuevos.

## Preguntas abiertas
- ~~Bordes superior e inferior: alto de golpe.~~ Confirmado por Lucas (2026-12-31).
- ~~Material: confirmar que queda fuera.~~ Confirmado por Lucas (2026-12-31): descartado.
