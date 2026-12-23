import SwiftData
import SwiftUI

struct AddTransactionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let autoRules: [AutoRule]

    @State private var amountText: String = ""
    @State private var txType: TxType = .expense
    @State private var category: String = "餐饮"
    @State private var channel: String = "微信支付"
    @State private var fundingSource: String = "银行卡"
    @State private var ledgerSpace: LedgerSpace = .personal
    @State private var note: String = ""
    @State private var location: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("金额与类型") {
                    Picker("类型", selection: $txType) {
                        ForEach(TxType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text("¥").font(.title2.bold()).foregroundStyle(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.title.bold())
                    }
                }

                Section("分类与渠道分离") {
                    Picker("消费分类", selection: $category) {
                        ForEach(SmartParserEngine.allCategories, id: \.self) { Text($0).tag($0) }
                    }
                    Picker("支付渠道", selection: $channel) {
                        ForEach(["微信支付", "支付宝", "银行卡", "Apple Pay"], id: \.self) { Text($0).tag($0) }
                    }
                    Picker("真实资金来源", selection: $fundingSource) {
                        ForEach(["银行卡", "招商银行卡", "微信零钱", "支付宝余额", "花呗"], id: \.self) { Text($0).tag($0) }
                    }
                    Picker("归属账本", selection: $ledgerSpace) {
                        ForEach(LedgerSpace.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                }

                Section("备注与地点") {
                    TextField("商户名或备注（可选）", text: $note)
                    TextField("消费地点，如：国贸商城（可选）", text: $location)
                }

                Section {
                    Button {
                        saveToCoolingList()
                    } label: {
                        Label("先放进 24 小时消费冷静期（防冲动）", systemImage: "snowflake")
                            .frame(maxWidth: .infinity)
                    }
                    .tint(.cyan)
                }
            }
            .navigationTitle("记一笔")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveRecord() }
                        .disabled((Double(amountText) ?? 0) <= 0)
                }
            }
        }
    }

    private func saveRecord() {
        guard let amt = Double(amountText), amt > 0 else { return }
        let rec = TransactionItem(
            amount: amt,
            type: txType,
            category: category,
            channel: channel,
            fundingSource: fundingSource,
            note: note,
            ledgerSpace: ledgerSpace,
            location: location
        )
        modelContext.insert(rec)
        dismiss()
    }

    private func saveToCoolingList() {
        guard let amt = Double(amountText), amt > 0 else { return }
        let item = CoolingItem(title: note.isEmpty ? category : note, amount: amt, category: category)
        modelContext.insert(item)
        dismiss()
    }
}
