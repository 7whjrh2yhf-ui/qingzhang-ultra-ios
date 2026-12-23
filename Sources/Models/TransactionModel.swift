import Foundation
import SwiftData

enum TxType: String, CaseIterable, Codable {
    case expense = "支出"
    case income = "收入"
    case transfer = "互转"
}

enum LedgerSpace: String, CaseIterable, Codable {
    case personal = "个人"
    case family = "家庭共享"
    case travelAA = "旅行AA"
}

@Model
final class TransactionItem {
    var id: UUID
    var amount: Double
    var typeRaw: String
    var category: String
    var channel: String       // 支付渠道：微信支付 / 支付宝 / 银行卡
    var fundingSource: String // 真实资金来源：招行卡 / 微信零钱 / 支付宝余额
    var note: String
    var ledgerSpaceRaw: String
    var location: String
    var createdAt: Date
    var isDedupMerged: Bool

    init(
        amount: Double,
        type: TxType = .expense,
        category: String = "餐饮",
        channel: String = "微信支付",
        fundingSource: String = "银行卡",
        note: String = "",
        ledgerSpace: LedgerSpace = .personal,
        location: String = "",
        createdAt: Date = Date(),
        isDedupMerged: Bool = false
    ) {
        self.id = UUID()
        self.amount = amount
        self.typeRaw = type.rawValue
        self.category = category
        self.channel = channel
        self.fundingSource = fundingSource
        self.note = note
        self.ledgerSpaceRaw = ledgerSpace.rawValue
        self.location = location
        self.createdAt = createdAt
        self.isDedupMerged = isDedupMerged
    }

    var txType: TxType {
        TxType(rawValue: typeRaw) ?? .expense
    }

    var ledgerSpace: LedgerSpace {
        LedgerSpace(rawValue: ledgerSpaceRaw) ?? .personal
    }
}

@Model
final class CoolingItem {
    var id: UUID
    var title: String
    var amount: Double
    var category: String
    var createdAt: Date
    var unlockAt: Date

    init(title: String, amount: Double, category: String = "购物", hours: Double = 24) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.category = category
        self.createdAt = Date()
        self.unlockAt = Date().addingTimeInterval(hours * 3600)
    }
}

@Model
final class AutoRule {
    var id: UUID
    var pattern: String
    var targetCategory: String
    var targetTag: String
    var isEnabled: Bool

    init(pattern: String, targetCategory: String, targetTag: String = "", isEnabled: Bool = true) {
        self.id = UUID()
        self.pattern = pattern
        self.targetCategory = targetCategory
        self.targetTag = targetTag
        self.isEnabled = isEnabled
    }
}
