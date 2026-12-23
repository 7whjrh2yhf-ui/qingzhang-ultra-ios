import SwiftData
import SwiftUI

struct CoolingAndRulesView: View {
    @Environment(\.modelContext) private var modelContext
    let coolingItems: [CoolingItem]
    let autoRules: [AutoRule]
    @Binding var coolingSavedTotal: Double

    @State private var newPattern: String = ""
    @State private var newCategory: String = "餐饮"
    @State private var newTag: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section("🧊 24 小时消费冷静清单（累计省下 ¥\(coolingSavedTotal, specifier: "%.2f")）") {
                    if coolingItems.isEmpty {
                        Text("暂无冷静期物品，记账时点击「放进冷静期」即可拦截冲动消费")
                            .font(.caption).foregroundStyle(.secondary)
                    } else {
                        ForEach(coolingItems) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(item.title).font(.subheadline.bold())
                                    Spacer()
                                    Text("¥\(item.amount, specifier: "%.2f")")
                                        .font(.subheadline.bold()).foregroundStyle(.red)
                                }
                                HStack {
                                    Button("🎉 不买了（记为省钱）") {
                                        coolingSavedTotal += item.amount
                                        modelContext.delete(item)
                                    }
                                    .buttonStyle(.borderedProminent).tint(.green).font(.caption)

                                    Button("确认购买入账") {
                                        let rec = TransactionItem(amount: item.amount, category: item.category, note: "[冷静后购入] \(item.title)")
                                        modelContext.insert(rec)
                                        modelContext.delete(item)
                                    }
                                    .buttonStyle(.bordered).font(.caption)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                Section("🧠 正则/关键词自动分类规则引擎") {
                    HStack {
                        TextField("关键词/正则，如：瑞幸|星巴克", text: $newPattern)
                        Picker("", selection: $newCategory) {
                            ForEach(SmartParserEngine.allCategories, id: \.self) { Text($0).tag($0) }
                        }
                        .labelsHidden()
                        Button("添加") {
                            guard !newPattern.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            modelContext.insert(AutoRule(pattern: newPattern, targetCategory: newCategory, targetTag: newTag))
                            newPattern = ""
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    ForEach(autoRules) { rule in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(rule.pattern).font(.caption.monospaced().bold())
                                Text("→ \(rule.targetCategory) \(rule.targetTag)").font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { rule.isEnabled },
                                set: { rule.isEnabled = $0 }
                            )).labelsHidden()
                        }
                    }
                    .onDelete { idxs in
                        idxs.forEach { modelContext.delete(autoRules[$0]) }
                    }
                }
            }
            .navigationTitle("冷静期与规则")
        }
    }
}
