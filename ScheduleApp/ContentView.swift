import SwiftUI

// 1. Верхний блок
struct TopStatusView: View {
    let currentTime: Date
    let nextLesson: Lesson?
    let selectedClass: String
    let onSelectClass: (String) -> Void
    let onEdit: () -> Void
    let onReset: () -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Menu {
                    Button("6.3", action: { onSelectClass("6.3") })
                    Button("6.4", action: { onSelectClass("6.4") })
                } label: {
                    HStack {
                        Image(systemName: "person.3")
                        Text(selectedClass).font(.headline)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.gray.opacity(0.3))
                    .cornerRadius(20)
                }
                
                Text("Расписание").font(.headline).foregroundColor(.secondary)
                Spacer()
                Button(action: onEdit) { Image(systemName: "pencil.circle").font(.title2) }
                Button(action: onReset) { Image(systemName: "arrow.counterclockwise").font(.title2) }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            Text(currentTime, style: .time)
                .font(.system(size: 70, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            
            if let nextLesson = nextLesson {
                VStack(spacing: 8) {
                    Text("Следующий урок:").font(.headline).foregroundColor(.gray)
                    Text(nextLesson.name).font(.title2).fontWeight(.bold).multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Label("\(nextLesson.startTime) - \(nextLesson.endTime)", systemImage: "clock")
                        if !nextLesson.room.isEmpty {
                            Label("\(nextLesson.room)", systemImage: "door.left.hand.open")
                        }
                    }
                    .font(.subheadline)
                }
                .padding(.vertical, 15)
                .padding(.horizontal)
                .frame(maxWidth: .infinity)
                .background(Color.blue.opacity(0.15))
                .cornerRadius(16)
                .padding(.horizontal, 16)
            } else {
                Text("Уроков больше нет 🎉").font(.title2).padding(.vertical, 20)
            }
        }
    }
}

// 2. Основной экран
struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @State private var showingEditSheet = false
    @State private var showingScheduleSheet = false
    
    // Вычисляем физический отступ снизу
    var physicalBottomPadding: CGFloat {
        let virtualHeight = UIScreen.main.bounds.height
        let physicalHeight = UIScreen.main.nativeBounds.height / UIScreen.main.nativeScale
        // Если виртуальный экран больше физического (твик XR на iPhone 8) - добавляем разницу
        return max(0, virtualHeight - physicalHeight)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                TopStatusView(
                    currentTime: currentTime,
                    nextLesson: getNextLesson(),
                    selectedClass: store.selectedClass,
                    onSelectClass: { store.selectedClass = $0 },
                    onEdit: { showingEditSheet = true },
                    onReset: {
                        store.schedules = ["6.3": defaultSchedule63]
                        store.save()
                    }
                )
                
                Spacer()
                
                Button(action: { showingScheduleSheet = true }) {
                    Label("Открыть расписание", systemImage: "calendar")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .padding(.horizontal, 16)
                        // Применяем умный отступ
                        .padding(.bottom, 20 + physicalBottomPadding)
                }
            }
            .ignoresSafeArea(.all, edges: .all)
        }
        .onReceive(timer) { input in
            self.currentTime = input
        }
        .sheet(isPresented: $showingEditSheet) {
            EditScheduleListView(store: store)
        }
        .sheet(isPresented: $showingScheduleSheet) {
            ScheduleListView(store: store)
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
            if lesson.startTime > currentTimeString { return lesson }
        }
        return nil
    }
}

// 3. Экран расписания
struct ScheduleListView: View {
    @ObservedObject var store: ScheduleStore
    @Environment(\.dismiss) var dismiss
    
    // Тот же умный отступ для шторки
    var physicalBottomPadding: CGFloat {
        let virtualHeight = UIScreen.main.bounds.height
        let physicalHeight = UIScreen.main.nativeBounds.height / UIScreen.main.nativeScale
        return max(0, virtualHeight - physicalHeight)
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("Расписание").font(.headline)
                    Spacer()
                    Button("Закрыть") { dismiss() }.font(.headline)
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                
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
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lesson.name).font(.headline)
                                        if !lesson.room.isEmpty {
                                            Text("Каб: \(lesson.room)").font(.subheadline).foregroundColor(.gray)
                                        }
                                    }
                                    Spacer()
                                    Text("\(lesson.startTime)\n\(lesson.endTime)")
                                        .font(.subheadline).foregroundColor(.secondary)
                                        .multilineTextAlignment(.trailing)
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 16)
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                                .cornerRadius(12)
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                    // Применяем умный отступ в самом низу списка
                    .padding(.bottom, 20 + physicalBottomPadding)
                }
            }
        }
        .ignoresSafeArea(.all, edges: .all)
    }
}

// 4. Экран редактирования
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
