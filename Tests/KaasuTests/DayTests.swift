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

    @Test func findsTheNextSuchDayOfAMonth() {
        #expect(today.next(dayOfMonth: 5) == Day(2027, 1, 5))
        #expect(today.next(dayOfMonth: 31) == Day(2026, 12, 31))
        #expect(today.next(dayOfMonth: 29) == today)
        #expect(Day(2027, 2, 1).next(dayOfMonth: 31) == Day(2027, 2, 28))
    }

    @Test func survivesADatePicker() {
        #expect(Day(date: today.date) == today)
    }
}
