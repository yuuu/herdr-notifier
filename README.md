# herdr-notifier

Show [Herdr app](https://github.com/herdrdev/herdr-app) notifications (an agent needs you, an agent finished, …) in the macOS Notification Center, and jump to that agent's space and tab when you click one.

Unofficial: this project is not affiliated with or endorsed by the Herdr project.

## How it works

- `mod/` is a copy of Herdr's own `toast` mod. It still shows the in-app toast, and also passes each notification to HerdrNotifier.app.
- `HerdrNotifier.app` is a small app that posts the notification. Clicking it brings Herdr to the front and runs the notification's action (for example `agent.focus`) with `herdr-app do`.
- macOS only lets an app post notifications under its own name, so they come from "HerdrNotifier", with the Herdr icon copied at build time.

## Requirements

- macOS 13 or later
- The Herdr app 0.1.15 or later (layouts can choose the toast mod), installed as `/Applications/Herdr.app`
- Xcode Command Line Tools (`swiftc`, `codesign`)

## Install

1. Build and install the app (to `~/Applications` by default):

   ```sh
   ./build.sh
   ```

   Settings: `PREFIX` (where to install), `BUNDLE_ID` (default `io.github.yuuu.herdr-notifier`), `HERDR_APP` (where to copy the icon from).

2. Send a test notification and allow notifications when macOS asks (or in System Settings → Notifications → HerdrNotifier):

   ```sh
   open -n -g -a HerdrNotifier --args "Herdr" "Test" "Hello from HerdrNotifier"
   ```

3. Install the mod into `~/.config/herdr-app/mods/herdr-notifier`:

   ```sh
   ./install-mod.sh
   ```

4. Make your layout use it. Shipped layouts are restored by Herdr, so clone the one you use (for example `layouts/main.json` → `layouts/main-notifier.json`), add this top-level key, and switch to it:

   ```json
   "toast": "herdr-notifier"
   ```

   Check that `herdr-app check ~/.config/herdr-app/mods/herdr-notifier` passes.

## Usage of the app on its own

```sh
open -n -g -a HerdrNotifier --args <title> <subtitle> <body> [<action name> <action args JSON>]
```

For example, to open the agent in terminal `t2b` on click:

```sh
open -n -g -a HerdrNotifier --args "Herdr" "Agent finished" "api: done" agent.focus '{"terminal":"t2b"}'
```

## Notes

- The app is signed ad hoc on your machine. If you rebuild it, macOS may ask for permission again.
- Herdr only notifies about what it detects itself. Desktop notifications sent by programs inside a terminal (OSC 9 / 777) are not shown by the Herdr app at the moment.
- When the Herdr app updates its `toast` mod, `mod/main.js` may need to be refreshed from the new version.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
