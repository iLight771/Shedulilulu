import SwiftUI

struct TopStatusView: View {
    let currentTime: Date
    let nextLesson: Lesson?
    
    var body: some View {
        VStack(spacing: 12) {
            Text(currentTime, style: .time)
                .font(.system(size: 60, weight: .bold, design: .rounded))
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

struct LessonRowView: View {
    let lesson: Lesson
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.name).font(.headline).minimumScaleFactor(0.8)
                if !lesson.room.isEmpty {
                    Text("Каб: \(lesson.room)").font(.subheadline).foregroundColor(.gray).minimumScaleFactor(0.8)
                }
            }
            Spacer()
            Text("\(lesson.startTime)\n\(lesson.endTime)")
                .font(.subheadline).foregroundColor(.secondary)
                .multilineTextAlignment(.trailing).fixedSize(horizontal: true, vertical: false)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @State private var showingEditSheet = false
    
    // Вычисляем реальную физическую высоту экрана (1334 / 2 = 667 для iPhone 8)
    var physicalHeight: CGFloat {
        return UIScreen.main.nativeBounds.height / UIScreen.main.nativeScale
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                TopStatusView(
                    currentTime: currentTime,
                    nextLesson: getNextLesson()
                )
                
                // ЗАМЕНА LIST НА SCROLLVIEW
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(Array(store.currentSchedule.enumerated()), id: \.element.id) { dayIndex, day in
                            
                            Text(day.dayName)
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.top, 16)
                                .padding(.bottom, 4)
                            
                            ForEach(day.lessons) { lesson in
                                LessonRowView(lesson: lesson)
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
                .background(Color(UIColor.systemGroupedBackground))
                // ЖЕСТКО ЗАДАЕМ ВЫСОТУ: берем физическую высоту и вычитаем примерную высоту верхнего блока + навбара
                .frame(height: physicalHeight - 270)
            }
            .onReceive(timer) { input in
                self.currentTime = input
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

struct EditScheduleListView: View {
    @ObservedObject var store: ScheduleStore
    @Environment(\.dismiss) var dismiss
    @State private var editingLesson: Lesson?
    @State private var editingDayIndex: Int = 0
    @State private var editingLessonIndex: Int = 0
    
    var body: some View {
        NavigationView {
            List {
                ForEach(Array(store.currentSchedule.enumerated()), id: \.element.id) { dayIndex, day in
                    Section(header: Text(day.dayName)) {
                        ForEach(Array(day.lessons.enumerated()), id: \.element.id) { lessonIndex, lesson in
                            HStack(alignment: .top) {
                                VStack(alignment: .leading) {
                                    Text(lesson.name).font(.headline)
                                    Text("\(lesson.startTime) - \(lesson.endTime) | \(lesson.room)")
                                        .font(.caption).foregroundColor(.gray)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(.gray.opacity(0.5))
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingLesson = lesson
                                editingDayIndex = dayIndex
                                editingLessonIndex = lessonIndex
                            }
                        }
                    }
                }
            }
            .navigationTitle("Редактирование")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                }
            }
            .sheet(item: $editingLesson) { lesson in
                EditSingleLessonView(lesson: lesson) { updatedLesson in
                    store.updateLesson(dayIndex: editingDayIndex, lessonIndex: editingLessonIndex, newLesson: updatedLesson)
                    editingLesson = nil
                }
            }
        }
    }
}

struct EditSingleLessonView: View {
    @Environment(\.dismiss) var dismiss
    @State var lesson: Lesson
    var onSave: (Lesson) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Название предмета")) { TextField("Предмет", text: $lesson.name) }
                Section(header: Text("Кабинет")) { TextField("Кабинет", text: $lesson.room) }
                Section(header: Text("Время")) {
                    TextField("Начало (08:05)", text: $lesson.startTime)
                    TextField("Конец (08:45)", text: $lesson.endTime)
                }
            }
            .navigationTitle("Изменить урок")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Отмена") { dismiss() },
                trailing: Button("Сохранить") { onSave(lesson); dismiss() }
            )
        }
    }
}
