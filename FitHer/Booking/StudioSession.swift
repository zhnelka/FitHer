import Foundation

// MARK: - Studio timetable

struct StudioSession: Equatable {
    let studio: String
    let activity: String
    let instructor: String
    let hour: Int
    let minute: Int
    let baseCents: Int
    let distanceMiles: Double
    let imageName: String
    let area: String

    static let timetable = [
        StudioSession(studio: "Garden Studio", activity: "Pilates", instructor: "Marina",
                      hour: 13, minute: 0, baseCents: 1_998, distanceMiles: 1.2,
                      imageName: "studioInterior", area: "Samal"),
        StudioSession(studio: "Flow Studio", activity: "Stretching", instructor: "Darina",
                      hour: 15, minute: 15, baseCents: 1_600, distanceMiles: 2.1,
                      imageName: "stretching", area: "Dostyk"),
        StudioSession(studio: "The Yoga Room", activity: "Yoga", instructor: "Aya",
                      hour: 18, minute: 0, baseCents: 1_800, distanceMiles: 1.6,
                      imageName: "yoga", area: "Medeu")
    ]

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Almaty") ?? .current
        return calendar
    }

    var timeLabel: String { String(format: "%02d:%02d", hour, minute) }

    func start(on day: Date) -> Date? {
        Self.calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day)
    }

    static func dateLabel(_ date: Date, includesTime: Bool = false) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = includesTime ? "EEE, MMM d · HH:mm" : "EEEE, MMM d"
        return formatter.string(from: date)
    }

    // Checkout amounts are simulated. Store prices in cents to preserve exact totals.
    func quote(discounted: Bool) -> StudioQuote {
        StudioQuote(base: baseCents, discount: discounted ? (baseCents + 5) / 10 : 0)
    }

    static func money(_ cents: Int) -> String {
        String(format: "$%d.%02d", cents / 100, cents % 100)
    }
}

struct StudioQuote {
    let base: Int
    let discount: Int
    var subtotal: Int { base - discount }
    var tax: Int { (subtotal + 5) / 10 }
    var total: Int { subtotal + tax }
}
