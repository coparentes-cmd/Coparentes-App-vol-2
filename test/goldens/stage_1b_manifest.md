# Stage 1b golden manifest

Status: Mac baselines in repo; CI uses ≤1% pixel tolerance (Mac vs Linux raster). Prefer re-record via `gh workflow run update-goldens -f branch=rebrand/stage-1b`.

## Variants
| File | Width | Text scale | Subject |
|---|---|---|---|
| `stage_1b/card_buttons_390_1_0.png` | 390 | 1.0 | BrandCard + primary/secondary buttons + input |
| `stage_1b/card_buttons_360_2_0.png` | 360 | 2.0 | BrandCard + buttons (large text) |
| `stage_1b/nav_shell_390_1_0.png` | 390 | 1.0 | FloatingBottomNavShell + ParentBottomNavBar (T4) |
| `stage_1b/nav_shell_430_1_3.png` | 430 | 1.3 | Same; selected Czat + active pill |

## Notes
- No pre-existing PNG goldens in repo before 1b (Stage 0c manifest only).
- Messaging-specific widgets not golden’d (C13).
