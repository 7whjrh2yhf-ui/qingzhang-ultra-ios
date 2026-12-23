import ActivityKit
import Foundation

public struct BudgetLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var todaySpend: Double
        public var dailySafeQuota: Double
        public var usedPercent: Int
        public var statusText: String

        public init(todaySpend: Double, dailySafeQuota: Double, usedPercent: Int, statusText: String) {
            self.todaySpend = todaySpend
            self.dailySafeQuota = dailySafeQuota
            self.usedPercent = usedPercent
            self.statusText = statusText
        }
    }

    public var monthTitle: String

    public init(monthTitle: String) {
        self.monthTitle = monthTitle
    }
}
