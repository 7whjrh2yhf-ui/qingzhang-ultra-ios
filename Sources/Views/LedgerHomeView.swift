import PhotosUI
import SwiftData
import SwiftUI

struct LedgerHomeView: View {
    @Environment(\.modelContext) private var modelContext
    let transactions: [TransactionItem]
    let autoRules: [AutoRule]
    let monthlyBudget: Double
    @Binding var showAddSheet: Bool

    @State private var selectedSpace: String = "全部"
    @State private var quickText: String = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var toastMessage: String?

    private var filtered: [TransactionItem] {
        if selectedSpace == "全部" { return transactions }
        return transactions.filter { $0.ledgerSpaceRaw == selectedSpace }
    }

    private var monthExpense: Double {
        let cal = Calendar.current
        return filtered
            .filter { $0.txType == .expense && cal.isDate($0.createdAt, equalTo: Date(), toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }

    private var monthIncome: Double {
        let cal = Calendar.current
        return filtered
            .filter { $0.txType == .income && cal.isDate($0.createdAt, equalTo: Date(), toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // 账本空间切换器
                    Picker("账本空间", selection: $selectedSpace) {
                        Text("全部").tag("全部")
                        ForEach(LedgerSpace.allCases, id: \.rawValue) { sp in
                            Text(sp.rawValue).tag(sp.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)

                    // 黑金液态玻璃总览卡片
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("本月真实总支出（已去重）")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.75))
                            Spacer()
                            Text("共 \(filtered.count) 笔")
                                .font(.caption2.bold())
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(.white.opacity(0.14), in: Capsule())
                                .foregroundStyle(.white)
                        }

                        Text("¥\(monthExpense, specifier: "%.2f")")
                            .font(.system(size: 36, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())

                        HStack(spacing: 16) {
                            Label("收入 ¥\(monthIncome, specifier: "%.0f")", systemImage: "arrow.down.left.circle.fill")
                                .foregroundStyle(.mint)
                            Label("预算余 ¥\(max(0, monthlyBudget - monthExpense), specifier: "%.0f")", systemImage: "shield.checkered")
                                .foregroundStyle(.indigo.opacity(0.95))
                        }
                        .font(.caption.weight(.semibold))

                        ProgressView(value: min(1.0, monthlyBudget > 0 ? monthExpense / monthlyBudget : 0))
                            .tint(.mint)
                    }
                    .padding(20)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.06, green: 0.09, blue: 0.18), Color(red: 0.16, green: 0.14, blue: 0.36)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                    )
                    .shadow(color: .indigo.opacity(0.25), radius: 14, y: 8)

                    // 一句话极速记账 + 离线截图 OCR
                    HStack(spacing: 8) {
                        TextField("一句话记账：星巴克 38.5 微信 招行卡", text: $quickText)
                            .textFieldStyle(.plain)
                            .font(.subheadline)
                            .padding(.horizontal, 12).padding(.vertical, 10)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                            .onSubmit { submitQuickText() }

                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Image(systemName: "camera.viewfinder")
                                .font(.headline)
                                .frame(width: 40, height: 40)
                                .background(Color.indigo.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                        }

                        Button(action: submitQuickText) {
                            Text("入账")
                                .font(.subheadline.bold())
                                .padding(.horizontal, 14).padding(.vertical, 10)
                                .background(Color.indigo, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                        }
                    }

                    if let msg = toastMessage {
                        Text(msg)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(Color.black.opacity(0.82), in: Capsule())
                    }

                    // 账单明细列表
                    if filtered.isEmpty {
                        ContentUnavailableView("暂无账单记录", systemImage: "tray", description: Text("点右上角「+」手动记一笔，或点相机图标选付款截图离线 OCR 入账"))
                            .padding(.top, 24)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(filtered) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Text(item.note.isEmpty ? item.category : item.note)
                                                .font(.subheadline.weight(.semibold))
                                                .lineLimit(1)
                                            if item.isDedupMerged {
                                                Text("已防重")
                                                    .font(.caption2.bold())
                                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                                    .background(Color.mint.opacity(0.2), in: Capsule())
                                                    .foregroundStyle(.teal)
                                            }
                                        }
                                        Text("\(item.category) · \(item.channel) → \(item.fundingSource) · \(item.ledgerSpaceRaw)")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(item.txType == .income ? "+" : "-")¥\(item.amount, specifier: "%.2f")")
                                        .font(.subheadline.bold())
                                        .monospacedDigit()
                                        .foregroundStyle(item.txType == .income ? .green : .primary)
                                }
                                .padding(14)
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                                .contextMenu {
                                    Button(role: .destructive) {
                                        modelContext.delete(item)
                                    } label: {
                                        Label("删除这笔账单", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("清账 Ultra")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }
                }
            }
            .onChange(of: selectedPhoto) { _, newItem in
                guard let newItem else { return }
                Task { await handleScreenshotImport(newItem) }
            }
        }
    }

    private func submitQuickText() {
        guard let parsed = SmartParserEngine.parse(text: quickText, rules: autoRules) else {
            showToast("未识别到有效金额，请重试")
            return
        }
        insertWithDedup(parsed)
        quickText = ""
    }

    private func handleScreenshotImport(_ pickerItem: PhotosPickerItem) async {
        guard let data = try? await pickerItem.loadTransferable(type: Data.self),
              let uiImage = UIImage(data: data) else { return }
        do {
            let text = try await VisionOCRService.recognizeText(from: uiImage)
            if let parsed = SmartParserEngine.parse(text: text, rules: autoRules) {
                insertWithDedup(parsed)
            } else {
                showToast("截图已扫描，未找到有效金额")
            }
        } catch {
            showToast("离线 OCR 识别失败")
        }
    }

    private func insertWithDedup(_ parsed: ParsedReceipt) {
        if let dup = SmartParserEngine.isDuplicateWithin30Minutes(amount: parsed.amount, in: transactions) {
            dup.isDedupMerged = true
            showToast("🛡️ 30分钟内跨渠道防重：已自动合并 ¥\(String(format: "%.2f", parsed.amount))")
            return
        }
        let sp = LedgerSpace(rawValue: selectedSpace) ?? .personal
        let rec = TransactionItem(
            amount: parsed.amount,
            type: .expense,
            category: parsed.category,
            channel: parsed.channel,
            fundingSource: parsed.fundingSource,
            note: parsed.note,
            ledgerSpace: sp
        )
        modelContext.insert(rec)
        showToast("✅ 已入账 ¥\(String(format: "%.2f", parsed.amount))（\(parsed.category)）")
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
            withAnimation { toastMessage = nil }
        }
    }
}
