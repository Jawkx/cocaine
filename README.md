<img src="assets/icon.png" width="128" alt="Cocaine icon: a slanted zip baggie of white powder">

# Cocaine

Keeps a MacBook awake with the lid closed, on battery, with no external display. One icon in the
menu bar, written in [Blood](https://blood-lang.org).

It does what [Sleepless](https://github.com/Jawkx/Sleepless) does, with a different icon and no Swift.

![Menu-bar glyphs: an empty bag, a full bag, and a full bag with a dot](assets/glyphs.png)

| Bag | Meaning |
|---|---|
| Empty | Off. The Mac sleeps normally. |
| Full | On. The Mac stays awake. |
| Full with a dot | On, and running on battery, so the auto-off safety nets are live. |

Left-click the bag to turn it on or off. Right-click or Control-click it for the menu:

<img src="assets/menu-on-dark.png" width="280" alt="The menu, switched on">

- **Turn off automatically:** after 1 or 2 hours, with a countdown.
- **Battery floor:** turns off at 5–50% on battery (15% by default).
- **Low Power Mode:** turns off on battery, unless you turned it on yourself.
- **Open at login:** off by default. Launching never turns it on. Quitting never turns it off.

## Install

You need an Apple silicon Mac, the Command Line Tools and Blood 0.0.19:

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh --version 0.0.19
./install.sh
```

`install.sh` builds the app into `/Applications` and adds a sudo rule for exactly two commands,
`pmset -a disablesleep 0` and `pmset -a disablesleep 1`. If you only run `./build.sh`, the app offers
to add the rule the first time you turn it on. `./uninstall.sh` removes everything.

A closed lid with heavy work running gets hot. Don't put the Mac in a bag like that. A reboot always
restores normal sleep.

## How it works

`pmset disablesleep` sets the kernel's `SleepDisabled` flag, the one setting that stops a closed lid
from sleeping the Mac. The app flips it with `sudo -n`, then reads it back every minute and after each
change, so the menu bar shows what the kernel says.

| File | What is in it |
|---|---|
| `main.blood`, `classes.blood` | Entry point, the Objective-C classes and their callbacks |
| `app.blood` | Behaviour: state, timers, safety nets |
| `menu.blood`, `baggie.blood` | The menu and the bag drawing |
| `logic.blood`, `power.blood` | Pure rules, and the `pmset`/`sudo` calls |
| `appkit.blood` | The AppKit calls the app uses |
| `render.blood`, `icon.blood`, `preview.blood`, `canvas.blood` | The artwork tool |

```sh
blood test            # rules and command lines; never runs pmset or sudo
./build.sh            # build/Cocaine.app
./build.sh --render   # redraw assets/ first; opens the menu briefly
```

Check single files (`blood check app.blood`), not the whole package: a bare `blood check` also reports
seven unused functions in Blood's own `objc` package.

## License

[MIT](LICENSE). The shell scripts are adapted from Sleepless, © 2026 Adam Boudjemaa.
