import Foundation

struct AIPortConfig: Codable {
    var providerName: String = "DeepSeek"
    var endpoint: String = "https://api.deepseek.com/v1/chat/completions"
    var model: String = "deepseek-chat"
    var apiKey: String = ""

    static let presets: [(String, String, String)] = [
        ("DeepSeek", "https://api.deepseek.com/v1/chat/completions", "deepseek-chat"),
        ("Google Gemini", "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions", "gemini-2.5-flash"),
        ("OpenAI", "https://api.openai.com/v1/chat/completions", "gpt-4o-mini"),
        ("通义千问 Qwen", "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions", "qwen-plus")
    ]
}

enum AIAdvisorService {
    static func ask(question: String, summary: String, config: AIPortConfig) async -> String {
        let trimmedKey = config.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty, let url = URL(string: config.endpoint) else {
            return offlineFallback(question: question, summary: summary)
        }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(trimmedKey)", forHTTPHeaderField: "Authorization")

        let payload: [String: Any] = [
            "model": config.model,
            "messages": [
                ["role": "system", "content": "你是清账 Ultra 的私人财务与经济学顾问，请基于用户脱敏账单摘要给出简洁、量化、可执行的中文建议。"],
                ["role": "user", "content": "【我的账单摘要】\n\(summary)\n\n【问题】\n\(question)"]
            ],
            "temperature": 0.4
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let choices = json["choices"] as? [[String: Any]],
               let msg = choices.first?["message"] as? [String: Any],
               let content = msg["content"] as? String {
                return content.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            return "接口返回格式异常，请检查模型名称或 API Key 余额。"
        } catch {
            return "网络请求失败：\(error.localizedDescription)\n\n" + offlineFallback(question: question, summary: summary)
        }
    }

    private static func offlineFallback(question: String, summary: String) -> String {
        """
        【本地离线诊断模式】
        你尚未配置外部 AI Key（可在上方填入 DeepSeek / Gemini / OpenAI Key 解锁大模型深度对话）。

        基于当前本地账单摘要：
        \(summary)

        建议行动：
        1. 将单笔超预算 10% 的非刚需消费先放入「24h 冷静期」；
        2. 保持必需支出 ≤ 50%、储蓄投资 ≥ 20%；
        3. 定期在设置中导出 Beancount / CSV 留存备份。
        """
    }
}
