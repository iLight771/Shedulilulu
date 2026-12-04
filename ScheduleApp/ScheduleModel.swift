import Foundation

struct Lesson: Identifiable, Codable {
    var id = UUID()
    var name: String
    var room: String
    var startTime: String
    var endTime: String
}

struct DaySchedule: Identifiable, Codable {
    var id = UUID()
    var dayName: String
    var lessons: [Lesson]
}

// Класс для хранения всего расписания разных классов
class ScheduleStore: ObservableObject {
    @Published var selectedClass: String = "6.3"
    @Published var schedules: [String: [DaySchedule]] = [:]
    
    init() {
        load()
    }
    
    // Загрузка из памяти телефона
    func load() {
        if let data = UserDefaults.standard.data(forKey: "saved_schedules"),
           let decoded = try? JSONDecoder().decode([String: [DaySchedule]].self, from: data) {
            self.schedules = decoded
        } else {
            // Если памяти нет, загружаем дефолтное расписание 6.3
            self.schedules = ["6.3": defaultSchedule63]
        }
    }
    
    // Сохранение в память
    func save() {
        if let encoded = try? JSONEncoder().encode(schedules) {
            UserDefaults.standard.set(encoded, forKey: "saved_schedules")
        }
    }
    
    // Получить расписание для текущего класса
    var currentSchedule: [DaySchedule] {
        return schedules[selectedClass] ?? defaultSchedule63
    }
    
    // Изменить урок
    func updateLesson(dayIndex: Int, lessonIndex: Int, newLesson: Lesson) {
        schedules[selectedClass]?[dayIndex].lessons[lessonIndex] = newLesson
        save()
    }
}

// Ваше дефолтное расписание (Пн-Пт)
let defaultSchedule63: [DaySchedule] = [
    DaySchedule(dayName: "Понедельник", lessons: [
        Lesson(name: "География", room: "Б3 6", startTime: "08:05", endTime: "08:45"),
        Lesson(name: "Труд", room: "Г1 15/21", startTime: "09:00", endTime: "09:40"),
        Lesson(name: "Литература", room: "Г3 9", startTime: "10:00", endTime: "10:40"),
        Lesson(name: "ИНО", room: "Г1 8/Г4 22", startTime: "11:00", endTime: "11:40"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "12:00", endTime: "12:40"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "12:50", endTime: "13:30"),
        Lesson(name: "Разговор о важном", room: "Б3 6", startTime: "13:40", endTime: "14:20")
    ]),
    DaySchedule(dayName: "Вторник", lessons: [
        Lesson(name: "Музыка", room: "Г4 21", startTime: "08:05", endTime: "08:45"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "09:00", endTime: "09:40"),
        Lesson(name: "Математика", room: "Г1 20", startTime: "10:00", endTime: "10:40"),
        Lesson(name: "Информатика", room: "", startTime: "11:00", endTime: "11:40"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "12:00", endTime: "12:40"),
        Lesson(name: "История", room: "Г2 9", startTime: "12:50", endTime: "13:30")
    ]),
    DaySchedule(dayName: "Среда", lessons: [
        Lesson(name: "Биология", room: "Г2 15", startTime: "08:05", endTime: "08:45"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "09:00", endTime: "09:40"),
        Lesson(name: "Математика", room: "Г1 20", startTime: "10:00", endTime: "10:40"),
        Lesson(name: "ИНО", room: "Г2 21/Г4 22", startTime: "11:00", endTime: "11:40"),
        Lesson(name: "История", room: "Г2 9", startTime: "12:00", endTime: "12:40"),
        Lesson(name: "Физкультура", room: "", startTime: "12:50", endTime: "13:30")
    ]),
    DaySchedule(dayName: "Четверг", lessons: [
        Lesson(name: "История", room: "Г2 9", startTime: "08:05", endTime: "08:45"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "09:00", endTime: "09:40"),
        Lesson(name: "Математика", room: "Г1 20", startTime: "10:00", endTime: "10:40"),
        Lesson(name: "Математика", room: "", startTime: "11:00", endTime: "11:40"),
        Lesson(name: "Труд", room: "Г1 15/21", startTime: "12:00", endTime: "12:40"),
        Lesson(name: "Литература", room: "Г3 9", startTime: "12:50", endTime: "13:30")
    ]),
    DaySchedule(dayName: "Пятница", lessons: [
        Lesson(name: "ИНО", room: "Г2 21/Г4 22", startTime: "08:05", endTime: "08:45"),
        Lesson(name: "Русский язык", room: "Г3 9", startTime: "09:00", endTime: "09:40"),
        Lesson(name: "Физкультура", room: "", startTime: "10:00", endTime: "10:40"),
        Lesson(name: "ИЗО", room: "Г1 8", startTime: "11:00", endTime: "11:40"),
        Lesson(name: "География", room: "Б3 6", startTime: "12:00", endTime: "12:40"),
        Lesson(name: "Математика", room: "Г1 20", startTime: "12:50", endTime: "13:30")
    ])
]
