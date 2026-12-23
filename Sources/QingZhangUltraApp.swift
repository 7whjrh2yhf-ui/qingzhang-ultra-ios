import SwiftData
import SwiftUI

@main
struct QingZhangUltraApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [TransactionItem.self, CoolingItem.self, AutoRule.self])
    }
}
