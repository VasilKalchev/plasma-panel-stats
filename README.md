# Compact Stats

![The panel line: CPU, GPU, memory, disk and network](docs/panel.png)

A KDE Plasma 6 widget that shows CPU, GPU, memory, disk and network on one
compact panel line. Click it for the details:

![The details window](docs/window.png)

## What it shows

- **On the panel:** CPU and GPU use and temperature, memory use, disk use and
  temperature, network traffic. A value turns red when it gets high.
- **In the window:** a few minutes of history with the newest value on the
  right, the load of each CPU thread, clocks, power, fan, video memory, swap,
  IP address, and the programs that use the most CPU and memory. Memory is
  added up per program and includes what was moved to swap.

What your computer has no sensor for is left out. The hotspot and memory
temperatures of the GPU are shown for AMD cards only.

## Install

It needs Plasma 6. It was only tested on Plasma 6.8 with an AMD CPU and GPU.

    git clone <this repository> plasma-compact-stats
    kpackagetool6 -t Plasma/Applet -i plasma-compact-stats

Then right-click a panel, choose "Add or Manage Widgets" and look for Compact
Stats. For the disk temperature, install `lm_sensors`. If `glxinfo` is
installed, the GPU gets a nicer name.

## Settings

Right-click the widget and choose "Configure Compact Stats".

- **Panel:** which values to show, their order, the icons, and when a value
  turns red. Besides the default ones there are CPU frequency, load average,
  video memory, GPU power, used memory, free disk space, and disk reads and
  writes.
- **Window:** which sections to show and how far back the graphs go.
- **Hardware:** which disk, temperature sensor, GPU and network interface to
  use, and how often to update.

The hardware is found automatically to begin with: the disk with your home folder and its
temperature sensor, the GPU with the most video memory, and the IP address of
the network interface with the default route.

## Privacy

The widget reads local sensors and process lists only. It sends nothing
anywhere.

## License

[MIT](LICENSE)
