import SwiftUI

struct AuthorizationView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 48)

            Text("Lunar")
                .font(LunarTheme.displayFont)
                .foregroundStyle(LunarTheme.text)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)

            Text("Quiet limits for the apps and sites that pull too hard.")
                .font(LunarTheme.bodyFont)
                .foregroundStyle(LunarTheme.secondaryText)
                .padding(.top, 16)
                .frame(maxWidth: 320, alignment: .leading)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

            Spacer()

            VStack(alignment: .leading, spacing: 16) {
                if let error = appModel.lastError {
                    Text(error)
                        .font(LunarTheme.captionFont)
                        .foregroundStyle(LunarTheme.secondaryText)
                }

                Button {
                    Task { await appModel.requestAuthorization() }
                } label: {
                    HStack {
                        if appModel.isRequestingAuth {
                            ProgressView()
                                .tint(LunarTheme.background)
                        }
                        Text(appModel.isRequestingAuth ? "Waiting…" : "Allow Screen Time")
                            .font(LunarTheme.headlineFont)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .foregroundStyle(LunarTheme.background)
                    .background(LunarTheme.text)
                }
                .disabled(appModel.isRequestingAuth)

                Text("Lunar uses Apple’s Screen Time APIs on this device only. Nothing leaves your phone.")
                    .font(LunarTheme.captionFont)
                    .foregroundStyle(LunarTheme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(appeared ? 1 : 0)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 36)
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                appeared = true
            }
        }
    }
}
