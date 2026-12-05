using Litsnow.Playnite.Services;
using Playnite.SDK;
using Playnite.SDK.Models;
using Playnite.SDK.Plugins;
using System;
using System.Diagnostics;
using System.Threading.Tasks;

namespace Litsnow.Playnite
{
    public sealed class LitsnowPlayController : PlayController
    {
        private static readonly ILogger Logger = LogManager.GetLogger();
        private readonly string launchTitle;
        private readonly int? launchAppId;
        private readonly string litsnowExecutablePath;
        private Stopwatch stopWatch;

        public LitsnowPlayController(Game game, string launchTitle, int? launchAppId, string litsnowExecutablePath)
            : base(game)
        {
            Name = ResourceProvider.GetString("LOCLitsnow_ControllerLaunchInLitsnow");
            this.launchTitle = launchTitle;
            this.launchAppId = launchAppId;
            this.litsnowExecutablePath = litsnowExecutablePath;
        }

        public override void Play(PlayActionArgs args)
        {
            stopWatch = Stopwatch.StartNew();
            if (!LitsnowLauncher.TryLaunch(litsnowExecutablePath, launchTitle, launchAppId, out var errorMessage))
            {
                Logger.Error(errorMessage);
                return;
            }

            StartWatching();
        }

        private static bool IsLitsnowRunning()
        {
            return Process.GetProcessesByName("Litsnow").Length > 0;
        }

        private async void StartWatching()
        {
            while (true)
            {
                if (IsLitsnowRunning())
                {
                    InvokeOnStarted(new GameStartedEventArgs());
                    break;
                }

                await Task.Delay(2000);
            }

            while (true)
            {
                if (!IsLitsnowRunning())
                {
                    InvokeOnStopped(new GameStoppedEventArgs(Convert.ToUInt64(stopWatch.Elapsed.TotalSeconds)));
                    break;
                }

                await Task.Delay(5000);
            }
        }
    }
}
