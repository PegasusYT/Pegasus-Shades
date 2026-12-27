# Pegasus Shades v1.2

Use **3458** for a dark road with white sides, or **8838** for the reverse. The side panels, ends and undersides follow each piece as you move, rotate or scale it. They have no collision.

[Road and structure previews](#model-previews) · [Release notes](https://github.com/PegasusYT/Pegasus-Shades/releases/tag/v1.2)

## Downloads

Choose **one** setup. Both use the same skins.

| Download | When to use it |
| --- | --- |
| [Server resource](https://github.com/PegasusYT/Pegasus-Shades/releases/download/v1.2/pegasus_shades_server.zip) | Run Shades on your server without editing maps. |
| [Map files](https://github.com/PegasusYT/Pegasus-Shades/releases/download/v1.2/Pegasus-Shades-Map-Files.zip) | Include Shades in a map you want to share. |

## Server resource

1. Put `pegasus_shades_server.zip` in `mods/deathmatch/resources/`. Leave it zipped and keep the filename.
2. Run these commands in the server console, one per line.

```text
refresh
start pegasus_shades_server
```

Load a map with a supported object and drive up to it. The resource skins existing objects. It doesn't spawn a map or add a menu.

## Add to your map

1. Extract `Pegasus-Shades-Map-Files.zip`. Copy the [pegasus_shades](pegasus_shades) folder next to your map's existing `meta.xml`.
2. Paste the [entries below](meta-entries.xml) just above `</meta>` in that file. Keep your map's other entries.
3. Save and restart the map.

**Already using v1.1 in your map?** Replace the `pegasus_shades` folder and restart the map. The XML entries are unchanged.

```xml
    <file src="pegasus_shades/pegasus.fx" />
    <file src="pegasus_shades/panels.txd" />
    <file src="pegasus_shades/3458.dff" />
    <file src="pegasus_shades/8838.dff" />
    <file src="pegasus_shades/6959.dff" />
    <file src="pegasus_shades/3095.dff" />
    <file src="pegasus_shades/8171.dff" />
    <file src="pegasus_shades/18450.dff" />
    <file src="pegasus_shades/8858.dff" />
    <script src="pegasus_shades/client.lua" type="client" />
    <script src="pegasus_shades/autoshade.lua" type="client" />
```

## Supported objects

| Models | What changes |
| --- | --- |
| 3458, 8558, 8838, 6959, 3095, 18449, 18450, 8171, 8858 | Skin plus sides, ends and underside |
| 7657, 3331, 3437, 2774, 3877 | Skin only |

Requires MTA:SA 1.6 build 22271 or newer and Shader Model 3.0.

## Troubleshooting

- **Missing from the resource list?** Only the server ZIP has its own `meta.xml`. Use the server download above and run `refresh`. The map files load as part of your map.
- **Resource running but the road looks unchanged?** Test with a 3458 or 8838. With admin access, run `/debugscript 3` in game and restart the resource or map. Include the model ID and any `[Pegasus Shades]` errors when reporting a problem.

## Model previews

![Graphite and pearl shades, launch pad, road bridge, runway and hatch](AutoShade-Roads.png)

![Railway, mesh gate, bridge truss, two pillars and rooftop beacon](AutoShade-Structures.png)
