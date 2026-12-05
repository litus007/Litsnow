using Microsoft.Win32;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Navigation;

namespace Litsnow.Playnite
{
    public partial class LitsnowSettingsView : UserControl
    {
        public LitsnowSettingsView()
        {
            InitializeComponent();
        }

        private void BrowseButton_Click(object sender, RoutedEventArgs e)
        {
            var dialog = new OpenFileDialog
            {
                Filter = "Litsnow|Litsnow.exe|Executables|*.exe|All files|*.*",
                Title = "Select Litsnow executable",
            };

            if (dialog.ShowDialog() == true && DataContext is LitsnowSettingsViewModel viewModel)
            {
                viewModel.Settings.LitsnowExecutablePath = dialog.FileName;
            }
        }

        private void HelpLink_RequestNavigate(object sender, RequestNavigateEventArgs e)
        {
            Process.Start(new ProcessStartInfo(e.Uri.AbsoluteUri) { UseShellExecute = true });
            e.Handled = true;
        }
    }
}
