using Playnite.SDK;
using Playnite.SDK.Data;
using System.Collections.Generic;

namespace Litsnow.Playnite
{
    public class LitsnowSettings
    {
        public string LitsnowExecutablePath { get; set; } = string.Empty;
        public bool ExecuteOnStartup { get; set; }
        public bool ExecuteOnLibraryUpdate { get; set; } = true;
        public bool ShowPlayActionsOnLaunch { get; set; } = true;
        public bool OnlyShowActionsForNotLibInstalledGames { get; set; } = true;
        public bool ImportDatabaseAsLibrary { get; set; }
        public bool MarkCompatibleGamesAsInstalled { get; set; } = true;
    }

    public class LitsnowSettingsViewModel : ObservableObject, ISettings
    {
        private readonly LitsnowLibraryPlugin plugin;
        private LitsnowSettings editingClone;

        private LitsnowSettings settings;
        public LitsnowSettings Settings
        {
            get => settings;
            set
            {
                settings = value;
                OnPropertyChanged();
            }
        }

        public LitsnowSettingsViewModel(LitsnowLibraryPlugin plugin)
        {
            this.plugin = plugin;
            var savedSettings = plugin.LoadPluginSettings<LitsnowSettings>();
            Settings = savedSettings ?? new LitsnowSettings();
        }

        public void BeginEdit()
        {
            editingClone = Serialization.GetClone(Settings);
        }

        public void CancelEdit()
        {
            Settings = editingClone;
        }

        public void EndEdit()
        {
            plugin.SavePluginSettings(Settings);
        }

        public bool VerifySettings(out List<string> errors)
        {
            errors = new List<string>();
            return true;
        }
    }
}
