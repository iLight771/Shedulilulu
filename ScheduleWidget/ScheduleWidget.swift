import WidgetKit
import SwiftUI

// 1. Упрощенная модель для виджета
struct WidgetLesson: Identifiable {
    let id = UUID()
    let name: String
    let startTime: String
    let endTime: String
    let room: String
}

// 2. Провайдер (таймлайн)
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), nextLesson: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), nextLesson: getNextLesson())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let currentDate = Date()
        let nextLesson = getNextLesson()
        let entry = SimpleEntry(date: currentDate, nextLesson: nextLesson)
        
        // Обновляем каждые 15 минут (ограничение iOS)
        let nextUpdateDate = Calendar.current.date(byAdding: .minute, value: 15, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdateDate))
        completion(timeline)
    }
    
    // Логика получения следующего урока (упрощенная копия)
    func getNextLesson() -> WidgetLesson? {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        
        // Пример: расписание на сегодня (в реальности нужно скопировать defaultSchedule63)
        let todayLessons: [WidgetLesson] = weekday == 6 ? [
            WidgetLesson(name: "ИНО", startTime: "08:05", endTime: "08:45", room: "Г2 21/Г4 22"),
            WidgetLesson(name: "Русский язык", startTime: "09:00", endTime: "09:40", room: "Г3 9")
        ] : []
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let currentTimeString = formatter.string(from: Date())
        
        for lesson in todayLessons {
            if lesson.startTime > currentTimeString {
                return lesson
            }
        }
        return nil
    }
}

// 3. Модель данных
struct SimpleEntry: TimelineEntry {
    let date: Date
    let nextLesson: WidgetLesson?
}

// 4. Интерфейс виджета
struct ScheduleWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Расписание")
                .font(.caption)
                .foregroundColor(.gray)
            
            if let lesson = entry.nextLesson {
                Text("Следующий:")
                    .font(.caption2)
                    .foregroundColor(.blue)
                
                Text(lesson.name)
                    .font(.headline)
                    .minimumScaleFactor(0.6)
                
                Text("\(lesson.startTime) - \(lesson.endTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if !lesson.room.isEmpty {
                    Text(lesson.room)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            } else {
                Text("Уроков больше нет 🎉")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding()
        .containerBackground(for: .widget) {
            Color.black.opacity(0.8)
        }
    }
}

// 5. Конфигурация виджета
@main
struct ScheduleWidget: Widget {
    let kind: String = "ScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ScheduleWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Расписание")
        .description("Показывает следующий урок.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
