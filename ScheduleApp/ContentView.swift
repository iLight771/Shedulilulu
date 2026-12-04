import SwiftUI

struct ContentView: View {
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text(currentTime, style: .time)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                if let nextLesson = getNextLesson() {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Следующий урок:")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text(nextLesson.name)
                            .font(.title)
                            .fontWeight(.bold)
                        HStack {
                            Image(systemName: "clock")
                            Text("\(nextLesson.startTime) - \(nextLesson.endTime)")
                        }
                        .font(.title3)
                        
                        if !nextLesson.room.isEmpty {
                            HStack {
                                Image(systemName: "door.left.hand.open")
                                Text("Кабинет: \(nextLesson.room)")
                            }
                            .font(.title3)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                } else {
                    Text("Уроков больше нет 🎉")
                        .font(.title2)
                }
                
                List(getTodaySchedule()) { lesson in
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
                }
                .listStyle(.plain)
            }
            .navigationTitle("Расписание 6.3")
            .onReceive(timer) { input in
                self.currentTime = input
            }
        }
    }
    
    func getTodaySchedule() -> [Lesson] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: currentTime)
        let index = weekday - 2 // Воскресенье = 1, Понедельник = 2
        if index >= 0 && index < scheduleData.count {
            return scheduleData[index].lessons
        }
        return []
    }
    
    func getNextLesson() -> Lesson? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let currentTimeString = formatter.string(from: currentTime)
        
        for lesson in getTodaySchedule() {
            if lesson.startTime > currentTimeString {
                return lesson
            }
        }
        return nil
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
