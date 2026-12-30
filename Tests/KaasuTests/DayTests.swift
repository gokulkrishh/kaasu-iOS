import Testing

@testable import Kaasu

struct DayTests {
    let today = Day(2026, 12, 29)

    @Test(arguments: [
        (Day(2026, 12, 29), "Today"), (Day(2026, 12, 28), "Yesterday"), (Day(2026, 11, 28), "28 Nov"),
        (Day(2025, 12, 28), "28 Dec 2025"),
    ])
    func readsAsWords(day: Day, text: String) {
        #expect(day.text(today: today) == text)
    }

    @Test(arguments: [
        (Day(2027, 1, 12), "in 14 days"), (Day(2026, 12, 30), "tomorrow"), (Day(2026, 12, 29), "today"),
        (Day(2026, 12, 28), "yesterday"), (Day(2026, 12, 19), "10 days ago"),
    ])
    func saysHowFarOff(day: Day, text: String) {
        #expect(day.distance(from: today) == text)
    }

    @Test func stepsBackOverAYear() {
        #expect(today.weekday == 3)
        #expect(Day(2027, 1, 2).weekday == 7)
        #expect(Day(2027, 1, 2).back(6) == Day(2026, 12, 27))
        #expect(today.back(0) == today)
    }
}
