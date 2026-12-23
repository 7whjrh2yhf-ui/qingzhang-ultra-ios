import AppIntents
import Foundation
import SwiftData
import UIKit

/// 原生 iOS 快捷指令动作：配合 iPhone「轻点背面」截屏，后台纯本地 Apple Vision OCR 自动入账！
struct CaptureReceiptIntent: AppIntent {
    static var title: LocalizedStringResource = "清账 Ultra · 识别截屏自动记账"
    static var description = IntentDescription("接收 iPhone 快捷指令传入的付款截图，调用 Apple Vision 本地离线识别金额并自动跨渠道去重入账。")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "付款截图")
    var screenshot: IntentFile

    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let uiImage = UIImage(data: screenshot.data) else {
            return .result(dialog: "未能读取截图图片，请重试。")
        }
        let ocrText = try await VisionOCRService.recognizeText(from: uiImage)
        guard let parsed = SmartParserEngine.parse(text: ocrText) else {
            return .result(dialog: "已识别文字，但未找到有效付款金额。")
        }

        let container = try ModelContainer(for: TransactionItem.self, CoolingItem.self, AutoRule.self)
        let context = ModelContext(container)
        let existing = (try? context.fetch(FetchDescriptor<TransactionItem>())) ?? []

        if let dup = SmartParserEngine.isDuplicateWithin30Minutes(amount: parsed.amount, in: existing) {
            dup.isDedupMerged = true
            try? context.save()
            return .result(dialog: "已拦截重复账单：¥\(String(format: "%.2f", parsed.amount)) 与 30 分钟内记录自动合并。")
        }

        let item = TransactionItem(
            amount: parsed.amount,
            type: .expense,
            category: parsed.category,
            channel: parsed.channel,
            fundingSource: parsed.fundingSource,
            note: "[敲背面OCR] \(parsed.note)"
        )
        context.insert(item)
        try? context.save()

        return .result(dialog: "已自动入账 ¥\(String(format: "%.2f", parsed.amount))（\(parsed.category) · \(parsed.channel)）")
    }
}

struct QingZhangShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CaptureReceiptIntent(),
            phrases: ["用 \(.applicationName) 截屏记账", "清账自动记账"],
            shortTitle: "截屏自动记账",
            systemImageName: "camera.viewfinder"
        )
    }
}
