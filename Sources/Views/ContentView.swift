import ActivityKit
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TransactionItem.createdAt, order: .reverse) private var transactions: [TransactionItem]
    @Query(sort: \CoolingItem.createdAt, order: .reverse) private var coolingItems: [CoolingItem]
    @Query private var autoRules: [AutoRule]

    @AppStorage("qz_monthly_budget") private var monthlyBudget: Double = 5000
    @AppStorage("qz_cooling_saved") private var coolingSavedTotal: Double = 0
    @AppStorage("qz_theme_mode") private var themeMode: String = "system"

    @State private var selectedTab: Int = 0
    @State private var showAddSheet: Bool = false

    var body: some View {
        TabView(selection: $selectedTab) {
            LedgerHomeView(
                transactions: transactions,
                autoRules: autoRules,
                monthlyBudget: monthlyBudget,
                showAddSheet: $showAddSheet
            )
            .tabItem { Label("明细", systemImage: "list.bullet.rectangle.portrait") }
            .tag(0)

            AnalyticsView(
                transactions: transactions,
                monthlyBudget: monthlyBudget,
                coolingSavedTotal: coolingSavedTotal
            )
            .tabItem { Label("统计", systemImage: "chart.pie.fill") }
            .tag(1)

            CoolingAndRulesView(
                coolingItems: coolingItems,
                autoRules: autoRules,
                coolingSavedTotal: $coolingSavedTotal
            )
            .tabItem { Label("冷静&规则", systemImage: "snowflake") }
            .tag(2)

            AIAndSettingsView(
                transactions: transactions,
                monthlyBudget: $monthlyBudget,
                themeMode: $themeMode,
                coolingSavedTotal: coolingSavedTotal
            )
            .tabItem { Label("AI与设置", systemImage: "sparkles") }
            .tag(3)
        }
        .preferredColorScheme(themeMode == "dark" ? .dark : (themeMode == "light" ? .light : nil))
        .sheet(isPresented: $showAddSheet) {
            AddTransactionSheet(autoRules: autoRules)
        }
        .onOpenURL { url in
            if url.host == "quick-add" {
                showAddSheet = true
            } else if url.host == "stats" {
                selectedTab = 1
            }
        }
        .onChange(of: transactions.count) { _, _ in
            syncWidgetSnapshot()
        }
        .onAppear {
            seedDefaultRulesIfNeeded()
            syncWidgetSnapshot()
        }
    }

    private func seedDefaultRulesIfNeeded() {
        guard autoRules.isEmpty else { return }
        let defaults = [
            AutoRule(pattern: "星巴克|瑞幸|Manner|喜茶", targetCategory: "餐饮", targetTag: "#咖啡饮品"),
            AutoRule(pattern: "滴滴|高德|地铁|公交", targetCategory: "交通", targetTag: "#通勤"),
            AutoRule(pattern: "山姆|盒马|美团买菜|永辉", targetCategory: "日用", targetTag: "#采购")
        ]
        defaults.forEach { modelContext.insert($0) }
    }

    private func syncWidgetSnapshot() {
        let cal = Calendar.current
        let now = Date()
        let todaySpend = transactions
            .filter { $0.txType == .expense && cal.isDateInToday($0.createdAt) }
            .reduce(0) { $0 + $1.amount }
        let monthRows = transactions
            .filter { $0.txType == .expense && cal.isDate($0.createdAt, equalTo: now, toGranularity: .month) }
        let monthSpend = monthRows.reduce(0) { $0 + $1.amount }

        let range = cal.range(of: .day, in: .month, for: now) ?? 1..<31
        let dayOfMonth = cal.component(.day, from: now)
        let daysLeft = max(1, range.count - dayOfMonth + 1)
        let dailySafe = max(0, (monthlyBudget - monthSpend) / Double(daysLeft))

        let topCat = Dictionary(grouping: monthRows, by: \.category)
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
            .max { $0.value < $1.value }?.key ?? "暂无"

        WidgetSnapshotStore.save(WidgetSnapshot(
            todaySpend: todaySpend,
            monthSpend: monthSpend,
            monthlyBudget: monthlyBudget,
            dailySafeQuota: dailySafe,
            coolingSavedTotal: coolingSavedTotal,
            topCategory: topCat,
            updatedAt: now
        ))
    }
}
