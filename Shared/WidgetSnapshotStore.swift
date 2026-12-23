import Foundation
import WidgetKit

public struct WidgetSnapshot: Codable, Equatable {
    public var todaySpend: Double
    public var monthSpend: Double
    public var monthlyBudget: Double
    public var dailySafeQuota: Double
    public var coolingSavedTotal: Double
    public var topCategory: String
    public var updatedAt: Date

    public static let placeholder = WidgetSnapshot(
        todaySpend: 68.5,
        monthSpend: 1840.0,
        monthlyBudget: 5000.0,
        dailySafeQuota: 145.0,
        coolingSavedTotal: 399.0,
        topCategory: "餐饮",
        updatedAt: Date()
    )

    public var remainingBudget: Double {
        monthlyBudget - monthSpend
    }

    public var usedRatio: Double {
        guard monthlyBudget > 0 else { return 0 }
        return min(1.0, max(0.0, monthSpend / monthlyBudget))
    }
}

public enum WidgetSnapshotStore {
    public static let appGroupID = "group.com.qingzhang.ultra"
    private static let snapshotKey = "qz_widget_snapshot_v1"

    public static func save(_ snapshot: WidgetSnapshot) {
        let defaults = UserDefaults(suiteName: appGroupID) ?? .standard
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: snapshotKey)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    public static func load() -> WidgetSnapshot {
        let defaults = UserDefaults(suiteName: appGroupID) ?? .standard
        guard let data = defaults.data(forKey: snapshotKey),
              let snap = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) else {
            return .placeholder
        }
        return snap
    }
}
