import Foundation

struct ClassBooking: Codable, Equatable, Identifiable {
    let id: UUID
    let activity: String
    let studio: String
    let start: Date
    let totalCents: Int
    let placedAt: Date
    var cancelled: Bool
}

enum BookingError: LocalizedError {
    case noMember, alreadyBooked, expiredSession, missingBooking, damagedHistory

    var errorDescription: String? {
        switch self {
        case .noMember: return "Open a local member profile before booking."
        case .alreadyBooked: return "You already have a booking for this class."
        case .expiredSession: return "This class has already started. Choose another date."
        case .missingBooking: return "This booking is no longer available."
        case .damagedHistory: return "Your bookings could not be read. Please reopen the app."
        }
    }
}

// MARK: - Local member bookings

@MainActor
struct BookingStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func history(for email: String?) throws -> [ClassBooking] {
        let key = try accountKey(email)
        guard let data = defaults.data(forKey: key) else { return [] }
        do {
            return try JSONDecoder().decode([ClassBooking].self, from: data)
        } catch {
            throw BookingError.damagedHistory
        }
    }

    @discardableResult
    func reserve(_ session: StudioSession, on date: Date, member: String?, discounted: Bool = false, now: Date = .now) throws -> ClassBooking {
        var bookings = try history(for: member)
        guard let start = session.start(on: date), start > now else { throw BookingError.expiredSession }
        guard !bookings.contains(where: { !$0.cancelled && $0.start == start && $0.studio == session.studio })
        else { throw BookingError.alreadyBooked }
        let booking = ClassBooking(id: UUID(), activity: session.activity, studio: session.studio, start: start,
                                   totalCents: session.quote(discounted: discounted).total, placedAt: now, cancelled: false)
        bookings.insert(booking, at: 0)
        try write(bookings, for: member)
        return booking
    }

    func cancel(_ id: UUID, member: String?, now: Date = .now) throws {
        var bookings = try history(for: member)
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { throw BookingError.missingBooking }
        guard bookings[index].start > now else { throw BookingError.expiredSession }
        bookings[index].cancelled = true
        try write(bookings, for: member)
    }

    private func accountKey(_ email: String?) throws -> String {
        let member = email?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        guard !member.isEmpty else { throw BookingError.noMember }
        return "fitHer.bookings.v1." + member
    }

    private func write(_ items: [ClassBooking], for email: String?) throws {
        let data = try JSONEncoder().encode(items)
        defaults.set(data, forKey: try accountKey(email))
    }
}
