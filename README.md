# AWTRIX NG Halloween Native App

A native **Berry** app for **AWTRIX NG** (Ulanzi TC002 52×16 & TC001 32×8 / ESP32 LED matrices) featuring a multi-week Halloween countdown, an animated haunted scene (flickering jack-o'-lantern, swooping bat, bobbing ghost, crescent moon), Halloween Day spooky one-liners, and an interactive **Trick-or-Treat** button game.

> **[Launch Live Interactive Preview in Browser →](https://gosieg.github.io/awtrix-ng-halloween/)** (switch modes and test the Select button)

## Previews

| Days Countdown | Haunted Scene | Halloween Day |
| :---: | :---: | :---: |
| ![Days Countdown](docs/previews/countdown.gif) | ![Haunted Scene](docs/previews/haunted.gif) | ![Halloween Day](docs/previews/halloween_day.gif) |

## Features

- **Offline Date-Aware Countdown:** Automatically shows `X DAYS TO HALLOWEEN` during October (configurable `countdown_days`, default `22` to cover Oct 10–31), switches to a live `HH:MM:SS` timer on Oct 30, and enters full Halloween Day mode on Oct 31.
- **Auto-Hide Off-Season:** Uses `should_show()` to stay out of rotation outside Halloween season.
- **Animated Haunted Scene:** Flickering jack-o'-lantern, swooping pixel bat, bobbing ghost, crescent moon, and twinkling purple/orange stars.
- **Interactive Trick-or-Treat & Controls:** Press **Select** (middle button) to open a `<TRICK | TREAT>` choice—press **Left** for a spooky Trick jump-scare or **Right** for a colorful candy shower! Outside the game, **Left** / **Right** cycle spooky lines (or toggle Countdown ↔ Haunted scene). The rotary **Knob** stays global.

## Installation

1. Open your AWTRIX NG **Web UI** (`http://<your-clock-ip>`).
2. Go to **Apps / Scripts** and create or replace the script named `Halloween`.
3. Paste the contents of [`halloween.be`](halloween.be) and save.
4. Click the **gear icon (⚙)** next to **Halloween** to configure:
   - **Countdown days before Oct 31:** Default `22`.
   - **Live HH:MM:SS timer on Oct 30:** Default `true`.
   - **Test mode (`0=auto, 1=days, 2=eve, 3=halloween`):** Preview any state immediately.
   - **Always show:** Keep the app visible off-season.
