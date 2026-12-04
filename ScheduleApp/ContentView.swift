import SwiftUI

struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Состояние для редактирования урока
    @State private var editingLesson: Lesson?
    @State private var editingDayIndex: Int = 0
    @State private var editingLessonIndex: Int = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Блок с текущим временем и следующим уроком
                VStack(spacing: 15) {
                    Text(currentTime, style: .time)
                        .font(.system(size: 50, weight: .bold))
                    
                    if let nextLesson = getNextLesson() {
                        VStack(spacing: 8) {
                            Text("Следующий урок:")
                                .font(.headline)
                                .foregroundColor(.gray)
                            Text(nextLesson.name)
                                .font(.title)
                                .fontWeight(.bold)
                            
                            HStack(spacing: 20) {
                                Label("\(nextLesson.startTime) - \(nextLesson.endTime)", systemImage: "clock")
                                if !nextLesson.room.isEmpty {
                                    Label("\(nextLesson.room)", systemImage: "door.left.hand.open")
                                }
                            }
                            .font(.title3)
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    } else {
                        Text("Уроков больше нет 🎉")
                            .font(.title2)
                            .padding(.vertical, 20)
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                // Список всех уроков на сегодня
                List {
                    ForEach(Array(store.currentSchedule.enumerated()), id: \.element.id) { dayIndex, day in
                        Section(header: Text(day.dayName).font(.headline)) {
                            ForEach(Array(day.lessons.enumerated()), id: \.element.id) { lessonIndex, lesson in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(lesson.name).font(.headline)
                                        if !lesson.room.isEmpty {
                                            Text("Каб: \(lesson.room)").font(.subheadline).foregroundColor(.gray)
                                        }
                                    }
                                    Spacer()
                                    Text("\(lesson.startTime)\n\(lesson.endTime)")
                                        .font(.caption)
                                        .multilineTextAlignment(.trailing)
                                }
                                // Клик по уроку для редактирования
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
                .listStyle(.insetGrouped)
                .onReceive(timer) { input in
                    self.currentTime = input
                }
            }
            .navigationTitle("Расписание \(store.selectedClass)")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    // Меню выбора класса
                    Menu {
                        Button("6.3", action: { store.selectedClass = "6.3" })
                        Button("6.4", action: { store.selectedClass = "6.4" })
                        Button("Добавить класс...", action: { /* В будущем можно добавить диалог */ })
                    } label: {
                        HStack {
                            Image(systemName: "person.3")
                            Text(store.selectedClass)
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    // Кнопка сброса (на случай если что-то сломали)
                    Button(action: {
                        store.schedules = ["6.3": defaultSchedule63]
                        store.save()
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                    }
                }
            }
            // Окно редактирования
            .sheet(item: $editingLesson) { lesson in
                EditLessonView(lesson: lesson) { updatedLesson in
                    store.updateLesson(dayIndex: editingDayIndex, lessonIndex: editingLessonIndex, newLesson: updatedLesson)
                    editingLesson = nil
                }
            }
        }
    }
    
    // Поиск следующего урока для выбранного класса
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

// Окно редактирования урока
struct EditLessonView: View {
    @Environment(\.dismiss) var dismiss
    @State var lesson: Lesson
    var onSave: (Lesson) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Название предмета")) {
                    TextField("Предмет", text: $lesson.name)
                }
                Section(header: Text("Кабинет")) {
                    TextField("Кабинет", text: $lesson.room)
                }
                Section(header: Text("Время")) {
                    TextField("Начало (08:05)", text: $lesson.startTime)
                    TextField("Конец (08:45)", text: $lesson.endTime)
                }
            }
            .navigationTitle("Изменить урок")
            .navigationBarItems(
                leading: Button("Отмена") { dismiss() },
                trailing: Button("Сохранить") {
                    onSave(lesson)
                    dismiss()
                }
            )
        }
    }
}
