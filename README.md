# Genshin Unlocker FPS

An app to play Genshin Impact above 120 FPS with
[genshin-fps-unlock](https://github.com/34736384/genshin-fps-unlock) without
touching Windows protection by hand before every session.

When you click **Play**, it:

1. turns off Windows **Smart App Control**;
2. opens the FPS Unlocker, which launches Genshin at the FPS you picked;
3. waits for the game to close (or for the **Close the game** button);
4. closes the Unlocker and **turns protection back on**, showing on screen whether it really came back.

## Screens

| Ready to play | In game | Session over |
|---|---|---|
| <img src="docs/1-inicio.png" width="260"> | <img src="docs/2-jogando.png" width="260"> | <img src="docs/3-fim.png" width="260"> |

| Protection was left off | Confirm closing the game | Confirm exiting the app |
|---|---|---|
| <img src="docs/4-religar.png" width="260"> | <img src="docs/5-confirmar-fechar.png" width="260"> | <img src="docs/6-confirmar-sair.png" width="260"> |

### When Genshin has an update

| Checking | Update available | Updating in the launcher | Updated |
|---|---|---|---|
| <img src="docs/7-procurando.png" width="200"> | <img src="docs/8-atualizacao.png" width="200"> | <img src="docs/9-atualizando.png" width="200"> | <img src="docs/10-atualizado.png" width="200"> |

While the launcher downloads, the app checks the installed version every 3 seconds (it can
stay in the tray). When the update finishes, it lets you know in several ways at once: the
window comes back to the front, a sound plays, the taskbar button flashes, the icon gets a
green dot (taskbar and tray) and a Windows balloon shows up.

The app has its own icon (a golden bolt on purple), so it is not confused with the FPS
Unlocker, which uses Paimon. To rebuild the icons: `tools/make-icon.ps1`.

- **In game**, the button becomes **Close the game**: it closes Genshin and turns protection back on.
- **Turn protection on** shows up if the app was killed in the middle of a session.

## Why this exists

Genshin caps the game at 120 FPS. The FPS Unlocker gets past that cap by writing
to the game's memory, so Windows treats it as suspicious software. Two different
protections are involved, and each needs a different fix.

### Microsoft Defender (antivirus)

Defender flags the Unlocker as `HackTool` and may delete the file without
warning. To avoid that, add an **exclusion for the Unlocker folder only**:

Windows Security → Virus & threat protection → Manage settings → Exclusions →
Add an exclusion → **Folder** → pick this project's `src` folder.

Defender keeps protecting the rest of the PC; it just stops scanning that
folder. So keep only the project files in it. To undo, remove the exclusion on
the same screen.

### Smart App Control

This is the protection behind the error:

> Failed to load stub module … An Application Control policy has blocked this file. Malicious binary reputation.

It blocks programs with a bad reputation and **does not accept per-file or
per-folder exceptions**: it is either on for everything or off. The Defender
exclusion does not apply to it.

This app turns it off only during the session and back on when the game closes,
by changing `HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy\VerifiedAndReputablePolicyState`
(0 = off, 1 = on) and applying it with `CiTool.exe -r`.
That is why the app asks for administrator rights when it opens.

**Be careful:**

- While the game is open, the PC runs without this protection. Do not install or
  open other unknown programs during a session.
- If the app is killed (or the PC shuts down) mid-session, protection may stay
  off. When you open the app again, it warns you and the button becomes
  **Turn protection on**. You can also turn it back on in Windows Security →
  App & browser control.
- On some Windows 11 builds, Smart App Control cannot be turned back on once off
  without reinstalling Windows. This app was tested on Windows 11 26H2, where
  turning it back on works.

### Your game account

Using the FPS Unlocker breaks HoYoverse's terms of service. There are no known
reports of bans for it, but the risk is yours.

## Installation

1. Download the latest release of
   [genshin-fps-unlock](https://github.com/34736384/genshin-fps-unlock/releases)
   and put `unlockfps_nc.exe` and `UnlockerStub.dll` in the `src` folder. These
   files are not in the repository.
2. Add the Defender exclusion for the `src` folder (see above).
3. In `src/fps_config.json`, set `GamePath` to the `GenshinImpact.exe` of your
   install.
4. Create the shortcut (run once in PowerShell, inside the project folder):

   ```powershell
   .\create-shortcut.ps1
   ```

5. Open the **Genshin Unlocker FPS** shortcut and accept the administrator prompt.

## Usage

- Pick the FPS with the presets (60, 144, 240, 300, 500, 1000) or the slider
  (60 to 1000, in steps of 1). The value is saved in `src/fps_config.json`.
- Click **Play**. First, the app compares the installed version (`config.ini` in the
  game folder) with the current version on HoYoverse's public server. If there is an
  update, the screen shows both versions and asks whether to download it:
  - **Update** opens the HoYoverse launcher through Epic, where the update button is,
    and moves to the waiting screen. Windows protection stays on during the download.
    There, **Notify me when done** hides the app in the tray and **Cancel** stops
    waiting. When it is done, **Play now** opens the game and **Later** goes back home.
  - **Not now** cancels the session, because Genshin will not open while outdated.
  - Without internet, the check is skipped and the game opens normally.
- The Launch → Playing → Close steps light up as the session goes.
- The **—** button hides the app in the system tray (the **^** arrow on the taskbar).
  It keeps following the game and shows a balloon when it turns protection back on.
  Click the icon to reopen; right-click for **Open** and **Exit**. The **×** quits the app.
- To finish, close the game normally or click **Close the game**.
- Hover the top badges to see what each one means: the protection badge explains it is
  **Smart App Control**, whether it is on or off, where it lives in Windows and the
  registry value; the game badge says whether `GenshinImpact.exe` is running.
- **Recent sessions** is collapsible: click the bar to open or close it. Inside there is
  a chart of hours played over the last 7 days (hover a bar for the day's total). The
  history is stored in `src/historico.log` (not in the repository).
- **Element themes:** the dots to the right of the badges change the accent color
  (Geo, Anemo, Pyro, Hydro, Electro, Dendro).
- **Light / dark:** the sun/moon button at the top switches the mode. Until you pick
  one, the app follows the Windows theme.
- The app remembers the theme, the mode and whether Recent sessions was open (in
  `src/ui_estado.txt`).

## Files

| File | Purpose |
|---|---|
| `src/GenshinUnlockerFPS.ps1` | The app (PowerShell + WPF) |
| `src/fps_config.json` | FPS Unlocker settings |
| `src/icone.png` | Header art, taken from the Unlocker |
| `src/app.ico`, `src/app.png` | The app's own icon (built by `tools/make-icon.ps1`) |
| `src/Genshin 300 FPS.bat` | Older command-line version, same logic |
| `create-shortcut.ps1` | Creates the shortcut with the icon and "Run as administrator" |

The app is a script, not an `.exe`, on purpose: a new unsigned executable would be
blocked by Smart App Control itself.
