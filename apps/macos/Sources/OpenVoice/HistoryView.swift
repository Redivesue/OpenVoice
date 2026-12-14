import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// The History tab: every pasted sentence, newest first and grouped by day,
/// kept by History so it survives a restart.
struct HistoryView: View {
    @ObservedObject private var history = History.shared
    @ObservedObject private var settings = AppSettings.shared
    @State private var query = ""
    /// The start of today, moved on at midnight, so Today and Yesterday
    /// stay right while the window is open.
    @State private var today = Calendar.current.startOfDay(for: .now)
    @State private var confirmingClear = false
    /// The mode and app shown; nil shows all.
    @State private var modeFilter: DictationMode?
    @State private var appFilter: String?

    var body: some View {
        let apps = History.apps(in: history.entries)
        // A filter on an app no entry has any more (its last one deleted)
        // is off, so it can't hide everything with no picker to clear it.
        let app = appFilter.flatMap { apps.contains($0) ? $0 : nil }
        let shown = History.filtered(History.matching(history.entries, query), mode: modeFilter, app: app)
        VStack(alignment: .leading, spacing: 0) {
            // The switch first, as a card: whether anything is kept at all.
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: settings.keepHistory ? "clock.arrow.circlepath" : "clock.badge.xmark")
                        .font(.title2)
                        .foregroundStyle(settings.keepHistory ? Color.accentColor : Color.secondary)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr("Keep history", "保存历史记录"))
                            .font(.body.weight(.medium))
                        Text(tr("On this Mac only, not in Time Machine backups. Turning it off deletes what was kept.",
                                "只保存在本机，不进入 Time Machine 备份。关闭后会删除已保存的记录。"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Toggle("", isOn: $settings.keepHistory)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        // Off means nothing kept: what was kept goes too.
                        .onChange(of: settings.keepHistory) { _, keep in
                            if !keep { history.clear() }
                        }
                }
                if settings.keepHistory {
                    Divider()
                    HStack {
                        Text(tr("Keep for", "保留时长"))
                        Spacer()
                        // Named for VoiceOver; the name is shown once, by the Text.
                        Picker(tr("Keep for", "保留时长"), selection: $settings.historyKeepDays) {
                            ForEach(History.keepDayChoices, id: \.self) { days in
                                Text(History.keepForLabel(days)).tag(days)
                            }
                        }
                        .labelsHidden()
                        .fixedSize()
                        .onChange(of: settings.historyKeepDays) { history.prune() }
                    }
                }
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.primary.opacity(0.05)))
            .padding([.horizontal, .top], 20)
            .padding(.bottom, 12)

            FailedSentencesSection()

            if !history.entries.isEmpty {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField(tr("Search", "搜索"), text: $query)
                        .textFieldStyle(.roundedBorder)
                    Menu(tr("Delete older than", "删除早于")) {
                        ForEach(History.keepDayChoices.filter { $0 > 0 }, id: \.self) { days in
                            Button(History.keepForLabel(days)) { history.deleteOlder(than: days) }
                        }
                    }
                    .fixedSize()
                    Button(tr("Export…", "导出…")) { export(shown) }
                        .help(tr("Save what is shown as Markdown", "将当前显示的记录保存为 Markdown"))
                    Button(tr("Clear", "清空"), role: .destructive) { confirmingClear = true }
                        .confirmationDialog(tr("Delete all history?", "删除全部历史记录？"), isPresented: $confirmingClear) {
                            Button(tr("Delete All", "全部删除"), role: .destructive) { history.clear() }
                        } message: {
                            Text(tr("Every entry is deleted from this Mac. This can't be undone.",
                                    "所有记录都会从本机删除，且无法恢复。"))
                        }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
                HStack {
                    Picker(tr("Mode", "模式"), selection: $modeFilter) {
                        Text(tr("All", "全部")).tag(DictationMode?.none)
                        ForEach([DictationMode.transcribe, .translate, .respond, .summarize], id: \.self) { mode in
                            Text(mode.label).tag(Optional(mode))
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    if !apps.isEmpty {
                        Picker(tr("App", "应用"), selection: $appFilter) {
                            Text(tr("All apps", "全部应用")).tag(String?.none)
                            ForEach(apps, id: \.self) { app in
                                Text(app).tag(Optional(app))
                            }
                        }
                        .labelsHidden()
                        .fixedSize()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
                HStack {
                    Text(tr("Click an entry to expand it; copy it to paste it again, or delete it.",
                            "点击一条记录可展开；复制后可再次粘贴，也可以删除。"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
            }

            if history.entries.isEmpty && !settings.keepHistory {
                ContentUnavailableView(
                    tr("History is off", "历史记录已关闭"),
                    systemImage: "clock.arrow.circlepath",
                    description: Text(tr("Turn on Keep history to see what you dictate here.", "打开「保存历史记录」后，听写内容会出现在这里。"))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if history.entries.isEmpty {
                ContentUnavailableView(
                    tr("No history yet", "暂无历史记录"),
                    systemImage: "clock.arrow.circlepath",
                    description: Text(tr("Transcribe, translate or ask Agent something and it'll show up here.", "转写、翻译或向 Agent 提问后，结果会出现在这里。"))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if shown.isEmpty {
                ContentUnavailableView.search(text: query.isEmpty ? (modeFilter?.label ?? app ?? "") : query)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // One section per day, newest first, so a long history
                // reads like a diary rather than one long list.
                List {
                    ForEach(History.byDay(shown), id: \.day) { group in
                        Section {
                            // A session's sentences as one card; a lone entry as itself.
                            ForEach(History.bySession(group.entries), id: \.first!.id) { session in
                                if session.count == 1 {
                                    HistoryRow(entry: session[0])
                                } else {
                                    SessionRow(entries: session)
                                }
                            }
                        } header: {
                            HStack {
                                Text(History.dayTitle(group.day, now: today))
                                Spacer()
                                Text("\(group.entries.count)")
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }
                .listStyle(.inset)
                Text(History.storageLine(count: history.entries.count, bytes: history.fileSize,
                                         oldest: history.entries.last?.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
            }
        }
        .frame(minWidth: 480, minHeight: 360)
        // Dates and times in the app's language, not the Mac's.
        .environment(\.locale, History.locale)
        // At midnight: Today and Yesterday move on, and what Keep for no
        // longer keeps goes, even with the app left running for days.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            today = Calendar.current.startOfDay(for: .now)
            history.prune()
        }
        .onAppear { history.prune() }
        .onChange(of: apps) { _, apps in
            if let appFilter, !apps.contains(appFilter) { self.appFilter = nil }
        }
    }

    /// Saves `entries` (what search and the filters show) as a Markdown file
    /// the user picks.
    private func export(_ entries: [HistoryEntry]) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = tr("OpenVoice history.md", "OpenVoice 历史记录.md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try History.markdown(entries).write(to: url, atomically: true, encoding: .utf8)
        } catch {
            // Say so, rather than leave the user looking for a file that
            // was never written (a read-only folder, a full disk).
            let alert = NSAlert(error: error)
            alert.messageText = tr("Couldn't export History", "无法导出历史记录")
            alert.runModal()
        }
    }
}

private struct HistoryRow: View {
    let entry: HistoryEntry
    @State private var isExpanded = false
    /// Briefly true after a copy, to swap the icon for "Copied": the copy
    /// itself is silent, so this shows the click registered.
    @State private var justCopied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: (entry.mode ?? .transcribe).iconName)
                    .foregroundStyle(.secondary)
                Text((entry.mode ?? .transcribe).label)
                if let app = entry.app {
                    Text("→ \(app)")
                }
                // The day is the section's header.
                Text(entry.date, style: .time)
                Spacer()
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundStyle(.tertiary)
                PinButton(ids: [entry.id], pinned: entry.pinned == true)
                Button {
                    copyToClipboard()
                } label: {
                    if justCopied {
                        Label(tr("Copied", "已复制"), systemImage: "checkmark")
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(.green)
                    } else {
                        Image(systemName: "doc.on.doc")
                    }
                }
                .buttonStyle(.plain)
                .help(tr("Copy to clipboard", "复制到剪贴板"))
                Button {
                    History.shared.remove(entry.id)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.plain)
                .help(tr("Delete", "删除"))
            }
            .font(.caption2)
            .foregroundStyle(.secondary)

            Text(entry.text)
                .font(.body)
                .lineLimit(isExpanded ? nil : 2)
                .textSelection(.enabled)
            // What was heard before clean-up, when it differs: open the entry to see it.
            if isExpanded, let raw = entry.raw {
                (Text(tr("Before clean-up: ", "整理前：")).bold() + Text(raw))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            if let output = entry.output, !output.isEmpty {
                Text("→ \(output)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(isExpanded ? nil : 2)
                    .textSelection(.enabled)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.15)) {
                isExpanded.toggle()
            }
        }
    }

    private func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(entry.output ?? entry.text, forType: .string)
        withAnimation(.easeInOut(duration: 0.1)) {
            justCopied = true
        }
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.easeInOut(duration: 0.2)) {
                justCopied = false
            }
        }
    }
}

/// A session of several entries as one card: the sentences joined, as they
/// were pasted. Open it to see each sentence, to copy or delete one.
private struct SessionRow: View {
    let entries: [HistoryEntry]
    @State private var isExpanded = false
    @State private var justCopied = false

    private var mode: DictationMode { entries[0].mode ?? .transcribe }
    private var text: String { History.joined(entries.map(\.text)) }
    /// The translations or summaries joined; none for Agent, whose answers
    /// only make sense next to their questions.
    private var output: String? {
        let outputs = entries.compactMap(\.output)
        return mode == .respond || outputs.count != entries.count ? nil : History.joined(outputs)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: mode.iconName)
                    .foregroundStyle(.secondary)
                Text(mode.label)
                if let app = entries[0].app {
                    Text("→ \(app)")
                }
                Text(entries[0].date, style: .time)
                Text(mode == .respond
                     ? tr("· \(entries.count) exchanges", "· \(entries.count) 轮问答")
                     : tr("· \(entries.count) sentences", "· \(entries.count) 句"))
                Spacer()
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundStyle(.tertiary)
                // The whole session, also its sentences search or the other
                // day hides: a pin keeps all of them.
                let session = History.wholeSessions(entries, in: History.shared.entries)
                PinButton(ids: session, pinned: History.shared.entries
                    .filter { session.contains($0.id) }.allSatisfy { $0.pinned == true })
                Button {
                    copyToClipboard()
                } label: {
                    if justCopied {
                        Label(tr("Copied", "已复制"), systemImage: "checkmark")
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(.green)
                    } else {
                        Image(systemName: "doc.on.doc")
                    }
                }
                .buttonStyle(.plain)
                .help(tr("Copy these sentences", "复制这些句子"))
                Button {
                    History.shared.remove(entries.map(\.id))
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.plain)
                .help(tr("Delete these sentences", "删除这些句子"))
            }
            .font(.caption2)
            .foregroundStyle(.secondary)

            if isExpanded {
                ForEach(entries) { entry in
                    HistoryRow(entry: entry)
                        .padding(.leading, 12)
                }
            } else {
                Text(text)
                    .font(.body)
                    .lineLimit(2)
                if let output {
                    Text("→ \(output)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.15)) {
                isExpanded.toggle()
            }
        }
    }

    private func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(History.copyText(entries), forType: .string)
        withAnimation(.easeInOut(duration: 0.1)) {
            justCopied = true
        }
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.easeInOut(duration: 0.2)) {
                justCopied = false
            }
        }
    }
}

/// Pins entries so Keep for and Delete older than leave them, or unpins them.
private struct PinButton: View {
    let ids: [UUID]
    let pinned: Bool

    var body: some View {
        Button {
            History.shared.togglePin(ids)
        } label: {
            Image(systemName: pinned ? "pin.fill" : "pin")
                .foregroundStyle(pinned ? Color.orange : Color.secondary)
        }
        .buttonStyle(.plain)
        .help(pinned ? tr("Unpin", "取消固定") : tr("Pin: Keep for and Delete older than leave it", "固定：不会被自动删除"))
    }
}

/// Sentences that failed, then failed again when retried at once: Retry sends
/// one again, and a result is copied and added to History. Shown even with
/// history off: their audio is in memory only, until the app quits.
private struct FailedSentencesSection: View {
    @ObservedObject private var failed = FailedSentences.shared

    var body: some View {
        if !failed.items.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(tr("Failed sentences, kept until you quit. Retry copies the result and adds it here.",
                        "失败的句子，保留到退出应用为止。重试成功后会复制结果并加入这里。"))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                ForEach(failed.items) { item in
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        VStack(alignment: .leading, spacing: 2) {
                            (Text(item.mode.label) + Text(" · ") + Text(item.date, style: .time))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(item.message)
                                .font(.callout)
                                .lineLimit(2)
                        }
                        Spacer()
                        if item.retrying {
                            ProgressView().controlSize(.small)
                        } else {
                            Button(tr("Retry", "重试")) { Task { await failed.retry(item.id) } }
                        }
                        Button {
                            failed.discard(item.id)
                        } label: {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .help(tr("Discard this sentence", "丢弃这句话"))
                        .disabled(item.retrying)
                    }
                }
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.orange.opacity(0.08)))
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
    }
}
