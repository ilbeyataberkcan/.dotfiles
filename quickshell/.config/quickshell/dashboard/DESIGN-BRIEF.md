# Dashboard design brief

A design brief for the Quickshell **system** dashboard. It shows the state of this computer and the controls for it: resources, audio, connections, notifications, background apps and power.

Personal productivity tools (timers, weather, calendar) are out of scope and belong in a separate dashboard later.

## 1. Context and hard rules

- **What it is:** a full-screen overlay drawn over whatever app is open, including fullscreen ones. Built in Quickshell (Qt Quick/QML) on Hyprland. It is a layer, not a window, and there is no top bar anywhere.
- **Screens:** the desktop is 1920×1080 at 60 Hz (27" AOC). The laptop has its own size. The layout must scale, so design at 1920×1080 and check 1366×768 and 2560×1440.
- **Open and close:**
  - Super+F11 toggles it with one keystroke.
  - Escape closes it on key **release**, so the key never reaches the app underneath.
  - Clicking empty space also closes it.
  - Super+D is taken by dictation.
- **Backdrop:** blurs and darkens the screen behind it (scrim `rgba(0,0,0,0.45)` plus compositor blur).
- **Grid:**
  - The dashboard is a grid that fills the screen. **Please define it:** column and row count, gap size and outer margin.
  - A widget can take one cell, several cells (spanning columns and/or rows), or a narrow strip, whatever suits its content. Each widget must scale cleanly with its cell size.
  - No hard edges, outlines, borders or highlight rings anywhere. Tiles are separated only by fill, depth and spacing.
- **Sockets:** each widget sits in a named socket (`clock`, `system`, `processes`, `audio-devices`, `audio-apps`, `connections`, `notifications`, `tray`, …). Each socket is filled by a swappable module. Give every widget's socket name and its cell span.
- **Layout:** fixed for now. Rearranging or remembering tiles can come later.
- **Design system: Synapsys.**
  - Surfaces: `#252320` surface, `#2c2a25` raised, `#302d27` dialog, `#1a1813` inset.
  - Text: `#f1f1f5`, `#a8a8b5`, `#6d6d80`.
  - Accent `#4845ff`, hover `#6a67ff`, warning `#f59e0b`.
  - Radii 6 and 10.
  - Type: Inter for body, Inter Display for large figures, "JetBrainsMono Nerd Font" for labels, numbers, units and icons.
- **Speed:** it must feel instant. It opens already rendered and polls only while visible.
- **Input:** works with mouse, touchpad and keyboard. Every control needs hover, pressed, focused and disabled states. Use tab and arrow navigation where it makes sense.
- **Existing patterns to keep:**
  - **Volume slider:** 0–153% (pavucontrol range). Snaps to 10/25/50/100% within 3%, with tick marks at those points. The wheel nudges 5%.
  - **App audio row:** app name on the title line. On its right, a quiet device picker opens a small dropdown (about 300 px) with a check on the current device.
  - **Tabs** (Output/Input, Wi-Fi/Bluetooth): centred, faint text tabs. Active at 90% opacity, inactive 40%, hover 70%. They may carry an icon.

## 2. Widgets

### 2.1 Clock — socket `clock`
- A large time and the date. Clicking or hovering shows a month calendar.

### 2.2 System resources — socket `system`
One combined, compact tile. It should read at a glance and still look interesting, for example small gauges or rings with a sparkline each.
- **CPU:** usage %, temperature °C, a 60 s sparkline, and optionally per-core mini bars on hover.
- **GPU (RTX 3070 Ti):** usage %, temperature °C, a 60 s sparkline.
- **VRAM:** used / total GB, as a bar.
- **RAM:** used / total GB, as a bar. Swap in small text.
- **Disks:** used / free per mount (`/`, `/Mergen`, …), plus read/write activity.
- **System health:** uptime, last boot time, and a count of failed systemd units. Clicking the count names the failed units.
- **Warning states:** warm colour (`#f59e0b`) when a temperature, usage or disk fill passes a threshold. Show what crossed it; don't recolour the whole tile.

### 2.3 Top processes — socket `processes`
- A narrow tile with the five heaviest processes, switchable between CPU and RAM.
- Each row: name, icon if it's an app, and its share.
- Clicking a row shows details, plus "end process" with a confirmation step.

### 2.4 Audio devices — socket `audio-devices`
- One tile with Output/Input tabs.
- **Each device row:** name, default marker (click to make default), volume slider, mute, and a **live level meter** (like pavucontrol).
- **Mark devices that are not real endpoints:**
  - "Main Audio" is a virtual sink feeding Carla and must never be picked as default.
  - "Microphone FX" is the end of the mic effects chain.
  - Both may be listed but must be visually labelled as virtual.

### 2.5 App audio: activity and "why can't I hear it" — socket `audio-apps`
- Per app (stream): icon, name, media title if available, volume, mute, routing picker, and a **live level meter**.
- Output tab: apps playing. Input tab: apps recording, with the mic they use.
- **Debug states, each shown inline on the row with a short reason:**
  - The app is open but silent (meter flat).
  - The app is playing but its own volume is 0 or muted.
  - The app is playing to a device that is muted or at 0.
  - The app is playing to a virtual device that goes nowhere: "Main Audio" with nothing downstream, or "Microphone FX".
  - The app has no output link at all.
- **Empty state:** "Nothing is playing", with the current default output named.

### 2.6 Now playing — socket `media`
- Cover, title, artist, play/pause, next/previous, seek.
- Mainly for Spotify. It works with any player that supports MPRIS, the standard Linux media-control interface.
- **When Spotify isn't running:** Spotify doesn't start at login, so the tile shows the last played track with a play button.
  - The last track is remembered by the dashboard.
  - Pressing play starts Spotify in the background and resumes that track.
  - The Spotify window shouldn't pop up for this.
  - Otherwise, collapse the tile to a thin strip.

### 2.7 Connections — socket `connections`
One tile with **Wi-Fi** and **Bluetooth** tabs, each with an icon, styled like the audio Output/Input tabs.

**Wi-Fi tab**
- **Status:** connected network, signal strength, wired vs Wi-Fi, internet reachable or not. Local IP on hover.
- **Live traffic:** download and upload speed with a 60 s sparkline.
- **Network list:** visible networks with signal, a lock icon if secured, and a "known" marker. Click a network to connect.
- **Password flow:** the old Waybar menu failed because it ran `nmcli device wifi connect` with no password and no prompt.
  - A secured, unknown network opens an **inline password field** in the dashboard, with a show/hide toggle.
  - The connection then saves as known, with the password stored by NetworkManager. No second password store.
  - If the stored password is rejected, the field reopens with "Wrong password".
- **Controls:** Wi-Fi radio on/off, disconnect, forget a network, rescan.
- **States:** connecting (spinner on the row), failed (reason in one line), no Wi-Fi hardware, radio off.

**Bluetooth tab**
- **Power:** a Bluetooth on/off toggle, plus a small icon control next to it for the **state at boot** (on or off). Let the design decide how the two read together.
  - Bluetooth is off today and there are no devices yet, so the default is "off at boot".
  - Turning Bluetooth on needs the bluetooth service running, even with the radio off. That's a one-time system setup step, and it's not done yet.
- **Paired devices:** a device-type icon (headset, keyboard, mouse, controller…), name, connected state and battery % where the device reports it. Click to connect or disconnect.
- **Pairing:** "Scan" lists nearby devices. Click one to pair. A PIN or passkey confirmation appears inline when the device asks for one.
- **Controls:** forget a device, and mark one as trusted so it reconnects automatically.
- **States:** connecting, failed (reason in one line), scanning, adapter off, no adapter.

### 2.8 Notifications — socket `notifications`
- **Waiting notifications:** the history of notifications not yet dismissed, newest first, grouped by app. Each keeps its icon, title, body and action buttons.
- Swipe or click to dismiss one; "clear all" per app and overall.
- A **do-not-disturb** toggle. When it is on, popups are held, but they still land here. Critical notifications still show, in amber.
- **Empty state:** "No notifications".

### 2.9 Clipboard history — socket `clipboard`
- Recent copied items, text and images, newest first. Click one to copy it again. Delete one, or clear all.
- Search box at the top.
- A **pause** toggle that stops recording, for copying passwords and other secrets. While paused, the tile shows a clear "Paused" state, so recording is never left off unnoticed.
- Items that password managers mark as sensitive are never recorded.

### 2.10 Background apps (tray) — socket `tray`
- A small strip of icons for apps running in the background (Bitwarden, Wispr Flow and others).
- Left-click opens or activates the app. Right-click opens the app's own menu as a native-looking dropdown. Hover shows the app's tooltip.
- Compact: one row of about 24 px icons, wrapping only if needed. A dot or badge when an app needs attention.
- Show **passive** items too. Spotify reports its icon as passive, and hiding passive icons is why it was missing from the old Waybar tray.

### 2.11 Carried over from the old Waybar sidebars (F9–F12)
- **Workspaces:** the numbered workspaces, showing which are occupied and active. Click to switch.
- **PIA VPN:** status, connect, disconnect, region picker. It could sit in Connections as a third tab.
- **Bitwarden:** open, and lock now.
- **Power:** lock, log out, suspend, reboot, shut down. Each asks for confirmation.
- **Battery (laptop only; hidden on the desktop):** %, time left, charging state, a 60 s graph.
- **Git context:** branch and dirty state of the repo of the focused window.

## 3. Later

- Fixed layout first. Rearranging and remembering tiles can come later.
- Mascot widget: a representation of the system inside the dashboard.
- A separate productivity dashboard: timer, stopwatch, focus timer, calendar.
