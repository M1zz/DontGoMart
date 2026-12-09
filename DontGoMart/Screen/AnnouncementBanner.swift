//
//  AnnouncementBanner.swift
//  DontGoMart
//
//  메인 화면 위에 붙는 '휴무 임박' 배너 — 고른 마트가 곧 쉬는 날이면 앱이 스스로 알린다(누르면 캘린더).
//  닫으면 같은 배너는 다시 뜨지 않는다.
//
//  운영자 공지는 LeeoKit 공지(`LeeoNotice`)가 띄운다 — 피드백 허브 ▸ 운영 ▸ 공지에서 쓴다.
//

import SwiftUI

/// 배너 한 장의 내용.
struct Announcement: Equatable {
    let id: String
    let title: String?
    let message: String
}

struct AnnouncementBanner: View {
    let announcement: Announcement
    let onDismiss: () -> Void
    /// 배너를 눌렀을 때 할 일.
    let onTap: () -> Void
    var tapHint: LocalizedStringKey = "달력에서 휴무일을 확인합니다"

    private let tint = Color("Pink")

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Button(action: onTap) { content }
                .buttonStyle(.plain)
                .accessibilityHint(Text(tapHint))
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text(accessibilityText))

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("공지 닫기"))
        }
        .padding(.leading, 14)
        .padding(.trailing, 6)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(tint.opacity(0.12))
        )
        .background(
            // 스크롤되는 카드 위에 겹쳐도 글자가 비치지 않게 바탕을 깐다
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .padding(.horizontal)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }

    private var content: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.body)
                .foregroundStyle(tint)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                if let title = announcement.title {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)
                }
                Text(announcement.message)
                    .font(.footnote)
                    .foregroundStyle(announcement.title == nil ? .primary : .secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.forward")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .padding(.top, 2)
                .accessibilityHidden(true)
        }
        .multilineTextAlignment(.leading)
        .contentShape(Rectangle())
    }

    /// 제목이 이미 무엇인지 말하므로 '공지' 를 붙이지 않는다.
    private var accessibilityText: String {
        [announcement.title, announcement.message].compactMap { $0 }.joined(separator: ", ")
    }
}

#Preview {
    VStack {
        AnnouncementBanner(
            announcement: Announcement(id: "preview", title: "내일 휴무예요",
                                       message: "12월 10일 (일) · 이마트 — 장보기는 미리 하세요"),
            onDismiss: {},
            onTap: {}
        )
        Spacer()
    }
}
