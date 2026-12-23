import ActivityKit
import SwiftUI

struct AIAndSettingsView: View {
    let transactions: [TransactionItem]
    @Binding var monthlyBudget: Double
    @Binding var themeMode: String
    let coolingSavedTotal: Double

    @AppStorage("qz_ai_endpoint") private var aiEndpoint: String = "https://api.deepseek.com/v1/chat/completions"
    @AppStorage("qz_ai_model") private var aiModel: String = "deepseek-chat"
    @AppStorage("qz_ai_key") private var aiKey: String = ""

    @State private var question: String = "分析我最近消费结构，给 3 条能省 15% 的建议"
    @State private var aiReply: String = "点击下方按钮即可获取财务诊断（不填 Key 也可体验本地离线诊断）。"
    @State private var isAsking: Bool = false
    @State private var liveActivityStatus: String = "未开启"

    var body: some View {
        NavigationStack {
            Form {
                Section("✨ BYOK AI 财务顾问") {
                    Picker("快捷预设", selection: $aiEndpoint) {
                        ForEach(AIPortConfig.presets, id: \.1) { preset in
                            Text(preset.0).tag(preset.1)
                        }
                    }
                    TextField("模型名称（如 deepseek-chat / gemini-2.5-flash）", text: $aiModel)
                    SecureField("API Key（仅存本机）", text: $aiKey)
                    TextField("向 AI 提问", text: $question)
                    Button {
                        Task { await runAI() }
                    } label: {
                        HStack {
                            if isAsking { ProgressView() }
                            Text(isAsking ? "分析中..." : "发送给 AI 财务顾问")
                        }
                    }
                    Text(aiReply).font(.caption).foregroundStyle(.secondary)
                }

                Section("🏝️ iPhone 原生灵动岛实况") {
                    Button("开启 / 刷新灵动岛预算监控") {
                        startOrUpdateDynamicIsland()
                    }
                    Text("当前状态：\(liveActivityStatus)").font(.caption).foregroundStyle(.secondary)
                }

                Section("🎨 外观与预算") {
                    Picker("昼夜主题", selection: $themeMode) {
                        Text("跟随系统").tag("system")
                        Text("陶瓷白天").tag("light")
                        Text("黑金暗夜").tag("dark")
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text("月度预算（元）")
                        Spacer()
                        TextField("5000", value: $monthlyBudget, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("📦 导出纯文本复式账本（Beancount）") {
                    ShareLink(item: buildBeancountText()) {
                        Label("分享 / 导出 .beancount 文件", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .navigationTitle("AI 与设置")
        }
    }

    private func runAI() async {
        isAsking = true
        let total = transactions.filter { $0.txType == .expense }.reduce(0) { $0 + $1.amount }
        let summary = "总支出 ¥\(String(format: "%.2f", total))，月预算 ¥\(Int(monthlyBudget))，冷静期已省 ¥\(Int(coolingSavedTotal))，共 \(transactions.count) 笔。"
        let cfg = AIPortConfig(endpoint: aiEndpoint, model: aiModel, apiKey: aiKey)
        aiReply = await AIAdvisorService.ask(question: question, summary: summary, config: cfg)
        isAsking = false
    }

    private func startOrUpdateDynamicIsland() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            liveActivityStatus = "请在 iPhone 设置中开启「实时活动」权限"
            return
        }
        let snap = WidgetSnapshotStore.load()
        let state = BudgetLiveActivityAttributes.ContentState(
            todaySpend: snap.todaySpend,
            dailySafeQuota: snap.dailySafeQuota,
            usedPercent: Int(snap.usedRatio * 100),
            statusText: snap.remainingBudget >= 0 ? "预算健康" : "已超支"
        )
        let attr = BudgetLiveActivityAttributes(monthTitle: "清账 Ultra")
        do {
            _ = try Activity.request(attributes: attr, content: .init(state: state, staleDate: nil))
            liveActivityStatus = "✅ 灵动岛实况已启动"
        } catch {
            liveActivityStatus = "启动失败：\(error.localizedDescription)"
        }
    }

    private func buildBeancountText() -> String {
        var lines = ["; 清账 Ultra iOS 原生版导出 Beancount", "option \"operating_currency\" \"CNY\"", ""]
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        for tx in transactions {
            lines.append("\(fmt.string(from: tx.createdAt)) * \"\(tx.note.isEmpty ? tx.category : tx.note)\"")
            lines.append("  Expenses:\(tx.category)  +\(String(format: "%.2f", tx.amount)) CNY")
            lines.append("  Assets:\(tx.channel)  -\(String(format: "%.2f", tx.amount)) CNY")
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }
}
