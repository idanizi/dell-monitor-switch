# dell-monitor-switch

Switch Dell monitor inputs from the keyboard on macOS — no OSD button mashing.

Uses [m1ddc](https://github.com/waydabber/m1ddc) (DDC/CI over USB-C) and [skhd](https://github.com/koekeishiya/skhd) (global hotkey daemon).

**[→ Landing page](https://idanizi.github.io/dell-monitor-switch/)**

## Tested on

| Component | Details |
|-----------|---------|
| **Mac** | Apple M3 Max, macOS Tahoe 26.4.1 (Apple Silicon) |
| **Monitor** | Dell S3423DWC 34" UltraSharp Ultrawide |
| **Connection** | Mac → USB-C, secondary device → HDMI-2 |

Should work on any Apple Silicon Mac running macOS 12+ and any Dell monitor that supports DDC/CI over USB-C.

## Requirements

- Apple Silicon Mac (m1ddc requires ARM + USB-C/Thunderbolt)
- [Homebrew](https://brew.sh)
- Dell monitor with DDC/CI support connected via USB-C

## Quick Install

> Installs scripts to `/usr/local/bin` — `sudo` password required.

```bash
curl -fsSL https://raw.githubusercontent.com/idanizi/dell-monitor-switch/master/install.sh | bash
```

Or clone and run locally:

```bash
git clone https://github.com/idanizi/dell-monitor-switch.git
cd dell-monitor-switch
chmod +x install.sh
./install.sh
```

Then grant Accessibility permission (prompted after install).

## Manual Install

```bash
# 1. Install tools
brew install m1ddc
brew tap koekeishiya/formulae && brew install skhd

# 2. Copy scripts (sudo required for /usr/local/bin)
sudo cp dell-*.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/dell-*.sh

# 3. Install skhd config
cp skhdrc ~/.skhdrc

# 4. Start skhd
skhd --start-service
```

**Grant Accessibility:** System Settings → Privacy & Security → Accessibility → add `/opt/homebrew/bin/skhd`

```bash
skhd --restart-service
```

## Hotkeys

| Shortcut | Input |
|----------|-------|
| `⌘⇧1` | HDMI-1 |
| `⌘⇧2` | HDMI-2 |
| `⌘⇧3` | USB-C (Mac) |

Or run scripts directly:

```bash
dell-usbc.sh    # Switch to USB-C
dell-hdmi1.sh   # Switch to HDMI-1
dell-hdmi2.sh   # Switch to HDMI-2
```

## Customization

### Find your input codes

```bash
# List displays and identify your Dell
m1ddc display list

# Switch to each input manually via OSD, then read current value
m1ddc display 1 get input
```

Standard Dell VCP 0x60 values:

| Input | Code |
|-------|------|
| USB-C | 27 |
| HDMI-1 | 17 |
| HDMI-2 | 18 |
| DisplayPort-1 | 15 |
| DisplayPort-2 | 19 |

Edit the scripts to use different codes:

```bash
# Example: switch to DisplayPort-1
/opt/homebrew/bin/m1ddc display 1 set input 15
```

### Multiple monitors

If Dell is not display `1`, run `m1ddc display list` and update the index in each script. For stability, use UUID instead of number:

```bash
# Get UUID
m1ddc display list detailed

# Use in script
/opt/homebrew/bin/m1ddc display uuid:XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX set input 27
```

> Note: `m1ddc display uuid:...` format works in m1ddc 1.2.0+ only. If it errors, fall back to display number.

### Change hotkeys

Edit `~/.skhdrc`:

```
cmd + shift - 1 : /usr/local/bin/dell-hdmi1.sh
cmd + shift - 2 : /usr/local/bin/dell-hdmi2.sh
cmd + shift - 3 : /usr/local/bin/dell-usbc.sh
```

Then reload: `skhd --reload`

## Troubleshooting

**skhd not working after install**
```bash
# Check logs
cat /tmp/skhd_$(whoami).err.log

# Usually means Accessibility not granted — add /opt/homebrew/bin/skhd in
# System Settings → Privacy & Security → Accessibility, then:
skhd --restart-service
```

**`m1ddc get input` returns unexpected value (e.g. 110)**

Normal — Dell monitors often report garbage on read. `set input` still works reliably.

**Display index changes between reboots**

Use UUID-based addressing (see Customization above).

**Input codes don't work on your Dell model**

Try alternate addressing:
```bash
m1ddc display 1 set input-alt 210   # USB-C fallback
m1ddc display 1 set input-alt 144   # HDMI-1 fallback
m1ddc display 1 set input-alt 145   # HDMI-2 fallback
```

## License

[MIT](LICENSE)
