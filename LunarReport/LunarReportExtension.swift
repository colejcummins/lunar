import DeviceActivity
import SwiftUI

@main
struct LunarReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        UsageReportScene { configuration in
            UsageReportView(configuration: configuration)
        }
    }
}
