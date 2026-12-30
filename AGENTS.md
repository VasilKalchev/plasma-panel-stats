# Notes for working on the code

- `contents/ui/main.qml`: sensors, panel line and window. `Metric`, `Section`, `KV` and `Spark` are its parts.
- `contents/ui/panelItems.js`: what the panel can show. A new value needs an entry there and a case in `panelValue()`.
- `contents/ui/Config*.qml`: the settings pages. The lists in `ConfigHardware.qml` come from the tree of all sensors.
- `contents/code/detect.sh`: finds what the settings leave on automatic. Run it by hand to see what it finds.

`utils/deploy.sh` installs the working tree and restarts plasmashell (the panels vanish for a few seconds).
`utils/package.sh <folder>` builds the `.plasmoid` from HEAD.

Gotchas:

- `S` sensors are read all the time, `D` sensors only while the window is open. One that the panel can show is an `S` with `enabled: root.expanded || root.shows(id)`.
- `has(sensor)` tells whether the sensor exists. An existing one can still have no value, as `gpu0/power` on AMD: check with `ok(sensor)`.
- `HistoryProxySource` index 0 is the newest value. `FillFromStart` with `ZeroAtEnd` keeps it on the right edge.
- Commands started from the widget are killed when plasmashell restarts, unless `kstart` gives them their own unit.
- The window opens before all sensors are known, and grows as rows appear. Plasma misses some of that: see the timer in `fullRepresentation`.
- Test the window on a panel as long as its widgets and on one across the whole screen.
- Keep machine details (host name, IP address, real program list) out of the screenshots in `docs/`.
- Screenshots are in dark mode. Only `docs/window.png` is light. `docs/store/` has 640 px copies for the KDE Store description, which doesn't scale pictures.
