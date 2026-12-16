import Foundation

enum AppSettings {
    static let alertLeadTimeMinutesKey = "alertLeadTimeMinutes"
    static let calendarOverridesKey = "calendarEnabledOverrides"
    static let snoozeOptionsKey = "enabledSnoozeOptions"

    /// Minutes before the meeting start when the full-screen alert fires. Default: 1.
    static var alertLeadTimeMinutes: Int {
        UserDefaults.standard.object(forKey: alertLeadTimeMinutesKey) as? Int ?? 1
    }

    static var alertLeadTime: TimeInterval { TimeInterval(alertLeadTimeMinutes * 60) }

    // MARK: - Snooze options

    /// The snooze choices offered on the alert, in display order. Never empty:
    /// an unset or empty/unreadable value falls back to the defaults.
    static func enabledSnoozeOptions(defaults: UserDefaults = .standard) -> [SnoozeOption] {
        guard let stored = defaults.stringArray(forKey: snoozeOptionsKey) else {
            return SnoozeOption.defaults
        }
        let enabled = SnoozeOption.all.filter { stored.contains($0.storageKey) }
        return enabled.isEmpty ? SnoozeOption.defaults : enabled
    }

    /// Turns one option on or off. The last remaining option can't be turned off,
    /// so the alert always has a way to snooze.
    static func setSnoozeOption(_ option: SnoozeOption, enabled: Bool, defaults: UserDefaults = .standard) {
        var current = Set(enabledSnoozeOptions(defaults: defaults))
        if enabled {
            current.insert(option)
        } else if current.count > 1 {
            current.remove(option)
        }
        defaults.set(SnoozeOption.all.filter(current.contains).map(\.storageKey), forKey: snoozeOptionsKey)
    }

    // MARK: - Calendar selection

    /// Calendars the user has explicitly switched on or off in Settings, keyed by
    /// calendar ID. Calendars without an entry follow Google Calendar's own
    /// "selected" flag, so new calendars and existing installs behave as before
    /// until the user changes something.
    static func calendarOverrides(defaults: UserDefaults = .standard) -> [String: Bool] {
        defaults.dictionary(forKey: calendarOverridesKey) as? [String: Bool] ?? [:]
    }

    static func isCalendarEnabled(
        id: String, selectedInGoogle: Bool, defaults: UserDefaults = .standard
    ) -> Bool {
        isCalendarEnabled(id: id, selectedInGoogle: selectedInGoogle, overrides: calendarOverrides(defaults: defaults))
    }

    /// The one rule for whether Punctual watches a calendar: the user's explicit
    /// choice if there is one, otherwise Google Calendar's "selected" flag. Used by
    /// both the fetch and the Settings switches so they can't disagree.
    static func isCalendarEnabled(id: String, selectedInGoogle: Bool, overrides: [String: Bool]) -> Bool {
        overrides[id] ?? selectedInGoogle
    }

    static func setCalendar(id: String, enabled: Bool, defaults: UserDefaults = .standard) {
        var overrides = calendarOverrides(defaults: defaults)
        overrides[id] = enabled
        defaults.set(overrides, forKey: calendarOverridesKey)
    }
}
