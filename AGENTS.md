# Notes for working on the code

- `contents/ui/main.qml`: sensors, panel line and window. `Metric`, `Section`, `KV` and `Spark` are its parts.
- `contents/ui/ConfigGeneral.qml`: the settings page. Its lists come from the tree of all sensors.
- `contents/code/detect.sh`: finds what the settings leave on automatic. Run it by hand to see what it finds.

`utils/deploy.sh` installs the working tree and restarts plasmashell (the panels vanish for a few seconds).
`utils/package.sh <folder>` builds the `.plasmoid` from HEAD.

Gotchas:

- `S` sensors are read all the time, `D` sensors only while the window is open. Use `D` for anything the panel line doesn't show.
- `has(sensor)` tells whether the sensor exists. An existing one can still have no value, as `gpu0/power` on AMD: check with `ok(sensor)`.
- `HistoryProxySource` index 0 is the newest value. `FillFromStart` with `ZeroAtEnd` keeps it on the right edge.
- Commands started from the widget are killed when plasmashell restarts, unless `kstart` gives them their own unit.
- Keep machine details (host name, IP address) out of the screenshots in `docs/`.
