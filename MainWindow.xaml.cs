using System.Globalization;
using System.IO;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Media3D;
using System.Windows.Threading;

namespace RelojFlotanteWin;

public partial class MainWindow : Window
{
    private readonly DispatcherTimer _timer = new() { Interval = TimeSpan.FromMilliseconds(250) };
    private readonly string _settingsPath = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "RelojFlotanteWin",
        "settings.json");
    private ClockSettings _settings = new();
    private MenuItem _secondsItem = null!;
    private MenuItem _dateItem = null!;
    private MenuItem _formatItem = null!;
    private MenuItem _topmostItem = null!;

    public MainWindow()
    {
        InitializeComponent();
        BuildContextMenu();
        _timer.Tick += (_, _) => UpdateClock();
    }

    private void Window_Loaded(object sender, RoutedEventArgs e)
    {
        LoadSettings();
        ApplySettings();
        UpdateClock();
        _timer.Start();
    }

    private void BuildContextMenu()
    {
        var menu = new ContextMenu();
        _secondsItem = AddToggle(menu, "Mostrar segundos", value => _settings.ShowSeconds = value);
        _dateItem = AddToggle(menu, "Mostrar fecha", value => _settings.ShowDate = value);
        _formatItem = AddToggle(menu, "Formato de 24 horas", value => _settings.Use24HourFormat = value);
        _topmostItem = AddToggle(menu, "Siempre visible", value => _settings.AlwaysOnTop = value);

        menu.Items.Add(new Separator());

        var resetPosition = new MenuItem { Header = "Centrar reloj" };
        resetPosition.Click += (_, _) =>
        {
            WindowStartupLocation = WindowStartupLocation.CenterScreen;
            Left = (SystemParameters.PrimaryScreenWidth - Width) / 2;
            Top = (SystemParameters.PrimaryScreenHeight - Height) / 2;
            WindowStartupLocation = WindowStartupLocation.Manual;
            SaveSettings();
        };
        menu.Items.Add(resetPosition);

        menu.Items.Add(new Separator());
        var exit = new MenuItem { Header = "Salir" };
        exit.Click += (_, _) => Close();
        menu.Items.Add(exit);

        menu.Opened += (_, _) => SyncMenuChecks();
        ContextMenu = menu;
    }

    private MenuItem AddToggle(ContextMenu menu, string title, Action<bool> setValue)
    {
        var item = new MenuItem { Header = title, IsCheckable = true };
        item.Click += (_, _) =>
        {
            setValue(item.IsChecked);
            ApplySettings();
            SaveSettings();
        };
        menu.Items.Add(item);
        return item;
    }

    private void SyncMenuChecks()
    {
        _secondsItem.IsChecked = _settings.ShowSeconds;
        _dateItem.IsChecked = _settings.ShowDate;
        _formatItem.IsChecked = _settings.Use24HourFormat;
        _topmostItem.IsChecked = _settings.AlwaysOnTop;
    }

    private void UpdateClock()
    {
        var now = DateTime.Now;
        var seconds = _settings.ShowSeconds ? ":ss" : string.Empty;
        var timeFormat = _settings.Use24HourFormat ? $"HH:mm{seconds}" : $"hh:mm{seconds} tt";

        TimeText.Text = now.ToString(timeFormat, CultureInfo.GetCultureInfo("es-ES"));
        TimeText.FontSize = _settings.ShowSeconds ? 39 : 46;
        DateText.Text = now.ToString("dddd, d 'de' MMMM", CultureInfo.GetCultureInfo("es-ES"));
        DateText.Visibility = _settings.ShowDate ? Visibility.Visible : Visibility.Collapsed;
    }

    private void ApplySettings()
    {
        Topmost = _settings.AlwaysOnTop;
        UpdateClock();
        SyncMenuChecks();
    }

    private void LoadSettings()
    {
        try
        {
            if (File.Exists(_settingsPath))
            {
                var saved = JsonSerializer.Deserialize<ClockSettings>(File.ReadAllText(_settingsPath));
                if (saved is not null)
                    _settings = saved;
            }
        }
        catch
        {
            _settings = new ClockSettings();
        }

        if (_settings.Left is double left && _settings.Top is double top && IsOnScreen(left, top))
        {
            Left = left;
            Top = top;
            WindowStartupLocation = WindowStartupLocation.Manual;
        }
    }

    private static bool IsOnScreen(double left, double top)
    {
        var right = SystemParameters.VirtualScreenLeft + SystemParameters.VirtualScreenWidth;
        var bottom = SystemParameters.VirtualScreenTop + SystemParameters.VirtualScreenHeight;
        return left > SystemParameters.VirtualScreenLeft - 100 && left < right - 50
            && top > SystemParameters.VirtualScreenTop - 50 && top < bottom - 50;
    }

    private void SaveSettings()
    {
        try
        {
            _settings.Left = Left;
            _settings.Top = Top;
            var directory = Path.GetDirectoryName(_settingsPath)!;
            Directory.CreateDirectory(directory);
            File.WriteAllText(_settingsPath, JsonSerializer.Serialize(_settings, new JsonSerializerOptions { WriteIndented = true }));
        }
        catch
        {
            // El reloj sigue funcionando aunque Windows no permita guardar la configuración.
        }
    }

    private void Window_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
    {
        if (e.ButtonState != MouseButtonState.Pressed || IsInsideButton(e.OriginalSource as DependencyObject))
            return;

        try
        {
            DragMove();
            SaveSettings();
        }
        catch (InvalidOperationException)
        {
            // Windows puede cancelar el arrastre si se suelta el botón muy rápido.
        }
    }

    private static bool IsInsideButton(DependencyObject? element)
    {
        while (element is not null)
        {
            if (element is Button)
                return true;
            element = element switch
            {
                Visual or Visual3D => VisualTreeHelper.GetParent(element),
                FrameworkContentElement content => content.Parent,
                _ => null
            };
        }
        return false;
    }

    private void Window_MouseDoubleClick(object sender, MouseButtonEventArgs e)
    {
        if (e.ChangedButton != MouseButton.Left || IsInsideButton(e.OriginalSource as DependencyObject))
            return;

        _settings.Use24HourFormat = !_settings.Use24HourFormat;
        ApplySettings();
        SaveSettings();
    }

    private void Window_KeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Escape)
            Close();
    }

    private void CloseButton_Click(object sender, RoutedEventArgs e) => Close();

    protected override void OnClosed(EventArgs e)
    {
        _timer.Stop();
        SaveSettings();
        base.OnClosed(e);
    }
}

public sealed class ClockSettings
{
    public bool ShowSeconds { get; set; }
    public bool ShowDate { get; set; } = true;
    public bool Use24HourFormat { get; set; } = true;
    public bool AlwaysOnTop { get; set; } = true;
    public double? Left { get; set; }
    public double? Top { get; set; }
}
