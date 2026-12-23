import SwiftUI
import WidgetKit

struct BudgetTimelineEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct BudgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> BudgetTimelineEntry {
        BudgetTimelineEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (BudgetTimelineEntry) -> Void) {
        completion(BudgetTimelineEntry(date: Date(), snapshot: WidgetSnapshotStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BudgetTimelineEntry>) -> Void) {
        let entry = BudgetTimelineEntry(date: Date(), snapshot: WidgetSnapshotStore.load())
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct BudgetHomeWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: BudgetTimelineEntry

    var body: some View {
        let snap = entry.snapshot
        Group {
            switch family {
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 2) {
                    Text("清账 · 今日 ¥\(snap.todaySpend, specifier: "%.0f")").font(.headline)
                    Text("日安全额 ¥\(snap.dailySafeQuota, specifier: "%.0f") · 已用 \(Int(snap.usedRatio * 100))%").font(.caption2)
                }
            case .systemMedium:
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("✦ 清账 Ultra").font(.caption2.bold()).foregroundStyle(.indigo)
                        Text("今日支出").font(.caption2).foregroundStyle(.secondary)
                        Text("¥\(snap.todaySpend, specifier: "%.2f")")
                            .font(.title2.bold()).monospacedDigit()
                        Text("日安全额 ¥\(snap.dailySafeQuota, specifier: "%.0f")")
                            .font(.caption2.bold()).foregroundStyle(.green)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 6) {
                        Text(snap.remainingBudget >= 0 ? "预算健康" : "已超支")
                            .font(.caption2.bold())
                            .foregroundStyle(snap.remainingBudget >= 0 ? .green : .red)
                        Text("本月结余").font(.caption2).foregroundStyle(.secondary)
                        Text("¥\(snap.remainingBudget, specifier: "%.0f")")
                            .font(.title3.bold()).monospacedDigit()
                        Text("轻点记一笔 ↗").font(.caption2.bold()).foregroundStyle(.indigo)
                    }
                }
            default:
                VStack(alignment: .leading, spacing: 6) {
                    Text("✦ 清账 Ultra").font(.caption2.bold()).foregroundStyle(.indigo)
                    Spacer()
                    Text("今日已花").font(.caption2).foregroundStyle(.secondary)
                    Text("¥\(snap.todaySpend, specifier: "%.1f")")
                        .font(.title3.bold()).monospacedDigit()
                    ProgressView(value: snap.usedRatio).tint(.indigo)
                    Text("安全额 ¥\(snap.dailySafeQuota, specifier: "%.0f")")
                        .font(.caption2.bold()).foregroundStyle(.green)
                }
            }
        }
        .widgetURL(URL(string: "qingzhang://quick-add"))
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct BudgetHomeWidget: Widget {
    let kind: String = "BudgetHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BudgetProvider()) { entry in
            BudgetHomeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("清账 Ultra 预算卡片")
        .description("在 iPhone 桌面与锁屏实时查看今日支出与安全额度，轻点直达记一笔。")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
