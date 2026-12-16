import XCTest
@testable import Punctual

final class SnoozeOptionTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "SnoozeOptionTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    // MARK: - Option

    func testStorageKeysRoundTrip() {
        for option in SnoozeOption.all {
            XCTAssertEqual(SnoozeOption(storageKey: option.storageKey), option)
        }
        XCTAssertNil(SnoozeOption(storageKey: "37"), "only offered options are accepted")
        XCTAssertNil(SnoozeOption(storageKey: "nonsense"))
    }

    func testWakeDate() {
        let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
        let start = now.addingTimeInterval(120)

        XCTAssertEqual(SnoozeOption.minutes(5).wakeDate(now: now, meetingStart: start), now.addingTimeInterval(300))
        XCTAssertEqual(SnoozeOption.untilStart.wakeDate(now: now, meetingStart: start), start)
        XCTAssertNil(SnoozeOption.untilStart.wakeDate(now: start, meetingStart: start), "not before the start")
        XCTAssertNil(SnoozeOption.untilStart.wakeDate(now: start.addingTimeInterval(1), meetingStart: start))
    }

    // MARK: - Settings

    func testDefaultsWhenUnset() {
        XCTAssertEqual(AppSettings.enabledSnoozeOptions(defaults: defaults), SnoozeOption.defaults)
    }

    func testEnableAndDisableKeepDisplayOrder() {
        AppSettings.setSnoozeOption(.minutes(10), enabled: true, defaults: defaults)
        AppSettings.setSnoozeOption(.minutes(1), enabled: false, defaults: defaults)

        XCTAssertEqual(
            AppSettings.enabledSnoozeOptions(defaults: defaults),
            [.minutes(5), .minutes(10), .untilStart]
        )
    }

    func testLastOptionCannotBeDisabled() {
        defaults.set(["5"], forKey: AppSettings.snoozeOptionsKey)
        AppSettings.setSnoozeOption(.minutes(5), enabled: false, defaults: defaults)

        XCTAssertEqual(AppSettings.enabledSnoozeOptions(defaults: defaults), [.minutes(5)])
    }

    func testEmptyOrUnreadableStoredValueFallsBackToDefaults() {
        defaults.set([String](), forKey: AppSettings.snoozeOptionsKey)
        XCTAssertEqual(AppSettings.enabledSnoozeOptions(defaults: defaults), SnoozeOption.defaults)

        defaults.set(["bogus"], forKey: AppSettings.snoozeOptionsKey)
        XCTAssertEqual(AppSettings.enabledSnoozeOptions(defaults: defaults), SnoozeOption.defaults)
    }
}
