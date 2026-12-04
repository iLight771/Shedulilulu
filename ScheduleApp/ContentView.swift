import SwiftUI

struct ContentView: View {
    @StateObject private var store = ScheduleStore()
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @State private var showingEditSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // --- ВЕРХНИЙ БЛОК (Время и Следующий урок) ---
                // Убрали ScrollView и maxHeight, чтобы блок занимал нужное место и не растягивался
                VStack(spacing: 20) {
                    Text(currentTime, style: .time)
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
                                .minimumScaleFactor(0.7)
                            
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
                        .padding(.horizontal)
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
                .padding(.bottom, 20) // Небольшой отступ снизу
                
                // --- НИЖНИЙ БЛОК (Список уроков) ---
                // Список теперь занимает всё оставшееся место на экране
                List {
                    ForEach(Array(store.currentSchedule.enumerated()), id: \.element.id) { dayIndex, day in
                        Section(header: Text(day.dayName).font(.headline).foregroundColor(.primary)) {
                            ForEach(day.lessons) { lesson in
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
                    }
                }
                .listStyle(.insetGrouped)
                .onReceive(timer) { input in
                    self.currentTime = input
                }
                // Растягиваем список на всё доступное пространство
                .frame(maxHeight: .infinity)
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
