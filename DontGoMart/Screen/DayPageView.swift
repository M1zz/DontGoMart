//
//  DayPageView.swift
//  DontGoMart
//
//  홈의 일력 한 장 — 벽에 걸린 하루 한 장짜리 달력.
//  큰 날짜 숫자, 굵은 가로줄, 빨간 날. "빨간 날 = 쉬는 날" 이라는 누구나 아는 규칙으로 답한다.
//  색은 종이(바탕), 먹(글자 · 줄), 빨간 날(Pink colorset) 셋뿐이고 모서리는 각지게 둔다.
//

import SwiftUI

/// 일력 한 장에 적을 것
struct DayPage {
    struct Store: Identifiable {
        let id: String
        let name: String
        let isClosedToday: Bool
        /// 오늘 뒤 가장 가까운 휴무일
        let nextClosed: Date?
    }

    struct Day: Identifiable {
        let date: Date
        let isClosed: Bool
        let isToday: Bool
        var id: Date { date }
    }

    let today: Date
    let stores: [Store]
    /// 오늘 뒤 가장 가까운 휴무일과 남은 날수
    let next: (date: Date, days: Int)?
    /// 오늘 쉬는 매장이 있을 때: "내일부터 다시 문을 열어요"
    let reopenText: String?
    /// 오늘부터 14일
    let twoWeeks: [Day]
    /// VoiceOver 가 맨 위 답을 읽는 말
    let spokenStatus: String

    var hasNoSelection: Bool { stores.isEmpty }
    var closedToday: [Store] { stores.filter(\.isClosedToday) }
    var allClosed: Bool { !stores.isEmpty && closedToday.count == stores.count }
}

struct DayPageView: View {
    let page: DayPage
    /// 펼친 아이폰 듀오에서는 달력이 옆 판에 이미 서 있어 달력 단추를 그리지 않는다
    let showsCalendarButton: Bool
    let onCalendar: () -> Void
    let onStores: () -> Void

    private let red = Color("Pink")
    private let onRed = Color("OnPink")
    private let ink = Color.primary

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: page.today.formatted(.app.year().month(.wide)))
                .font(.footnote.weight(.bold))
                .kerning(1)
                .padding(.bottom, 6)
                .accessibilityHidden(true)
            rule(3, page.allClosed ? red : ink)

            answer
            if !page.closedToday.isEmpty { closedBand } else { rule(3, ink) }

            nextClosedLine
            rule(1, ink)

            ForEach(page.stores) { storeRow($0) }

            if !page.stores.isEmpty {
                Text("2주 휴무 달력")
                    .font(.footnote.weight(.bold))
                    .padding(.top, 18)
                    .padding(.bottom, 6)
                    .accessibilityAddTraits(.isHeader)
                twoWeekGrid
            }

            buttons
                .padding(.top, 20)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
    }

    // MARK: - 오늘의 답: 큰 날짜와 영업 · 휴무

    private var answer: some View {
        HStack(alignment: .bottom) {
            Text(verbatim: Self.dayNumber(page.today))
                .font(.system(size: 170, weight: .black))
                .tracking(-6)
                .monospacedDigit()
                .foregroundStyle(page.allClosed ? red : ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(verbatim: page.today.formatted(.app.weekday(.wide)))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(page.allClosed ? red : ink)
                if page.hasNoSelection {
                    Text("매장을 선택해주세요")
                        .font(.title3.weight(.heavy))
                    Text("설정에서 추적할 매장을 고르세요")
                        .font(.footnote)
                } else if page.closedToday.isEmpty {
                    Text("오늘 영업해요")
                        .font(.title.weight(.heavy))
                }
            }
            .multilineTextAlignment(.trailing)
            .padding(.bottom, 22)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: page.spokenStatus))
        .accessibilityAddTraits(.isHeader)
    }

    /// 쉬는 매장이 있으면 빨간 띠로 크게 알린다
    private var closedBand: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(page.allClosed ? "오늘 휴무예요" : "일부만 휴무예요")
                .font(.title.weight(.heavy))
            Text(verbatim: page.closedToday.map(\.name).joined(separator: " · "))
                .font(.subheadline.weight(.bold))
            if let reopen = page.reopenText {
                Text(verbatim: reopen)
                    .font(.subheadline)
            }
        }
        .foregroundStyle(onRed)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(red)
        .accessibilityElement(children: .combine)
    }

    // MARK: - 다음 휴무일 한 줄

    @ViewBuilder
    private var nextClosedLine: some View {
        if let next = page.next {
            HStack(alignment: .firstTextBaseline) {
                Text("다음 휴무일")
                    .font(.footnote.weight(.bold))
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(verbatim: next.date.formatted(.app.month().day().weekday(.wide)))
                        .font(.title2.weight(.heavy))
                        .foregroundStyle(red)
                    if next.days == 1 {
                        Text("내일").font(.subheadline.weight(.bold))
                    } else {
                        Text("\(next.days)일 남음").font(.subheadline.weight(.bold))
                    }
                }
                .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 12)
            .accessibilityElement(children: .combine)
        } else if !page.hasNoSelection {
            Text("휴무일 정보가 없습니다")
                .font(.subheadline)
                .padding(.vertical, 12)
        }
    }

    // MARK: - 매장마다 한 줄

    private func storeRow(_ store: DayPage.Store) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(verbatim: store.name)
                    .font(.body.weight(.bold))
                Spacer(minLength: 8)
                if let next = store.nextClosed, !store.isClosedToday {
                    Text(verbatim: next.formatted(.app.month().day().weekday(.abbreviated)))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel(Text("다음 휴무일") + Text(verbatim: " ") + Text(verbatim: next.formatted(.app.month().day().weekday(.wide))))
                }
                Text(store.isClosedToday ? "휴무" : "영업")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(store.isClosedToday ? onRed : ink)
                    .padding(.horizontal, store.isClosedToday ? 8 : 0)
                    .padding(.vertical, 2)
                    .background(store.isClosedToday ? red : .clear)
            }
            .padding(.vertical, 11)
            rule(1, ink)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - 앞으로 2주 달력표: 빨간 칸이 쉬는 날

    private var twoWeekGrid: some View {
        Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            ForEach(0..<2, id: \.self) { week in
                GridRow {
                    ForEach(page.twoWeeks.dropFirst(week * 7).prefix(7)) { day in
                        dayCell(day)
                    }
                }
            }
        }
        .overlay(Rectangle().strokeBorder(ink, lineWidth: 1))
    }

    private func dayCell(_ day: DayPage.Day) -> some View {
        VStack(spacing: 1) {
            Text(verbatim: day.date.formatted(.app.weekday(.narrow)))
                .font(.caption2.weight(.semibold))
            Text(verbatim: Self.dayNumber(day.date))
                .font(.callout.weight(.heavy))
                .monospacedDigit()
                .underline(day.isToday)
        }
        .foregroundStyle(day.isClosed ? onRed : ink)
        .frame(maxWidth: .infinity, minHeight: 46)
        .background(day.isClosed ? red : .clear)
        .overlay(Rectangle().strokeBorder(ink, lineWidth: 0.5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: day.date.appFormatted(date: .complete) + ", ") + Text(day.isClosed ? "휴무" : "영업"))
    }

    // MARK: - 아래 두 단추

    private var buttons: some View {
        HStack(spacing: 0) {
            if showsCalendarButton {
                boxButton("휴무일 캘린더", hint: "달력에서 휴무일을 확인합니다", action: onCalendar)
                Rectangle().fill(ink).frame(width: 2)
            }
            boxButton("매장 선택", hint: "매장 선택 및 알림 설정 화면을 엽니다", action: onStores)
        }
        .fixedSize(horizontal: false, vertical: true)
        .overlay(Rectangle().strokeBorder(ink, lineWidth: 2))
    }

    private func boxButton(_ title: LocalizedStringKey, hint: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 6)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text(hint))
    }

    /// 날짜 숫자만 ("4"). 한국어 날짜 서식은 "4일" 이 되어 일력의 큰 숫자가 되지 못한다
    private static func dayNumber(_ date: Date) -> String {
        Calendar.app.component(.day, from: date).formatted(.number.locale(.app))
    }

    private func rule(_ height: CGFloat, _ color: Color) -> some View {
        Rectangle().fill(color).frame(height: height).accessibilityHidden(true)
    }
}
