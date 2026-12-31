using System.Windows;
using System.Windows.Controls;
using QuickPanel.Services;

namespace QuickPanel.Settings;

public partial class WhatsNewWindow : Window
{
    public WhatsNewWindow(IReadOnlyList<WhatsNewRelease> releases, string currentVersion)
    {
        InitializeComponent();
        // Tope de alto: 600 o lo que entre en el área de trabajo (pantallas chicas / escala alta).
        // Con SizeToContent=Height la ventana se ajusta al contenido hasta ese tope; recién ahí scrollea la lista.
        MaxHeight = Math.Min(600, SystemParameters.WorkArea.Height - 40);
        TitleText.Text = string.Format(Loc.T("WhatsNew_Title"), currentVersion);

        bool several = releases.Count > 1;
        foreach (var release in releases)
        {
            if (several)
            {
                var ver = new TextBlock
                {
                    Text = release.Version.ToString(),
                    FontSize = 11,
                    FontWeight = FontWeights.SemiBold,
                    Margin = new Thickness(2, 4, 0, 6)
                };
                ver.SetResourceReference(TextBlock.ForegroundProperty, "Md3OnSurfaceVariant");
                ItemsPanel.Children.Add(ver);
            }
            foreach (var item in release.Items)
                ItemsPanel.Children.Add(BuildCard(item));
        }
    }

    private static UIElement BuildCard(WhatsNewItem item)
    {
        var stack = new StackPanel();

        var title = new TextBlock
        {
            Text = Loc.T(item.TitleKey),
            FontSize = 13.5,
            FontWeight = FontWeights.SemiBold,
            TextWrapping = TextWrapping.Wrap,
            Margin = new Thickness(0, 0, 0, 4)
        };
        title.SetResourceReference(TextBlock.ForegroundProperty, "Md3OnSurface");
        stack.Children.Add(title);

        var body = new TextBlock
        {
            Text = Loc.T(item.BodyKey),
            FontSize = 12.5,
            TextWrapping = TextWrapping.Wrap
        };
        body.SetResourceReference(TextBlock.ForegroundProperty, "Md3OnSurfaceVariant");
        stack.Children.Add(body);

        if (item.Apply != null)
        {
            bool canApply = item.CanApply?.Invoke() ?? true;
            if (canApply)
            {
                var btn = new Button
                {
                    Style = (Style)Application.Current.FindResource("Md3FilledButton"),
                    HorizontalAlignment = HorizontalAlignment.Right,
                    Margin = new Thickness(0, 10, 0, 0)
                };
                if (item.IsApplied?.Invoke() == true)
                {
                    btn.Content = Loc.T("WhatsNew_Enabled");
                    btn.IsEnabled = false;
                }
                else
                {
                    btn.Content = Loc.T("WhatsNew_Enable");
                    btn.Click += (_, _) =>
                    {
                        item.Apply();
                        btn.Content = Loc.T("WhatsNew_Enabled");
                        btn.IsEnabled = false;
                    };
                }
                stack.Children.Add(btn);
            }
            else if (item.UnavailableKey != null)
            {
                var note = new TextBlock
                {
                    Text = Loc.T(item.UnavailableKey),
                    FontSize = 11,
                    TextWrapping = TextWrapping.Wrap,
                    Margin = new Thickness(0, 10, 0, 0)
                };
                note.SetResourceReference(TextBlock.ForegroundProperty, "Md3OnSurfaceVariant");
                stack.Children.Add(note);
            }
        }

        var card = new Border
        {
            CornerRadius = new CornerRadius(12),
            Padding = new Thickness(14),
            Margin = new Thickness(0, 0, 0, 10),
            Child = stack
        };
        card.SetResourceReference(Border.BackgroundProperty, "Md3SurfaceContainer");
        return card;
    }

    private void Close_Click(object sender, RoutedEventArgs e) => Close();
}
