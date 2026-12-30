# Panel Stats

<img alt="The widget on a panel: CPU, GPU, memory, disk and network, each with an icon" src="docs/panel.png" width="500">

A KDE Plasma 6 widget that shows CPU, GPU, memory, disk and network on one
line of your panel. Click it to see the details.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/window-dark.png">
  <img alt="The details window: graphs and values for the CPU, GPU, memory, network and disk, and the programs that use the most CPU and memory" src="docs/window.png" width="750">
</picture>

## Features

- **One line for everything.** CPU and GPU use and temperature, memory use,
  disk use and temperature, and network traffic. A temperature, or memory or
  disk use, turns red when it gets high.
- **Your choice of values.** CPU frequency, load average, video memory, GPU
  power, used memory, free disk space, and disk reads and writes are there
  too. You set the order, the icons and the limits for red.
- **Details in one click.** Graphs of the last minutes, the load of each CPU
  thread, clocks, power, fan, swap, your IP address, and the programs that
  use the most CPU and memory.
- **Memory per program.** All processes with the same name count as one
  program, and what was moved to swap counts too.
- **Finds your hardware.** You can also choose the disk, temperature sensor,
  GPU and network interface yourself.
- **Follows your Plasma colors**, light or dark.

## Before you install

You need Plasma 6. The widget is tested on Plasma 6.8 with an AMD CPU and an
AMD graphics card. Other hardware is untested:
[tell me](https://github.com/VasilKalchev/plasma-panel-stats/issues) how it
goes.

A normal Plasma desktop has everything the widget needs. Two packages add to
it:

| Package | What it adds |
|---|---|
| `lm_sensors` (`lm-sensors` on Debian and Ubuntu) | The disk temperature |
| `glx-utils` (`mesa-utils` on Debian and Ubuntu) | A nicer name for the GPU |

## Installing

From the [KDE Store](https://store.kde.org/p/2385790/):

1. Right-click your panel and choose **Add or Manage Widgets…**
2. Click **Get New…**, download new Plasma widgets, search for
   **Panel Stats** and click **Install**.
3. Drag **Panel Stats** to the panel.

Or from a file:

1. Download the `.plasmoid` file from the
   [latest release](https://github.com/VasilKalchev/plasma-panel-stats/releases/latest).
2. In the folder with the file, run:

   ```sh
   kpackagetool6 -t Plasma/Applet -i panel-stats-*.plasmoid
   ```

3. Right-click your panel and choose **Add or Manage Widgets…**
4. Search for **Panel Stats** and drag it to the panel.

The values appear on the panel within a few seconds.

To install the current code instead of a release, run:

```sh
git clone https://github.com/VasilKalchev/plasma-panel-stats.git
kpackagetool6 -t Plasma/Applet -i plasma-panel-stats
```

## Using the details window

Click the widget to open the window, and click it again to close it. Drag the
edge of the window to make it taller: the program lists get longer.

On a panel that is only as long as its widgets, the window is as wide as the
panel. On a longer one it keeps its normal width.

**Open System Monitor** starts Plasma's own System Monitor.

## Changing the settings

Right-click the widget and choose **Configure Panel Stats…**

<img alt="The Panel page of the settings: a row of checkboxes for each group, with arrows to change the order" src="docs/settings.png" width="700">

| Page | What you set there |
|---|---|
| **Panel** | The values on the panel, their order, the icons, and when values turn red |
| **Window** | The sections of the window, and how many minutes the graphs go back |
| **Hardware** | The disk, disk temperature sensor, GPU and network interface, and how often to update |

The same panel with other values in another order:

<img alt="A panel with network traffic first, then CPU use, frequency and load, GPU use, video memory and power, used memory and free disk space" src="docs/panel-custom.png" width="620">

On **Automatic**, the widget shows the disk with your home folder, the GPU
with the most video memory, and the network interface with the default route.
Network traffic is always the sum of all interfaces.

## Fixing problems

### A value is missing

The widget leaves out what your computer has no sensor for. If System Monitor
shows the value, choose the device on the **Hardware** page. The hotspot and
memory temperatures of the GPU exist for AMD cards only.

### The disk temperature is missing

1. Install `lm_sensors`.
2. For a SATA drive, load the kernel module that reads its temperature:

   ```sh
   sudo modprobe drivetemp
   ```

3. Log out and back in.

To see what the widget finds on your computer, run:

```sh
sh ~/.local/share/plasma/plasmoids/com.github.vasilkalchev.panelstats/contents/code/detect.sh
```

It prints one line each for the disk, its temperature sensor and the network
interface. A missing line means that nothing was found.

### The line doesn't fit on a vertical panel

The widget needs a horizontal panel.

## Updating and removing

To update, download the new release and run:

```sh
kpackagetool6 -t Plasma/Applet -u panel-stats-*.plasmoid
systemctl --user restart plasma-plasmashell
```

The second command restarts your panels, so they disappear for a few seconds.

To remove the widget, run:

```sh
kpackagetool6 -t Plasma/Applet -r com.github.vasilkalchev.panelstats
```

## Privacy

The widget reads local sensors and the list of running programs. It makes no
network connections and stores only its settings.

## Contributing

Report bugs and ideas in the
[issues](https://github.com/VasilKalchev/plasma-panel-stats/issues).
[AGENTS.md](AGENTS.md) explains how the code is organized, and
[CHANGELOG.md](CHANGELOG.md) lists what changed in each version.

## License

[MIT](LICENSE)
