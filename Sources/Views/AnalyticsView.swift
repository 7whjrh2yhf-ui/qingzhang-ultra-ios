import Charts
import SwiftUI

struct AnalyticsView: View {
    let transactions: [TransactionItem]
    let monthlyBudget: Double
    let coolingSavedTotal: Double

    private var expenses: [TransactionItem] {
        transactions.filter { $0.txType == .expense }
    }

    private var categorySlices: [(String, Double)] {
        Dictionary(grouping: expenses, by: \.category)
            .map { ($0.key, $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.1 > $1.1 }
    }

    private var totalSpend: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private var projectedMonthSpend: Double {
        let cal = Calendar.current
        let now = Date()
        let elapsed = max(1, cal.component(.day, from: now))
        let totalDays = cal.range(of: .day, in: .month, for: now)?.count ?? 30
        let monthSpend = expenses
            .filter { cal.isDate($0.createdAt, equalTo: now, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
        return (monthSpend / Double(elapsed)) * Double(totalDays)
    }

    private var fireTarget: Double {
        max(totalSpend, 3000) * 12 * 25
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Swift Charts 原生分类占比图
                    VStack(alignment: .leading, spacing: 10) {
                        Text("消费结构分布（Swift Charts）")
                            .font(.headline)
                        if categorySlices.isEmpty {
                            Text("记一笔后即可查看原生交互图表")
                                .font(.caption).foregroundStyle(.secondary)
                        } else {
                            Chart(categorySlices, id: \.0) { slice in
                                BarMark(
                                    x: .value("金额", slice.1),
                                    y: .value("分类", slice.0)
                                )
                                .foregroundStyle(.indigo.gradient)
                                .cornerRadius(6)
                            }
                            .frame(height: 210)
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))

                    // 金融学与现金流预测卡
                    VStack(alignment: .leading, spacing: 10) {
                        Text("🔮 月末现金流预测 & FIRE 4% 目标")
                            .font(.headline)
                        HStack {
                            metricBox(title: "预测月末支出", value: "¥\(Int(projectedMonthSpend))", color: .indigo)
                            metricBox(title: "4% FIRE 目标", value: "¥\(Int(fireTarget / 10000))万", color: .purple)
                            metricBox(title: "冷静期已省", value: "¥\(Int(coolingSavedTotal))", color: .green)
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                }
                .padding()
            }
            .navigationTitle("统计与金融模型")
        }
    }

    private func metricBox(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.caption2).foregroundStyle(.secondary)
            Text(value).font(.headline.bold()).foregroundStyle(color).monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
    }
}
