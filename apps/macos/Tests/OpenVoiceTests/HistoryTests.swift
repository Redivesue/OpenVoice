import Foundation
import Testing
@testable import OpenVoice

struct HistoryTests {
    private func entry(_ text: String, translation: String? = nil) -> HistoryEntry {
        HistoryEntry(id: UUID(), date: .now, text: text, mode: .translate, translation: translation)
    }

    /// Search finds a word in what was said or in what came of it, in any
    /// case and with or without accents; an empty search shows everything.
    @Test func searchLooksAtWhatWasSaidAndWhatWasPasted() {
        let entries = [entry("See you at three", translation: "À tout à l'heure"), entry("Ship the release")]
        #expect(History.matching(entries, "ship").map(\.text) == ["Ship the release"])
        #expect(History.matching(entries, "a TOUT").map(\.text) == ["See you at three"])
        #expect(History.matching(entries, "  ").count == 2)
        #expect(History.matching(entries, "nothing").isEmpty)
    }
}

@MainActor
struct HistoryDayTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Toronto")!
        return calendar
    }

    private func at(_ text: String, _ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> HistoryEntry {
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
        return HistoryEntry(id: UUID(), date: date, text: text, mode: .transcribe)
    }

    /// Entries are grouped by the calendar day they were said on, newest day
    /// first, and keep their order within a day; midnight starts a new day.
    @Test func entriesAreGroupedByDay() {
        let entries = [at("late", 2026, 12, 14, 0, 5), at("before midnight", 2026, 12, 13, 23, 55),
                       at("morning", 2026, 12, 13, 9), at("last week", 2026, 12, 7, 12)]
        let days = History.byDay(entries, calendar: calendar)
        #expect(days.map { $0.entries.map(\.text) } == [["late"], ["before midnight", "morning"], ["last week"]])
        #expect(days.map(\.day) == [at("", 2026, 12, 14, 0).date, at("", 2026, 12, 13, 0).date, at("", 2026, 12, 7, 0).date])
        #expect(History.byDay([], calendar: calendar).isEmpty)
    }

    /// Today and Yesterday by name; other days by date, with the year only
    /// when it isn't this year.
    @Test func dayTitlesNameTodayAndYesterday() {
        let now = at("", 2026, 12, 14, 10).date
        #expect(History.dayTitle(at("", 2026, 12, 14, 0).date, now: now, calendar: calendar) == tr("Today", "今天"))
        #expect(History.dayTitle(at("", 2026, 12, 13, 0).date, now: now, calendar: calendar) == tr("Yesterday", "昨天"))
        let earlier = History.dayTitle(at("", 2026, 12, 8, 0).date, now: now, calendar: calendar)
        #expect(earlier.contains("8") && !earlier.contains("2026"))
        #expect(History.dayTitle(at("", 2025, 12, 8, 0).date, now: now, calendar: calendar).contains("2025"))
    }

    /// The app's language changes only the words: the Mac's region (date
    /// order) and 12- or 24-hour clock stay.
    @Test func theLocaleKeepsTheMacsRegionAndClock() {
        let date = at("", 2026, 12, 8, 15).date
        var style = Date.FormatStyle(date: .abbreviated, time: .shortened)
        style.timeZone = calendar.timeZone
        func shown(_ language: AppLanguage, _ mac: String) -> String {
            date.formatted(style.locale(History.locale(language, keeping: Locale(identifier: mac))))
        }
        #expect(shown(.english, "en_GB").hasPrefix("8 Dec 2026"))
        #expect(shown(.english, "en_GB").contains("15:00"))
        #expect(shown(.english, "en_US").contains("3:00"))
        #expect(shown(.english, "en_US@hours=h23").contains("15:00"))
        #expect(shown(.chinese, "de_DE").contains("12月8日"))
        #expect(shown(.chinese, "de_DE").contains("15:00"))
        #expect(History.locale(.chinese, keeping: Locale(identifier: "en_GB")).region == Locale.Region("GB"))
    }

    /// Other days are written in the app's language, whatever the Mac's is.
    @Test func dayTitlesFollowTheAppLanguage() {
        let settings = AppSettings.shared
        let old = settings.appLanguage
        defer { settings.appLanguage = old }
        let now = at("", 2026, 12, 14, 10).date, day = at("", 2026, 12, 8, 0).date
        settings.appLanguage = .chinese
        #expect(History.dayTitle(day, now: now, calendar: calendar).contains("12月"))
        settings.appLanguage = .english
        #expect(History.dayTitle(day, now: now, calendar: calendar).contains("Dec"))
    }
}

struct HistoryKeepForTests {
    private let now = Date(timeIntervalSince1970: 2_000_000_000)

    private func ago(_ days: Double) -> HistoryEntry {
        HistoryEntry(id: UUID(), date: now.addingTimeInterval(-days * 86_400), text: "\(days)", mode: .transcribe)
    }

    /// Keep for N days drops what is older than N days; Forever (0) keeps
    /// everything; both keep at most the newest `max`.
    @Test func oldEntriesGoAfterTheChosenDays() {
        let entries = [ago(0), ago(0.5), ago(6.9), ago(7.1), ago(40)]
        #expect(History.pruned(entries, keepDays: 1, now: now).map(\.text) == ["0.0", "0.5"])
        #expect(History.pruned(entries, keepDays: 7, now: now).map(\.text) == ["0.0", "0.5", "6.9"])
        #expect(History.pruned(entries, keepDays: 30, now: now).count == 4)
        #expect(History.pruned(entries, keepDays: 0, now: now).count == 5)
        #expect(History.pruned(entries, keepDays: 0, max: 2, now: now).map(\.text) == ["0.0", "0.5"])
    }

    /// Forever stays the default, as History kept entries before this setting.
    @Test func foreverIsTheDefaultChoice() {
        #expect(History.keepDayChoices.contains(0))
        #expect(History.maxEntries == 2000)
    }
}

@MainActor
struct HistoryStorageTests {
    /// The line under the list says how many entries, how big, and since when.
    @Test func theStorageLineCountsSizesAndDates() {
        let oldest = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 12))!
        let line = History.storageLine(count: 312, bytes: 84_000, oldest: oldest)
        #expect(line.contains("312"))
        #expect(line.contains("84 kB"))
        #expect(line.contains("2"))
        #expect(History.storageLine(count: 1, bytes: 300, oldest: nil).components(separatedBy: " · ").count == 2)
        // An oldest entry from another year says which year.
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 14))!
        let lastYear = Calendar.current.date(from: DateComponents(year: 2025, month: 11, day: 9, hour: 12))!
        #expect(History.storageLine(count: 2, bytes: 1, oldest: lastYear, now: now).contains("2025"))
        #expect(!History.storageLine(count: 2, bytes: 1, oldest: oldest, now: now).contains("2026"))
    }

    /// Delete older than ignores the safety limit and Keep for: it only
    /// removes entries older than the days chosen.
    @Test func deleteOlderThanKeepsEverythingNewer() {
        let now = Date.now
        let entries = (0..<5).map { HistoryEntry(id: UUID(), date: now.addingTimeInterval(Double(-$0) * 3 * 86_400),
                                                 text: "\($0)", mode: .transcribe) }
        #expect(History.pruned(entries, keepDays: 7, max: .max).map(\.text) == ["0", "1", "2"])
    }
}

struct HistoryEntryDetailsTests {
    /// What was heard is kept only when clean-up changed it.
    @Test func theOriginalIsKeptOnlyWhenItDiffers() {
        #expect(History.original("um so I think we should go", of: "I think we should go") == "um so I think we should go")
        #expect(History.original(" I think we should go ", of: "I think we should go") == nil)
        #expect(History.original("  ", of: "Hello") == nil)
        #expect(History.original(nil, of: "Hello") == nil)
    }

    /// A history.json from before these fields still loads, and a new entry
    /// keeps its session, app and original through a save.
    @Test func oldFilesStillLoadAndNewFieldsRoundTrip() throws {
        let old = #"[{"id":"6F9619FF-8B86-D011-B42D-00CF4FC964FF","date":786000000,"text":"Hello","mode":"transcribe"}]"#
        let loaded = try JSONDecoder().decode([HistoryEntry].self, from: Data(old.utf8))
        #expect(loaded.first?.text == "Hello")
        #expect(loaded.first?.session == nil && loaded.first?.app == nil && loaded.first?.raw == nil)

        let session = UUID()
        let entry = HistoryEntry(id: UUID(), date: .now, text: "Hello there", mode: .transcribe, raw: "uh hello there",
                                 session: session, app: "Slack", appID: "com.tinyspeck.slackmacgap")
        let back = try JSONDecoder().decode(HistoryEntry.self, from: JSONEncoder().encode(entry))
        #expect(back.session == session && back.app == "Slack" && back.appID == "com.tinyspeck.slackmacgap")
        #expect(back.raw == "uh hello there")
    }

    /// Search also finds an entry by its app, and by words clean-up removed.
    @Test func searchLooksAtTheAppAndTheWordsBeforeCleanUp() {
        let entries = [HistoryEntry(id: UUID(), date: .now, text: "Send it to Kanwal.", mode: .transcribe,
                                    raw: "send it to Cavell", app: "Slack"),
                       HistoryEntry(id: UUID(), date: .now, text: "Lunch?", mode: .transcribe, app: "Notes")]
        #expect(History.matching(entries, "cavell").map(\.text) == ["Send it to Kanwal."])
        #expect(History.matching(entries, "slack").map(\.text) == ["Send it to Kanwal."])
        #expect(History.matching(entries, "notes").map(\.text) == ["Lunch?"])
    }
}

struct HistorySessionTests {
    private func entry(_ text: String, _ session: UUID?) -> HistoryEntry {
        HistoryEntry(id: UUID(), date: .now, text: text, mode: .transcribe, session: session)
    }

    /// A session's sentences come together in the order they were said;
    /// entries without a session stay on their own.
    @Test func sentencesOfASessionAreGroupedInTheOrderSaid() {
        let a = UUID(), b = UUID()
        // Newest first, as History stores them.
        let entries = [entry("b2", b), entry("b1", b), entry("old", nil), entry("a3", a), entry("a2", a), entry("a1", a),
                       entry("older", nil)]
        #expect(History.bySession(entries).map { $0.map(\.text) } == [["b1", "b2"], ["old"], ["a1", "a2", "a3"], ["older"]])
        #expect(History.bySession([]).isEmpty)
    }

    /// A session reads as it was pasted: spaced, but not next to Chinese.
    @Test func aSessionIsJoinedLikeDictation() {
        #expect(History.joined(["Send the report.", "Thanks."]) == "Send the report. Thanks.")
        #expect(History.joined(["你好。", "谢谢。"]) == "你好。谢谢。")
        #expect(History.joined([]) == "")
    }
}

@Suite struct HistoryCopyTests {
    private func entry(_ text: String, _ mode: DictationMode, translation: String? = nil, answer: String? = nil) -> HistoryEntry {
        HistoryEntry(id: UUID(), date: .now, text: text, mode: mode, translation: translation, answer: answer)
    }

    /// Agent copies each question with its answer.
    @Test func agentCopiesQuestionsWithAnswers() {
        let text = History.copyText([entry("What time is it?", .respond, answer: "Ten."),
                                     entry("And tomorrow?", .respond, answer: "Sunny.")])
        #expect(text == "What time is it?\nTen.\n\nAnd tomorrow?\nSunny.")
    }

    /// Translate copies the translations; without one for each, the text.
    @Test func translateCopiesTranslationsWhenEachHasOne() {
        #expect(History.copyText([entry("Hallo.", .translate, translation: "Hello."),
                                  entry("Danke.", .translate, translation: "Thanks.")]) == "Hello. Thanks.")
        #expect(History.copyText([entry("Hallo.", .translate, translation: "Hello."),
                                  entry("Danke.", .translate)]) == "Hallo. Danke.")
    }
}

struct HistoryFilterTests {
    private func entry(_ text: String, _ mode: DictationMode?, _ app: String?) -> HistoryEntry {
        HistoryEntry(id: UUID(), date: .now, text: text, mode: mode, app: app)
    }

    /// Mode and app filters combine; nil shows all, and an entry from before
    /// modes were kept counts as Transcribe.
    @Test func filtersByModeAndApp() {
        let entries = [entry("a", .transcribe, "Slack"), entry("b", .translate, "Slack"), entry("c", .transcribe, "Notes"),
                       entry("d", nil, nil)]
        #expect(History.filtered(entries, mode: nil, app: nil).count == 4)
        #expect(History.filtered(entries, mode: .transcribe, app: nil).map(\.text) == ["a", "c", "d"])
        #expect(History.filtered(entries, mode: nil, app: "Slack").map(\.text) == ["a", "b"])
        #expect(History.filtered(entries, mode: .transcribe, app: "Slack").map(\.text) == ["a"])
        #expect(History.apps(in: entries) == ["Notes", "Slack"])
    }
}
