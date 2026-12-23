import Foundation

struct ParsedReceipt {
    let amount: Double
    let category: String
    let channel: String
    let fundingSource: String
    let note: String
}

enum SmartParserEngine {
    static let allCategories = ["餐饮", "交通", "购物", "日用", "娱乐", "住房", "医疗", "学习", "其他"]

    static func parse(text: String, rules: [AutoRule] = []) -> ParsedReceipt? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // 1. 提取金额（支持 ¥ / RMB / 元 / 外币简单折算）
        var amount: Double? = nil
        let fxMap: [(String, Double)] = [
            ("USD", 7.25), ("\\$", 7.25), ("HKD", 0.93), ("EUR", 7.85), ("JPY", 0.048), ("TWD", 0.225)
        ]
        for (sym, rate) in fxMap {
            if let v = firstMatchNumber(pattern: "(?:\(sym))\\s*(\\d+(?:\\.\\d{1,2})?)", in: trimmed) {
                amount = (v * rate * 100).rounded() / 100
                break
            }
        }
        if amount == nil {
            let patterns = [
                "(?:人民币|RMB|¥|￥)\\s*(\\d+(?:\\.\\d{1,2})?)",
                "(?:支付|付款|消费|支出|扣款)[^\\d]{0,6}(\\d+(?:\\.\\d{1,2})?)",
                "(\\d+(?:\\.\\d{1,2})?)\\s*元",
                "(\\d+(?:\\.\\d{1,2})?)"
            ]
            for p in patterns {
                if let v = firstMatchNumber(pattern: p, in: trimmed), v > 0 {
                    amount = v
                    break
                }
            }
        }
        guard let validAmount = amount, validAmount > 0 else { return nil }

        // 2. 识别支付渠道与真实资金来源
        let channel: String
        if trimmed.contains("微信") { channel = "微信支付" }
        else if trimmed.contains("支付宝") || trimmed.contains("花呗") { channel = "支付宝" }
        else { channel = "银行卡" }

        let fundingSource: String
        if trimmed.contains("零钱") { fundingSource = "微信零钱" }
        else if trimmed.contains("余额宝") || trimmed.contains("支付宝余额") { fundingSource = "支付宝余额" }
        else if trimmed.contains("花呗") { fundingSource = "花呗" }
        else if trimmed.contains("招行") || trimmed.contains("招商") { fundingSource = "招商银行卡" }
        else if trimmed.contains("建行") || trimmed.contains("建设") { fundingSource = "建设银行卡" }
        else { fundingSource = "银行卡" }

        // 3. 规则引擎优先匹配
        var category = guessCategory(from: trimmed)
        var tagSuffix = ""
        for rule in rules where rule.isEnabled && !rule.pattern.isEmpty {
            if let regex = try? NSRegularExpression(pattern: rule.pattern, options: [.caseInsensitive]),
               regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) != nil {
                category = rule.targetCategory
                if !rule.targetTag.isEmpty { tagSuffix = " \(rule.targetTag)" }
                break
            }
        }

        let cleanNote = String(trimmed.prefix(24)) + tagSuffix
        return ParsedReceipt(
            amount: validAmount,
            category: category,
            channel: channel,
            fundingSource: fundingSource,
            note: cleanNote
        )
    }

    static func guessCategory(from text: String) -> String {
        let map: [(String, [String])] = [
            ("餐饮", ["星巴克", "瑞幸", "咖啡", "奶茶", "火锅", "美团", "饿了么", "饭", "面", "餐", "烧烤", "肯德基", "麦当劳"]),
            ("交通", ["滴滴", "高德", "打车", "地铁", "公交", "高铁", "12306", "加油", "停车", "航班"]),
            ("购物", ["淘宝", "京东", "拼多多", "苹果", "Apple", "优衣库", "服饰", "鞋", "商城"]),
            ("日用", ["山姆", "盒马", "超市", "便利店", "7-11", "全家", "罗森", "屈臣氏", "买菜"]),
            ("娱乐", ["电影", "Steam", "游戏", "KTV", "门票", "会员", "网易云", "腾讯视频"]),
            ("住房", ["房租", "水费", "电费", "燃气", "物业", "宽带"]),
            ("医疗", ["医院", "药房", "挂号", "体检", "牙科"]),
            ("学习", ["书", "课程", "考试", "培训", "ChatGPT", "Claude", "Gemini"])
        ]
        for (cat, kws) in map {
            if kws.contains(where: { text.localizedCaseInsensitiveContains($0) }) {
                return cat
            }
        }
        return "其他"
    }

    static func isDuplicateWithin30Minutes(amount: Double, in items: [TransactionItem], now: Date = Date()) -> TransactionItem? {
        items.first { item in
            item.txType == .expense &&
            abs(item.amount - amount) < 0.001 &&
            abs(now.timeIntervalSince(item.createdAt)) <= 1800
        }
    }

    private static func firstMatchNumber(pattern: String, in text: String) -> Double? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges >= 2,
              let range = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return Double(text[range])
    }
}
