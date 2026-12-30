import Foundation
import Testing
@testable import LegadoCore

// Each check is opt-in through its input file environment variable.
// No remote source or response is included in the application or normal test run.
struct BookSourceRemoteProbe {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["LEGADO_SOURCE_CHAIN_FILE"] != nil))
    func sampleReadingPipelines() async throws {
        let path = try #require(ProcessInfo.processInfo.environment["LEGADO_SOURCE_CHAIN_FILE"])
        let sources = try BookSourceImporter().decode(Data(contentsOf: URL(fileURLWithPath: path)))
        var reports: [BookSourceDebugReport] = []
        let transport = ProbeTransport()
        let keyword = ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_KEYWORD"] ?? "斗罗大陆"
        for source in sources {
            var report = await BookSourceDebugger(transport: transport).run(source: source, keyword: keyword)
            report.contentPreview = nil
            reports.append(report)
            print("SOURCE_CHAIN \(source.bookSourceName) " + String(decoding: try JSONEncoder().encode(report), as: UTF8.self))
        }
        if let output = ProcessInfo.processInfo.environment["LEGADO_SOURCE_CHAIN_OUTPUT"] {
            try JSONEncoder().encode(reports).write(to: URL(fileURLWithPath: output))
            try JSONEncoder().encode(await transport.records()).write(to: URL(fileURLWithPath: output + ".requests.json"))
        }
        #expect(reports.count == sources.count)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_FILE"] != nil))
    func sampleSearches() async throws {
        guard let path = ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_FILE"] else { return }
        let sources = try BookSourceImporter().decode(Data(contentsOf: URL(fileURLWithPath: path)))
        let transport = ProbeTransport()
        let service = BookSearchService(transport: transport, networkPolicy: .init(), history: .init())
        let keyword = ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_KEYWORD"] ?? "斗罗大陆"
        let page = Int(ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_PAGE"] ?? "1") ?? 1
        var rows: [[String: JSONValue]] = []
        for await outcome in service.searchOutcomes(keyword: keyword, page: page, sources: sources, maximumConcurrentSources: 3, includeDisabled: true) {
            let source = try #require(sources.first { $0.id == outcome.sourceID })
            let row: [String: JSONValue] = [
                "name": .string(source.bookSourceName), "source": .string(source.id),
                "count": .number(Double(outcome.books.count)),
                "books": .array(outcome.books.prefix(3).map { .object([
                    "name": .string($0.name), "url": .string($0.bookURL), "author": .string($0.author),
                    "cover": .string($0.coverURL ?? ""), "wordCount": .string($0.wordCount ?? "")
                ]) }),
                "diagnostics": .array(outcome.diagnostics.map { .object(["code": .string($0.code), "message": .string($0.message), "rule": .string($0.rule)]) })
            ]
            rows.append(row)
            print("SOURCE_PROBE " + JSONValue.object(row).stringValue)
        }
        let report = JSONValue.object(["keyword": .string(keyword), "page": .number(Double(page)), "outcomes": .array(rows.map(JSONValue.object)), "requests": .array(await transport.records())])
        if let output = ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_OUTPUT"] {
            try JSONEncoder().encode(report).write(to: URL(fileURLWithPath: output))
        }
        #expect(rows.count == Set(sources.map(\.id)).count)
    }

    /// Validate a pack through the importer, rejecting invalid entries and duplicate source IDs.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["LEGADO_AUDIT_IMPORT_CHECK"] != nil))
    func validateImportPack() throws {
        let path = try #require(ProcessInfo.processInfo.environment["LEGADO_AUDIT_IMPORT_CHECK"])
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let result = try BookSourceImporter().prepare(data: data, existing: [], duplicatePolicy: .fail)
        print("SOURCE_IMPORT \(result.inserted) sources, \(result.warnings.count) warnings")
    }

    /// Probe the first navigable Discover category and first listed book in each supplied source.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["LEGADO_SOURCE_EXPLORE_FILE"] != nil))
    func sampleExploreReadingPipelines() async throws {
        let environment = ProcessInfo.processInfo.environment
        let path = try #require(environment["LEGADO_SOURCE_EXPLORE_FILE"])
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let sources = try BookSourceImporter().decode(data)
        let transport = ProbeTransport()
        let explore = BookExploreService(transport: transport)
        let reader = NetworkBookService(transport: transport)
        let encoder = JSONEncoder()
        var reports: [ExploreReadingProbeReport] = []
        for source in sources {
            let report = await probeExploreReading(source: source, explore: explore, reader: reader)
            reports.append(report)
            let encoded = try encoder.encode(report)
            print("SOURCE_EXPLORE " + String(decoding: encoded, as: UTF8.self))
            #expect(report.reachedContent, "发现链路未读到有效正文：\(source.bookSourceName)")
        }
        if let output = environment["LEGADO_SOURCE_EXPLORE_OUTPUT"] {
            try encoder.encode(reports).write(to: URL(fileURLWithPath: output), options: .atomic)
        }
    }

    /// Follow the Discover pipeline for one source and keep metadata and diagnostics for each reached stage.
    private func probeExploreReading(
        source: BookSource,
        explore: BookExploreService,
        reader: NetworkBookService
    ) async -> ExploreReadingProbeReport {
        var report = ExploreReadingProbeReport(sourceID: source.id, sourceName: source.bookSourceName)
        let pageLimit = 5
        let categories = await explore.kinds(for: source)
        let navigable = categories.kinds.filter { $0.navigableURL != nil }
        report.steps.append(.init(stage: .categories, count: navigable.count, diagnostics: categories.diagnostics))
        guard let category = navigable.first else { return report }
        report.category = category.title

        let books = await explore.explore(source: source, kind: category, infoMap: categories.infoMap)
        report.steps.append(.init(stage: .explore, count: books.books.count, diagnostics: books.diagnostics))
        guard let sample = books.books.first else { return report }
        report.book = sample.name

        let detail = await reader.loadDetail(searchBook: sample, source: source)
        report.steps.append(.init(stage: .detail, diagnostics: detail.diagnostics))
        let toc = await reader.loadChapters(book: detail.book, source: source, maxPages: pageLimit)
        let readable = toc.chapters.filter { !$0.isVolume }
        report.steps.append(.init(stage: .toc, count: readable.count, diagnostics: toc.diagnostics))
        guard let chapter = readable.first else { return report }
        report.chapter = chapter.title

        let nextChapterURL = readable.dropFirst().first?.url
        let content = await reader.loadContent(
            book: detail.book, chapter: chapter, source: source,
            nextChapterURL: nextChapterURL, maxPages: pageLimit
        )
        let characters = content.content.trimmingCharacters(in: .whitespacesAndNewlines).count
        report.steps.append(.init(stage: .content, count: characters, diagnostics: content.diagnostics))
        return report
    }
}

private struct ExploreReadingProbeReport: Encodable {
    struct Step: Encodable {
        enum Stage: String, Encodable { case categories, explore, detail, toc, content }

        let stage: Stage
        // Counts navigable categories, books, readable chapters, or content characters for the given stage.
        var count: Int? = nil
        let diagnostics: [RuleDiagnostic]
    }

    let sourceID: String
    let sourceName: String
    var category: String?
    var book: String?
    var chapter: String?
    var steps: [Step] = []

    var reachedContent: Bool {
        guard let last = steps.last, last.stage == .content, let count = last.count, count > 0 else { return false }
        return !last.diagnostics.contains { $0.severity == .error }
    }
}

private actor ProbeTransport: HTTPTransport {
    private var values: [JSONValue] = []
    private let transport = URLSessionHTTPTransport()

    func data(for request: URLRequest) async throws -> HTTPResponse {
        do {
            let response = try await transport.data(for: request)
            var record: [String: JSONValue] = [
                "url": .string(request.url?.absoluteString ?? ""),
                "finalURL": .string(response.finalURL.absoluteString),
                "status": .number(Double(response.statusCode)),
                "bytes": .number(Double(response.data.count)),
                "preview": .string(String(response.decodedText.prefix(240)))
            ]
            if let directory = ProcessInfo.processInfo.environment["LEGADO_SOURCE_PROBE_SNAPSHOT_DIR"] {
                let folder = URL(fileURLWithPath: directory, isDirectory: true)
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let file = folder.appendingPathComponent(UUID().uuidString + ".response")
                try response.data.write(to: file)
                record["snapshot"] = .string(file.path)
            }
            values.append(.object(record))
            return response
        } catch {
            values.append(.object(["url": .string(request.url?.absoluteString ?? ""), "error": .string(error.localizedDescription)]))
            throw error
        }
    }

    func records() -> [JSONValue] { values }
}
