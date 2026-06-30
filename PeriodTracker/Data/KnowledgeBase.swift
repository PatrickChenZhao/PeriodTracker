import Foundation

struct KnowledgeArticle: Identifiable, Hashable {
    let id: String
    let title: String
    let category: String
    let summary: String
    let markdown: String
}

enum KnowledgeBase {
    static let disclaimer = "健康内容仅作科普参考，不提供医疗诊断；如出现持续疼痛、异味、发热或异常出血，请及时咨询医生。"

    static let articles: [KnowledgeArticle] = [
        KnowledgeArticle(
            id: "discharge-clear",
            title: "透明白带",
            category: "白带颜色",
            summary: "透明或蛋清样分泌物常见于排卵期附近。",
            markdown: """
            ### 透明白带

            透明、拉丝或蛋清样分泌物，常见于排卵期附近。它通常与雌激素水平变化有关，多数情况下属于正常生理现象。

            若同时出现明显异味、瘙痒、疼痛或发热，应记录症状并考虑咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "discharge-white",
            title: "乳白白带",
            category: "白带颜色",
            summary: "少量乳白色分泌物通常较常见，需结合气味和不适感观察。",
            markdown: """
            ### 乳白白带

            少量乳白色分泌物通常较常见。经期前后、黄体期或压力变化时都可能出现。

            如果呈豆腐渣样并伴随瘙痒、灼热或异味，建议及时咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "discharge-yellow",
            title: "黄色白带",
            category: "白带颜色",
            summary: "黄色分泌物需要结合气味、瘙痒、疼痛等信号观察。",
            markdown: """
            ### 黄色白带

            淡黄色、无明显异味且无不适时，可能与氧化或少量经血混合有关。

            如果黄色明显、伴随异味、瘙痒、尿痛或下腹痛，应尽快咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "discharge-green",
            title: "绿色白带",
            category: "白带颜色",
            summary: "绿色分泌物通常不是典型生理表现，应关注伴随症状。",
            markdown: """
            ### 绿色白带

            绿色或黄绿色分泌物通常不是典型生理表现。若伴随泡沫样、异味、瘙痒或疼痛，应尽快就医。

            App 只做本地记录和科普提醒，不进行诊断。
            """
        ),
        KnowledgeArticle(
            id: "discharge-brown",
            title: "褐色白带",
            category: "白带颜色",
            summary: "褐色常见于少量陈旧血液，需关注持续时间和出血量。",
            markdown: """
            ### 褐色白带

            褐色分泌物常见于经期前后，可能是少量陈旧血液。若持续时间长、量增多或伴随疼痛，应记录并咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "discharge-bloody",
            title: "血色分泌物",
            category: "白带颜色",
            summary: "少量血色可能与经期相关，非经期出血需要持续观察。",
            markdown: """
            ### 血色分泌物

            经期附近少量血色分泌物较常见。若发生在非经期、持续反复或出血量明显，应咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "discharge-gray",
            title: "灰色白带",
            category: "白带颜色",
            summary: "灰色并伴异味时需特别关注。",
            markdown: """
            ### 灰色白带

            灰色分泌物如果伴随鱼腥味、瘙痒或不适，需要尽快咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "discharge-clumpy",
            title: "豆腐渣样白带",
            category: "白带颜色",
            summary: "豆腐渣样常需关注是否伴随瘙痒、灼热。",
            markdown: """
            ### 豆腐渣样白带

            豆腐渣样分泌物若伴随瘙痒、灼热或疼痛，需要及时咨询医生。请避免自行用药或延误处理。
            """
        ),
        KnowledgeArticle(
            id: "pain-relief",
            title: "痛经缓解",
            category: "经期常识",
            summary: "热敷、休息、补水和轻柔活动可能帮助缓解不适。",
            markdown: """
            ### 痛经缓解

            适度热敷、补水、休息、轻柔拉伸和规律作息，可能帮助缓解轻中度不适。

            若疼痛突然加重、影响生活、伴随发热或异常出血，应及时咨询医生。
            """
        ),
        KnowledgeArticle(
            id: "period-basics",
            title: "经期基础",
            category: "经期常识",
            summary: "周期和行经天数存在个体差异，本 App 仅基于本地记录做趋势预测。",
            markdown: """
            ### 经期基础

            常见周期长度约 21 到 35 天，行经天数因人而异。压力、睡眠、运动、体重变化和疾病都可能影响周期。

            本 App 的预测只使用本机本地记录，不上传、不联网，也不替代医疗建议。
            """
        )
    ]

    static func article(for dischargeColor: DischargeColor) -> KnowledgeArticle? {
        articles.first { $0.id == dischargeColor.knowledgeID }
    }
}
