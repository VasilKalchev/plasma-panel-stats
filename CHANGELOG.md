# Changelog

## 1.2.2

- New name: Panel Stats, before it was Compact Stats. The id is now `com.github.vasilkalchev.panelstats`, so Plasma sees it as a new widget: remove the old one, then add this one to the panel and set it up again.

## 1.2.1

- A click on the widget closes its open window. The window could close and open again at once.
- The list of programs is right when `top` has saved settings of its own.
- Without a CPU name, as on ARM, the GPU name is no longer shown in its place.
- Program names are shown as plain text, also when they contain HTML.
- The graphs also work with 1 minute of history and an update every 60 seconds.
- On a panel across the whole screen, the window keeps its normal width. It was as wide as the panel.
- The window is tall enough the first time it opens. Its button could be cut off.

## 1.2.0

- Choose what the panel shows and in which order. New there: CPU frequency, load average, video memory, GPU power, used memory, free disk space, disk reads and writes.
- Icons can be hidden, and the limits where values turn red can be changed.
- Choose the sections of the window and how far back its graphs go.

## 1.1.0

- Finds the disk, its temperature sensor, the GPU and the network interface by itself.
- Settings page to choose them, and the update interval.
- Leaves out what the computer has no sensor for.
- The graphs move from right to left, with the newest value on the right.
- System Monitor stays open when the panels restart.
- The CPU icon is no longer a solid square with some icon themes.
- Process CPU use is right in languages that write decimals with a comma.
- New id, `com.github.vasilkalchev.compactstats`, and MIT license.

## 1.0

- First version, for one computer.
