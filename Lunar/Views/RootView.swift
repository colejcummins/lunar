import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            LunarScreenBackground()
            Group {
                if appModel.isAuthorized {
                    HomeView()
                } else {
                    AuthorizationView()
                }
            }
        }
        .tint(LunarTheme.accent)
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task {
                await appModel.refreshAuthorizationStatus()
                appModel.reload()
            }
        }
    }
}
