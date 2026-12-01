# ASSETS

## Supplied Visual Assets (Expected)

| Purpose | Expected file | Notes |
|---|---|---|
| Light wallpaper | `assets/wallpapers/78698.jpg` | Clean Light base wallpaper. Use as-is. |
| Light wallpaper alt | `assets/wallpapers/wallpaper_light.png` | Alternate Light wallpaper name. |
| Dark wallpaper | `assets/wallpapers/78697.jpg` | Clean Dark base wallpaper. Use as-is. |
| Dark wallpaper alt | `assets/wallpapers/wallpaper_dark.png` | Alternate Dark wallpaper name. |
| Reference | `assets/reference/78693.png` | Design/reference only, not runtime UI. |
| Reference | `assets/reference/78694.png` | Design/reference only, not runtime UI. |
| Reference | `assets/reference/ignis_gl_reference.png` | Design/reference only, not runtime UI. |

## Important

- The generation environment could **not visually inspect** the supplied image files because the model does not support image input. Placeholder valid PNG-by-content files were created under the expected filenames so the project compiles structurally.
- **Replace placeholders with the real supplied assets before visual QA.**
- Do not regenerate, stretch, distort, or crop key elements of the Suzuki Ignis GL or background composition.
- `BoxFit.cover` is used with center alignment for wallpaper rendering; validate on target 9"/10" 16:9 head units and adjust alignment only if needed while preserving the car/background composition.

## Alignment Rules

- Single shared responsive layout uses `LayoutBuilder` and proportional coordinates.
- Interactive widgets align over: left circular speedometer ring, center music panel, horizontal system monitor bar, bottom 5-slot dock.
- Avoid double-rendering baked-in icons/progress/dividers where interactive widgets are placed.
- Use `maxLines` + `ellipsis`/`FittedBox` where appropriate to prevent overflow.
