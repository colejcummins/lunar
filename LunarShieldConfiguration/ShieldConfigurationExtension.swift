import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Custom shield chrome — same near-black / off-white language as the app.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(
        shielding application: Application,
        in category: ActivityCategory
    ) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(
        shielding webDomain: WebDomain,
        in category: ActivityCategory
    ) -> ShieldConfiguration {
        makeConfiguration()
    }

    private func makeConfiguration() -> ShieldConfiguration {
        let background = UIColor(red: 0.039, green: 0.039, blue: 0.043, alpha: 1)
        let titleColor = UIColor(red: 0.945, green: 0.941, blue: 0.925, alpha: 1)
        let subtitleColor = UIColor(red: 0.55, green: 0.55, blue: 0.57, alpha: 1)
        let buttonLabel = UIColor(red: 0.08, green: 0.08, blue: 0.09, alpha: 1)
        let buttonFill = UIColor(red: 0.92, green: 0.91, blue: 0.89, alpha: 1)

        return ShieldConfiguration(
            backgroundBlurStyle: .dark,
            backgroundColor: background,
            icon: UIImage(systemName: "moon.fill"),
            title: ShieldConfiguration.Label(text: "Lunar", color: titleColor),
            subtitle: ShieldConfiguration.Label(
                text: "Today’s limit is up. It resets at midnight.",
                color: subtitleColor
            ),
            primaryButtonLabel: ShieldConfiguration.Label(text: "OK", color: buttonLabel),
            primaryButtonBackgroundColor: buttonFill,
            secondaryButtonLabel: nil
        )
    }
}
