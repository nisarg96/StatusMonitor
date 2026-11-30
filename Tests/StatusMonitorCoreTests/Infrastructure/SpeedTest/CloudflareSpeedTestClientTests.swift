import Foundation
import Testing
@testable import StatusMonitorCore

// Every request in this file is answered by SpeedTestStubProtocol. The base URL uses the reserved .invalid host,
// so a request that escaped the stub could not reach a real server either.

@Suite("CloudflareSpeedTestClient", .serialized, .timeLimit(.minutes(1)))
struct CloudflareSpeedTestClientTests {
    private let testBase = URL(string: "https://speed.test.invalid")!

    private var fastTuning: CloudflareSpeedTestClient.Tuning {
        CloudflareSpeedTestClient.Tuning(
            parallelStreams: 2,
            downloadRequestBytes: 200_000,
            uploadBodyBytes: 50_000,
            downloadCap: Int64.max,
            uploadCap: Int64.max,
            latencyRequests: 3,
            warmUpCeiling: 0.1,
            measuredDuration: 0.3,
            sampleInterval: 0.05,
            uploadCountingDelay: 0
        )
    }

    private func makeClient(tuning: CloudflareSpeedTestClient.Tuning? = nil) -> CloudflareSpeedTestClient {
        CloudflareSpeedTestClient(
            baseURL: testBase,
            makeConfiguration: {
                let configuration = URLSessionConfiguration.ephemeral
                configuration.protocolClasses = [SpeedTestStubProtocol.self]
                return configuration
            },
            clock: CloudflareSpeedTestClient.systemClock,
            tuning: tuning ?? fastTuning
        )
    }

    private func expectNoUnexpectedRequests() {
        #expect(SpeedTestStubBook.shared.unexpectedRequests.isEmpty)
    }

    @Test("the default base URL is the Cloudflare endpoint")
    func defaultBaseURL() {
        #expect(CloudflareSpeedTestClient.defaultBaseURL.absoluteString == "https://speed.cloudflare.com")
    }

    @Test("a download run returns a download rate, and packet loss is not measured")
    func downloadRunReturnsResult() async throws {
        SpeedTestStubBook.shared.reset { path, bytes in
            path == "/__down" ? .respond(status: 200, bodyBytes: bytes ?? 0) : .respond(status: 200, bodyBytes: 0)
        }
        let log = SpeedTestProgressLog()
        let result = try await makeClient().run { log.record($0) }
        let downloadMbps = try #require(result.downloadMbps)
        #expect(downloadMbps > 0)
        #expect(result.uploadMbps != nil)
        #expect(result.packetLossPercent == nil)
        expectNoUnexpectedRequests()
    }

    /**
     Checks the rates and latency of one stubbed run against loose ranges.

     The URLSession delegate threads call the clock in no fixed order, and the stub answers instantly, so no
     exact Mbit/s value is stable at client level. The exact arithmetic is pinned in `SpeedTestWindowTests`.
     Latency comes from timed stub round trips, so only its sign is asserted: it is nil or non-negative.

     The upload cap is not tested here. `SpeedTestStubProtocol` drains the upload body without counting it, so a
     test could not observe the counted upload bytes, and faking that would prove nothing. The download cap is
     likewise not observable as a byte count at client level. Its limit is pinned by
     `SpeedTestWindowTests.dataCapEndsWindow`, and `downloadCapEndsPhaseEarly` checks that it ends the phase early.
     */
    @Test("download and upload rates are finite and in a loose range, and latency is nil or non-negative")
    func ratesAndLatencyInLooseRange() async throws {
        SpeedTestStubBook.shared.reset { _, bytes in .respond(status: 200, bodyBytes: bytes ?? 0) }
        let result = try await makeClient().run { _ in }
        let downloadMbps = try #require(result.downloadMbps)
        let uploadMbps = try #require(result.uploadMbps)
        #expect(downloadMbps.isFinite && downloadMbps > 0 && downloadMbps < 1_000_000)
        #expect(uploadMbps.isFinite && uploadMbps >= 0 && uploadMbps < 1_000_000)
        if let latencyMs = result.latencyMs {
            #expect(latencyMs >= 0)
        }
        expectNoUnexpectedRequests()
    }

    @Test("progress arrives in the order latency, download, upload")
    func progressOrder() async throws {
        SpeedTestStubBook.shared.reset { _, bytes in .respond(status: 200, bodyBytes: bytes ?? 0) }
        let log = SpeedTestProgressLog()
        _ = try await makeClient().run { log.record($0) }
        let phases = log.phases
        #expect(phases.first == "latency")
        #expect(phases.filter { $0 == "latency" }.count == 1)
        let lastDownload = try #require(phases.lastIndex(of: "download"))
        let firstUpload = try #require(phases.firstIndex(of: "upload"))
        #expect(lastDownload < firstUpload)
        expectNoUnexpectedRequests()
    }

    @Test("an upload run completes with an upload rate")
    func uploadRunReturnsRate() async throws {
        SpeedTestStubBook.shared.reset { _, bytes in .respond(status: 200, bodyBytes: bytes ?? 0) }
        let result = try await makeClient().run { _ in }
        let uploadMbps = try #require(result.uploadMbps)
        #expect(uploadMbps >= 0)
        expectNoUnexpectedRequests()
    }

    @Test("the download data cap ends the download phase before the measured duration")
    func downloadCapEndsPhaseEarly() async throws {
        SpeedTestStubBook.shared.reset { _, bytes in .respond(status: 200, bodyBytes: bytes ?? 0) }
        var tuning = fastTuning
        tuning.downloadCap = 100_000
        tuning.measuredDuration = 5
        let log = SpeedTestProgressLog()
        let started = Date()
        _ = try await makeClient(tuning: tuning).run { log.record($0) }
        let firstUpload = try #require(log.all.first { $0.progress.isUpload })
        #expect(firstUpload.at.timeIntervalSince(started) < 2.5)
        expectNoUnexpectedRequests()
    }

    @Test("one download stream failing does not fail the run while another succeeds")
    func partialStreamFailure() async throws {
        let counter = SpeedTestCallCounter()
        SpeedTestStubBook.shared.reset { path, bytes in
            if path == "/__down", (bytes ?? 0) > 0, counter.next() == 1 {
                return .respond(status: 500, bodyBytes: 0)
            }
            return .respond(status: 200, bodyBytes: bytes ?? 0)
        }
        let result = try await makeClient().run { _ in }
        let downloadMbps = try #require(result.downloadMbps)
        #expect(downloadMbps > 0)
        expectNoUnexpectedRequests()
    }

    @Test("a redirect to another host is not followed and fails the run")
    func redirectToOtherHostRefused() async {
        SpeedTestStubBook.shared.reset { path, bytes in
            if path == "/__down", (bytes ?? 0) > 0 {
                return .redirect(location: "https://other.test.invalid/__down?bytes=\(bytes ?? 0)")
            }
            return .respond(status: 200, bodyBytes: bytes ?? 0)
        }
        await #expect(throws: SpeedTestError.serviceUnavailable) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }

    @Test("only same-host https redirects are allowed")
    func redirectPolicy() throws {
        let original = try #require(URL(string: "https://speed.test.invalid/__down?bytes=1"))
        let sameHost = URL(string: "https://SPEED.test.invalid/other")
        #expect(SpeedTestStream.allowsRedirect(from: original, to: sameHost))
        #expect(!SpeedTestStream.allowsRedirect(from: original, to: URL(string: "http://speed.test.invalid/x")))
        #expect(!SpeedTestStream.allowsRedirect(from: original, to: URL(string: "https://evil.invalid/x")))
        #expect(!SpeedTestStream.allowsRedirect(from: original, to: nil))
    }

    @Test("an offline error maps to offline and stops at the first request")
    func offlineStopsAtFirstRequest() async {
        SpeedTestStubBook.shared.reset { _, _ in .fail(.notConnectedToInternet) }
        await #expect(throws: SpeedTestError.offline) {
            try await makeClient().run { _ in }
        }
        #expect(SpeedTestStubBook.shared.requestsStarted == 1)
        expectNoUnexpectedRequests()
    }

    @Test("a 500 status maps to serviceUnavailable")
    func serverErrorMapsToServiceUnavailable() async {
        SpeedTestStubBook.shared.reset { _, _ in .respond(status: 500, bodyBytes: 0) }
        await #expect(throws: SpeedTestError.serviceUnavailable) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }

    @Test("every download stream failing with a 500 maps to serviceUnavailable while latency succeeds")
    func allDownloadStreamsFailing() async {
        SpeedTestStubBook.shared.reset { path, bytes in
            let isDownload = path == "/__down" && (bytes ?? 0) > 0
            return isDownload ? .respond(status: 500, bodyBytes: 0) : .respond(status: 200, bodyBytes: 0)
        }
        await #expect(throws: SpeedTestError.serviceUnavailable) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }

    @Test("a latency body that disagrees with the request maps to invalidResponse")
    func shortBodyMapsToInvalidResponse() async {
        SpeedTestStubBook.shared.reset { _, _ in .respond(status: 200, bodyBytes: 5) }
        await #expect(throws: SpeedTestError.invalidResponse) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }

    @Test("cancelling the run invalidates the session and throws cancelled")
    func cancellationInvalidatesSession() async throws {
        SpeedTestStubBook.shared.reset { _, _ in .hold }
        let client = makeClient()
        let task = Task { try await client.run { _ in } }
        var waited = 0
        while SpeedTestStubBook.shared.requestsStarted == 0 && waited < 200 {
            try await Task.sleep(nanoseconds: 10_000_000)
            waited += 1
        }
        try #require(SpeedTestStubBook.shared.requestsStarted > 0)
        task.cancel()
        await #expect(throws: SpeedTestError.cancelled) {
            try await task.value
        }
        var polled = 0
        while SpeedTestStubBook.shared.requestsStopped == 0 && polled < 200 {
            try await Task.sleep(nanoseconds: 10_000_000)
            polled += 1
        }
        #expect(SpeedTestStubBook.shared.requestsStopped >= 1)
        expectNoUnexpectedRequests()
    }

    @Test("a 429 on a download stream maps to rateLimited")
    func downloadTooManyRequestsMapsToRateLimited() async {
        SpeedTestStubBook.shared.reset { path, bytes in
            let isDownload = path == "/__down" && (bytes ?? 0) > 0
            return isDownload ? .respond(status: 429, bodyBytes: 0) : .respond(status: 200, bodyBytes: 0)
        }
        await #expect(throws: SpeedTestError.rateLimited) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }

    @Test("a 503 on a download stream maps to serviceUnavailable")
    func downloadServiceUnavailableMapsToServiceUnavailable() async {
        SpeedTestStubBook.shared.reset { path, bytes in
            let isDownload = path == "/__down" && (bytes ?? 0) > 0
            return isDownload ? .respond(status: 503, bodyBytes: 0) : .respond(status: 200, bodyBytes: 0)
        }
        await #expect(throws: SpeedTestError.serviceUnavailable) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }

    @Test("a 503 on the upload maps to serviceUnavailable")
    func uploadServiceUnavailableMapsToServiceUnavailable() async {
        SpeedTestStubBook.shared.reset { path, bytes in
            if path == "/__up" {
                return .respond(status: 503, bodyBytes: 0)
            }
            return .respond(status: 200, bodyBytes: bytes ?? 0)
        }
        await #expect(throws: SpeedTestError.serviceUnavailable) {
            try await makeClient().run { _ in }
        }
        expectNoUnexpectedRequests()
    }
}

private extension SpeedTestProgress {
    var isUpload: Bool {
        if case .upload = self { return true }
        return false
    }
}
