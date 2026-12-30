import SwiftUI

struct ContentView: View {
    @State private var game = GameManager()
    @State private var shopTab: Int = 0 // 0: 테이블, 1: 카드 뒷면
    @State private var missionTab: Int = 0 // 0: 일반, 1: 히든
    @State private var shakeTrigger: CGFloat = 0
    @State private var selectedRelicAnim: RelicType? = nil
    @State private var relicAppear: Bool = false

    var body: some View {
        ZStack {
            let isBossFight = (game.screen == .playing && game.currentBoss != nil)

            LinearGradient(
                colors: isBossFight
                    ? [Color(red: 0.42, green: 0.06, blue: 0.09), Color(red: 0.12, green: 0.02, blue: 0.04)]
                    : game.currentSkin.gradientColors,
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.45), value: isBossFight)
            
            // 홈(대기) 화면에서만 뒤쪽에 트럼프 카드가 날아다니는 효과
            if game.screen == .home {
                FloatingCardsBackground()
            }

            switch game.screen {
            case .home:
                homeView
            case .playing:
                gameView
            case .shop:
                shopView
            case .missions:
                missionView
            }

            // 미션 달성 시 상단 토스트 배너
            if let toast = game.missionToast {
                VStack {
                    Text(toast)
                        .font(.subheadline.bold())
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(.yellow)
                        .clipShape(Capsule())
                        .shadow(radius: 6)
                        .padding(.top, 12)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    // MARK: - 홈 화면 (직업 선택 + 시작)
    private var homeView: some View {
        VStack(spacing: 18) {
            HStack {
                Text("BEST \(game.bestDepth)층")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.15))
                    .clipShape(Capsule())
                Spacer()
                Text("🪙 \(game.totalChips)")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.yellow.opacity(0.25))
                    .clipShape(Capsule())
            }
            .foregroundStyle(.white)

            VStack(spacing: 6) {
                Text("DEEP BLACKJACK")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("지하철 한 손 로그라이크 카드 게임")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }

            // 직업 선택 카드 (스크롤 가능)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    ForEach(JobClass.allCases) { job in
                        let unlocked = game.isJobUnlocked(job)
                        let selected = game.selectedJob == job
                        Button {
                            game.buyOrSelectJob(job)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: job.icon)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(selected ? Color.yellow : Color.white.opacity(0.15))
                                    .foregroundStyle(selected ? .black : .white)
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(job.name)
                                            .font(.headline.bold())
                                        Text("♥ \(job.startHearts)")
                                            .font(.caption.bold())
                                            .foregroundStyle(.red)
                                    }
                                    Text(job.description)
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                Spacer()
                                if !unlocked {
                                    Text("🪙 \(job.unlockCost)")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(.yellow.opacity(0.3))
                                        .clipShape(Capsule())
                                } else if selected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.yellow)
                                }
                            }
                            .padding(14)
                            .foregroundStyle(.white)
                            .background(selected ? Color.white.opacity(0.22) : Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
            }

            VStack(spacing: 12) {
                BigActionButton(title: "탐험 시작", color: .orange) {
                    game.startNewRun()
                }
                HStack(spacing: 12) {
                    BigActionButton(title: "스킨 상점", color: .blue) {
                        game.screen = .shop
                    }
                    BigActionButton(title: "미션 도감", color: .purple) {
                        game.screen = .missions
                    }
                }
            }
        }
        .padding(20)
    }

    // MARK: - 게임 화면
    private var gameView: some View {
        VStack(spacing: 16) {
            // 상단 정보 바
            HStack {
                Button {
                    game.screen = .home
                } label: {
                    Image(systemName: "house.fill")
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Text("DEPTH \(game.depth)")
                    .font(.title3)
                    .fontWeight(.black)
                    .foregroundStyle(game.currentBoss != nil ? .yellow : .white)
                Spacer()
                HStack(spacing: 2) {
                    ForEach(0..<max(game.hearts, 0), id: \.self) { _ in
                        Text("❤️")
                    }
                }
            }

            // 보유 유물 아이콘
            if !game.activeRelics.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(game.activeRelics) { relic in
                            Label(relic.name, systemImage: relic.icon)
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.white.opacity(0.18))
                                .clipShape(Capsule())
                                .foregroundStyle(.white)
                        }
                    }
                }
            }

            Spacer()

            // 딜러 / 보스 영역
            VStack(spacing: 12) {
                if let boss = game.currentBoss {
                    VStack(spacing: 8) {
                        HStack {
                            Label("BOSS", systemImage: "flame.fill")
                                .font(.caption.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(.red)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())

                            Text(boss.name)
                                .font(.title3.bold())
                                .foregroundStyle(.yellow)

                            Spacer()

                            Text("\(game.bossHearts) / \(boss.maxHearts)")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white.opacity(0.9))
                        }

                        // 보스 HP 바
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(.black.opacity(0.45))
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(
                                            colors: [.red, .orange],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * CGFloat(game.bossHearts) / CGFloat(max(boss.maxHearts, 1)))
                                    .animation(.spring(response: 0.35), value: game.bossHearts)
                            }
                        }
                        .frame(height: 12)

                        // 기믹 배지
                        Label(boss.gimmick, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.yellow)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.black.opacity(0.4))
                            .clipShape(Capsule())
                    }
                    .padding(14)
                    .background(.red.opacity(0.18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.red.opacity(0.6), lineWidth: 1.5)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    Text("DEALER \(game.showDealerHidden ? "(\(game.dealerScore))" : "")")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.8))
                }

                HStack(spacing: -12) {
                    ForEach(Array(game.dealerHand.enumerated()), id: \.element.id) { index, card in
                        let hideAll = (game.currentBoss?.hideBothCards == true) && !game.showDealerHidden
                        let hideSecond = (index == 1) && !game.showDealerHidden
                        CardView(card: card, isHidden: hideAll || hideSecond, backSkin: game.currentCardBack)
                    }
                }
            }

            // 상태 메시지
            Text(game.statusMessage)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(.black.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 16))

            // 플레이어 영역
            VStack(spacing: 10) {
                HStack(spacing: -12) {
                    ForEach(game.playerHand) { card in
                        CardView(card: card, backSkin: game.currentCardBack)
                    }
                }
                Text("MY SCORE: \(game.playerScore)")
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                if let next = game.nextCardPreview {
                    Text("점술가 예지: 다음 카드 \(next.suit.rawValue)\(next.rank.label)")
                        .font(.caption.bold())
                        .foregroundStyle(.cyan)
                }
            }

            Spacer()

            // 하단 액션 버튼
            if game.phase == .playing {
                HStack(spacing: 10) {
                    BigActionButton(title: "HIT", color: .green) {
                        game.hit()
                    }
                    BigActionButton(title: "DOUBLE", color: game.playerHand.count == 2 ? .orange : .gray) {
                        game.doubleDown()
                    }
                    .disabled(game.playerHand.count != 2)
                    BigActionButton(title: "STAND", color: .red) {
                        game.stand()
                    }
                }
            } else if game.phase == .roundOver {
                BigActionButton(title: "다음으로", color: .orange) {
                    game.nextActionAfterRound()
                }
            } else if game.phase == .gameOver {
                BigActionButton(title: "DEPTH \(game.depth) 종료 · 홈으로", color: .red) {
                    game.nextActionAfterRound()
                }
            }
        }
        .padding(20)
        .modifier(ShakeEffect(amount: 10, shakesPerUnit: 3, animatableData: shakeTrigger))
        .onChange(of: game.hearts) { oldValue, newValue in
            if newValue < oldValue {
                withAnimation(.default) {
                    shakeTrigger += 1
                }
            }
        }
        .onChange(of: game.bossHearts) { oldValue, newValue in
            if newValue < oldValue {
                withAnimation(.default) {
                    shakeTrigger += 1
                }
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { game.phase == .relicSelection },
            set: { _ in }
        )) {
            relicFullScreenView
        }
    }

    // MARK: - 유물 3택 전체 화면 (이펙트 포함)
        private var relicFullScreenView: some View {
            let canReroll = game.relicRerollsRemaining > 0 && game.totalChips >= game.relicRerollCost

            return ZStack {
                // 다크 판타지 전체 배경
                LinearGradient(
                    colors: [
                        Color(red: 0.14, green: 0.08, blue: 0.06),
                        Color(red: 0.05, green: 0.03, blue: 0.04)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // 상단 은은한 황금 후광
                RadialGradient(
                    colors: [Color.orange.opacity(0.22), Color.clear],
                    center: .top,
                    startRadius: 20,
                    endRadius: 380
                )
                .ignoresSafeArea()

                VStack(spacing: 22) {
                    Spacer(minLength: 10)

                    // 헤더
                    VStack(spacing: 8) {
                        Text("DEPTH \(game.depth) 클리어")
                            .font(.caption.bold())
                            .tracking(2)
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.orange.opacity(0.16))
                            .clipShape(Capsule())

                        Text("유물 선택")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundStyle(.white)

                        Text("운명을 바꿀 힘 하나를 선택하세요")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.7))
                    }

                    // 유물 카드 3장
                    VStack(spacing: 14) {
                        ForEach(Array(game.relicChoices.enumerated()), id: \.element.id) { index, relic in
                            let isSelected = (selectedRelicAnim == relic)

                            Button {
                                guard selectedRelicAnim == nil else { return }
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                                    selectedRelicAnim = relic
                                }
                                game.haptic(.medium)

                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                                    game.pickRelic(relic)
                                    selectedRelicAnim = nil
                                }
                            } label: {
                                HStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: isSelected ? [.yellow, .orange] : [.orange.opacity(0.35), .red.opacity(0.2)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 56, height: 56)

                                        Image(systemName: relic.icon)
                                            .font(.title2.bold())
                                            .foregroundStyle(isSelected ? .black : .yellow)
                                    }

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(relic.name)
                                            .font(.headline.bold())
                                            .foregroundStyle(.white)
                                            .multilineTextAlignment(.leading)

                                        Text(relic.description)
                                            .font(.subheadline)
                                            .foregroundStyle(.white.opacity(0.82))
                                            .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(18)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.white.opacity(isSelected ? 0.16 : 0.08))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            isSelected ? Color.yellow : Color.orange.opacity(0.35),
                                            lineWidth: isSelected ? 2.5 : 1.2
                                        )
                                )
                                .shadow(color: isSelected ? .yellow.opacity(0.45) : .clear, radius: 14)
                                .scaleEffect(isSelected ? 1.04 : (selectedRelicAnim != nil ? 0.95 : 1.0))
                                .opacity(selectedRelicAnim != nil && !isSelected ? 0.45 : 1.0)
                            }
                            .buttonStyle(.plain)
                            .offset(y: relicAppear ? 0 : 28)
                            .opacity(relicAppear ? 1 : 0)
                            .animation(
                                .spring(response: 0.42, dampingFraction: 0.78)
                                .delay(Double(index) * 0.07),
                                value: relicAppear
                            )
                        }
                    }

                    Spacer(minLength: 6)

                    // 리롤 버튼 (게임당 총 2회, 회당 30칩)
                    Button {
                        guard selectedRelicAnim == nil else { return }
                        relicAppear = false
                        game.rerollRelicChoices()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            relicAppear = true
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text("리롤 (🪙 \(game.relicRerollCost))")
                            Text("• \(game.relicRerollsRemaining)/2")
                                .font(.caption.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(.black.opacity(0.25))
                                .clipShape(Capsule())
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(canReroll ? Color.orange : Color.white.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                    .disabled(!canReroll)
                    .padding(.bottom, 12)
                }
                .padding(24)
            }
            .onAppear {
                relicAppear = false
                withAnimation {
                    relicAppear = true
                }
            }
        }

    // MARK: - 스킨 상점 (테이블 / 카드 뒷면 탭)
    private var shopView: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    game.screen = .home
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
                Spacer()
                Text("스킨 상점")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Spacer()
                Text("🪙 \(game.totalChips)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.yellow)
            }

            Picker("상점 탭", selection: $shopTab) {
                Text("테이블 스킨").tag(0)
                Text("카드 뒷면").tag(1)
            }
            .pickerStyle(.segmented)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    if shopTab == 0 {
                        ForEach(TableSkin.allCases) { skin in
                            let unlocked = game.isSkinUnlocked(skin)
                            let selected = game.currentSkin == skin
                            Button {
                                game.buyOrSelectSkin(skin)
                            } label: {
                                HStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(LinearGradient(colors: skin.gradientColors, startPoint: .top, endPoint: .bottom))
                                        .frame(width: 56, height: 40)
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.5)))
                                    Text(skin.name)
                                        .font(.headline.bold())
                                        .foregroundStyle(.white)
                                    Spacer()
                                    if selected {
                                        Text("적용 중")
                                            .font(.caption.bold())
                                            .foregroundStyle(.yellow)
                                    } else if unlocked {
                                        Text("선택")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white.opacity(0.8))
                                    } else {
                                        Text("🪙 \(skin.unlockCost)")
                                            .font(.caption.bold())
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(.yellow.opacity(0.3))
                                            .clipShape(Capsule())
                                            .foregroundStyle(.white)
                                    }
                                }
                                .padding()
                                .background(.white.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }
                    } else {
                        ForEach(CardBackSkin.allCases) { skin in
                            let unlocked = game.isCardBackUnlocked(skin)
                            let selected = game.currentCardBack == skin
                            Button {
                                game.buyOrSelectCardBack(skin)
                            } label: {
                                HStack(spacing: 14) {
                                    CardView(card: nil, isHidden: true, backSkin: skin)
                                        .scaleEffect(0.58)
                                        .frame(width: 44, height: 60)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(skin.name)
                                            .font(.headline.bold())
                                            .foregroundStyle(skin == .gold24k ? .yellow : .white)
                                        if let ach = skin.achievementText {
                                            Text("업적: \(ach)")
                                                .font(.caption)
                                                .foregroundStyle(.white.opacity(0.75))
                                        }
                                    }
                                    Spacer()
                                    if selected {
                                        Text("적용 중")
                                            .font(.caption.bold())
                                            .foregroundStyle(.yellow)
                                    } else if unlocked {
                                        Text("선택")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white.opacity(0.8))
                                    } else if let cost = skin.unlockCost {
                                        Text("🪙 \(cost)")
                                            .font(.caption.bold())
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(skin == .gold24k ? Color.yellow.opacity(0.45) : Color.yellow.opacity(0.3))
                                            .clipShape(Capsule())
                                            .foregroundStyle(.white)
                                    } else {
                                        Image(systemName: "lock.fill")
                                            .foregroundStyle(.white.opacity(0.6))
                                    }
                                }
                                .padding(12)
                                .background(skin == .gold24k ? Color.yellow.opacity(0.14) : Color.white.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
    }

    // MARK: - 미션 도감 화면
    private var missionView: some View {
        let completedCount = game.completedMissionIds.count
        let totalCount = allMissions.count
        let filtered = allMissions.filter { missionTab == 0 ? !$0.isHidden : $0.isHidden }

        return VStack(spacing: 16) {
            HStack {
                Button {
                    game.screen = .home
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
                Spacer()
                Text("미션 도감 (\(completedCount)/\(totalCount))")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Spacer()
                Text("🪙 \(game.totalChips)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.yellow)
            }

            // 전체 달성률 바
            ProgressView(value: Double(completedCount), total: Double(totalCount))
                .tint(.yellow)

            Picker("미션 탭", selection: $missionTab) {
                Text("일반 미션").tag(0)
                Text("히든 미션").tag(1)
            }
            .pickerStyle(.segmented)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    ForEach(filtered) { mission in
                        let done = game.completedMissionIds.contains(mission.id)
                        let current = min(game.statValue(for: mission.statKey), mission.targetValue)
                        let hideDetail = mission.isHidden && !done

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(hideDetail ? "???" : mission.title)
                                    .font(.headline.bold())
                                    .foregroundStyle(done ? .yellow : .white)
                                Spacer()
                                if done {
                                    Text("완료")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(.yellow.opacity(0.3))
                                        .clipShape(Capsule())
                                        .foregroundStyle(.yellow)
                                } else if let rewardCard = mission.rewardCardBack {
                                    Text(hideDetail ? "🃏 ???" : "🃏 \(rewardCard.name)")
                                        .font(.caption.bold())
                                        .foregroundStyle(.cyan)
                                } else {
                                    Text("+\(mission.rewardChips)🪙")
                                        .font(.caption.bold())
                                        .foregroundStyle(.yellow.opacity(0.9))
                                }
                            }

                            Text(hideDetail ? "조건을 달성하면 공개되는 히든 미션입니다." : mission.description)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.75))

                            if !hideDetail {
                                HStack {
                                    ProgressView(value: Double(current), total: Double(mission.targetValue))
                                        .tint(done ? .yellow : .green)
                                    Text("\(current)/\(mission.targetValue)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                            }
                        }
                        .padding(14)
                        .background(done ? Color.yellow.opacity(0.14) : Color.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
        }
        .padding(20)
    }
    // MARK: - 홈 화면 배경 떠다니는 트럼프 카드 효과
    struct FloatingCardsBackground: View {
        private struct FloatingCardSpec: Identifiable {
            let id: Int
            let symbol: String
            let color: Color
            let xRatio: CGFloat     // 화면 가로 위치 (0.0 ~ 1.0)
            let size: CGFloat       // 카드 크기
            let duration: Double    // 한 번 올라가는 데 걸리는 시간
            let delay: Double       // 시작 딜레이
            let rotation: Double    // 회전 각도
        }

        private let specs: [FloatingCardSpec] = [
            .init(id: 0, symbol: "♠", color: .white,  xRatio: 0.12, size: 58, duration: 14, delay: 0.0, rotation: 25),
            .init(id: 1, symbol: "♥", color: .red,    xRatio: 0.82, size: 48, duration: 16, delay: 1.5, rotation: -30),
            .init(id: 2, symbol: "♦", color: .orange, xRatio: 0.35, size: 42, duration: 18, delay: 3.0, rotation: 40),
            .init(id: 3, symbol: "♣", color: .white,  xRatio: 0.65, size: 64, duration: 15, delay: 0.8, rotation: -20),
            .init(id: 4, symbol: "♠", color: .white,  xRatio: 0.90, size: 52, duration: 19, delay: 4.2, rotation: 35),
            .init(id: 5, symbol: "♥", color: .red,    xRatio: 0.22, size: 50, duration: 17, delay: 2.3, rotation: -25),
            .init(id: 6, symbol: "♦", color: .yellow, xRatio: 0.52, size: 40, duration: 20, delay: 5.0, rotation: 18)
        ]

        @State private var animate = false

        var body: some View {
            GeometryReader { geo in
                ZStack {
                    ForEach(specs) { spec in
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(spec.color.opacity(0.22), lineWidth: 1.2)
                            )
                            .overlay(
                                Text(spec.symbol)
                                    .font(.system(size: spec.size * 0.45, weight: .bold))
                                    .foregroundStyle(spec.color.opacity(0.32))
                            )
                            .frame(width: spec.size, height: spec.size * 1.4)
                            .rotationEffect(.degrees(animate ? spec.rotation : -spec.rotation))
                            .position(
                                x: geo.size.width * spec.xRatio,
                                y: animate ? -spec.size * 1.6 : geo.size.height + spec.size * 1.6
                            )
                            .animation(
                                .linear(duration: spec.duration)
                                    .repeatForever(autoreverses: false)
                                    .delay(spec.delay),
                                value: animate
                            )
                    }
                }
                .onAppear {
                    animate = true
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false) // 터치 방해 안 하게!
        }
    }
}
