# Lyven desktop components

The shared sources live in `qml/`. Run `python scripts/sync_widget_sources.py` after changing shared controls and commit both copies. The companion widget is installed independently.

## Using the design in another Qt Quick app

Import `Theme.js` as Theme and call `Theme.palette(light, accent)` with a QML color. For a neutral theme, use `#f4f4f4`. Bind controls to the returned ink, muted, panel, field, line and lifted roles. Use the backgroundStart role for the main canvas. Reserve saturated colors for user content.

| Role | Usage |
| --- | --- |
| Theme.type.caption | Supporting labels, 13 px |
| Theme.type.body | Input and navigation, 14 px |
| Theme.type.title | Editable titles and cards, 16 px |
| Theme.type.heading | Dialog headings, 20 px |
| Theme.icon | 18 px glyphs with a 1.6 px round stroke |
| Theme.wash | Subtle fills behind colored items |
| Theme.onColor | Black or white text on a solid swatch |

Use LyvenIcon with a path from Theme.paths or your own 18 × 18 SVG path. Keep a visible keyboard focus ring around the parent action. Use one navigation item per workspace and a local switcher for the workspace's views. Keep settings and utility actions at the bottom of the sidebar.

ColorButton takes a label, colors and a string value. Its chosen signal returns normalized #rrggbb. For optional overrides, enable allowReset and supply inheritedColor. An empty string clears the override. Pass animate from the app's motion preference. The popup uses GlassPopup, PopupMotion and GlassTextField.

## Calendar behavior

The desktop app resolves an event's optional eventColor first, then its calendar color. Changing the calendar leaves overrides intact. Reset removes the field completely. JSON preserves entry overrides. Calendar defaults and visibility are local preferences. The standalone widget reads the entry override and otherwise uses its own category colors.

Use From and To for timed entries. An end at or before the start falls on the following day. The stored duration remains between 5 minutes and 24 hours. Undated tasks retain a duration estimate. A double-click on a weekly block positions the editor beside the block when space permits. Compact windows center the editor if neither side fits.
