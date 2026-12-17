---
name: release
description: Publica una versión nueva de SidePanel for Browsers (QuickPanel) en GitHub Releases y en la Microsoft Store con todo lo agregado desde la última publicación. Usar cuando Lucas pida sacar, publicar o "poner en producción" una versión, subir lo último a la Store o a GitHub, o escriba /release (opcionalmente con la versión, ej. /release 1.0.19).
---

# Publicar una versión (GitHub + Microsoft Store)

Circuito completo para dejar disponibles las últimas funciones en los dos canales. Seguilo en
orden. Avisá a Lucas en una línea antes de cada paso que publica algo (push, tag, release,
importación en Partner Center) y **pedí confirmación explícita antes de "Enviar para
certificación"**.

Herramientas del repo (todas en `store/`, ASCII puro, PowerShell 5.1):

| Script | Qué hace |
|---|---|
| `store/bump-version.ps1 -Version X.Y.Z` | Versión en `.csproj` (3 campos), `installer.iss` y `Package.appxmanifest` (`X.Y.Z.0`). |
| `store/build-msix.ps1 [-OutDir …]` | Paquete de la Store sin Visual Studio: publish + manifiesto resuelto + `makepri` + `makeappx` → `.appxbundle` sin firmar. |
| `store/update-listing.ps1 -ExportCsv … -Data store/listing-X.Y.Z.json -OutCsv …` | Aplica los textos de la versión al CSV exportado de Partner Center y valida límites. |

## 0. Antes de empezar

- `git status` limpio en `main` y al día con `origin/main`. Si hay cambios sin commitear, preguntá.
- `dotnet build QuickPanel.csproj -c Release` sin errores.
- **Versión:** si Lucas no la dice, la siguiente *patch* de la mayor entre el último tag de
  GitHub (`git tag --sort=-v:refname`, ignorar el tag huérfano `v2.0.0`) y la última de la Store
  (`Version` de `Package.appxmanifest`). Nunca reutilizar un número enviado a Partner Center (D-013).
- **Qué cambió:** `git log --oneline <último tag>..HEAD` + entradas de `docs/HISTORY.md` desde la
  última publicación. Para la Store comparar contra la última *submission* (puede ser anterior al
  último tag de GitHub). Describir funciones para el usuario, no detalles internos.

## 1. Versión y commit

```powershell
.\store\bump-version.ps1 -Version X.Y.Z
dotnet build QuickPanel.csproj -c Release
```
Commit y push a `main`. En PowerShell 5.1 el mensaje va **siempre en archivo** (`git commit -F
<archivo>`): con `-m` y comillas dobles dentro se rompe el comando. Terminar el mensaje con la
línea `Co-Authored-By` que indique el sistema.

## 2. GitHub Release

1. Notas en inglés (Markdown), agrupadas por tema (ver el release `v1.0.18` como modelo), con
   sección **Download**: `QuickPanelSetup.exe` (instalador) y `QuickPanel-vX.Y.Z.zip` (portable).
   Cerrar con `**Full Changelog**: https://github.com/lucasgiusiano/SidePanel-for-Browsers/compare/<anterior>...vX.Y.Z`.
2. `git tag vX.Y.Z` + `git push origin vX.Y.Z` → dispara `.github/workflows/release.yml`
   (compila, ZIP, instalador Inno Setup, crea el release con notas automáticas vacías).
3. Seguir la corrida por la API pública:
   `https://api.github.com/repos/lucasgiusiano/SidePanel-for-Browsers/actions/runs?event=push`
   (filtrar `head_branch == vX.Y.Z`; consultar cada 30 s hasta `completed`). Si falla, leer el log
   y corregir antes de seguir. Inno Setup **no** está instalado localmente: el instalador solo se
   prueba acá.
4. Reemplazar las notas: en Chrome, `…/releases/edit/vX.Y.Z`, completar
   `textarea[name="release[body]"]` y `input[name="release[name]"]` (`vX.Y.Z — SidePanel for
   Browsers`) con el setter nativo + eventos `input`/`change`, y clic en **Update release**.
   La API pública cachea ~1 min: verificar leyendo la página del release, no la API.

## 3. Paquete de la Store

```powershell
.\store\build-msix.ps1 -OutDir "$env:TEMP\QuickPanel-msix"
Copy-Item "$env:TEMP\QuickPanel-msix\QuickPanel.Package_X.Y.Z.0_x64.appxbundle" "$env:USERPROFILE\Downloads\"
```
No hay Visual Studio con empaquetado MSIX en esta PC (Build Tools 2022 no trae los targets
DesktopBridge); por eso existe el script. Exige `Services/CloudSync/CloudSyncSecrets.cs` con
valores reales: sin eso la versión de la Store sale con el sync roto.

## 4. Textos de la Store (9 idiomas)

Crear `store/listing-X.Y.Z.json` copiando la estructura del anterior. Por idioma
(`en`, `es-es`, `de`, `fr`, `it`, `pt`, `zh` = chino **tradicional**, `zh-hans`, `ja`):
- `releaseNotes`: líneas `Nuevo:/Mejorado:` en el idioma (en: `New:/Improved:`, de `Neu:/Verbessert:`,
  fr `Nouveau :/Amélioré :`, it `Novità:/Migliorato:`, pt `Novo:/Melhorado:`, zh `新功能:/改進:`,
  zh-hans `新功能:/改进:`, ja `新機能:/改善:`). **Máx. 1500 caracteres.** Solo lo de esta versión.
- `descriptionAppend`: viñetas nuevas (se insertan tras la última viñeta; japonés usa `・`, el
  resto `- `). O `description` completa si un idioma quedó desactualizado.
- `features`: filas `FeatureN` a pisar. **Máx. 20 características de ≤ 200 caracteres**; si la
  lista está llena, fusionar características afines para hacer lugar.
- Estilo: español con voseo; nombres de opciones tal como en `Services/Translations.cs`
  (Quick/Fancy/Off y Normal/Medium/Slim no se traducen). Mencionar la app como
  "SidePanel for Browsers" (D-020).

## 5. Partner Center

Usar la sesión de Lucas en Claude in Chrome **en una pestaña en segundo plano, sin capturas ni
clics de pantalla** (solo `navigate`, `get_page_text`, `find`, `javascript_tool`, `form_input`,
`file_upload`): la ventana del navegador suele estar en el monitor 1 y Lucas la usa. Si algo
exige pantalla, trabajar en el monitor 2 o pedírselo. Esperar ~8–10 s tras cada `navigate`.

1. `https://partner.microsoft.com/dashboard/products/9N3Z0WKL8KPN/overview` → si no hay borrador,
   clic en **Iniciar actualización** (elemento `he-button`; buscarlo por texto y hacer
   `.click()`). Anotar el id de submission de los enlaces `…/submissions/<id>/…`.
2. **Exportar descripciones** → baja `listingData-9N3Z0WKL8KPN-<id>.csv` a `Downloads`.
3. ```powershell
   .\store\update-listing.ps1 -ExportCsv "$env:USERPROFILE\Downloads\listingData-9N3Z0WKL8KPN-<id>.csv" `
       -Data .\store\listing-X.Y.Z.json -OutCsv "$env:TEMP\listing-import-X.Y.Z.csv"
   ```
   El script solo cambia Description, ReleaseNotes y FeatureN, y aborta si se pasa un límite.
4. **Importar descripciones**: `file_upload` al input `#listing-import-filename` con el CSV
   generado. Tarda varios minutos ("Guardando n de 9 idiomas"); consultar con lecturas cortas
   (una espera larga dentro de `javascript_tool` corta por timeout) hasta ver **Actualizado**.
   Verificar un idioma en `…/submissions/<id>/listings?languageid=<n>&languagecode=<code>`
   (ids: en 1, es-es 15, de 9, fr 18, it 58, pt 25, zh 2, zh-hans 262, ja 12).
5. **Paquete:** `file_upload` admite como máximo 10 MB, y el bundle pesa ~76 MB. Pedirle a Lucas
   que arrastre `Downloads\QuickPanel.Package_X.Y.Z.0_x64.appxbundle` en
   `…/submissions/<id>/packages`, que espere a **Validated** y que quite el paquete de la versión
   anterior si sigue en la lista. Confirmar después leyendo la página.
6. Con el paquete validado y todo en "Completado/Actualizado", **preguntar** a Lucas y recién ahí
   clic en **Enviar para certificación**. Con `runFullTrust` la revisión es manual (días).

## 6. Cierre

- `docs/HISTORY.md`: entrada de la publicación (versión, commits, qué se publicó en cada canal).
- `docs/CONTEXT.md` → invariante de versionado si cambió qué canal va adelante.
- Commit (`store/listing-X.Y.Z.json`, docs) y push a `main`.
- Borrar temporales (`$env:TEMP\QuickPanel-msix`, CSV generados). El bundle en `Downloads`
  se deja hasta que Partner Center lo valide.
- Informar a Lucas: link del release, estado de la submission, prueba manual pendiente.
