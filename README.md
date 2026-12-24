# Pegasus Shades v1.1

[**Download Pegasus Shades (108 KB)**](https://github.com/PegasusYT/Pegasus-Shades/raw/refs/heads/main/Pegasus-Shades-Map-Files.zip) · [Preview all 12 models](#model-previews)

Skins for 12 MTA:SA objects. They load with your map. There's no separate resource to start.

## Add to your map

1. Extract the download. Copy the [pegasus_shades](pegasus_shades) folder into your map, next to your existing `meta.xml`. Keep the folder name and all 11 files inside it.
2. Paste the [lines below](meta-entries.xml) just before `</meta>` in your map's `meta.xml`. Keep your existing map and script entries.
3. Save and restart the map. Test with a 3458 for a dark road with white sides or an 8838 for the reverse.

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
| 3458, 8838, 6959, 3095, 18450, 8171, 8858 | Skin plus sides, ends and underside |
| 7657, 3331, 3437, 2774, 3877 | Skin only |

The extra panels follow the original object when you move, rotate or resize it. They have no collision. Keep the folder with the map when you share it.

Requires MTA:SA 1.6 build 22271 or newer and Shader Model 3.0.

## Model previews

![Graphite and pearl shades, launch pad, road bridge, runway and hatch](AutoShade-Roads.png)

![Railway, mesh gate, bridge truss, two pillars and rooftop beacon](AutoShade-Structures.png)
