# Wonder World · دنیای شگفتی‌ها

A playable Godot 4.7.2 prototype of an offline, untimed route puzzle. **Wonder World is a working title**, not a store release.

Rotate tiles to carry water from a spring to a destination. The **Living world** mode opens a different next puzzle depending on which destination you restore: the reed bridge or the hidden tunnel. **Classic world** has the same opening and controls, but both destinations lead to a shared follow-on board. Replay the valley to compare them. Four authored 5×5 boards, Persian and English text, undo and reset, local language/route/completion saves. No accounts, servers, telemetry, ads, or in-app purchases. Tile rotations reset when a board is restarted or the app is closed.

## Run on a Mac or desktop

1. Download or clone this repository.
2. In Godot **4.7.2 Standard**, choose **Import** and select `project.godot`.
3. Press **F6 only if `main.tscn` is open**, or use **Run Project (F5)**. Click tiles to turn them; you can also use **Tab** and **Space**. Teal paths are connected to the spring. Gold corners mark fixed crossings.

## اجرای بازی روی مک

در Godot 4.7.2 پروژه را با فایل `project.godot` وارد کن و **F5** را بزن. داخل بازی روی **فارسی** بزن. مسیرها را بچرخان تا آب به مقصد برسد. در «دنیای پویا»، احیای نیزار یا لانه معمای بعدی را عوض می‌کند. برای امتحان مسیر دوم به دره برگرد.

## Tests

From the repository root, using Godot 4.7.2:

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script res://tests/test_game.gd
```

The tests exercise the actual main scene and button signals, flow rules, solved and unsolved boards, branch choice, undo, localization and save/reload. See [the test plan](tests/PLAYTEST.md) for the remaining interactive checks.

## Android debug APK (next verification)

In the Godot editor install the matching **4.7.2 export templates**, then configure the Android SDK and Java 17 paths in **Editor Settings → Export → Android**. Under **Project → Export** add **Android**, keep **Use Gradle Build** off for the first debug APK, and choose a distinct test package ID such as `com.bahramkhakbaz.wonderworld.prototype`. Export a debug `.apk`, install it on a test phone, and follow the offline checks in the playtest plan. Do not take this prototype as store-ready or use the test package identity as a release decision. [Godot Android export documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)

## Assets

The included static Persian-focused subset of Noto Sans Arabic is derived from [Google Fonts](https://github.com/google/fonts/tree/main/ofl/notosansarabic); see the [SIL Open Font License](assets/fonts/OFL.txt). Tiles and icon are original to this prototype.
