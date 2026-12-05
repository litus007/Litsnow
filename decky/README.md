# Lits now for Decky Loader

Play GeForce NOW on your Steam Deck from Game Mode. The Lits now plugin for [Decky Loader](https://decky.xyz) installs the Lits now app for you, adds GeForce NOW games to your Steam library, and starts them with Steam's own Play button.

![A game streaming through Lits now in Game Mode](docs/screenshots/in-game.jpg)

## Install

You need a Steam Deck (or another SteamOS device), an internet connection, and a GeForce NOW account. Installing or updating Lits now also requires host OpenSSL 3.0 or later with Ed25519 support. The plugin isn't in the Decky Plugin Store yet, so you install it from a link.

### 1. Install Decky Loader

Skip this step if Decky Loader is already on your Deck.

1. Press the **Steam** button, then choose **Power → Switch to Desktop**.
2. If you've never set a password for the `deck` user, open **Konsole**, run `passwd` and choose one. The Decky installer asks for it.
3. Open a web browser, go to [decky.xyz](https://decky.xyz) and download the installer.
4. Run the downloaded `decky_installer.desktop`. If the browser can't open it, open it from the **Downloads** folder in Dolphin.
5. Choose the **release** version and enter your password when asked.
6. Double-click **Return to Gaming Mode** on the desktop.

### 2. Install the Lits now plugin

1. Press the **⋯** (Quick Access) button and open the **plug** tab. That's Decky.
2. Select the **gear** icon to open Decky's settings.
3. Under **General**, turn on **Developer mode**. A **Developer** tab appears.
4. Open **Developer**, select **Install Plugin from URL** and enter:

   ```
   https://github.com/litus007/Litsnow/releases/download/decky-v0.1.1/Litsnow.zip
   ```

5. Confirm the install. **Lits now** now shows up in Decky's plugin list.

Newer plugin versions are published as their own releases. The [release list](https://github.com/litus007/Litsnow/releases) shows them as **Lits now Decky plugin**.

### 3. Install Lits now and sign in

1. Open **⋯ → plug tab → Lits now**.
2. Select **Install Lits now** for the stable release, or **Install nightly** for the newest build. The plugin downloads the official Flatpak from GitHub, so you don't need Desktop Mode. You can switch channels later under **Install → Nightly builds**.
3. Select **Launch Lits now** and sign in with your NVIDIA account. After that, the panel shows you as signed in.

![The Install page with the installed version and update check](docs/screenshots/install-page.jpg)

## Use it

### Add games

Open the plugin's full-screen page and choose **Add games**. Search the GeForce NOW catalog, pick the store you own the game on, and select **Add to Library**. The game shows up in your Steam library with its artwork and in an **Lits now** collection.

| Search the catalog | Added to your library |
| --- | --- |
| ![Searching the GeForce NOW catalog](docs/screenshots/add-games-search.jpg) | ![The game listed under Added to your library](docs/screenshots/add-games-added.jpg) |

| Steam library | Lits now collection |
| --- | --- |
| ![Added games under Non-Steam](docs/screenshots/steam-library.jpg) | ![The Lits now collection](docs/screenshots/litsnow-collection.jpg) |

### Play

Press **Play** on a game you added. Lits now opens full screen, requests a rig and goes straight into the game. When the session ends, Lits now closes and you're back in Steam.

For Steam games that are also on GeForce NOW, the game's page gets a **Play on Lits now** button next to Steam's Install or Play button.

| Game page | Starting a session |
| --- | --- |
| ![A game's Steam page with Play](docs/screenshots/steam-game-page.jpg) | ![Lits now requesting a rig](docs/screenshots/session-starting.jpg) |

### During a session

Press **View** and **Menu** together to open the session menu (Lits now 1.0.4 nightlies and later). From there you can take a screenshot, show stats, manage controllers or end the session. The game doesn't receive the button press.

| Session menu | Ending a session |
| --- | --- |
| ![The Lits now session menu over a game](docs/screenshots/session-menu.jpg) | ![The end-session confirmation](docs/screenshots/end-session.jpg) |

### Stream settings

Closing Lits now or switching games from Decky brings Lits now to the foreground and asks for confirmation there. Confirming ends the cloud session, finishes any recording, and closes the app before another game starts. Cancelling keeps the current session running. If the request times out or your installed Lits now does not support it, Decky leaves the app running instead of killing it.

The **Stream** page sets resolution, frame rate, bitrate, codec and HDR. Under **Device**, **Steam Deck identity** tells GeForce NOW the device is a Steam Deck, which unlocks 90 fps. Lits now turns it on automatically the first time it runs on a Deck. Settings are read-only while Lits now is running.

| Picture | Device |
| --- | --- |
| ![Resolution, frame rate, bitrate and codec](docs/screenshots/stream-settings.jpg) | ![HDR, Steam Deck identity and Steam Big Picture mode](docs/screenshots/stream-device-settings.jpg) |

## Troubleshooting

- **The plugin doesn't appear after installing.** Open Decky's settings and select **Restart Decky** under **General**, or restart the Deck.
- **Lits now asks you to sign in every time.** Update to the newest Lits now. On a Steam Deck, Lits now saves your sign-in to a file instead of the desktop keyring, which stays locked in Game Mode.
- **On DroidDeck, Install Lits now says to set up Flatpak.** Set up Flatpak from DroidDeck's Store, then select **Install Lits now** again. The plugin installs the ARM64 build through DroidDeck's Flatpak helper. The first install also downloads the KDE runtime, which can take a while.
- **Lits now installation reports a signature or OpenSSL error.** The plugin verifies stable and nightly Flatpaks against the production Ed25519 key before running either Flatpak installer. Missing manifests, invalid signatures, mismatched downloads, and unavailable or incompatible host OpenSSL stop installation. Update the plugin and your host OS; do not bypass verification.
- **An old version of Lits now starts.** Close every Lits now window, including any left open in Desktop Mode, then launch it again. The plugin only uses the copies listed under [How it finds Lits now](#how-it-finds-litsnow).

## How it finds Lits now

The plugin checks these locations in order:

1. A path you chose under **Install → Location**.
2. The Flatpak `io.github.litus007.Litsnow`, user installation first, then system. On DroidDeck, the plugin starts it through `droiddeck-flatpak-run`, so the window opens in gamescope.
3. On DroidDeck, the newest Lits now AppImage imported through DroidDeck, under `/opt/appimages/user`.
4. The newest `Lits now*.AppImage` in `~/Applications`, `~/AppImages`, `~/Downloads`, `~/Desktop`, `~/.local/bin` or `~`.
5. `/usr/bin/litsnow-qt` from the `.deb`.

Stream settings go to the same `settings.json` that the app reads. That file is `~/.var/app/io.github.litus007.Litsnow/config/Litsnow` for the Flatpak and `~/.config/Litsnow` for other installs. Lits now's core owns the file while the app runs, and the plugin detects this through the core's `core.lock` in `/proc/locks`. The plugin writes the file the same way the core does: an atomic replace that keeps a `.bak` copy, and every key the plugin doesn't edit stays untouched.

Game Mode only shows apps that Steam starts, so the plugin always launches Lits now through Steam shortcuts. **Play on Lits now** reuses the plugin's Lits now shortcut and passes the game to it, so it doesn't add a shortcut per game.

## Develop

Requirements: Node.js 22, Python 3.11, and host OpenSSL 3.0 or later with Ed25519 support. Run all commands from `decky/`.

```sh
npx pnpm@9 install
npx pnpm@9 run typecheck
npx pnpm@9 run build
npx pnpm@9 run test
npx pnpm@9 run package   # writes out/Litsnow.zip
```

To install a build on a device, copy `out/Litsnow.zip` to the device. Then install it from Decky's settings: **Developer → Install plugin from ZIP file**.

Releases are published by `decky.yml`. When a push to `dev` changes `decky/` and `package.json` has a version that isn't released yet, it publishes a `decky-v<version>` prerelease with `Litsnow.zip`. Releases are immutable, so bump `version` in `package.json` to publish a new build, then update the install link above.

The backend lives in `main.py`. Its logic lives in `py_modules/litsnow_decky`, which has no Decky dependency, so `tests/` exercises it directly. The frontend in `src/` uses Steam's own components from `@decky/ui`.
