import SwiftUI
import UIKit

@Observable
class GameManager {
    // 영구 저장 데이터
    var bestDepth: Int {
        get { UserDefaults.standard.integer(forKey: "bestDepth") }
        set { UserDefaults.standard.set(newValue, forKey: "bestDepth") }
    }
    var totalChips: Int {
        get { UserDefaults.standard.integer(forKey: "totalChips") }
        set { UserDefaults.standard.set(newValue, forKey: "totalChips") }
    }
    var selectedSkinRaw: String {
        get { UserDefaults.standard.string(forKey: "selectedSkin") ?? TableSkin.classicGreen.rawValue }
        set { UserDefaults.standard.set(newValue, forKey: "selectedSkin") }
    }
    var unlockedSkinsRaw: String {
        get { UserDefaults.standard.string(forKey: "unlockedSkins") ?? TableSkin.classicGreen.rawValue }
        set { UserDefaults.standard.set(newValue, forKey: "unlockedSkins") }
    }
    var selectedCardBackRaw: String {
        get { UserDefaults.standard.string(forKey: "selectedCardBack") ?? CardBackSkin.classicNavy.rawValue }
        set { UserDefaults.standard.set(newValue, forKey: "selectedCardBack") }
    }
    var unlockedCardBacksRaw: String {
        get { UserDefaults.standard.string(forKey: "unlockedCardBacks") ?? CardBackSkin.classicNavy.rawValue }
        set { UserDefaults.standard.set(newValue, forKey: "unlockedCardBacks") }
    }
    var unlockedJobsRaw: String {
        get { UserDefaults.standard.string(forKey: "unlockedJobs") ?? JobClass.ordinary.rawValue }
        set { UserDefaults.standard.set(newValue, forKey: "unlockedJobs") }
    }

    // 미션 통계 & 완료 목록 (UserDefaults JSON 저장)
    var stats: [String: Int] = [:]
    var completedMissionIds: Set<String> = []
    var missionToast: String? = nil

    // 화면 & 런 상태
    var screen: GameScreen = .home
    var phase: GamePhase = .playing
    var selectedJob: JobClass = .ordinary

    var depth: Int = 1
    var hearts: Int = 3
    var maxHearts: Int = 3
    var earnedChipsThisRun: Int = 0
    var tookDamageThisRun: Bool = false

    // 연속 추적 카운터
    var blackjackStreak: Int = 0
    var noDamageWinStreak: Int = 0
    var drawStreak: Int = 0
    var bossDamagedThisFight: Bool = false

    var deck: [Card] = []
    var playerHand: [Card] = []
    var dealerHand: [Card] = []
    var showDealerHidden: Bool = false
    var isDoubleDown: Bool = false

    // 유물 & 보스 상태
    var activeRelics: [RelicType] = []
    var relicChoices: [RelicType] = []
    var glassShieldUsedThisFloor: Bool = false
    var knightShieldUsedThisFloor: Bool = false

    // 런당 유물 리롤 시스템 (총 2회, 회당 30칩)
    var relicRerollsRemaining: Int = 2
    let relicRerollCost: Int = 30

    var currentBoss: BossInfo? = nil
    var bossHearts: Int = 0

    var statusMessage: String = ""

    init() {
        loadMissionData()
    }

    // MARK: - 미션 저장/불러오기/체크
    private func loadMissionData() {
        if let data = UserDefaults.standard.data(forKey: "missionStats"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            stats = decoded
        }
        if let ids = UserDefaults.standard.stringArray(forKey: "completedMissionIds") {
            completedMissionIds = Set(ids)
        }
    }

    private func saveMissionData() {
        if let data = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(data, forKey: "missionStats")
        }
        UserDefaults.standard.set(Array(completedMissionIds), forKey: "completedMissionIds")
    }

    func statValue(for key: String) -> Int {
        stats[key] ?? 0
    }

    private func addStat(_ key: String, by amount: Int = 1) {
        stats[key] = (stats[key] ?? 0) + amount
        saveMissionData()
        checkMissions()
    }

    private func setMaxStat(_ key: String, value: Int) {
        if value > (stats[key] ?? 0) {
            stats[key] = value
            saveMissionData()
            checkMissions()
        }
    }

    private func checkMissions() {
        for mission in allMissions {
            guard !completedMissionIds.contains(mission.id) else { continue }
            if statValue(for: mission.statKey) >= mission.targetValue {
                completedMissionIds.insert(mission.id)
                totalChips += mission.rewardChips

                var rewardText = "+\(mission.rewardChips)칩"
                if let cardBack = mission.rewardCardBack {
                    _ = unlockCardBackIfNeeded(cardBack)
                    rewardText = "카드[\(cardBack.name)] + \(mission.rewardChips)칩"
                }

                missionToast = "🏆 \(mission.title) · \(rewardText)"
                haptic(.success)
                saveMissionData()

                let toastText = missionToast
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                    if self.missionToast == toastText {
                        self.missionToast = nil
                    }
                }
            }
        }
    }

    // MARK: - 헬퍼
    var currentSkin: TableSkin {
        TableSkin(rawValue: selectedSkinRaw) ?? .classicGreen
    }

    var currentCardBack: CardBackSkin {
        CardBackSkin(rawValue: selectedCardBackRaw) ?? .classicNavy
    }

    func isSkinUnlocked(_ skin: TableSkin) -> Bool {
        unlockedSkinsRaw.split(separator: ",").map(String.init).contains(skin.rawValue)
    }

    func isCardBackUnlocked(_ skin: CardBackSkin) -> Bool {
        unlockedCardBacksRaw.split(separator: ",").map(String.init).contains(skin.rawValue)
    }

    func isJobUnlocked(_ job: JobClass) -> Bool {
        unlockedJobsRaw.split(separator: ",").map(String.init).contains(job.rawValue)
    }

    func buyOrSelectSkin(_ skin: TableSkin) {
        if isSkinUnlocked(skin) {
            selectedSkinRaw = skin.rawValue
            haptic(.light)
        } else if totalChips >= skin.unlockCost {
            totalChips -= skin.unlockCost
            unlockedSkinsRaw += ",\(skin.rawValue)"
            selectedSkinRaw = skin.rawValue
            haptic(.success)
        }
    }

    func buyOrSelectCardBack(_ skin: CardBackSkin) {
        if isCardBackUnlocked(skin) {
            selectedCardBackRaw = skin.rawValue
            haptic(.light)
        } else if let cost = skin.unlockCost, totalChips >= cost {
            totalChips -= cost
            unlockedCardBacksRaw += ",\(skin.rawValue)"
            selectedCardBackRaw = skin.rawValue
            haptic(.success)
        }
    }

    private func unlockCardBackIfNeeded(_ skin: CardBackSkin) -> Bool {
        guard !isCardBackUnlocked(skin) else { return false }
        unlockedCardBacksRaw += ",\(skin.rawValue)"
        return true
    }

    func buyOrSelectJob(_ job: JobClass) {
        if isJobUnlocked(job) {
            selectedJob = job
            haptic(.light)
        } else if totalChips >= job.unlockCost {
            totalChips -= job.unlockCost
            unlockedJobsRaw += ",\(job.rawValue)"
            selectedJob = job
            haptic(.success)
        }
    }

    // MARK: - 게임 시작 / 라운드 세팅
    func startNewRun() {
        depth = 1
        maxHearts = selectedJob.startHearts
        hearts = maxHearts
        earnedChipsThisRun = 0
        tookDamageThisRun = false
        blackjackStreak = 0
        noDamageWinStreak = 0
        drawStreak = 0
        activeRelics = []
        relicRerollsRemaining = 2
        screen = .playing
        setupFloor()
        haptic(.medium)
    }

    private func setupFloor() {
        glassShieldUsedThisFloor = false
        knightShieldUsedThisFloor = false

        setMaxStat(StatKey.maxDepth, value: depth)
        if selectedJob == .ordinary && depth >= 15 {
            setMaxStat(StatKey.hiddenOrdinaryDepth15, value: 1)
        }
        if selectedJob == .seer && depth >= 10 && !tookDamageThisRun {
            setMaxStat(StatKey.hiddenSeerNoDamage10, value: 1)
        }

        if depth % 5 == 0 {
            bossDamagedThisFight = false
            if depth == 5 {
                currentBoss = BossInfo(name: "안개의 환영술사", maxHearts: 10, gimmick: "안개 장막 · 모든 패 비공개", hideBothCards: true, minWinScore: 0)
            } else if depth == 10 {
                currentBoss = BossInfo(name: "오만의 철왕", maxHearts: 15, gimmick: "왕의 칙령 · 합 18 미만 정지 시 패배", hideBothCards: false, minWinScore: 18)
            } else {
                currentBoss = BossInfo(name: "심연의 군주", maxHearts: 20, gimmick: "심연의 저주 · 패 비공개 + 18 미만 패배", hideBothCards: true, minWinScore: 18)
            }
            bossHearts = currentBoss!.maxHearts
        } else {
            currentBoss = nil
            bossHearts = 0
        }

        dealNewHand()
    }

    func dealNewHand() {
        deck = buildDeck().shuffled()
        playerHand = [deck.removeLast(), deck.removeLast()]
        dealerHand = [deck.removeLast(), deck.removeLast()]
        showDealerHidden = false
        isDoubleDown = false
        phase = .playing
        statusMessage = currentBoss != nil ? "보스전! \(currentBoss!.gimmick)" : "HIT 또는 STAND를 선택하세요"
    }

    private func buildDeck() -> [Card] {
        var newDeck: [Card] = []
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                newDeck.append(Card(suit: suit, rank: rank))
            }
        }
        return newDeck
    }

    // MARK: - 점수 계산
    func calculateScore(for hand: [Card], allowTwinAce: Bool = false) -> Int {
        var total = hand.reduce(0) { $0 + $1.rank.value }
        var aceCount = hand.filter { $0.rank == .ace }.count

        while total > 21 && aceCount > 0 {
            if allowTwinAce && total - 6 <= 21 && total - 6 >= 17 {
                total -= 6
            } else {
                total -= 10
            }
            aceCount -= 1
        }
        return total
    }

    var playerScore: Int {
        calculateScore(for: playerHand, allowTwinAce: activeRelics.contains(.twinAce))
    }

    var dealerScore: Int {
        calculateScore(for: dealerHand)
    }

    var nextCardPreview: Card? {
        guard selectedJob == .seer, phase == .playing, let last = deck.last else { return nil }
        return last
    }

    // MARK: - 플레이어 액션
    func hit() {
        guard phase == .playing else { return }
        if deck.isEmpty { deck = buildDeck().shuffled() }
        playerHand.append(deck.removeLast())
        haptic(.light)

        if playerScore > 21 {
            if activeRelics.contains(.glassShield) && !glassShieldUsedThisFloor {
                glassShieldUsedThisFloor = true
                playerHand.removeLast()
                statusMessage = "유리 방패가 버스트를 막아줬습니다!"
                addStat(StatKey.bustBlocked)
                haptic(.success)
                return
            }
            if selectedJob == .knight && !knightShieldUsedThisFloor {
                knightShieldUsedThisFloor = true
                if Bool.random() {
                    playerHand.removeLast()
                    statusMessage = "수호자 패시브로 버스트를 방어했습니다!"
                    addStat(StatKey.bustBlocked)
                    haptic(.success)
                    return
                }
            }
            addStat(StatKey.totalBusts)
            if depth == 1 {
                setMaxStat(StatKey.hiddenFloor1BustDie, value: 1)
            }
            showDealerHidden = true
            handleRoundLoss(reason: "버스트! (21 초과)")
        }
    }
    
    func doubleDown() {
            guard phase == .playing, playerHand.count == 2 else { return }
            isDoubleDown = true
            haptic(.medium)
            hit()
            if phase == .playing {
                stand()
            }
        }

    func stand() {
        guard phase == .playing else { return }
        showDealerHidden = true

        if let boss = currentBoss, boss.minWinScore > 0, playerScore < boss.minWinScore {
            handleRoundLoss(reason: "\(boss.name) 기믹 발동! (\(boss.minWinScore) 미만 패배)")
            return
        }

        let dealerStandThreshold = activeRelics.contains(.heavyDie) ? 18 : 17
        while dealerScore < dealerStandThreshold {
            if deck.isEmpty { deck = buildDeck().shuffled() }
            dealerHand.append(deck.removeLast())
        }

        if dealerScore > 21 || playerScore > dealerScore {
            handleRoundWin()
        } else if playerScore == dealerScore {
            if activeRelics.contains(.scaleWeight) {
                handleRoundWin(reasonPrefix: "저울의 추! 무승부 → 승리! ")
            } else {
                drawStreak += 1
                addStat(StatKey.totalDraws)
                if drawStreak >= 3 { setMaxStat(StatKey.hiddenDrawStreak3, value: 1) }
                statusMessage = "무승부! 다시 한 판 진행합니다."
                phase = .roundOver
                haptic(.medium)
            }
        } else {
            handleRoundLoss(reason: "딜러 승리 (\(dealerScore) vs \(playerScore))")
        }
    }

    private func handleRoundWin(reasonPrefix: String = "") {
        let isBlackjackEffect = (playerScore == 21) || (activeRelics.contains(.bloodDie) && playerScore == 20)
        var reward = currentBoss != nil ? 40 : 15

        if isBlackjackEffect && selectedJob == .gambler { reward = Int(Double(reward) * 1.5) }
        if isBlackjackEffect && activeRelics.contains(.goldenChip) { reward *= 2 }
        if dealerScore > 21 && activeRelics.contains(.riftHammer) { reward *= 2 }
        if isBlackjackEffect && activeRelics.contains(.leadChip) { reward += 30 }
        if activeRelics.contains(.thiefCoin) {
            let diamondCount = playerHand.filter { $0.suit == .diamonds }.count
            reward += diamondCount * 5
        }
        
        // 더블 다운 승리 시 획득 칩 2배
        if isDoubleDown { reward *= 2 }
        let doubleTag = isDoubleDown ? "[더블 다운!] " : ""

        totalChips += reward
        earnedChipsThisRun += reward
        addStat(StatKey.totalChipsEarned, by: reward)
        haptic(.success)

        // 연속 & 기본 누적 갱신
        drawStreak = 0
        blackjackStreak = isBlackjackEffect ? blackjackStreak + 1 : 0
        noDamageWinStreak += 1

        addStat(StatKey.totalWins)
        addStat(StatKey.jobWins(selectedJob))
        if isBlackjackEffect { addStat(StatKey.totalBlackjacks) }

        var unlockedNotice: [String] = []
        if blackjackStreak >= 3 {
            setMaxStat(StatKey.hiddenBlackjackStreak3, value: 1)
            if unlockCardBackIfNeeded(.oracle21) { unlockedNotice.append("신내림 21") }
        }
        if noDamageWinStreak >= 5 {
            setMaxStat(StatKey.hiddenNoDamageStreak5, value: 1)
            if unlockCardBackIfNeeded(.unblemished) { unlockedNotice.append("백옥의 방패") }
        }

        if let boss = currentBoss {
            var bossDamage = isDoubleDown ? 2 : 1
            if isBlackjackEffect && activeRelics.contains(.herosCrest) {
                bossDamage += 1
            }
            bossHearts = max(0, bossHearts - bossDamage)
            if bossHearts > 0 {
                statusMessage = "\(doubleTag)\(reasonPrefix)보스 타격(-\(bossDamage))! 남은 보스 HP: \(bossHearts) (+\(reward)칩)"
            } else {
                addStat(StatKey.bossKills)
                addStat(StatKey.jobBossKills(selectedJob))
                if hearts == 1 { setMaxStat(StatKey.hiddenLowHeartBoss, value: 1) }
                if activeRelics.isEmpty { setMaxStat(StatKey.hiddenNoRelicBoss, value: 1) }
                if currentCardBack == .gold24k { setMaxStat(StatKey.hiddenGoldSkinBoss, value: 1) }
                if !bossDamagedThisFight {
                    setMaxStat(StatKey.hiddenNoDamageBoss, value: 1)
                    if unlockCardBackIfNeeded(.flawlessCrown) { unlockedNotice.append("무결의 왕관") }
                }
                statusMessage = "\(doubleTag)\(reasonPrefix)\(boss.name) 처치! 대박 보상 +\(reward)칩"
            }
        } else {
            statusMessage = isBlackjackEffect
                ? "\(doubleTag)\(reasonPrefix)블랙잭 승리! +\(reward)칩"
                : "\(doubleTag)\(reasonPrefix)승리! +\(reward)칩"
        }

        if !unlockedNotice.isEmpty {
            statusMessage += "\n🎉 스킨 해금: \(unlockedNotice.joined(separator: ", "))"
        }

        if depth > bestDepth { bestDepth = depth }
        phase = .roundOver
    }

    private func handleRoundLoss(reason: String) {
        let basePenalty = activeRelics.contains(.goldenChip) ? 2 : 1
        let penalty = isDoubleDown ? max(2, basePenalty * 2) : basePenalty
        hearts = max(0, hearts - penalty)
        tookDamageThisRun = true
        blackjackStreak = 0
        noDamageWinStreak = 0
        drawStreak = 0
        if currentBoss != nil { bossDamagedThisFight = true }
        haptic(.error)

        if hearts == 0 {
            statusMessage = "\(reason) · 탐험 종료"
            phase = .gameOver
        } else {
            statusMessage = "\(reason) (하트 -\(penalty))"
            phase = .roundOver
        }
    }

    func nextActionAfterRound() {
        if phase == .gameOver {
            screen = .home
            return
        }

        if let _ = currentBoss, bossHearts > 0 {
            dealNewHand()
            return
        }
        if dealerScore == playerScore && playerScore <= 21 && hearts > 0 && showDealerHidden && !activeRelics.contains(.scaleWeight) {
            dealNewHand()
            return
        }

        if depth % 3 == 0 {
            let candidates = RelicType.allCases.filter { !activeRelics.contains($0) || $0 == .medkit }
            relicChoices = Array(candidates.shuffled().prefix(3))
            phase = .relicSelection
        } else {
            depth += 1
            setupFloor()
        }
    }

    func rerollRelicChoices() {
        guard relicRerollsRemaining > 0 else { return }
        guard totalChips >= relicRerollCost else { return }

        totalChips -= relicRerollCost
        relicRerollsRemaining -= 1

        let candidates = RelicType.allCases.filter { !activeRelics.contains($0) || $0 == .medkit }
        relicChoices = Array(candidates.shuffled().prefix(3))
        haptic(.light)
    }

    func pickRelic(_ relic: RelicType) {
        if relic == .medkit {
            hearts = min(maxHearts + 1, hearts + 1)
        } else if !activeRelics.contains(relic) {
            activeRelics.append(relic)
        }
        addStat(StatKey.totalRelicsPicked)
        haptic(.success)
        depth += 1
        setupFloor()
    }

    // MARK: - 햅틱 진동
    enum HapticType { case light, medium, success, error }
    func haptic(_ type: HapticType) {
        switch type {
        case .light: UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium: UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .success: UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .error: UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }
}
