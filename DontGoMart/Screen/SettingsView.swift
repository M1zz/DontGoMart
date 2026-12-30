//
//  SettingsView.swift
//  DontGoMart
//
//  Created by hyunho lee on 7/8/23.
//

import SwiftUI
import WidgetKit
import UIKit
import StoreKit
import LeeoKit

struct SettingsView: View {
    @Binding var isShowingSettings: Bool
    @AppStorage(AppStorageKeys.notificationEnabled, store: UserDefaults(suiteName: Utillity.appGroupId)) var isNotificationEnabled: Bool = false
    @AppStorage(AppStorageKeys.notificationHour, store: UserDefaults(suiteName: Utillity.appGroupId)) var notificationHour: Int = 9
    @AppStorage(AppStorageKeys.notificationMinute, store: UserDefaults(suiteName: Utillity.appGroupId)) var notificationMinute: Int = 0
    @AppStorage(AppStorageKeys.beforeDayNotificationEnabled, store: UserDefaults(suiteName: Utillity.appGroupId)) var beforeDayNotificationEnabled: Bool = true
    @AppStorage(AppStorageKeys.notificationLeadDays, store: UserDefaults(suiteName: Utillity.appGroupId)) var notificationLeadDays: Int = NotificationManager.defaultLeadDays

    @StateObject private var martSelection = MartSelectionManager.shared
    @StateObject private var customMartManager = CustomMartManager.shared

    private let notificationManager = NotificationManager.shared
    @State private var showingPermissionAlert = false
    @State private var showingTimePicker = false
    @State private var showingCustomMartEditor = false
    @State private var editingCustomMart: CustomMart? = nil

    @ObservedObject private var plans = PlanManager.shared
    @State private var showingPaywall = false
    @State private var showingGraduation = false
    @State private var showingManageSubscriptions = false
    @State private var restoreMessage: String?
    @State private var showingGiftSupport = false

    /// 개발자(마스터) 모드 — LeeoSupportSection 의 '버전' 행을 7번 탭하면 켜진다.
    /// 켜져 있을 때만 접수된 피드백·사용 통계 진입점이 보인다. 키 이름은 LeeoKit 과 같아야 한다.
    @AppStorage("dev.masterMode") private var isMasterMode = false

    var body: some View {
        NavigationStack {
            Form {
                planSection
                martSelectionSection
                customMartSection
                notificationSection
                Section {
                    LeeoSupportSection<DontGoMartSpec>()
                    // 앞으로 만들 기능 — 원본은 DontGoMartRoadmap.swift
                    NavigationLink(LeeoRoadmapText.entry) { RoadmapScreen() }
                    // 친구에게 소개하기 — App Store ID 가 없으면 그리지 않는다
                    LeeoShareAppLink<DontGoMartSpec>()
                    if isMasterMode {
                        NavigationLink {
                            LeeoUsageStatsView<DontGoMartSpec>()
                        } label: {
                            Label("사용 통계 (개발자)", systemImage: "chart.bar.xaxis")
                        }
                    }
                } header: {
                    Text("지원")
                }
            }
            // 피사계 심도: 내 매장 편집 창이 뜬 동안 설정이 뒤로 물러난다
            .leeoDepth(showingCustomMartEditor)
            .navigationTitle("설정")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        WidgetManager.shared.updateWidget()
                        isShowingSettings = false
                    } label: {
                        Label("완료", systemImage: "checkmark")
                    }
                }
            }
            .onAppear {
                #if DEBUG
                // 스토어 스크린샷용: -ScreenshotScreen pattern 이면 내 매장 → 패턴 편집까지 바로 연다
                if UserDefaults.standard.string(forKey: "ScreenshotScreen") == "pattern" {
                    showingCustomMartEditor = true
                }
                #endif
                Task {
                    await checkAndSyncNotificationStatus()
                }
            }
            .background(
                NotificationPermissionAlert(isPresented: $showingPermissionAlert)
            )
            .sheet(isPresented: $showingCustomMartEditor) {
                CustomMartEditView(editingMart: editingCustomMart)
            }
            .paywall(for: nil, isPresented: $showingPaywall)
            .sheet(isPresented: $showingGraduation) {
                LeeoGraduationOfferView(graduate: plans.product(PlanProducts.proGraduate)) {
                    await plans.refresh()
                }
            }
            .manageSubscriptionsSheet(isPresented: $showingManageSubscriptions)
            // 선물이 안 되면 결제 번호 · 코드를 붙여 문의한다.
            // LeeoFeedbackView 는 자기 NavigationStack 과 닫기 단추를 갖고 있다 — 감싸지 않는다.
            .sheet(isPresented: $showingGiftSupport) {
                LeeoFeedbackView<DontGoMartSpec>(initialType: .bug, extraInfo: plans.gift?.supportLines ?? [],
                                                 initialCategory: .purchase)
            }
            .alert(restoreMessage ?? "", isPresented: Binding(
                get: { restoreMessage != nil },
                set: { if !$0 { restoreMessage = nil } }
            )) {
                Button("확인", role: .cancel) {}
            }
        }
    }

    // MARK: - Plan Section (돈꼬마트 Plus · Pro)

    /// 지금 칸 · 요금제 보기, 구독 중이면 구독 관리와 '평생으로 바꾸기', 응원(팁), 그리고 구매 복원.
    private var planSection: some View {
        Section {
            // 산 사람은 이 자리에서 내 회원 카드로, 무료면 요금제 화면으로 간다
            if let plan = plans.tier.plan {
                LeeoMemberCardRow<DontGoMartSpec>(plan) { PaywallView() }
            } else {
                Button { showingPaywall = true } label: {
                    LabeledContent("요금제 보기", value: plans.tier.title)
                }
            }
            if let subscription = plans.subscription {
                Button(LeeoLadderText.manageSubscription) { showingManageSubscriptions = true }
                // 구독을 평생으로 바꾸는 길을 늘 열어 둔다. 연 구독은 졸업가, 주 · 월 구독은 페이월의 평생.
                Button(LeeoLadderText.switchToLifetimeEntry) {
                    if PlanProducts.yearlies.contains(subscription.productID),
                       plans.product(PlanProducts.proGraduate) != nil {
                        showingGraduation = true
                    } else {
                        showingPaywall = true
                    }
                }
            }
            // 응원(팁): 낸 사람에게는 줄에 후원자 배지가 선다. 상품을 못 불러오면 줄이 서지 않는다.
            LeeoTipJarLink<DontGoMartSpec>(tipJar: DontGoMartTips.jar, systemImage: "cup.and.saucer.fill")
            // Pro 선물 보내기 · 받은 코드 넣기: 선물 상품이 와야 선다
            if let gift = plans.gift {
                GiftRows(gift: gift, isPro: plans.tier == .pro, onContactSupport: { showingGiftSupport = true })
            }
            Button(Utillity.restorePurchases) {
                Task {
                    restoreMessage = await plans.restore()
                        ? String(localized: "구매를 복원했어요.")
                        : String(localized: "이 Apple 계정에서 구매한 기록을 찾지 못했어요.")
                }
            }
            .disabled(plans.isWorking)
        } header: {
            Text(LeeoTipText.planSection)
        } footer: {
            if plans.isLegacy {
                Text("모든 기능이 무료일 때부터 써 주셔서 Pro를 그대로 드려요.")
            }
        }
    }

    // MARK: - Mart Selection Section

    private var martSelectionSection: some View {
        Section(header: Text("추적할 매장 선택 (여러개 가능)")) {
            // 대형마트 지역별
            martToggle(
                martType: .normal(type: .sunday),
                icon: "cart.fill",
                color: .blue,
                label: String(localized: "대형마트 (일요일 휴무)_label", defaultValue: "Supermarket (Sunday closed)")
            )

            martToggle(
                martType: .normal(type: .wednesday),
                icon: "cart.fill",
                color: .cyan,
                label: String(localized: "대형마트 (수요일 휴무)_label", defaultValue: "Supermarket (Wednesday closed)")
            )

            martToggle(
                martType: .normal(type: .mixed),
                icon: "cart.fill",
                color: .teal,
                label: String(localized: "대형마트 (울산 혼합)_label", defaultValue: "Supermarket (Ulsan mixed)")
            )

            martToggle(
                martType: .normal(type: .jeju),
                icon: "cart.fill",
                color: .mint,
                label: String(localized: "대형마트 (제주)_label", defaultValue: "Supermarket (Jeju)")
            )

            // 코스트코 지점별
            martToggle(
                martType: .costco(type: .normal),
                icon: "building.2.fill",
                color: .red,
                label: String(localized: "코스트코 일반매장_label", defaultValue: "Costco Regular")
            )

            martToggle(
                martType: .costco(type: .daegu),
                icon: "building.2.fill",
                color: .orange,
                label: String(localized: "코스트코 대구점_label", defaultValue: "Costco Daegu")
            )

            martToggle(
                martType: .costco(type: .ilsan),
                icon: "building.2.fill",
                color: .green,
                label: String(localized: "코스트코 일산점_label", defaultValue: "Costco Ilsan")
            )

            martToggle(
                martType: .costco(type: .ulsan),
                icon: "building.2.fill",
                color: .purple,
                label: String(localized: "코스트코 울산점_label", defaultValue: "Costco Ulsan")
            )

            // 공휴일
            martToggle(
                martType: .holiday,
                icon: "calendar.badge.exclamationmark",
                color: .pink,
                label: String(localized: "설날/추석 공휴일_label", defaultValue: "Lunar New Year/Chuseok Holidays")
            )
        }
    }

    private func martToggle(martType: MartType, icon: String, color: Color, label: String) -> some View {
        Toggle(isOn: Binding(
            get: { martSelection.isSelected(martType) },
            set: { _ in
                martSelection.toggleMart(martType)
                WidgetManager.shared.updateWidget()
                AppUsage.log(.martChanged)
            }
        )) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(label)
            }
        }
    }

    // MARK: - Custom Mart Section

    private var customMartSection: some View {
        Section(header: Text("나만의 마트")) {
            if customMartManager.customMarts.isEmpty {
                Text("자주 가는 마트의 휴무 패턴을 추가하세요")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(customMartManager.customMarts) { mart in
                    HStack {
                        Toggle(isOn: Binding(
                            get: { mart.isEnabled && martSelection.isSelected(.custom(id: mart.id.uuidString)) },
                            set: { isOn in
                                var updatedMart = mart
                                updatedMart.isEnabled = isOn
                                customMartManager.updateCustomMart(updatedMart)

                                // toggleMart 를 쓰면 껐다 켤 때 선택이 어긋나므로 목표 상태로 직접 맞춘다
                                martSelection.setSelected(isOn, for: .custom(id: mart.id.uuidString))
                                WidgetManager.shared.updateWidget()
                            }
                        )) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: mart.color) ?? .gray)
                                    .frame(width: 12, height: 12)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(mart.name)
                                        .font(.subheadline)
                                    Text(mart.patterns.map { $0.displayText }.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }

                        Button(action: {
                            editingCustomMart = mart
                            showingCustomMartEditor = true
                        }) {
                            Image(systemName: "pencil")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("\(mart.name) 수정"))

                        Button(action: {
                            customMartManager.deleteCustomMart(mart)
                            WidgetManager.shared.updateWidget()
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("\(mart.name) 삭제"))
                    }
                }
            }

            Button(action: {
                editingCustomMart = nil
                showingCustomMartEditor = true
            }) {
                Label("마트 추가", systemImage: "plus.circle.fill")
            }
            // 저장을 누르기 전에 무료로 몇 곳까지인지 알 수 있게
            PlanLimitNote(feature: .moreMarts, count: customMartManager.customMarts.count, limit: PlanLimits.customMarts)
                .foregroundStyle(.secondary)

            // 내가 넣은 가게 목록은 칸과 상관없이 언제나 글로 내보낸다
            if let storeList {
                ShareLink(item: storeList) {
                    Label("가게 목록 내보내기", systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    /// 나만의 마트와 단골 식당을 휴무 규칙과 함께 적은 글. 넣은 가게가 없으면 nil.
    private var storeList: String? {
        let restaurants = RestaurantManager.shared.restaurants
        let marts = customMartManager.customMarts
        guard !marts.isEmpty || !restaurants.isEmpty else { return nil }
        var lines: [String] = []
        if !marts.isEmpty {
            lines.append(String(localized: "나만의 마트"))
            lines += marts.map { "· \($0.name) — " + $0.patterns.map(\.displayText).joined(separator: ", ") }
        }
        if !restaurants.isEmpty {
            if !lines.isEmpty { lines.append("") }
            lines.append(String(localized: "단골 식당"))
            lines += restaurants.map { "· \($0.name) — \($0.patternSummary)" }
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Notification Section

    private var notificationSection: some View {
        Section(header: Text("알림설정")) {
            Toggle("휴무일 알림", isOn: $isNotificationEnabled)
                .onChange(of: isNotificationEnabled) {
                    Task {
                        await handleNotificationToggle()
                    }
                }

            if isNotificationEnabled {
                Picker("알림 시점", selection: $notificationLeadDays) {
                    ForEach(NotificationManager.leadDayPresets, id: \.self) { days in
                        Text("\(days)일 전").tag(days)
                    }
                }
                .onChange(of: notificationLeadDays) {
                    Task {
                        await notificationManager.setupSmartNotifications(for: tasks)
                    }
                }

                Toggle("장보기 좋은 날 알림 (전날)", isOn: $beforeDayNotificationEnabled)
                    .onChange(of: beforeDayNotificationEnabled) {
                        Task {
                            await notificationManager.setupSmartNotifications(for: tasks)
                        }
                    }

                HStack {
                    Text("알림 시간")
                        .foregroundColor(.primary)
                    Spacer()
                    Button(action: {
                        showingTimePicker.toggle()
                    }) {
                        Text(String(format: "%02d:%02d", notificationHour, notificationMinute))
                            .foregroundColor(.blue)
                            .leeoRolling(notificationHour * 60 + notificationMinute)
                    }
                }

                if showingTimePicker {
                    HStack {
                        Spacer()
                        Picker("시", selection: $notificationHour) {
                            ForEach(0..<24) { hour in
                                Text("\(hour)시").tag(hour)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100)

                        Picker("분", selection: $notificationMinute) {
                            ForEach([0, 30], id: \.self) { minute in
                                Text("\(minute)분").tag(minute)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100)
                        Spacer()
                    }
                    .onChange(of: notificationHour) {
                        Task {
                            await notificationManager.setupSmartNotifications(for: tasks)
                        }
                    }
                    .onChange(of: notificationMinute) {
                        Task {
                            await notificationManager.setupSmartNotifications(for: tasks)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Private Methods

    @MainActor
    private func handleNotificationToggle() async {
        if isNotificationEnabled {
            let status = await notificationManager.checkAuthorizationStatus()

            if status == .authorized {
                await notificationManager.setupSmartNotifications(for: tasks)
                AppUsage.log(.notificationOn)
                debugLog("✅ [SettingsView] 알림이 활성화되었습니다.")
            } else if status == .denied {
                isNotificationEnabled = false
                showingPermissionAlert = true
                debugLog("❌ [SettingsView] 알림 권한이 거부된 상태입니다.")
            } else {
                let authorized = await notificationManager.requestAuthorization()
                if authorized {
                    await notificationManager.setupSmartNotifications(for: tasks)
                    debugLog("✅ [SettingsView] 알림 권한 허용 후 알림이 활성화되었습니다.")
                } else {
                    isNotificationEnabled = false
                    showingPermissionAlert = true
                    debugLog("❌ [SettingsView] 알림 권한이 거부되어 알림을 비활성화했습니다.")
                }
            }
        } else {
            notificationManager.cancelAllNotifications()
            debugLog("🔕 [SettingsView] 알림이 비활성화되었습니다.")
        }
    }

    @MainActor
    private func checkAndSyncNotificationStatus() async {
        let status = await notificationManager.checkAuthorizationStatus()

        if (status == .denied || status == .notDetermined) && isNotificationEnabled {
            isNotificationEnabled = false
        }

        if isNotificationEnabled && status == .authorized {
            await notificationManager.setupSmartNotifications(for: tasks)
        }
    }
}


struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(isShowingSettings: .constant(true))
    }
}

// MARK: - NotificationPermissionAlert

struct NotificationPermissionAlert: View {
    @Binding var isPresented: Bool

    var body: some View {
        EmptyView()
            .alert("알림 권한 필요", isPresented: $isPresented) {
                Button("설정으로 이동") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("취소", role: .cancel) { }
            } message: {
                Text("휴무일 알림을 받으려면 설정에서 알림 권한을 허용해주세요.")
            }
    }
}

// MARK: - 선물

/// 요금제 칸 안, 응원 줄 아래의 **선물** 줄. Pro 를 다른 사람에게 보내고(보내는 사람은 소모성 선물 상품을 산다),
/// 받은 코드는 여기서 넣는다. 받는 사람은 Pro 평생을 산 것과 같아진다(`DontGoMartSpec.monetization`).
///
/// ⚠️ 상품이 App Store 에서 와야 줄이 선다(`isAvailable`). 단, 이미 결제했거나 주고받은 선물이 있는 사람에게는 늘 보인다.
/// ⚠️ 문구는 LeeoKit 카탈로그에 있다(`LeeoGiftText`).
/// ⚠️ 엔진(`LeeoGiftStore`)은 따로 관찰한다. 상품은 앱이 뜬 뒤에 오는데 `PlanManager` 는 그 변화를 알리지 않는다.
private struct GiftRows: View {
    @ObservedObject var gift: LeeoGiftStore
    let isPro: Bool
    let onContactSupport: () -> Void

    var body: some View {
        let sends = gift.isAvailable || gift.pendingCount > 0 || !gift.sentGifts.isEmpty
        if sends {
            NavigationLink {
                LeeoGiftPickerView<DontGoMartSpec>(gifts: [gift], showsRedeemLink: false,
                                                   onContactSupport: onContactSupport)
            } label: {
                Label(LeeoGiftText.sendEntry, systemImage: "gift.fill")
            }
        }
        // 이미 Pro 인 사람은 받을 것이 없다. 받은 적이 있으면 그 기록을 볼 수 있게만 남긴다.
        if (sends || gift.redeemed != nil) && (!isPro || gift.redeemed != nil) {
            NavigationLink {
                LeeoGiftRedeemView<DontGoMartSpec>(gift: gift, onContactSupport: onContactSupport)
            } label: {
                Label(LeeoGiftText.redeemEntry, systemImage: "giftcard")
            }
        }
    }
}
