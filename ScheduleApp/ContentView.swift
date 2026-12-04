import SwiftUI

struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Состояние для открытия экрана редактирования
    @State private var showingEditSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // --- ВЕРХНИЙ БЛОК (Время и Следующий урок) ---
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        Text(currentTime, style: .time)
                            // АДАПТИВНОСТЬ: Размер шрифта зависит от ширины экрана
                            .font(.system(size: min(UIScreen.main.bounds.width * 0.15, 60), weight: .bold, design: .rounded))
                            .padding(.top, 10)
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                        
                        if let nextLesson = getNextLesson() {
                            VStack(spacing: 10) {
                                Text("Следующий урок:")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                
                                Text(nextLesson.name)
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .multilineTextAlignment(.center)
                                    .minimumScaleFactor(0.7) // Чтобы длинные названия влезали
                                
                                HStack(spacing: 15) {
                                    Label("\(nextLesson.startTime) - \(nextLesson.endTime)", systemImage: "clock")
                                    if !nextLesson.room.isEmpty {
                                        Label("\(nextLesson.room)", systemImage: "door.left.hand.open")
                                    }
                                }
                                .font(.title3)
                                .minimumScaleFactor(0.7)
                                .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, 20)
                            .padding(.horizontal) // Добавлено для отступов по бокам
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.15))
                            .cornerRadius(20)
                            .padding(.horizontal)
                        } else {
                            Text("Уроков больше нет 🎉")
                                .font(.title2)
                                .padding(.vertical, 30)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.bottom, 10)
                }
                // АДАПТИВНОСТЬ: Верхний блок не занимает больше 40% высоты экрана
                .frame(maxHeight: UIScreen.main.bounds.height * 0.4)
                
                // --- НИЖНИЙ БЛОК (Список уроков только для просмотра) ---
                List {
                    ForEach(Array(store.currentSchedule.enumerated()), id: \.element.id) { dayIndex, day in
                        Section(header: Text(day.dayName).font(.headline).foregroundColor(.primary)) {
                            ForEach(day.lessons) { lesson in
                                HStack(alignment: .top) { // Выравнивание по верху для длинных строк
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lesson.name)
                                            .font(.headline)
                                            .minimumScaleFactor(0.8) // Сжимаем шрифт на узких экранах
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
                                        .fixedSize(horizontal: true, vertical: false) // Время не должно переноситься некрасиво
                                }
                                .padding(.vertical, 4)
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
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Слева — выбор класса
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
                // Справа — кнопка редактирования и сброса
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 15) {
                        Button(action: {
                            showingEditSheet = true
                        }) {
                            Image(systemName: "pencil.circle")
                                .font(.title3)
                        }
                        
                        Button(action: {
                            // Сброс к дефолтному расписанию
                            store.schedules = ["6.3": defaultSchedule63]
                            store.save()
                        }) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.title3)
                        }
                    }
                }
            }
            // Открытие экрана редактирования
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

// --- ЭКРАН РЕДАКТИРОВАНИЯ ВСЕГО СПИСКА ---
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
                                    Text(lesson.name)
                                        .font(.headline)
                                        .minimumScaleFactor(0.8)
                                    Text("\(lesson.startTime) - \(lesson.endTime) | \(lesson.room)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .lineLimit(1) // Обрезаем, если не влезает
                                        .minimumScaleFactor(0.8)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray.opacity(0.5))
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

// --- ОКНО РЕДАКТИРОВАНИЯ ОДНОГО УРОКА ---
struct EditSingleLessonView: View {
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
                        .keyboardType(.numbersAndPunctuation) // Удобная клавиатура для ввода времени
                    TextField("Конец (08:45)", text: $lesson.endTime)
                        .keyboardType(.numbersAndPunctuation)
                }
            }
            .navigationTitle("Изменить урок")
            .navigationBarTitleDisplayMode(.inline)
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
