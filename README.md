# OpenMW Linux Discord Rich Presence

Discord Rich Presence for OpenMW on Linux. Shows your character's name, race,
class, level, and current location to other Discord users while you play.

It works by pairing two pieces:

- **`OpenMWLinuxRichPresence.lua`** — an in-game OpenMW Lua script that reads
  your player state every few seconds and writes it to the OpenMW log.
- **`openmw-discord`** — a launcher wrapper script that starts OpenMW, tails
  that log, and pushes the parsed state to Discord over its local IPC socket.

## Requirements

- OpenMW 0.49+ (Lua scripting support; developed/tested against 0.51).
- A Discord client that exposes the local Rich Presence IPC socket
  (`$XDG_RUNTIME_DIR/discord-ipc-0`). This has been tested with **Vesktop**;
  the official Discord Linux client and other Vencord-based clients should
  also work as long as Rich Presence isn't disabled in settings.
- Python 3 (for `openmw-discord`).

## Installing

1. Clone/copy this directory anywhere you like, then run:

   ```sh
   ./install.sh
   ```

   This symlinks `openmw-discord` into `~/.local/bin/` and prints the steps
   below.

2. Add this directory as a data source in your `openmw.cfg`, and enable the
   Lua script:

   ```
   data="/path/to/OpenMWLinuxDiscordRichPresence"
   content=OpenMWLinuxRichPresence.omwscripts
   ```

   (`install.sh` prints the exact `data=` line for wherever you cloned it.)

3. Make sure `~/.local/bin` is on your `PATH`, then point your launcher at
   `openmw-discord` instead of `openmw` directly. For a Steam launch command:

   ```
   openmw-discord %command%
   ```

That's it — launching normally through Steam (or running `openmw-discord`
directly from a terminal) now starts OpenMW and reports rich presence.

## Using it

Once running, `openmw-discord`:

- Starts OpenMW (or attaches to an already-running instance) and connects to
  Discord's IPC socket.
- Shows a basic "playing Morrowind" presence immediately, then updates it
  every 5 seconds once the Lua script starts reporting your character's
  name, race, class, level, and location.
- Clears the presence and exits cleanly when OpenMW closes.

Nothing further is required in normal play — just launch the game as usual
through Steam (or your launcher of choice) using the `openmw-discord %command%`
launch line.

### Optional: Discord asset images

By default, presence entries show no images. To add a large/small image, edit
the top of `openmw-discord`:

```python
LARGE_IMAGE = ""  # asset key or URL for a character portrait
SMALL_IMAGE = ""  # asset key or URL for a class icon
LARGE_TEXT  = "The Elder Scrolls III: Morrowind"
```

`LARGE_IMAGE`/`SMALL_IMAGE` must be asset keys uploaded to a Discord
application you control (Discord's own Morrowind `APP_ID` is used by default,
so unless you swap in your own application ID, you likely won't have upload
access — leave these blank in that case).

### Debug logging

Set `OPENMW_DISCORD_DEBUG=1` to also print debug output to stderr. Regardless
of that variable, debug output is always appended to `/tmp/openmw-discord.log`
for troubleshooting (e.g. log-tailing issues, PID detection, IPC handshake
failures).

```sh
OPENMW_DISCORD_DEBUG=1 openmw-discord
```

### Uninstalling

```sh
openmw-discord --uninstall
```

This removes a stale config file left by older versions and prints the
remaining manual steps (reverting your Steam launch command, deleting the
script/symlink).

## Using an alternate OpenMW build (AppImage, Flatpak, etc.)

By default `openmw-discord` launches whatever `openmw` resolves to on your
`PATH` — normally the distro package (e.g. the Arch/pacman `openmw` package).

If you need to run a different build instead — an AppImage, a Flatpak, a
self-built binary, a specific version pinned outside your package manager —
override it with the `OPENMW_BIN` environment variable in your launch
command. `OPENMW_BIN` is parsed as a shell-style command, so multi-word
commands work too:

```sh
# AppImage
OPENMW_BIN=/path/to/OpenMW_Engine-0.51.0-x86_64.AppImage openmw-discord %command%

# Flatpak
OPENMW_BIN="flatpak run org.openmw.OpenMW" openmw-discord %command%

# Any other custom build
OPENMW_BIN=/opt/openmw-custom/bin/openmw openmw-discord %command%
```

`openmw-discord` handles both cases transparently:

- If OpenMW is already running (e.g. started separately), it attaches to the
  existing process instead of launching a new one.
- If the launch command is a wrapper that forks and exits (as AppImages
  often do), it detects the exit and automatically starts tracking the real
  `openmw` process so rich presence and shutdown detection keep working.

## How it works (internals)

- The Lua script (`OpenMWLinuxRichPresence.lua`) runs every 5 seconds and
  prints a line like `[DISCORD] name=...|race=...|class=...|level=...|location=...`
  to OpenMW's log file (`~/.config/openmw/openmw.log`).
- `openmw-discord` tails that log file (handling truncation/rotation), parses
  those lines, and sends a `SET_ACTIVITY` IPC command to Discord whenever the
  state changes.
- Player identification (PID tracking) uses `pgrep -x openmw` first, falling
  back to scanning `/proc/*/exe` for a process named `openmw` — this makes it
  resilient to AppImage/Flatpak wrapper processes that don't match the fast
  path.

## Troubleshooting

- **"Discord IPC socket not found"** — Discord (or Vesktop) isn't running, or
  Rich Presence is disabled in its settings.
- **Presence never updates past the initial state** — confirm
  `content=OpenMWLinuxRichPresence.omwscripts` is active in your `openmw.cfg`
  and that the data path in `data=` points at this directory. Check
  `/tmp/openmw-discord.log` for parse errors.
- **Presence doesn't clear when quitting** — make sure OpenMW is being
  launched *through* `openmw-discord` (not the other way around), so it can
  catch process exit and send the cleanup signal.
