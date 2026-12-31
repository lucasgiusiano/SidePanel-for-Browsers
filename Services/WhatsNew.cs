using QuickPanel.Models;

namespace QuickPanel.Services;

/// <summary>
/// Catálogo de novedades por versión. En cada publicación se agrega la entrada de la versión
/// y sus claves de texto en los 9 idiomas (D-023). La ventana de novedades se muestra una vez
/// por versión al actualizar (nunca en la primera instalación).
/// </summary>
public sealed record WhatsNewItem(string TitleKey, string BodyKey,
    Func<bool>? CanApply = null, Action? Apply = null, Func<bool>? IsApplied = null,
    string? UnavailableKey = null);

public sealed record WhatsNewRelease(Version Version, IReadOnlyList<WhatsNewItem> Items);

public static class WhatsNew
{
    public static readonly IReadOnlyList<WhatsNewRelease> Releases = new[]
    {
        new WhatsNewRelease(new Version(1, 0, 19), new[]
        {
            new WhatsNewItem(
                "WhatsNew_1019_DockHide_Title", "WhatsNew_1019_DockHide_Body",
                CanApply: () => SettingsService.Current.MenuMode == MenuMode.Dock,
                Apply: () => { SettingsService.Current.HideDockWithPanel = true; SettingsService.Save(); },
                IsApplied: () => SettingsService.Current.HideDockWithPanel,
                UnavailableKey: "WhatsNew_DockOnly"),
        }),
    };

    /// <summary>PC del desarrollador: con QUICKPANEL_DEV=1 no se muestra la ventana sola.</summary>
    public static bool SuppressedOnThisPc => Environment.GetEnvironmentVariable("QUICKPANEL_DEV") == "1";

    /// <summary>Normaliza a Major.Minor.Build (ignora Revision, que el MSIX siempre trae en 0).</summary>
    public static bool TryParse(string? s, out Version v)
    {
        v = new Version(0, 0, 0);
        if (!Version.TryParse(s, out var p)) return false;
        v = new Version(p.Major, p.Minor, Math.Max(p.Build, 0));
        return true;
    }

    /// <summary>Releases con previous &lt; v &lt;= current, de la más nueva a la más vieja.</summary>
    public static IReadOnlyList<WhatsNewRelease> For(string previous, string current)
    {
        if (!TryParse(previous, out var prev) || !TryParse(current, out var cur))
            return Array.Empty<WhatsNewRelease>();

        return Releases
            .Where(r => r.Items.Count > 0 && r.Version > prev && r.Version <= cur)
            .OrderByDescending(r => r.Version)
            .ToList();
    }
}
