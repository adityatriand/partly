import SwiftUI

enum Release {
    // From Info.plist, which scripts/build-dmg.sh writes from the VERSION file; "dev" when run unbundled.
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
}

@main
struct PartlyApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup("Partly") {
            RootView()
                .environmentObject(model)
        }
        .defaultSize(width: 1120, height: 800)
        .commands {
            CommandGroup(after: .toolbar) {
                Button("Refresh Jobs") { Task { await model.refresh() } }
                    .keyboardShortcut("r")
                    .disabled(model.refreshing)
                Button("Check for Updates") { Task { await model.checkForUpdate() } }
                    .disabled(model.updating)
            }
        }
    }
}
