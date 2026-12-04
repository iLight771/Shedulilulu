import SwiftUI

// 1. Выносим верхний блок в отдельную структуру
struct TopStatusView: View {
    let currentTime: Date
    let nextLesson: Lesson?
    let screenWidth: CGFloat
    
    var body: some View {
        VStack(spacing: 12) {
            Text(currentTime, style: .time)
                .font(.system(
                    size: min(max(screenWidth * 0.15, 40), 70),
                    weight: .bold,
                    design: .rounded
                ))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding(.top, 10)
            
            if let nextLesson = nextLesson {
                VStack(spacing: 8) {
                    Text("Следующий урок:")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    Text(nextLesson.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.7)
                    
                    HStack(spacing: 12) {
                        Label("\(nextLesson.startTime) - \(nextLesson.endTime)", systemImage: "clock")
                        if !nextLesson.room.isEmpty {
                            Label("\(nextLesson.room)", systemImage: "door.left.hand.open")
                        }
                    }
                    .font(.subheadline)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
                }
                .padding(.vertical, 15)
                .padding(.horizontal)
                .frame(maxWidth: .infinity)
                .background(Color.blue.opacity(0.15))
                .cornerRadius(16)
                .padding(.horizontal, 16)
            } else {
                Text("Уроков больше нет 🎉")
                    .font(.title2)
                    .padding(.vertical, 20)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, 10)
    }
}

// 2. Выносим строку списка в отдельную структуру
struct LessonRowView: View {
    let lesson: Lesson
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.name)
                    .font(.headline)
                    .minimumScaleFactor(0.8)
                if !lesson.room.isEmpty {
                    Text("Каб: \(lesson.room)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .minimumScaleFactor(0.8)
                }
            }
            Spacer()
            Text("\(lesson.startTime)\n\(lesson.endTime)")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: true, vertical: false)
        }
        .padding(.vertical, 4)
    }
}

// 3. Основной ContentView теперь выглядит очень просто
struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @State private var showingEditSheet = false
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    TopStatusView(
                        currentTime: currentTime,
                        nextLesson: getNextLesson(),
                        screenWidth: geometry.size.width
                    )
                    
                    List {
                        ForEach(Array(store.currentSchedule.enumerated()), id: \.element.id) { dayIndex, day in
                            Section(header: Text(day.dayName).font(.headline).foregroundColor(.primary)) {
                                ForEach(day.lessons) { lesson in
                                    LessonRowView(lesson: lesson)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .onReceive(timer) { input in
                    self.currentTime = input
                }
            }
            .navigationTitle("Расписание \(store.selectedClass)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("6.3", action: { store.selectedClass = "6.3" })
                        Button("6.4", action: { store.selectedClass = "6.4" })
                    } label: {
                        HStack {
                            Image(systemName: "person.3")
                            Text(store.selectedClass)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 15) {
                        Button(action: { showingEditSheet = true }) {
                            Image(systemName: "pencil.circle").font(.title3)
                        }
                        Button(action: {
                            store.schedules = ["6.3": defaultSchedule63]
                            store.save()
                        }) {
                            Image(systemName: "arrow.counterclockwise").font(.title3)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingEditSheet) {
                EditScheduleListView(store: store)
            }
        }
    }
    
    func getNextLesson() -> Lesson? {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: currentTime)
        let index = weekday - 2
        guard index >= 0 && index < store.currentSchedule.count else { return nil }
        
        let todayLessons = store.currentSchedule[index].lessons
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let currentTimeString = formatter.string(from: currentTime)
        
        for lesson in todayLessons {
            if lesson.startTime > currentTimeString {
                return lesson
            }
        }
        return nil
    }
}

// Экран редактирования оставляем как был (он легкий)
struct EditScheduleListView: View {
    // ... (код без изменений)
}
