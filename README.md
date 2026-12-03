# SleepToggle

A lightweight macOS menu bar app that toggles `pmset -a disablesleep` so your Mac stays awake when closed or idle, protected by Touch ID (with automatic password fallback).

## How it works
- Runs natively via macOS AppKit (`NSStatusBar`) in a stay-open AppleScript app—no background daemons or third-party apps.
- Uses a tiny compiled Swift `LocalAuthentication` helper inside the `.app` bundle to trigger Touch ID before running `sudo -n /usr/bin/pmset -a disablesleep 0|1`.
- Displays a bolt icon (`bolt.fill`) in the menu bar when sleep is disabled, and a moon icon (`moon.zzz.fill`) when normal sleep is active.

## Setup (Run in Terminal)

From the folder containing `SleepToggle.applescript`, run these steps in order:

### 1. Compile the stay-open `.app`
```bash
osacompile -s -o /Applications/SleepToggle.app SleepToggle.applescript
```
*(If using Script Editor instead: press `Cmd + K` to compile first, otherwise **Stay open after run handler** stays greyed out in **File -> Export...**)*

### 2. Build the Touch ID / password helper inside the app
```bash
cat << 'EOF' > /tmp/sleeptoggle_auth.swift
import LocalAuthentication
import Foundation

let context = LAContext()
let semaphore = DispatchSemaphore(value: 0)
var authSuccess = false

context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "toggle Mac sleep") { success, _ in
    authSuccess = success
    semaphore.signal()
}

semaphore.wait()
exit(authSuccess ? 0 : 1)
EOF

swiftc /tmp/sleeptoggle_auth.swift -o /Applications/SleepToggle.app/Contents/Resources/auth
rm -f /tmp/sleeptoggle_auth.swift
```

### 3. Allow `pmset` via scoped `sudoers`
```bash
echo '%admin ALL=(ALL) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1' | sudo tee /etc/sudoers.d/sleeptoggle
sudo chmod 440 /etc/sudoers.d/sleeptoggle
sudo visudo -c -f /etc/sudoers.d/sleeptoggle
```

### 4. Hide the Dock icon, sign, and launch
```bash
/usr/libexec/PlistBuddy -c "Add :LSUIElement bool true" /Applications/SleepToggle.app/Contents/Info.plist
xattr -cr /Applications/SleepToggle.app
codesign --force --deep --sign - /Applications/SleepToggle.app
open /Applications/SleepToggle.app
```

*(Note: Anytime you recompile or modify `SleepToggle.app`, re-run the `xattr -cr` and `codesign` lines above so macOS doesn't block or break the signature.)*

## Open at Login
Open **System Settings -> General -> Login Items & Extensions** and add `SleepToggle.app` under **Open at Login**.
