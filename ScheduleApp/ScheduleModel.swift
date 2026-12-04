import Foundation

struct Lesson: Identifiable, Codable {
    let id = UUID()
    let name: String
    let room: String
    let startTime: String
    let endTime: String
}

struct DaySchedule: Identifiable {
    let id = UUID()
    let dayName: String
    let lessons: [Lesson]
}

let scheduleData: [DaySchedule] = [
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
