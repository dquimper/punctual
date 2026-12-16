import Foundation

/// One way to snooze a full-screen meeting alert. The user picks which of these
/// are offered in Settings.
enum SnoozeOption: Hashable, Identifiable, Sendable {
    case minutes(Int)
    /// Remind again at the meeting's start time. Only meaningful before the start.
    case untilStart

    /// Every option the user can switch on, in display order.
    static let all: [SnoozeOption] = [.minutes(1), .minutes(2), .minutes(5), .minutes(10), .untilStart]

    /// What a fresh install offers.
    static let defaults: [SnoozeOption] = [.minutes(1), .minutes(5), .untilStart]

    /// Used when nothing else applies, e.g. "until it starts" after the start.
    static let fallback: SnoozeOption = .minutes(1)

    var id: String { storageKey }

    /// Stable string persisted in UserDefaults.
    var storageKey: String {
        switch self {
        case .minutes(let minutes): "\(minutes)"
        case .untilStart: "untilStart"
        }
    }

    init?(storageKey: String) {
        guard let option = Self.all.first(where: { $0.storageKey == storageKey }) else { return nil }
        self = option
    }

    /// Menu item and Settings label.
    var title: String {
        switch self {
        case .minutes(1): "1 minute"
        case .minutes(let minutes): "\(minutes) minutes"
        case .untilStart: "Until the meeting starts"
        }
    }

    /// Compact form for a single button: "Snooze 5 min", "Snooze until start".
    var shortTitle: String {
        switch self {
        case .minutes(let minutes): "\(minutes) min"
        case .untilStart: "until start"
        }
    }

    /// When the alert should come back, or nil if this option makes no sense now
    /// (`untilStart` once the meeting has started).
    func wakeDate(now: Date, meetingStart: Date) -> Date? {
        switch self {
        case .minutes(let minutes):
            now.addingTimeInterval(TimeInterval(minutes * 60))
        case .untilStart:
            meetingStart > now ? meetingStart : nil
        }
    }
}
