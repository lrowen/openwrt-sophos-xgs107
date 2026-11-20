# Galaxy Tab S6 Lite (SM-P610) – speed-up & debloat

Device: SM-P610 (gta4xlwifi), Android 13, One UI 5.1, 3.7 GB RAM. Used mostly for streaming apps and occasional pen notes (Samsung Notes).

## ADB over wifi

1. Settings → About tablet → Software information → tap **Build number** 7 times.
2. Developer options → **Wireless debugging** (tap the name, not just the toggle).
3. Pair once: *Pair device with pairing code* → `adb pair IP:PAIR_PORT CODE`.
4. Connect: `adb connect IP:PORT` (the port on the main Wireless debugging screen, **different** from the pairing port; it changes after every reboot / toggle).

Pairing survives reboots; only the connect port changes.

## What was done

| Step | Detail |
|------|--------|
| Animations | `window/transition/animator` scale = 0.5 (`settings put global ...`) |
| Debloat | 103 system packages removed for user 0 (`pm uninstall -k --user 0`): Bixby, Samsung Free, game launcher/tools/GOS, AR Zone/ARCore, Kids, Edge panels, Samsung browser/dialer/messages/calendar/gallery/video, Smart Switch, SmartThings, Secure Folder, Samsung Cloud, Gmail/Maps/YouTube stock, Chrome, Google app, Netflix partner, Hiya, OneDrive/Link to Windows, ... |
| User apps removed | Termux, Termux:X11, Andronix, NetHunter KeX/Store, Uno, Exploding Kittens, Kindle |
| Storage | `pm trim-caches 100G`, `pm clear` on removed packages, Telegram data cleared (10 GB). 81% → 48% used |
| Compile | `cmd package compile -m speed-profile -a` |
| Background | `device_config put activity_manager max_cached_processes 16` and `max_phantom_processes 16`; `appops RUN_IN_BACKGROUND/RUN_ANY_IN_BACKGROUND ignore` on Outlook, Excel, OneNote, Photos, Google Home, Sheets, Desmos, Xournal, SmartThings |

Result: RAM available ~75 MB → ~1.1 GB, storage 81% → 48%.

## Kept on purpose

Samsung Notes + pen stack (Air Command, handwriting, Smart Capture), Samsung account/Knox, Galaxy Store, Play Store/GMS (ReVanced microG too), My Files, One UI launcher/keyboard, Firefox, Tailscale, streaming apps (system Netflix, Disney+, Plex, Jellyfin, Twitch, Parsec, Moonlight).

## Scripts

- `debloat.sh` – re-apply the package removal (e.g. after a Samsung OTA reinstalls things).
- `restore.sh` – bring every removed system package back (`cmd package install-existing`).

Both need `ADB_TARGET=ip:port`. Uninstalled *user* apps (Termux etc.) are gone and not restorable by script; Telegram data was wiped.

## Notes

- Reboot after debloat to free RAM held by removed processes.
- `device_config` / `appops` settings can reset after OTA or reboot; re-run if the tablet gets slow again.
- `am set-standby-bucket ... restricted` did not stick on this build; the appops block is what works.

## Netflix did not load (2026-11-20) – not caused by the debloat

After the debloat the system Netflix opened but its home stayed empty. I restored
`com.netflix.partner.activation` first (harmless, still installed now, but it was
not the cause; `debloat.sh` still lists it, remove it from the list if you want to
keep it). Real cause: the router's WireGuard tunnel for Netflix was down, see
[../mikrotik-wg-netflix](../mikrotik-wg-netflix/README.md).
