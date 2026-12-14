import Foundation
import Testing
@testable import OpenVoice

/// History against a real history.json, in a temporary folder of its own,
/// under the conditions it meets on users' Macs. Serialized: the tests set
/// AppSettings' Keep history and Keep for (in the test runner's defaults,
/// not the app's) and put them back.
@MainActor
@Suite(.serialized)
struct HistoryFileTests {
    private let folder: URL
    private var file: URL { folder.appendingPathComponent("history.json") }
    private var aside: URL { folder.appendingPathComponent("history.unreadable.json") }

    init() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("history-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    /// Runs `body` with Keep history and Keep for set, then puts them back.
    private func with(keep: Bool = true, days: Int = 0, _ body: () throws -> Void) rethrows {
        let settings = AppSettings.shared
        let (oldKeep, oldDays) = (settings.keepHistory, settings.historyKeepDays)
        settings.keepHistory = keep
        settings.historyKeepDays = days
        defer {
            settings.keepHistory = oldKeep
            settings.historyKeepDays = oldDays
            try? FileManager.default.removeItem(at: folder)
        }
        try body()
    }

    private func write(_ entries: [HistoryEntry]) throws {
        try JSONEncoder().encode(entries).write(to: file)
    }

    private func entry(_ text: String, daysAgo: Double = 0) -> HistoryEntry {
        HistoryEntry(id: UUID(), date: .now.addingTimeInterval(-daysAgo * 86_400), text: text, mode: .transcribe)
    }

    /// What history.json holds now; nil when it is missing or unreadable.
    private func load() -> [HistoryEntry]? {
        (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode([HistoryEntry].self, from: $0) }
    }

    private func text(_ url: URL) -> String? {
        try? String(contentsOf: url, encoding: .utf8)
    }

    // MARK: Loading

    /// A first launch: no file, nothing shown, nothing created until an add.
    @Test func noFileMeansEmpty() {
        with {
            let history = History(directory: folder)
            #expect(history.entries.isEmpty)
            #expect(history.fileSize == 0)
            #expect(!FileManager.default.fileExists(atPath: file.path))
        }
    }

    /// A history.json written by an earlier release (no app, session, raw or
    /// pin) loads as it is, and isn't set aside.
    @Test func aFileFromAnEarlierReleaseLoads() throws {
        try with {
            let old = #"""
            [{"id":"6F9619FF-8B86-D011-B42D-00CF4FC964FF","date":787000000,"text":"From 0.1.183","mode":"transcribe"},
             {"id":"7F9619FF-8B86-D011-B42D-00CF4FC964FF","date":786000000,"text":"Before modes"}]
            """#
            try Data(old.utf8).write(to: file)
            let history = History(directory: folder)
            #expect(history.entries.map(\.text) == ["From 0.1.183", "Before modes"])
            #expect(history.entries[1].mode == nil)
            #expect(!FileManager.default.fileExists(atPath: aside.path))
            #expect(history.fileSize > 0)
        }
    }

    /// A damaged file is set aside, not overwritten by the next add; a second
    /// damaged file replaces the first one set aside.
    @Test func aDamagedFileIsSetAsideNotOverwritten() throws {
        try with {
            try Data("{not json".utf8).write(to: file)
            let history = History(directory: folder)
            #expect(history.entries.isEmpty)
            #expect(text(aside) == "{not json")
            history.add("After the damage", mode: .transcribe)
            #expect(load()?.map(\.text) == ["After the damage"])
            #expect(text(aside) == "{not json")
        }
    }

    /// History off at launch deletes what an earlier run kept, the set-aside
    /// file too, and keeps nothing new.
    @Test func historyOffDeletesEverythingAtLaunch() throws {
        try with(keep: false) {
            try write([entry("secret")])
            try Data("{".utf8).write(to: aside)
            let history = History(directory: folder)
            #expect(history.entries.isEmpty)
            #expect(!FileManager.default.fileExists(atPath: file.path))
            #expect(!FileManager.default.fileExists(atPath: aside.path))
            history.add("not kept", mode: .transcribe)
            #expect(history.entries.isEmpty)
        }
    }

    // MARK: Keep for, the limit and maintenance

    /// At launch, entries older than Keep for go, and the file is rewritten.
    @Test func launchRemovesWhatIsOlderThanKeepFor() throws {
        try with(days: 7) {
            try write([entry("today"), entry("last month", daysAgo: 31)])
            let history = History(directory: folder)
            #expect(history.entries.map(\.text) == ["today"])
            #expect(load()?.map(\.text) == ["today"])
        }
    }

    /// Forever keeps a year-old entry; changing Keep for and pruning (as the
    /// picker does) then removes it.
    @Test func changingKeepForPrunesAtOnce() throws {
        try with(days: 0) {
            try write([entry("today"), entry("last year", daysAgo: 365)])
            let history = History(directory: folder)
            #expect(history.entries.count == 2)
            AppSettings.shared.historyKeepDays = 30
            history.prune()
            #expect(history.entries.map(\.text) == ["today"])
            #expect(load()?.count == 1)
        }
    }

    /// A file over the limit (an old build, or a long Forever) is cut to the
    /// newest 2000 at launch.
    @Test func moreThanTheLimitIsCutToTheNewest() throws {
        try with {
            try write((0..<2500).map { entry("\($0)", daysAgo: Double($0) / 100) })
            let history = History(directory: folder)
            #expect(history.entries.count == History.maxEntries)
            #expect(history.entries.first?.text == "0")
            #expect(history.entries.last?.text == "1999")
        }
    }

    /// Clear deletes everything, the set-aside file too.
    @Test func clearLeavesNothingBehind() throws {
        try with {
            try Data("{".utf8).write(to: file)
            let history = History(directory: folder)
            history.add("one", mode: .transcribe)
            history.clear()
            #expect(history.entries.isEmpty)
            #expect(load()?.isEmpty == true)
            #expect(!FileManager.default.fileExists(atPath: aside.path))
        }
    }

    /// Delete older than removes only older entries, and the size follows.
    @Test func deleteOlderThanAndTheSizeLine() throws {
        try with {
            try write([entry("today"), entry("last week", daysAgo: 8), entry("last month", daysAgo: 31)])
            let history = History(directory: folder)
            let before = history.fileSize
            history.deleteOlder(than: 7)
            #expect(history.entries.map(\.text) == ["today"])
            #expect(history.fileSize > 0 && history.fileSize < before)
            history.deleteOlder(than: 7)
            #expect(history.entries.count == 1)
        }
    }

    /// The file stays out of Time Machine after every write.
    @Test func theFileIsLeftOutOfBackups() {
        with {
            let history = History(directory: folder)
            history.add("one", mode: .transcribe)
            history.add("two", mode: .transcribe)
            #expect((try? file.resourceValues(forKeys: [.isExcludedFromBackupKey]))?.isExcludedFromBackup == true)
        }
    }

    /// Text in any script, emoji included, comes back as it was written.
    @Test func anyTextRoundTrips() {
        with {
            let texts = ["你好，世界。", "Ça va très bien 👍🏽", "مرحبا", "line one\nline two", String(repeating: "a", count: 8000)]
            let history = History(directory: folder)
            for text in texts { history.add(text, mode: .transcribe) }
            #expect(load()?.map(\.text) == texts.reversed())
            #expect(History(directory: folder).entries.map(\.text) == texts.reversed())
        }
    }
}

// MARK: Entry details (app, session, before clean-up)

extension HistoryFileTests {
    /// Each entry keeps its session, app and original through a save and a
    /// relaunch; a translation's original isn't stored twice.
    @Test func sessionAppAndOriginalSurviveARelaunch() {
        with {
            let history = History(directory: folder)
            let source = HistorySource(session: UUID(), app: "Slack", appID: "com.tinyspeck.slackmacgap")
            history.add("I think we should go.", mode: .transcribe, raw: "um so I think we should go", source: source)
            history.add("Bonjour.", mode: .translate, translation: "Hello.", raw: "Bonjour.", source: source)
            let back = History(directory: folder).entries
            #expect(back.map(\.session) == [source.session, source.session])
            #expect(back.allSatisfy { $0.app == "Slack" && $0.appID == "com.tinyspeck.slackmacgap" })
            #expect(back[1].raw == "um so I think we should go")
            #expect(back[0].raw == nil)
        }
    }

    /// An entry added without a session (a retried sentence, the Translate
    /// window) has none, and loads next to entries that do.
    @Test func entriesWithoutASessionMixWithNewOnes() {
        with {
            let history = History(directory: folder)
            history.add("retried", mode: .transcribe)
            history.add("live", mode: .transcribe, source: HistorySource(session: UUID(), app: nil, appID: nil))
            let back = History(directory: folder).entries
            #expect(back.map(\.text) == ["live", "retried"])
            #expect(back[0].session != nil && back[1].session == nil && back[0].app == nil)
        }
    }
}

// MARK: Sessions

extension HistoryFileTests {
    /// Deleting a card removes the sentences it shows and nothing else:
    /// not the rest of the session that search hides.
    @Test func deletingACardLeavesTheRest() {
        with {
            let history = History(directory: folder)
            let a = HistorySource(session: UUID(), app: nil, appID: nil)
            let b = HistorySource(session: UUID(), app: nil, appID: nil)
            history.add("a1", mode: .transcribe, source: a)
            history.add("b1", mode: .transcribe, source: b)
            history.add("a2", mode: .transcribe, source: a)
            history.add("lone", mode: .transcribe)
            let a1 = history.entries.filter { $0.text == "a1" }.map(\.id)
            history.remove(a1)
            #expect(History(directory: folder).entries.map(\.text) == ["lone", "a2", "b1"])
        }
    }

    /// A session going past midnight shows under both days, as one card in
    /// each; interleaved sessions (Agent between two dictations) stay apart.
    @Test func sessionsAcrossMidnightAndInterleaved() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let midnight = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14))!
        let s = UUID(), agent = UUID()
        func at(_ text: String, _ seconds: Double, _ session: UUID) -> HistoryEntry {
            HistoryEntry(id: UUID(), date: midnight.addingTimeInterval(seconds), text: text, mode: .transcribe, session: session)
        }
        let entries = [at("after", 60, s), at("question", 30, agent), at("before", -60, s), at("earlier", -120, s)]
        let days = History.byDay(entries, calendar: calendar)
        #expect(days.count == 2)
        #expect(History.bySession(days[0].entries).map { $0.map(\.text) } == [["after"], ["question"]])
        #expect(History.bySession(days[1].entries).map { $0.map(\.text) } == [["earlier", "before"]])
    }
}

// MARK: Filters

extension HistoryFileTests {
    /// Search and the filters narrow together, as the History tab applies
    /// them; an app with nothing left shows nothing, not everything.
    @Test func searchAndFiltersCombine() {
        func entry(_ text: String, _ mode: DictationMode, _ app: String?, output: String? = nil) -> HistoryEntry {
            HistoryEntry(id: UUID(), date: .now, text: text, mode: mode, translation: output, app: app)
        }
        let entries = [entry("Send the report", .transcribe, "Slack"), entry("Report is late", .translate, "Mail", output: "Le rapport"),
                       entry("Lunch?", .transcribe, "Slack"), entry("report again", .transcribe, nil)]
        let reports = History.matching(entries, "report")
        #expect(History.filtered(reports, mode: .transcribe, app: nil).map(\.text) == ["Send the report", "report again"])
        #expect(History.filtered(reports, mode: nil, app: "Mail").map(\.text) == ["Report is late"])
        #expect(History.filtered(History.matching(entries, "rapport"), mode: .translate, app: "Mail").count == 1)
        #expect(History.filtered(entries, mode: .respond, app: nil).isEmpty)
        #expect(History.filtered(entries, mode: nil, app: "Notes").isEmpty)
    }
}

// MARK: Pin and export

extension HistoryFileTests {
    /// A pin is saved, survives Keep for at launch and Delete older than,
    /// and unpinning lets the entry go; Clear removes pinned entries too.
    @Test func pinsAreSavedAndProtectFromAutomaticDeletes() throws {
        try with(days: 7) {
            let old = HistoryEntry(id: UUID(), date: .now.addingTimeInterval(-6 * 86_400), text: "address", mode: .transcribe)
            try write([old])
            let history = History(directory: folder)
            history.togglePin([old.id])
            AppSettings.shared.historyKeepDays = 1
            let relaunched = History(directory: folder)
            #expect(relaunched.entries.map(\.text) == ["address"])
            #expect(relaunched.entries[0].pinned == true)
            relaunched.deleteOlder(than: 1)
            #expect(relaunched.entries.count == 1)
            relaunched.togglePin([old.id])
            relaunched.prune()
            #expect(relaunched.entries.isEmpty)

            relaunched.add("new", mode: .transcribe)
            relaunched.togglePin(relaunched.entries.map(\.id))
            relaunched.clear()
            #expect(History(directory: folder).entries.isEmpty)
        }
    }

    /// Pinning a session pins every sentence; a session only partly pinned
    /// becomes fully pinned, and pinning again unpins it all.
    @Test func pinningASessionPinsAllItsSentences() {
        with {
            let history = History(directory: folder)
            let source = HistorySource(session: UUID(), app: nil, appID: nil)
            for text in ["one", "two", "three"] { history.add(text, mode: .transcribe, source: source) }
            let ids = history.entries.map(\.id)
            history.togglePin([ids[0]])
            history.togglePin(ids)
            #expect(history.entries.allSatisfy { $0.pinned == true })
            history.togglePin(ids)
            #expect(History(directory: folder).entries.allSatisfy { $0.pinned == nil })
        }
    }

    /// Export of nothing is just the title; export of what was added reads
    /// back in Markdown with the app, in any script.
    @Test func exportOfRealEntries() {
        with {
            #expect(History.markdown([]).trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("# "))
            #expect(!History.markdown([]).contains("##"))
            let history = History(directory: folder)
            let source = HistorySource(session: UUID(), app: "Notes", appID: "com.apple.Notes")
            history.add("你好。", mode: .transcribe, source: source)
            history.add("谢谢。", mode: .transcribe, source: source)
            let md = History.markdown(history.entries)
            #expect(md.contains("你好。谢谢。"))
            #expect(md.contains("→ Notes"))
            #expect(md.contains("## " + tr("Today", "今天")))
        }
    }
}
