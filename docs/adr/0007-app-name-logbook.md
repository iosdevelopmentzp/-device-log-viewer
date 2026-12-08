# 0007. The app is called Logbook; the code keeps the name LogReader

Date: 2026-12-08. Status: accepted.

## Context

The owner decided on 2026-12-06 that each of the owner's apps gets a ship name. LogReader becomes Logbook. The change is only the name that a person sees: the menu bar, the Dock, Finder, Activity Monitor, the window title and the texts of the app.

The installed copy is `/Applications/LogReader.app`. It updates itself with `Scripts/update.sh` from the build clone in `~/Library/Application Support/LogReader/source`. The first update after the rename runs from that old app: the old `update.sh` gets the new `main` and starts the new `Scripts/install.sh`.

## Decision

- `PRODUCT_NAME = Logbook` and `INFOPLIST_KEY_CFBundleDisplayName = Logbook` in both configurations. The bundle is `Logbook.app`, `CFBundleName`, `CFBundleDisplayName` and `CFBundleExecutable` are `Logbook`.
- The executable is `Logbook` too. Activity Monitor, Force Quit, Console and crash reports then show the new name, and a Debug build that Xcode runs shows it as well. The scripts that find the process are all in this repository: `Scripts/quit.sh` asks the bundle ID to quit and then looks for an executable inside `Logbook.app` or `LogReader.app`, so it also quits an old copy that still runs under the old name. It does not match the bare name: "Logbook" is a common word and another app may use it.
- `PRODUCT_MODULE_NAME = LogReader`: the Swift module, the scheme, the target, the Xcode project, the packages, the types and the files keep their names.
- The bundle IDs do not change (`com.dev.com.LogReader`, Debug `com.dev.com.LogReader.debug`). macOS keeps the privacy decisions and the settings per bundle ID, and the signature requirement of a signed install names the bundle ID and the certificate, not the bundle name. So the Files and Folders decision, the settings, the projects and the presets stay.
- `Scripts/install.sh` installs to `/Applications/Logbook.app`. When `LogReader.app` is in the same folder and has the bundle ID `com.dev.com.LogReader`, the script removes it as the last step, after the new bundle, `installed.json`, the status and `open`: it unregisters the path from Launch Services and deletes it. A failed delete prints a warning and does not fail the update, because the new app already runs. A bundle with another bundle ID stays. The script also deletes the old `LogReader.app` product in its own `DerivedData/Install`: it has the release bundle ID, and Launch Services could still find it there. The old bundle is deleted and not moved to the Trash: in the Trash it still has the same bundle ID, and Launch Services can open it from there. It is a build product that the clone builds again at any time.
- The support folder stays `~/Library/Application Support/LogReader`. The old app reads `update/status.json` and the lock there while its update runs, and its `update.sh` and `installed.json` point to the clone there. A new path would break the first update from the old app or need a move that two versions of the scripts agree on. The same goes for `~/Library/Caches/LogReader`, `~/.config/logreader` and the profile folder `.logreader` in each project.

## Consequences

- The first update from the old app installs Logbook and removes LogReader.app without a manual step.
- A Dock item that was kept for `/Applications/LogReader.app` shows a question mark after the move. Add `/Applications/Logbook.app` to the Dock again.
- A `main` without this change installs `LogReader.app` again, next to `Logbook.app`. This happens when Logbook was installed from the branch before the merge and Update Now builds the old `main`, or when a later commit on `main` reverts the rename. The old `quit.sh` looks only for the process name `LogReader`, so it does not quit the running Logbook either. Remove the extra bundle by hand, or install again from a `main` that has this change.
- Paths, folders and code still say LogReader. Only the visible name says Logbook.
