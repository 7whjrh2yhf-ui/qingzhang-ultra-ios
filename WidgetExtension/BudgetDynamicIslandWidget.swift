import ActivityKit
import SwiftUI
import WidgetKit

struct BudgetDynamicIslandWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BudgetLiveActivityAttributes.self) { context in
            // 锁屏实时活动横幅
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("✦ 清账 Ultra · \(context.state.statusText)")
                        .font(.caption.bold()).foregroundStyle(.indigo)
                    Text("今日支出 ¥\(context.state.todaySpend, specifier: "%.2f")")
                        .font(.headline.bold()).monospacedDigit()
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("安全额 ¥\(context.state.dailySafeQuota, specifier: "%.0f")")
                        .font(.subheadline.bold()).foregroundStyle(.green)
                    Text("预算已用 \(context.state.usedPercent)%")
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
            .padding()
            .activityBackgroundTint(.black.opacity(0.85))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading) {
                        Text("今日支出").font(.caption2).foregroundStyle(.secondary)
                        Text("¥\(context.state.todaySpend, specifier: "%.1f")").font(.headline.bold())
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing) {
                        Text("日安全额").font(.caption2).foregroundStyle(.secondary)
                        Text("¥\(context.state.dailySafeQuota, specifier: "%.0f")").font(.headline.bold()).foregroundStyle(.green)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Link(destination: URL(string: "qingzhang://quick-add")!) {
                        Text("➕ 轻点记一笔（预算已用 \(context.state.usedPercent)%）")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(Color.indigo, in: Capsule())
                            .foregroundStyle(.white)
                    }
                }
            } compactLeading: {
                Image(systemName: "yensign.circle.fill").foregroundStyle(.indigo)
            } compactTrailing: {
                Text("¥\(Int(context.state.todaySpend))").font(.caption2.bold()).monospacedDigit()
            } minimal: {
                Image(systemName: "yensign.circle.fill").foregroundStyle(.indigo)
            }
        }
    }
}
