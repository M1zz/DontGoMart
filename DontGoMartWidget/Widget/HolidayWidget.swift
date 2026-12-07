//
//  CalendarWidget.swift
//  CalendarWidget
//
//  Created by hyunho lee on 2023/06/15.
//

import WidgetKit
import SwiftUI
import Intents

struct HolidayWidgetEntryView : View {
    
    var entry: HolidayEntry
    var config: MonthConfig

    init(entry: HolidayEntry) {
        self.entry = entry
        self.config = MonthConfig.determineConfig(from: entry.date)
    }
    
    var body: some View {
        // 작은 위젯 한 칸에 세 줄이 다 들어가야 한다. 마트 이름이 길면 글이 줄어들 뿐,
        // 칸 밖으로 밀려나거나 날짜가 잘리지 않게 줄 수와 줄어드는 한도를 정해 둔다.
        VStack(spacing: 2) {
            Text(entry.holidayText)
                .font(.headline)
                .fontWeight(.bold)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            HStack(spacing: 4) {
                Text(config.emojiText)
                    .font(.title2)
                Text(entry.date.weekdayDisplayFormat)
                    .font(.title3)
                    .fontWeight(.bold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundColor(config.weekdayTextColor)
                Spacer(minLength: 0)
            }

            Text(entry.date.dayDisplayFormat)
                .font(.system(size: 50, weight: .heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundColor(config.dayTextColor)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) { // 위젯 배경 모디파이어 추가
            LinearGradient(gradient: Gradient(colors: [config.backgroundColor, config.backgroundColor]), startPoint: .top, endPoint: .bottom)
        }
        .widgetURL(Utillity.calendarDeepLink)
    }
}

struct HolidayWidget: Widget {
    let kind: String = "HolidayWidget"
    
    var body: some WidgetConfiguration {
        IntentConfiguration(kind: kind, intent: ConfigurationIntent.self, provider: HolidayWidgetProvider()) { entry in
            HolidayWidgetEntryView(entry: entry).appLocale()
        }
        .configurationDisplayName("Closure Alert Widget")
        .description("Alerts you when a closed day is within a week!")
        .supportedFamilies([.systemSmall])
    }
}

struct CalendarWidget_Previews: PreviewProvider {
    static var previews: some View {
        HolidayWidgetEntryView(entry: HolidayEntry(date: Date(), configuration: ConfigurationIntent(), holidayText: "Preview"))
            .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}

