# TheftGuard (iOS 17+, SwiftUI)

## What iOS does not allow
No third-party app can detect, block, delay or fake a power-off, or run after shutdown. This app does not pretend otherwise. Staying traceable while off comes from Apple's Find My network (supported iPhones only, for a limited time).

## Files
- TheftGuardApp.swift: app entry plus a delegate that resumes monitoring on background relaunch
- ContentView.swift: home menu
- Helpers.swift: Settings opener and a small info view
- LocationStore.swift: location manager, significant-change monitoring, saved location
- LimitsView.swift: honest allowed / not-allowed screen
- ChecklistView.swift: theft-protection checklist
- TheftAlertView.swift: alert to a trusted contact (Messages compose sheet)
- TrackingView.swift: permission flow, monitoring toggle, last saved location
- ShortcutsGuideView.swift: Airplane Mode automation steps
- LostPhoneGuideView.swift: recovery guide with icloud.com/find
- Info-additions.plist: the keys to add (below)

## Run in Xcode
1. Xcode > File > New > Project > iOS > App. Name it TheftGuard, Interface SwiftUI, Language Swift.
2. Select the project > Target > General > Minimum Deployments: iOS 17.0.
3. Delete the generated App and ContentView files. Drag all the .swift files above into the project (tick "Copy items" and your target).
4. Target > Signing & Capabilities: choose your Team. Click + Capability > Background Modes and tick Location updates.
5. Target > Info tab > Custom iOS Target Properties, add:
   - Privacy - Location When In Use Usage Description (NSLocationWhenInUseUsageDescription)
   - Privacy - Location Always and When In Use Usage Description (NSLocationAlwaysAndWhenInUseUsageDescription)
   The Background Modes capability adds UIBackgroundModes = location. Info-additions.plist shows the exact keys and strings.
6. Plug in your iPhone, select it as the run destination and press Run. Use a real device: the Simulator can't send texts and doesn't fake significant changes well.
7. In the app: Last-known location > Allow location > Upgrade to "Always" > turn on the toggle. If the Always prompt doesn't appear, set it in Settings > TheftGuard > Location.
8. Significant-change updates fire after moving roughly 500 m or changing cell towers, so test by travelling a short distance.

## Notes
- Written without compiling in this environment; if Xcode flags anything, it should be minor.
- The Always permission is shown in App Review as a sensitive request; explain the purpose in review notes if you submit.
