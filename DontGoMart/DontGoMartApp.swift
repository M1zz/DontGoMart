//
//  DontGoMartApp.swift
//  DontGoMart
//
//  Created by hyunho lee on 2023/06/15.
//

import SwiftUI
import LeeoKit

@main
struct DontGoMartApp: App {

    @Environment(\.scenePhase) private var scenePhase
    /// 할인 배너에서 연 페이월
    @State private var showsSalePaywall = false
    /// 첫 실행 안내를 봤는지 (OnboardingView). 새 설치에만 false.
    @AppStorage(OnboardingGate.seenKey) private var hasSeenOnboarding = false

    init() {
        // LeeoKit 을 켠다 — 백업 금고(예약된 복원 · 업데이트 직전 백업, 저장된 마트를 읽기 전에 가장 먼저) ·
        // 사용량 · 크래시 진단 · 개발자 공지(피드백 허브 ▸ 운영 ▸ 공지). 실패해도 앱 동작에는 영향이 없다.
        LeeoKit.bootstrap(DontGoMartSpec.self)
        // 이미 쓰던 사람은 첫 실행 안내를 건너뛴다. 저장된 마트를 처음 읽기 전에 봐야 새 설치를 가려낼 수 있다.
        OnboardingGate.markSeenIfExistingUser()
        // 앱 시작 시 즉시 tasks 초기화
        Self.initializeTasks()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if hasSeenOnboarding || OnboardingGate.isAutomatedLaunch {
                    mainScreen
                } else {
                    // 첫 실행 안내가 끝나야 본 화면이 선다 — 리뷰 · 만족도 · 할인 배너 · 축하 같은 첫 실행 물음도 그 뒤로 미뤄진다.
                    OnboardingView { skipped in
                        AppUsage.logOnboarding(skipped: skipped)
                        hasSeenOnboarding = true
                    }
                    // 화면을 갈아 끼우는 온보딩은 LeeoKit 이 알아채지 못한다 — 이번 실행에는 리뷰 · 응원 같은 물음을 띄우지 않는다.
                    .onAppear { LeeoPromptStage.shared.quietAsks() }
                }
            }
            // 아랍어: 오른쪽에서 왼쪽, 양력, 숫자 0~9
            .appLocale()
            // 큰 글씨 접근성 옵션도 레이아웃이 깨지지 않는 선에서 지원 (기본 글씨의 2배 이상).
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            // 아이폰 듀오: 창 크기로 접힘을 재서 아래로 흘린다. 시트 · 알림창도 접힌 선을 비킨다 (LeeoKit Fold).
            .foldAware()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // 앱이 foreground 로 진입할 때마다 widget 데이터를 다시 push.
            // Provider 의 .after(nextMidnight) 정책과 함께 매일 최소 1회 갱신 보장.
            if newPhase == .active {
                WidgetManager.shared.updateWidget()
                // 산 칸을 영수증으로 다시 읽는다 — 다른 기기에서 산 것 · 구독 만료 · 환불 (켤 때는 ClosedDaysView 가 읽는다)
                Task { await PlanManager.shared.refresh() }
            }
            // 갑자기 바뀐 휴무일을 받아 온다. 뒤에 있는 동안에도 하루 한두 번 (→ ClosureChanges.swift)
            if newPhase == .active { Task { await ClosureChanges.refresh() } }
            if newPhase == .background { ClosureChanges.schedule() }
            // 단골 식당 Spotlight 색인을 지금 목록에 맞춘다
            if newPhase == .active || newPhase == .background {
                Task { await RestaurantQuery.reindex() }
                // Siri 가 마트 이름(나만의 마트 포함)을 알아듣게 한다
                DontGoMartShortcuts.updateAppShortcutParameters()
            }
        }
        .backgroundTask(.appRefresh(ClosureChanges.taskIdentifier)) {
            ClosureChanges.schedule()
            await ClosureChanges.refresh()
        }
    }

    /// 본 화면과 그 위의 첫 실행 물음들 (만족도 · 답장 · 축하 · 할인 배너 · 리뷰 · 알림 정리).
    private var mainScreen: some View {
        ClosedDaysView()
            .leeoSatisfactionCheck(DontGoMartSpec.self)
            // 개발자가 보낸 의견에 답장하면, 앱이 앞으로 올 때 답장을 시트로 보여 준다 (LeeoKit).
            .leeoFeedbackReplyNotice(DontGoMartSpec.self)
            // 유료가 되면 축하, 모든 사용자에게 한 번은 감사 인사 (LeeoKit)
            .leeoCelebrations(appName: DontGoMartSpec.displayName)
            // 할인 기간이면 앱을 연 뒤 한 번 할인 배너를 띄운다. 단추는 요금제를 연다 (LeeoKit).
            .leeoSaleBanner { showsSalePaywall = true }
            .sheet(isPresented: $showsSalePaywall) { PaywallView(source: "sale") }
            .onAppear {
                WidgetManager.shared.updateWidget()
                ReviewManager.incrementAppOpenCount()
                ReviewManager.requestReviewIfAppropriate()

                Task {
                    await setupSmartNotifications()
                }

                // 옛 후원자 확인 → LeeoKit 팁 장부로 옮기고, 상품 · 응원 점수를 맞춘다
                Task {
                    await DontGoMartTips.start()
                }

                // 익명 사용 스냅샷 (피드백과 같은 CloudKit 허브로, 12시간에 한 번)
                AppUsage.reportSnapshot()
            }
    }

    /// 내장 마트별 휴무 규칙. 커스텀 마트와 동일한 ClosurePattern 으로 선언한다.
    /// (예전엔 마트마다 generateBiweeklyTasks 를 명령형으로 나열했으나 데이터로 통일)
    private static let builtInMartRules: [(type: MartType, patterns: [ClosurePattern])] = [
        // 대형마트
        (.normal(type: .sunday),    [ClosurePattern(weeks: [.second, .fourth], weekday: .sunday)]),
        (.normal(type: .wednesday), [ClosurePattern(weeks: [.second, .fourth], weekday: .wednesday)]),
        (.normal(type: .mixed),     [ClosurePattern(weeks: [.second], weekday: .wednesday),
                                     ClosurePattern(weeks: [.fourth], weekday: .sunday)]),
        (.normal(type: .jeju),      [ClosurePattern(weeks: [.second], weekday: .friday),
                                     ClosurePattern(weeks: [.fourth], weekday: .saturday)]),
        // 코스트코
        (.costco(type: .normal),    [ClosurePattern(weeks: [.second, .fourth], weekday: .sunday)]),
        (.costco(type: .daegu),     [ClosurePattern(weeks: [.second, .fourth], weekday: .monday)]),
        (.costco(type: .ilsan),     [ClosurePattern(weeks: [.second, .fourth], weekday: .wednesday)]),
        (.costco(type: .ulsan),     [ClosurePattern(weeks: [.second], weekday: .wednesday),
                                     ClosurePattern(weeks: [.fourth], weekday: .sunday)]),
    ]

    /// 휴무일 표(`tasks`)를 채운다. 이미 채워졌으면 그대로 둔다 — Siri 가 앱을 뒤에서 깨울 때도 부른다.
    static func initializeTasks() {
        // tasks 배열이 이미 초기화되어 있으면 스킵
        guard tasks.isEmpty else { return }

        let currentYear = Calendar.app.component(.year, from: Date())

        // 내장 마트: 선언형 규칙을 공통 엔진으로 펼친다 (작년~내년 3년치)
        for (martType, patterns) in Self.builtInMartRules {
            for targetYear in (currentYear - 1)...(currentYear + 1) {
                for date in ClosureRuleEngine.closedDates(patterns: patterns, year: targetYear) {
                    tasks.append(MetaMartsClosedDays(
                        type: martType,
                        task: [MartCloseData(title: martType.displayName)],
                        taskDate: date
                    ))
                }
            }
        }

        // 설날/추석 공휴일
        tasks.append(contentsOf: generateHolidayTasks(forYear: currentYear))

        // 갑자기 바뀐 휴무일 (→ ClosureChanges.swift)
        tasks = ClosureChanges.apply(ClosureChanges.saved ?? [], to: tasks)

        // 커스텀 마트
        CustomMartManager.shared.loadCustomMarts()
        CustomMartManager.shared.updateTasksWithCustomMarts()

        debugLog("✅ Tasks 초기화 완료: \(tasks.count)개")
    }

    private func setupSmartNotifications() async {
        let notificationManager = NotificationManager.shared

        let userDefaults = UserDefaults(suiteName: Utillity.appGroupId)
        let isNotificationEnabled = userDefaults?.bool(forKey: AppStorageKeys.notificationEnabled) ?? false

        guard isNotificationEnabled else { return }

        let status = await notificationManager.checkAuthorizationStatus()

        switch status {
        case .authorized:
            await notificationManager.setupSmartNotifications(for: tasks)
        case .notDetermined:
            break
        default:
            break
        }
    }

    // 설날/추석 휴무일 생성 (음력 자동 계산 — 연도 하드코딩 없이 매년 유효)
    private static func generateHolidayTasks(forYear year: Int) -> [MetaMartsClosedDays] {
        var tasks: [MetaMartsClosedDays] = []

        // 작년 ~ 내후년까지 넉넉히 (위젯 지평선 + 연말 롤오버 대비)
        for targetYear in (year - 1)...(year + 2) {
            // 설날: 음력 1월 1일, 추석: 음력 8월 15일
            let lunarHolidays: [(month: Int, day: Int, name: String)] = [
                (1, 1, "설날"),
                (8, 15, "추석")
            ]
            for holiday in lunarHolidays {
                if let date = Self.gregorianDate(lunarMonth: holiday.month, lunarDay: holiday.day, gregorianYear: targetYear) {
                    tasks.append(MetaMartsClosedDays(
                        type: .holiday,
                        task: [MartCloseData(title: holiday.name)],
                        taskDate: date
                    ))
                    debugLog("\(targetYear) - \(holiday.name) 추가")
                }
            }
        }

        return tasks
    }

    /// 음력(月/日)을 해당 양력 연도의 그레고리력 날짜로 변환.
    /// Foundation 의 중국식 음력(.chinese)이 한국 설날/추석과 동일한 규칙이라 이를 사용한다.
    /// 윤달(isLeapMonth)은 제외해 평달 기준으로 찾는다.
    static func gregorianDate(lunarMonth: Int, lunarDay: Int, gregorianYear: Int) -> Date? {
        var gregorian = Calendar(identifier: .gregorian)
        let seoul = TimeZone(identifier: "Asia/Seoul") ?? .current
        gregorian.timeZone = seoul
        var lunar = Calendar(identifier: .chinese)
        lunar.timeZone = seoul

        guard let yearStart = gregorian.date(from: DateComponents(year: gregorianYear, month: 1, day: 1)) else {
            return nil
        }
        for offset in 0..<366 {
            guard let candidate = gregorian.date(byAdding: .day, value: offset, to: yearStart) else { continue }
            let comps = lunar.dateComponents([.month, .day, .isLeapMonth], from: candidate)
            if comps.month == lunarMonth,
               comps.day == lunarDay,
               (comps.isLeapMonth ?? false) == false {
                return gregorian.startOfDay(for: candidate)
            }
        }
        return nil
    }
}
