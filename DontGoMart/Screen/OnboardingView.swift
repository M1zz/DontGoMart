//
//  OnboardingView.swift
//  DontGoMart
//
//  처음 설치한 사람에게만 한 번 보이는 안내. 글을 읽히는 대신 앱의 첫 설정을 여기서 바로 한다.
//    1. 내가 가는 마트 고르기 — 고르는 즉시 그 마트의 다음 휴무일(D-n)이 보인다. 고른 것이 그대로 앱 설정이 된다.
//    2. 홈 화면 위젯 두는 법 (아이폰만)
//    3. 휴무 알림 — 권한은 여기서 이유를 보여 준 뒤 단추를 눌렀을 때만 묻는다.
//
//  띄울지 말지는 `OnboardingGate` 가 정한다 (새 설치에만, 스크린샷 · 시험 실행에선 띄우지 않는다).
//

import SwiftUI

// MARK: - 띄울지 정하기

enum OnboardingGate {
    /// 본 적 있는지. 새 설치에만 false 로 남는다.
    static let seenKey = "hasSeenOnboarding"

    /// 스크린샷 스크립트 · 시험 실행이면 안내를 띄우지 않는다 (바로 본 화면).
    static var isAutomatedLaunch: Bool {
        let info = ProcessInfo.processInfo
        if info.environment["XCTestConfigurationFilePath"] != nil { return true }
        if info.arguments.contains(where: { $0.hasPrefix("-Screenshot") }) { return true }
        return UserDefaults.standard.string(forKey: "ScreenshotScreen") != nil
    }

    /// 앱을 켜자마자, 저장된 마트를 읽기 전에 한 번 부른다.
    /// 이미 쓰던 사람(고른 마트 · 만든 마트 · 알림 설정이 있거나 앱을 연 적이 있음)이면 본 것으로 적어 둔다.
    /// `MartSelectionManager` 는 처음 깨어날 때 기본 마트를 저장하므로, 그보다 먼저 봐야 새 설치를 가려낼 수 있다.
    static func markSeenIfExistingUser() {
        let local = UserDefaults.standard
        #if DEBUG
        // `-ForceOnboarding`: 쓰던 사람이어도 안내를 띄운다. 출시 빌드에는 없다.
        if ProcessInfo.processInfo.arguments.contains("-ForceOnboarding") {
            local.set(false, forKey: seenKey)
            return
        }
        #endif
        guard !local.bool(forKey: seenKey) else { return }
        let shared = UserDefaults(suiteName: Utillity.appGroupId)
        let hasData = shared?.object(forKey: AppStorageKeys.selectedMartTypes) != nil
            || shared?.object(forKey: "customMarts") != nil
            || shared?.object(forKey: AppStorageKeys.notificationEnabled) != nil
            || local.integer(forKey: "appOpenCount") > 0
        if hasData { local.set(true, forKey: seenKey) }
    }
}

// MARK: - 화면

struct OnboardingView: View {
    /// 끝났을 때. 건너뛰었으면 true.
    let onFinish: (_ skipped: Bool) -> Void

    private enum Step: CaseIterable { case mart, widget, notification }

    /// 비전 프로에는 홈 화면 위젯을 두는 방법이 달라 위젯 단계를 뺀다.
    private static var steps: [Step] {
        #if os(visionOS)
        [.mart, .notification]
        #else
        Step.allCases
        #endif
    }

    @State private var index = 0
    @State private var isAskingPermission = false
    @StateObject private var martSelection = MartSelectionManager.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var step: Step { Self.steps[index] }
    private var isLast: Bool { index == Self.steps.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                Group {
                    switch step {
                    case .mart: martStep
                    case .widget: widgetStep
                    case .notification: notificationStep
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .id(step)
                .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                                                    removal: .opacity))
            }
            bottomBar
        }
        .tint(Color("Pink"))
    }

    // MARK: 위 · 아래 막대

    private var topBar: some View {
        HStack {
            HStack(spacing: 6) {
                ForEach(Self.steps.indices, id: \.self) { i in
                    Capsule()
                        .fill(i == index ? Color("Pink") : Color.secondary.opacity(0.3))
                        .frame(width: i == index ? 20 : 8, height: 8)
                }
            }
            .accessibilityHidden(true)
            Spacer()
            if !isLast {
                Button("건너뛰기") { finish(skipped: true) }
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(minHeight: 44)
    }

    @ViewBuilder
    private var bottomBar: some View {
        VStack(spacing: 8) {
            switch step {
            case .mart:
                primaryButton("다음", action: next)
                    .disabled(martSelection.selectedMartTypes.isEmpty)
            case .widget:
                primaryButton("다음", action: next)
            case .notification:
                primaryButton("알림 받고 시작하기") {
                    Task { await turnOnNotifications() }
                }
                .disabled(isAskingPermission)
                Button("알림 없이 시작하기") { finish(skipped: false) }
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .frame(maxWidth: 560)
    }

    private func primaryButton(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 50)
        }
        .buttonStyle(.borderedProminent)
        .foregroundStyle(Color("OnPink"))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    /// 본 화면으로 넘어간다. 동작 줄이기를 켰으면 바로 바뀐다.
    private func finish(skipped: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
            onFinish(skipped)
        }
    }

    private func next() {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.4)) {
            index = min(index + 1, Self.steps.count - 1)
        }
    }

    // MARK: 1. 내 마트

    private var martStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header(icon: "cart.fill",
                   title: "어느 마트에 가세요?",
                   message: "고르는 대로 다음 휴무일을 바로 알려 드려요. 여러 곳을 골라도 돼요.")

            NextClosedDayCard(selected: martSelection.getSelectedMartTypes())

            VStack(spacing: 0) {
                ForEach(Self.martChoices, id: \.storageKey) { mart in
                    martRow(mart)
                    if mart != Self.martChoices.last {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        }
    }

    /// 설정의 '추적할 매장 선택' 과 같은 마트들 (설날 · 추석은 나중에 설정에서).
    private static let martChoices: [MartType] =
        LargeMartBranch.allCases.map { .normal(type: $0) } + CostcoBranch.allCases.map { .costco(type: $0) }

    private func martRow(_ mart: MartType) -> some View {
        let isOn = martSelection.isSelected(mart)
        return Button {
            martSelection.toggleMart(mart)
            WidgetManager.shared.updateWidget()
            AppUsage.log(.martChanged)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isOn ? Color("Pink") : Color.secondary)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Circle().fill(mart.themeColor).frame(width: 8, height: 8)
                            .accessibilityHidden(true)
                        Text(mart.displayName)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                    if case .normal(let branch) = mart {
                        Text(branch.regionName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: 2. 위젯

    private var widgetStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header(icon: "square.grid.2x2.fill",
                   title: "앱을 열지 않아도 보여요",
                   message: "홈 화면에 위젯을 두면 다음 휴무일이 늘 눈에 들어와요.")

            NextClosedDayCard(selected: martSelection.getSelectedMartTypes())

            VStack(alignment: .leading, spacing: 14) {
                howToRow(1, "홈 화면의 빈 곳을 길게 누르세요")
                howToRow(2, "왼쪽 위 '편집'에서 '위젯 추가'를 누르세요")
                howToRow(3, "'돈꼬마트'를 찾아 위젯을 고르세요")
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        }
    }

    private func howToRow(_ number: Int, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(.subheadline.bold())
                .foregroundStyle(Color("OnPink"))
                .frame(width: 26, height: 26)
                .background(Circle().fill(Color("Pink")))
                .accessibilityHidden(true)
            Text(text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: 3. 알림

    private var notificationStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header(icon: "bell.badge.fill",
                   title: "쉬는 날 전에 알려 드릴까요?",
                   message: "휴무일 며칠 전에 알려 드려서 헛걸음하지 않게 해요. 언제 받을지는 설정에서 바꿀 수 있어요.")
        }
    }

    /// 설정의 '휴무일 알림' 을 켜는 것과 같다. 허락을 받으면 알림을 잡고, 아니면 알림 없이 시작한다.
    @MainActor
    private func turnOnNotifications() async {
        isAskingPermission = true
        defer { isAskingPermission = false }
        let manager = NotificationManager.shared
        let status = await manager.checkAuthorizationStatus()
        let granted: Bool
        switch status {
        case .authorized, .provisional, .ephemeral: granted = true
        case .notDetermined: granted = await manager.requestAuthorization()
        default: granted = false
        }
        let shared = UserDefaults(suiteName: Utillity.appGroupId)
        shared?.set(granted, forKey: AppStorageKeys.notificationEnabled)
        if granted {
            await manager.setupSmartNotifications(for: tasks)
            AppUsage.log(.notificationOn)
        }
        finish(skipped: false)
    }

    // MARK: 공통

    private func header(icon: String, title: LocalizedStringKey, message: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(Color("Pink"))
                .accessibilityHidden(true)
            Text(title)
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }
}

// MARK: - 다음 휴무일 카드

/// 고른 마트의 가장 가까운 휴무일. 홈 화면 위젯처럼 D-n 을 크게 보인다.
private struct NextClosedDayCard: View {
    let selected: [MartType]

    private var next: (date: Date, days: Int, names: String)? {
        let calendar = Calendar.app
        let today = calendar.startOfDay(for: Date())
        let upcoming = tasks
            .filter { selected.contains($0.type) && $0.taskDate >= today }
            .sorted { $0.taskDate < $1.taskDate }
        guard let first = upcoming.first else { return nil }
        var names: [String] = []
        for task in upcoming where calendar.isDate(task.taskDate, inSameDayAs: first.taskDate) {
            if !names.contains(task.type.displayName) { names.append(task.type.displayName) }
        }
        let days = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: first.taskDate)).day ?? 0
        return (first.taskDate, days, names.joined(separator: ", "))
    }

    var body: some View {
        HStack(spacing: 16) {
            if let next {
                VStack(alignment: .leading, spacing: 4) {
                    Text("다음 휴무일")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(next.date.formatted(.app.month().day().weekday(.wide)))
                        .font(.headline)
                    Text(next.names)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Group {
                    if next.days <= 0 {
                        Text("오늘")
                    } else {
                        Text(verbatim: "D-\(next.days)")
                    }
                }
                .font(.largeTitle.bold())
                .foregroundStyle(Color("Pink"))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            } else {
                Text("마트를 하나 이상 골라 주세요")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color("Pink").opacity(0.12)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityText))
    }

    private var accessibilityText: String {
        guard let next else { return String(localized: "마트를 하나 이상 골라 주세요") }
        let when = next.days <= 0
            ? String(localized: "오늘")
            : String(format: String(localized: "%lld일 남음"), locale: .app, next.days)
        return [String(localized: "다음 휴무일"),
                next.date.formatted(.app.month().day().weekday(.wide)),
                next.names, when].joined(separator: ", ")
    }
}

#Preview {
    OnboardingView { _ in }
}
