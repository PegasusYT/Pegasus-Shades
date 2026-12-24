# Pegasus Shades

[Download pegasus_shades.zip](https://github.com/PegasusYT/Pegasus-Shades/raw/refs/heads/main/pegasus_shades.zip) · v1.1.0 · MTA:SA 1.6

Pegasus Shades automatically skins 12 map objects in the editor and in Race. Place a 3458 and you get a graphite deck with pearl sides. Place an 8838 and the colors flip.

**AutoShade** fits side panels, end caps and an underside to seven models. Move, rotate or scale the original piece and the trim follows. The trim has no collision, so the driving surface stays the same.

| Models | Effect |
| --- | --- |
| 3458, 8838, 6959, 3095, 18450, 8171, 8858 | Shading and fitted trim |
| 7657, 3331, 3437, 2774, 3877 | Shading only |

## Run as a standalone resource

Put `pegasus_shades.zip` in `server/mods/deathmatch/resources/` and leave it zipped. Run these commands in the server console.

```text
refresh
start pegasus_shades
```

You can start it with the editor open. Saving a map saves the original objects. Players see the effects while the resource is running on their server.

## Bundle with one map

Use this option if the map should load the effects itself. Keep the standalone resource stopped to avoid applying the effects twice.

1. Extract the ZIP into a temporary folder. If your map already has a `client.lua`, rename the extracted one to `pegasus_shades.lua` and update its script entry below to match.
2. Copy both Lua scripts, `pegasus.fx` and the entire `trim/` folder beside your map’s `meta.xml`. Keep your map’s own `meta.xml`.
3. Add the entries below just before `</meta>`. Save the map resource and restart it on the server.

```xml
    <file src="pegasus.fx" />
    <file src="trim/panels.txd" />
    <file src="trim/3458.dff" />
    <file src="trim/8838.dff" />
    <file src="trim/6959.dff" />
    <file src="trim/3095.dff" />
    <file src="trim/8171.dff" />
    <file src="trim/18450.dff" />
    <file src="trim/8858.dff" />
    <script src="client.lua" type="client" />
    <script src="autoshade.lua" type="client" />
```

Requires MTA:SA 1.6.0 build 22271 or later on the client and server, and Shader Model 3.0 on the client.

## Model previews

![Graphite and pearl shades, launch pad, road bridge, runway and hatch with fitted trim](AutoShade-Roads.png)

![Railway with fitted trim, mesh gate, bridge truss, two pillars and a rooftop beacon](AutoShade-Structures.png)
