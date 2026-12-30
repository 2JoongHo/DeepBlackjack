import SwiftUI

// MARK: - 카드 모델
enum Suit: String, CaseIterable {
    case spades = "♠"
    case hearts = "♥"
    case diamonds = "♦"
    case clubs = "♣"

    var color: Color {
        switch self {
        case .hearts, .diamonds: return .red
        case .spades, .clubs: return .black
        }
    }
}

enum Rank: Int, CaseIterable {
    case two = 2, three, four, five, six, seven, eight, nine, ten
    case jack = 11, queen = 12, king = 13, ace = 14

    var label: String {
        switch self {
        case .jack: return "J"
        case .queen: return "Q"
        case .king: return "K"
        case .ace: return "A"
        default: return "\(rawValue)"
        }
    }

    var value: Int {
        switch self {
        case .jack, .queen, .king: return 10
        case .ace: return 11
        default: return rawValue
        }
    }
}

struct Card: Identifiable, Equatable {
    let id = UUID()
    let suit: Suit
    let rank: Rank
}

// MARK: - 게임 진행 상태
enum GameScreen {
    case home
    case playing
    case shop
    case missions
}

enum GamePhase {
    case playing
    case roundOver
    case relicSelection
    case gameOver
}

// MARK: - 직업 클래스 (판타지 톤 통일)
enum JobClass: String, CaseIterable, Identifiable {
    case ordinary   // 방랑자
    case gambler    // 연금술사
    case knight     // 수호자
    case seer       // 예지자

    var id: String { rawValue }

    var name: String {
        switch self {
        case .ordinary: return "방랑자"
        case .gambler: return "연금술사"
        case .knight: return "수호자"
        case .seer: return "예지자"
        }
    }

    var description: String {
        switch self {
        case .ordinary: return "특수 능력 없음 · 기본에 충실한 정통파"
        case .gambler: return "21 달성 시 획득 칩 +50%"
        case .knight: return "매 층 첫 버스트 50% 확률로 방어"
        case .seer: return "다음에 뽑을 카드 1장 미리보기"
        }
    }

    var icon: String {
        switch self {
        case .ordinary: return "figure.walk"
        case .gambler: return "flask.fill"
        case .knight: return "shield.fill"
        case .seer: return "eye.fill"
        }
    }
    
    var unlockCost: Int {
            switch self {
            case .ordinary: return 0
            case .gambler: return 100
            case .knight: return 150
            case .seer: return 200
            }
        }

        var startHearts: Int {
            switch self {
            case .ordinary: return 3
            case .gambler: return 3
            case .knight: return 4
            case .seer: return 3
            }
        }
}

// MARK: - 유물 (3층마다 3택)
enum RelicType: String, CaseIterable, Identifiable, Codable {
    case glassShield      // 유리 방패
    case medkit           // 구급키트
    case heavyDie         // 무거운 주사위
    case twinAce          // 쌍둥이 에이스
    case goldenChip       // 황금 칩
    case scaleWeight      // 저울의 추
    case bloodDie         // 피의 주사위
    case herosCrest       // 용사의 문장
    case riftHammer       // 균열의 망치
    case leadChip         // 납 칩
    case thiefCoin        // 도둑의 동전

    var id: String { rawValue }

    var name: String {
        switch self {
        case .glassShield: return "유리 방패"
        case .medkit: return "구급키트"
        case .heavyDie: return "무거운 주사위"
        case .twinAce: return "쌍둥이 에이스"
        case .goldenChip: return "황금 칩"
        case .scaleWeight: return "저울의 추"
        case .bloodDie: return "피의 주사위"
        case .herosCrest: return "용사의 문장"
        case .riftHammer: return "균열의 망치"
        case .leadChip: return "납 칩"
        case .thiefCoin: return "도둑의 동전"
        }
    }

    var icon: String {
        switch self {
        case .glassShield: return "shield.lefthalf.filled"
        case .medkit: return "cross.case.fill"
        case .heavyDie: return "cube.fill"
        case .twinAce: return "sparkles"
        case .goldenChip: return "dollarsign.circle.fill"
        case .scaleWeight: return "scalemass.fill"
        case .bloodDie: return "die.face.6.fill"
        case .herosCrest: return "shield.checkered"
        case .riftHammer: return "hammer.fill"
        case .leadChip: return "circle.grid.2x1.fill"
        case .thiefCoin: return "diamond.fill"
        }
    }

    var description: String {
        switch self {
        case .glassShield: return "층마다 1회 버스트 무효화"
        case .medkit: return "즉시 하트 +1 회복"
        case .heavyDie: return "딜러가 18 이상일 때만 스탠드"
        case .twinAce: return "버스트 위기 시 A를 5로도 계산"
        case .goldenChip: return "21 승리 시 칩 2배 (패배 시 하트-1 추가)"
        case .scaleWeight: return "무승부(Draw) 시 플레이어의 승리로 판정합니다."
        case .bloodDie: return "20으로 승리해도 블랙잭(21)과 같은 보상/효과를 받습니다."
        case .herosCrest: return "블랙잭(21)으로 보스 타격 시 보스 HP가 2칸 감소합니다."
        case .riftHammer: return "딜러가 버스트(21 초과)로 패배 시 획득 칩이 2배가 됩니다."
        case .leadChip: return "블랙잭(21) 승리 시 칩 +30 (페널티 없음)."
        case .thiefCoin: return "보유한 다이아(♦) 카드 1장당 승리 칩 +5."
        }
    }
}

// MARK: - 보스 정보 (5/10/15층 등)
struct BossInfo {
    let name: String
    let maxHearts: Int
    let gimmick: String
    let hideBothCards: Bool
    let minWinScore: Int // 0이면 제한 없음
}

// MARK: - 테이블 스킨
enum TableSkin: String, CaseIterable, Identifiable {
    case classicGreen
    case deepSea
    case neonNight
    case royalGold

    var id: String { rawValue }

    var name: String {
        switch self {
        case .classicGreen: return "클래식 그린"
        case .deepSea: return "딥 씨 블루"
        case .neonNight: return "네온 나이트"
        case .royalGold: return "로얄 골드"
        }
    }

    var unlockCost: Int {
        switch self {
        case .classicGreen: return 0
        case .deepSea: return 100
        case .neonNight: return 200
        case .royalGold: return 350
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .classicGreen: return [Color(red: 0.05, green: 0.25, blue: 0.16), Color(red: 0.02, green: 0.12, blue: 0.08)]
        case .deepSea: return [Color(red: 0.05, green: 0.18, blue: 0.34), Color(red: 0.02, green: 0.07, blue: 0.15)]
        case .neonNight: return [Color(red: 0.16, green: 0.06, blue: 0.28), Color(red: 0.05, green: 0.02, blue: 0.10)]
        case .royalGold: return [Color(red: 0.28, green: 0.20, blue: 0.06), Color(red: 0.10, green: 0.07, blue: 0.02)]
        }
    }
}

// MARK: - 카드 뒷면 스킨 (칩 구매 + 24K 금칠 + 히든 미션 전용 10종)
enum CardBackSkin: String, CaseIterable, Identifiable {
    // 기본 & 상점 구매
    case classicNavy
    case crimsonVelvet
    case emeraldPattern
    case gold24k

    // 히든 미션 전용 10종
    case razorEdge       // 한 끗 차이 (하트 1개 보스 격파)
    case flawlessCrown   // 완벽한 승리 (무피해 보스 격파)
    case doppelganger    // 도플갱어 (3연속 무승부)
    case oracle21        // 신내림 (블랙잭 3연속)
    case unblemished     // 무결점 등반 (5판 연속 무피해)
    case yoloFlame       // 인생 뭐 있나 (1층 버스트 패배)
    case bareKnuckle     // 맨손 격투 (유물 0개 보스 격파)
    case imperialGold    // 황금의 위엄 (24K 골드 끼고 보스 격파)
    case roomLegend      // 방구석의 전설 (일반인으로 15층)
    case clairvoyant     // 천리안 (점술가로 10층 무피해)

    var id: String { rawValue }

    var name: String {
        switch self {
        case .classicNavy: return "클래식 네이비"
        case .crimsonVelvet: return "크림슨 벨벳"
        case .emeraldPattern: return "에메랄드 문양"
        case .gold24k: return "24K 골드 에디션"
        case .razorEdge: return "한 끗의 칼날"
        case .flawlessCrown: return "무결의 왕관"
        case .doppelganger: return "거울의 도플갱어"
        case .oracle21: return "신내림 21"
        case .unblemished: return "백옥의 방패"
        case .yoloFlame: return "불꽃의 파산"
        case .bareKnuckle: return "강철 맨손"
        case .imperialGold: return "황제의 금인"
        case .roomLegend: return "떠돌이의 증표" // 기존: "방구석의 전설"
        case .clairvoyant: return "천리안의 눈"
        }
    }

    var unlockCost: Int? {
        switch self {
        case .classicNavy: return 0
        case .crimsonVelvet: return 100
        case .emeraldPattern: return 180
        case .gold24k: return 1000
        default: return nil // 히든 미션 전용
        }
    }

    var achievementText: String? {
        switch self {
        case .razorEdge: return "히든: 한 끗 차이"
        case .flawlessCrown: return "히든: 완벽한 승리"
        case .doppelganger: return "히든: 도플갱어"
        case .oracle21: return "히든: 신내림"
        case .unblemished: return "히든: 무결점 등반"
        case .yoloFlame: return "히든: 인생 뭐 있나"
        case .bareKnuckle: return "히든: 맨손 격투"
        case .imperialGold: return "히든: 황금의 위엄"
        case .roomLegend: return "히든: 이름 없는 전설" // achievementText
        case .clairvoyant: return "히든: 천리안"
        default: return nil
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .classicNavy: return [Color(red: 0.14, green: 0.22, blue: 0.36), Color(red: 0.08, green: 0.12, blue: 0.22)]
        case .crimsonVelvet: return [Color(red: 0.52, green: 0.10, blue: 0.15), Color(red: 0.28, green: 0.04, blue: 0.08)]
        case .emeraldPattern: return [Color(red: 0.08, green: 0.42, blue: 0.26), Color(red: 0.03, green: 0.20, blue: 0.13)]
        case .gold24k: return [Color(red: 0.98, green: 0.84, blue: 0.30), Color(red: 0.72, green: 0.50, blue: 0.08)]

        case .razorEdge: return [Color(red: 0.65, green: 0.08, blue: 0.12), Color(red: 0.10, green: 0.02, blue: 0.04)]
        case .flawlessCrown: return [Color(red: 0.95, green: 0.95, blue: 1.00), Color(red: 0.62, green: 0.72, blue: 0.88)]
        case .doppelganger: return [Color(red: 0.38, green: 0.42, blue: 0.48), Color(red: 0.14, green: 0.16, blue: 0.20)]
        case .oracle21: return [Color(red: 0.26, green: 0.08, blue: 0.45), Color(red: 0.06, green: 0.02, blue: 0.14)]
        case .unblemished: return [Color(red: 0.16, green: 0.52, blue: 0.68), Color(red: 0.06, green: 0.22, blue: 0.36)]
        case .yoloFlame: return [Color(red: 0.92, green: 0.36, blue: 0.08), Color(red: 0.35, green: 0.06, blue: 0.02)]
        case .bareKnuckle: return [Color(red: 0.36, green: 0.32, blue: 0.28), Color(red: 0.14, green: 0.12, blue: 0.10)]
        case .imperialGold: return [Color(red: 1.00, green: 0.78, blue: 0.18), Color(red: 0.45, green: 0.20, blue: 0.02)]
        case .roomLegend: return [Color(red: 0.14, green: 0.18, blue: 0.28), Color(red: 0.06, green: 0.08, blue: 0.14)]
        case .clairvoyant: return [Color(red: 0.08, green: 0.38, blue: 0.48), Color(red: 0.02, green: 0.12, blue: 0.20)]
        }
    }

    var borderColor: Color {
        switch self {
        case .gold24k, .imperialGold: return .white
        case .razorEdge: return .red
        case .flawlessCrown: return .yellow
        case .doppelganger: return .mint
        case .oracle21: return .yellow
        case .unblemished: return .cyan
        case .yoloFlame: return .orange
        case .bareKnuckle: return .gray
        case .roomLegend: return .green
        case .clairvoyant: return .cyan
        default: return .white.opacity(0.35)
        }
    }

    var emblemIcon: String {
        switch self {
        case .classicNavy: return "suit.spade.fill"
        case .crimsonVelvet: return "suit.heart.fill"
        case .emeraldPattern: return "suit.diamond.fill"
        case .gold24k: return "crown.fill"
        case .razorEdge: return "heart.slash.fill"
        case .flawlessCrown: return "crown.fill"
        case .doppelganger: return "arrow.left.and.right"
        case .oracle21: return "21.square.fill"
        case .unblemished: return "shield.checkered"
        case .yoloFlame: return "flame.fill"
        case .bareKnuckle: return "hand.raised.fill"
        case .imperialGold: return "laurel.leading"
        case .roomLegend: return "house.lodge.fill"
        case .clairvoyant: return "eye.circle.fill"
        }
    }
}
