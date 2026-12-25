# Idle Runner – Idle Slayer Script

Idle Runner plays [Idle Slayer](https://store.steampowered.com/app/1353300/Idle_Slayer/) for you: it jumps, shoots, rages, claims rewards and plays the minigames, bonus stages and boss fights.

> Works only with the **Steam version** of the game on **Windows**.

## Features

- Jumps, shoots and boosts while you are away
- Rages during Mega Hordes (optionally only together with a Soul Bonus) and can craft Rage Pills, Souls Compass and (Bi)Dimensional items for them
- Collects Silver Boxes, claims quests and collects minions
- Plays Bonus Stage 2 and 3, or skips bonus stages if you prefer
- Plays the minigames: Chest Hunt (with an optional "Perfect Chest Hunt" strategy), Ascending Heights and Grapple Run
- Fights the bosses: Victor, Knight and Soul Stone Guardian EX
- Cycles portals
- Buys upgrades automatically every few minutes (never the Random Box Vertical Magnets)
- Ascends automatically when the game marks Ascend as **Recommended** (checked every 10 minutes)
- Shows statistics for everything it did in the **Log** tab

Hover over any option in the Idle Runner window to see what it does.

## Installation

You have two options:

1. **Run the .exe** (easy)

   - Go to [GitHub Releases](https://github.com/Devil4ngle/Idle_Slayer_Script/releases).
   - Download `Idle Runner_x64.exe` (64-bit Windows, almost every PC today) or `Idle Runner_x32.exe` ([which one do I need?](https://support.microsoft.com/en-us/windows/32-bit-and-64-bit-windows-frequently-asked-questions-c6ca9541-8dce-4d48-0415-94a3faa2e13d)).
   - Run it. On Windows 11, right-click it and choose **Run as administrator**.

   ![image](https://github.com/Devil4ngle/Idle_Slayer_Script/assets/101042789/a6224058-0f4b-435e-bca0-45730f9b3dd4)

2. **Compile it from the source code** (if you don't want to run a downloaded .exe, or your antivirus blocks it)

   - Download the [source code](https://github.com/Devil4ngle/Idle_Slayer_Script/releases) and **unzip** it.
   - Download and install both the [AutoIt Full Installation **and** the AutoIt Script Editor](https://www.autoitscript.com/site/autoit/downloads/).

     ![image](https://github.com/Devil4ngle/Idle_Slayer_Script/assets/101042789/df50f05b-530e-4777-bfd3-5012adf77baf)

   - Right-click `Idle Runner.au3` and click **Compile with Options**.

     ![image](https://github.com/Devil4ngle/Idle_Slayer_Script/assets/101042789/5dc44eb5-aa9a-435f-82fb-710526cc4795)

   - Click **Compile Script**. This creates the .exe files next to the script.

## Setup

The script recognises what is happening in the game by looking at the **exact colour of specific pixels**. Everything below makes sure the game looks exactly the way the script expects.

### Windows

- **Display scale must be 100%**: *Settings → System → Display → Scale and layout → 100%*. Restart the game after changing it.
- **Colour profile must be the default sRGB profile**: search Windows for **Colour Management**, open the **Advanced** tab and set **Device profile** to **System default (sRGB IEC61966-2.1)**. Restart the game (or your PC) afterwards. Custom monitor profiles change the colours on screen, which breaks pixel detection (e.g. Chest Hunt gets stuck).
- On **Windows 11**, run Idle Runner **as administrator**.

### Game settings

- Windowed mode with a resolution of **1280x720**. The **Log** tab tells you if the size is wrong.
- Language: **English**.
- Character: always play as **Anna** with her **default skin**.
- Keybinds: **Jump = Up arrow**, **Boost = Right arrow**.
- Disable the **custom cursor**.
- Disable the **dialogue for Portals**.
- Enable **rounded bulk**.
- Enable **hide locked quest rewards**.
- Do **not** buy the **Random Box Vertical Magnet** or the **Special Random Box Vertical Magnet**.

### Keep the game in the foreground

Jumping, shooting and raging are sent straight to the game window, so they keep working while the game is in the background. **Everything that needs to "see" the game** (minigames, bonus stages, boss fights, claiming rewards, buying upgrades, ascending) **only works while the game is visible in the foreground.** When one of these starts, the script brings the game to the front by itself, so avoid clicking other windows while a minigame, bonus stage or boss fight is running.

### Requirements per feature

| Feature | What you need |
|---|---|
| Collecting minions | Ascension upgrade **Leadership Master** (sends all minions and claims all rewards at once) |
| Bonus Stage 2 | Ascension upgrade **Protect**, and **Hard Mode disabled** |
| Bonus Stage 3 | Ascension upgrades **Protect** and **Board The Platforms** |
| Chest Hunt | If you don't have the **Lockpicking 100** divinity, tick **No Lockpicking** in the *Minigames* tab |
| Grapple Run | In the game settings: **Aim Assist ON**, **Auto-unhook ON**, **Unhook Mode: Tap or Click** |
| Boss fights (Victor, Knight) | A **Bat Long Bow** or a **multishot bow**, and the boss already beaten in story mode |
| Soul Stone Guardian EX | The dark divinities **Buckshot**, **Aerial Barrage** and **Arrow Choke**, jump set to **Up arrow (primary)** and **Space (secondary)**, a **+0 bow with the Electroshot skill**, and a **ring with at least +15 attack speed** |

Only Bonus Stage 2 and 3 are played. Tick **Skip Bonus Stage** if you haven't unlocked them yet.

## Hotkeys

| Key | Action |
|---|---|
| `Home` | Pause / resume the script |
| `Shift + Esc` | Close the script |
| `Ctrl + Shift + B` | Buy upgrades now |

## Troubleshooting

**"AutoIt Error ... Variable must be of type Object" when starting the script**
Close the script and start it again. Don't start it from the Windows search bar; start it from its file or a shortcut instead.

**The Log tab says the game size is wrong, but it's 1280x720 in the game**
Set Windows' display scale to 100% (see [Setup](#windows)) and restart the game.

**Chest Hunt gets stuck even though the resolution is correct**
Set the colour profile to the sRGB system default (see [Setup](#windows)) and restart the game or your PC.

**Chest Hunt skips half of the chests**
You probably don't have the Lockpicking 100 divinity: tick **No Lockpicking** in the *Minigames* tab.

**Minions aren't collected**
You need the Ascension upgrade **Leadership Master**.

**Rage doesn't trigger**
Set the game language to English.

**The script only jumps and doesn't do anything else**
The game has to be in the foreground for everything except jumping, shooting and raging.

**It still doesn't work**
Run the script as administrator and restart the game. If that doesn't help, restart your PC.

**What's the best Jump Rate?**
There is no single best value. Many players find a lower jump rate works better, so try a few values.

## Community

Questions, ideas or problems? Join the [Idle Slayer Scripting Discord server](https://discord.gg/aEaBr77UDn).

## Showcase

[![Watch the video](https://img.youtube.com/vi/uDY0wCMQZX8/hqdefault.jpg)](https://www.youtube.com/watch?v=uDY0wCMQZX8)

[![Watch the video](https://img.youtube.com/vi/8fPHeHPHHlo/hqdefault.jpg)](https://www.youtube.com/watch?v=8fPHeHPHHlo)

[![Watch the video](https://img.youtube.com/vi/ummuxK_9-ck/hqdefault.jpg)](https://www.youtube.com/watch?v=ummuxK_9-ck)

## For Developers

Notes for anyone changing the script, by hand or with an AI coding assistant (Claude, Copilot, ChatGPT, ...).

### Pixel coordinates: screenshot X + 7 = script X

The script uses `Opt("PixelCoordMode", 0)`, so every `PixelSearch`, `PixelGetColor` and `MouseClick` coordinate is relative to the game's **window rectangle**. On Windows 10/11 that rectangle includes an invisible 7 px border on the left that screenshots don't show.

So when you take a coordinate from a screenshot made with **Alt + PrtSc** (and read it in paint.net, Paint, Python, ...):

- **X:** add 7 (screenshot x=117 becomes `117 + 7 = 124` in the script)
- **Y:** stays the same (the title bar is included in both)

Colours (hex values) read from the screenshot are correct as they are.

### Testing coordinates against the running game

- Verify a coordinate or colour with a small read-only test script first (only `WinActivate` + `PixelGetColor` / `PixelSearch`, no clicks or key presses) before changing the script.
- `PixelGetColor` / `PixelSearch` read the **screen**, so the game must be visible. If an editor or terminal covers the game during the test, you will read the editor's colours instead.
- `PixelSearch` returns the first match in the **top-most row** of the area, so rounded pixel-art corners can make an edge look a few pixels off. Scan a single row to find an exact edge.
- Some UI elements are animated (for example the green "Recommended" badge in the Ascension menu bobs up and down by a few pixels), so search a small area instead of a single pixel.

---

Buy me a [coffee](https://www.buymeacoffee.com/devil4ngle) :coffee:
