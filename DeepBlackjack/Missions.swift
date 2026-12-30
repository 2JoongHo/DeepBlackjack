import Foundation

// MARK: - 미션 카테고리
enum MissionCategory: String, CaseIterable {
    case combat = "전투·누적"
    case job = "직업별"
    case style = "플레이·유물"
    case hidden = "히든"
}

// MARK: - 미션 정의
struct Mission: Identifiable {
    let id: String
    let title: String
    let description: String
    let category: MissionCategory
    let statKey: String
    let targetValue: Int
    let rewardChips: Int
    var rewardCardBack: CardBackSkin? = nil // <- var로 변경!
    var isHidden: Bool { category == .hidden }
}

// MARK: - 통계 키 상수 (오타 방지용)
enum StatKey {
    static let totalWins = "total_wins"
    static let totalDraws = "total_draws"
    static let totalBusts = "total_busts"
    static let totalBlackjacks = "total_blackjacks"
    static let bossKills = "boss_kills"
    static let maxDepth = "max_depth"
    static let totalRelicsPicked = "total_relics_picked"
    static let bustBlocked = "bust_blocked"
    static let totalChipsEarned = "total_chips_earned"

    // 직업별 승리 & 보스 격파
    static func jobWins(_ job: JobClass) -> String { "wins_\(job.rawValue)" }
    static func jobBossKills(_ job: JobClass) -> String { "boss_\(job.rawValue)" }

    // 히든 전용 플래그/카운터
    static let hiddenLowHeartBoss = "hidden_low_heart_boss"
    static let hiddenNoDamageBoss = "hidden_no_damage_boss"
    static let hiddenDrawStreak3 = "hidden_draw_streak_3"
    static let hiddenBlackjackStreak3 = "hidden_blackjack_streak_3"
    static let hiddenNoDamageStreak5 = "hidden_no_damage_streak_5"
    static let hiddenFloor1BustDie = "hidden_floor1_bust_die"
    static let hiddenNoRelicBoss = "hidden_no_relic_boss"
    static let hiddenGoldSkinBoss = "hidden_gold_skin_boss"
    static let hiddenOrdinaryDepth15 = "hidden_ordinary_depth_15"
    static let hiddenSeerNoDamage10 = "hidden_seer_no_damage_10"
}

// MARK: - 전체 미션 목록
let allMissions: [Mission] = [
    // 1. 전투·누적 (14개)
    Mission(id: "boss_1", title: "첫 번째 지배자", description: "보스를 1회 격파하세요.", category: .combat, statKey: StatKey.bossKills, targetValue: 1, rewardChips: 50),
    Mission(id: "boss_10", title: "보스 사냥꾼", description: "보스를 총 10회 격파하세요.", category: .combat, statKey: StatKey.bossKills, targetValue: 10, rewardChips: 120),
    Mission(id: "boss_50", title: "심연의 학살자", description: "보스를 총 50회 격파하세요.", category: .combat, statKey: StatKey.bossKills, targetValue: 50, rewardChips: 300),
    Mission(id: "boss_100", title: "보스 100킬", description: "보스를 총 100회 격파하세요.", category: .combat, statKey: StatKey.bossKills, targetValue: 100, rewardChips: 800),

    Mission(id: "win_10", title: "워밍업", description: "총 10회 승리하세요.", category: .combat, statKey: StatKey.totalWins, targetValue: 10, rewardChips: 40),
    Mission(id: "win_50", title: "단골 승부사", description: "총 50회 승리하세요.", category: .combat, statKey: StatKey.totalWins, targetValue: 50, rewardChips: 100),
    Mission(id: "win_100", title: "백전노장", description: "총 100회 승리하세요.", category: .combat, statKey: StatKey.totalWins, targetValue: 100, rewardChips: 250),

    Mission(id: "draw_5", title: "팽팽한 승부", description: "무승부를 총 5회 기록하세요.", category: .combat, statKey: StatKey.totalDraws, targetValue: 5, rewardChips: 40),
    Mission(id: "draw_20", title: "비김의 미학", description: "무승부를 총 20회 기록하세요.", category: .combat, statKey: StatKey.totalDraws, targetValue: 20, rewardChips: 120),
    Mission(id: "draw_100", title: "무승부의 제왕", description: "무승부를 총 100회 기록하세요.", category: .combat, statKey: StatKey.totalDraws, targetValue: 100, rewardChips: 700),

    Mission(id: "bj_5", title: "손맛이 좋군", description: "블랙잭(21)을 5회 달성하세요.", category: .combat, statKey: StatKey.totalBlackjacks, targetValue: 5, rewardChips: 60),
    Mission(id: "bj_30", title: "21의 마술사", description: "블랙잭(21)을 30회 달성하세요.", category: .combat, statKey: StatKey.totalBlackjacks, targetValue: 30, rewardChips: 200),

    Mission(id: "depth_10", title: "지하철 10정거장", description: "최고 10층에 도달하세요.", category: .combat, statKey: StatKey.maxDepth, targetValue: 10, rewardChips: 100),
    Mission(id: "depth_20", title: "심연 탐험가", description: "최고 20층에 도달하세요.", category: .combat, statKey: StatKey.maxDepth, targetValue: 20, rewardChips: 300),

    // 2. 직업별 (8개 - 판타지 톤)
    Mission(id: "ord_win_30", title: "길 위의 선구자", description: "방랑자로 30회 승리하세요.", category: .job, statKey: StatKey.jobWins(.ordinary), targetValue: 30, rewardChips: 150),
    Mission(id: "ord_boss_10", title: "무명인의 기적", description: "방랑자로 보스를 10회 격파하세요.", category: .job, statKey: StatKey.jobBossKills(.ordinary), targetValue: 10, rewardChips: 400),

    Mission(id: "gam_win_30", title: "황금의 연성", description: "연금술사로 30회 승리하세요.", category: .job, statKey: StatKey.jobWins(.gambler), targetValue: 30, rewardChips: 150),
    Mission(id: "gam_boss_10", title: "현자의 돌", description: "연금술사로 보스를 10회 격파하세요.", category: .job, statKey: StatKey.jobBossKills(.gambler), targetValue: 10, rewardChips: 400),

    Mission(id: "kni_win_30", title: "불굴의 성벽", description: "수호자로 30회 승리하세요.", category: .job, statKey: StatKey.jobWins(.knight), targetValue: 30, rewardChips: 150),
    Mission(id: "kni_boss_10", title: "심연의 방패", description: "수호자로 보스를 10회 격파하세요.", category: .job, statKey: StatKey.jobBossKills(.knight), targetValue: 10, rewardChips: 400),

    Mission(id: "see_win_30", title: "운명의 관찰자", description: "예지자로 30회 승리하세요.", category: .job, statKey: StatKey.jobWins(.seer), targetValue: 30, rewardChips: 150),
    Mission(id: "see_boss_10", title: "별자리의 기록자", description: "예지자로 보스를 10회 격파하세요.", category: .job, statKey: StatKey.jobBossKills(.seer), targetValue: 10, rewardChips: 400),

    // 3. 플레이·유물 (4개)
    Mission(id: "relic_5", title: "수집의 시작", description: "유물을 총 5회 선택하세요.", category: .style, statKey: StatKey.totalRelicsPicked, targetValue: 5, rewardChips: 50),
    Mission(id: "relic_30", title: "유물 애호가", description: "유물을 총 30회 선택하세요.", category: .style, statKey: StatKey.totalRelicsPicked, targetValue: 30, rewardChips: 180),
    Mission(id: "block_10", title: "위기 탈출 넘버원", description: "유물·패시브로 버스트를 10회 방어하세요.", category: .style, statKey: StatKey.bustBlocked, targetValue: 10, rewardChips: 200),
    Mission(id: "bust_30", title: "욕심은 금물", description: "버스트(21 초과)를 30회 경험하세요.", category: .style, statKey: StatKey.totalBusts, targetValue: 30, rewardChips: 80),

    // 4. 히든 미션 (10개 - 전용 카드 뒷면 보상)
    Mission(id: "hid_low_hp_boss", title: "한 끗 차이", description: "하트 1개만 남기고 보스를 격파하세요.", category: .hidden, statKey: StatKey.hiddenLowHeartBoss, targetValue: 1, rewardChips: 100, rewardCardBack: .razorEdge),
    Mission(id: "hid_nodmg_boss", title: "완벽한 승리", description: "체력을 잃지 않고 보스를 격파하세요.", category: .hidden, statKey: StatKey.hiddenNoDamageBoss, targetValue: 1, rewardChips: 100, rewardCardBack: .flawlessCrown),
    Mission(id: "hid_draw_3", title: "도플갱어", description: "3연속 무승부를 기록하세요.", category: .hidden, statKey: StatKey.hiddenDrawStreak3, targetValue: 1, rewardChips: 100, rewardCardBack: .doppelganger),
    Mission(id: "hid_bj_3", title: "신내림", description: "블랙잭(21)을 3연속 달성하세요.", category: .hidden, statKey: StatKey.hiddenBlackjackStreak3, targetValue: 1, rewardChips: 100, rewardCardBack: .oracle21),
    Mission(id: "hid_streak_5", title: "무결점 등반", description: "5판 연속 무피해로 승리하세요.", category: .hidden, statKey: StatKey.hiddenNoDamageStreak5, targetValue: 1, rewardChips: 100, rewardCardBack: .unblemished),
    Mission(id: "hid_floor1_bust", title: "인생 뭐 있나", description: "1층 첫 판에 버스트로 패배하세요.", category: .hidden, statKey: StatKey.hiddenFloor1BustDie, targetValue: 1, rewardChips: 50, rewardCardBack: .yoloFlame),
    Mission(id: "hid_norelic_boss", title: "맨손 격투", description: "유물 0개 상태로 보스를 격파하세요.", category: .hidden, statKey: StatKey.hiddenNoRelicBoss, targetValue: 1, rewardChips: 150, rewardCardBack: .bareKnuckle),
    Mission(id: "hid_gold_boss", title: "황금의 위엄", description: "24K 골드 스킨 착용 후 보스를 격파하세요.", category: .hidden, statKey: StatKey.hiddenGoldSkinBoss, targetValue: 1, rewardChips: 200, rewardCardBack: .imperialGold),
    Mission(id: "hid_ord_15", title: "이름 없는 전설", description: "방랑자로 15층에 도달하세요.", category: .hidden, statKey: StatKey.hiddenOrdinaryDepth15, targetValue: 1, rewardChips: 200, rewardCardBack: .roomLegend),
    Mission(id: "hid_seer_10", title: "흐리지 않는 눈", description: "예지자로 10층까지 무피해로 돌파하세요.", category: .hidden, statKey: StatKey.hiddenSeerNoDamage10, targetValue: 1, rewardChips: 200, rewardCardBack: .clairvoyant)
]
