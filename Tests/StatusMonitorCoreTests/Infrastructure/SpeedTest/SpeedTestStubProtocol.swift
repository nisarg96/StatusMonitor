import Foundation
import Testing
@testable import StatusMonitorCore

class SpeedTestStubProtocol: URLProtocol {
    static let host = "speed.test.invalid"
    static let userAgent = "StatusMonitor speed test"

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        SpeedTestStubBook.shared.recordStart()
        guard let url = request.url, let stubbed = Self.stubbedRoute(for: url), hasExpectedUserAgent else {
            SpeedTestStubBook.shared.recordUnexpected(request.url?.absoluteString ?? "<no URL>")
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        if stubbed.path == "/__up" {
            Self.drain(request.httpBodyStream)
        }
        switch SpeedTestStubBook.shared.currentHandler()(stubbed.path, stubbed.bytes) {
        case let .respond(status, bodyBytes):
            respond(url: url, status: status, bodyBytes: bodyBytes)
        case let .fail(code):
            client?.urlProtocol(self, didFailWithError: URLError(code))
        case .hold:
            break
        case let .redirect(location: target):
            redirect(url: url, target: target)
        }
    }

    override func stopLoading() {
        SpeedTestStubBook.shared.recordStop()
    }

    private var hasExpectedUserAgent: Bool {
        request.value(forHTTPHeaderField: "User-Agent") == Self.userAgent
    }

    private static func stubbedRoute(for url: URL) -> (path: String, bytes: Int?)? {
        guard url.host == host, let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        let items = components.queryItems ?? []
        switch components.path {
        case "/__down":
            guard items.count == 1, items[0].name == "bytes", let value = items[0].value, let count = Int(value) else {
                return nil
            }
            return ("/__down", count)
        case "/__up":
            return items.isEmpty ? ("/__up", nil) : nil
        default:
            return nil
        }
    }

    private static func drain(_ stream: InputStream?) {
        guard let stream else { return }
        stream.open()
        defer { stream.close() }
        var buffer = [UInt8](repeating: 0, count: 16_384)
        while stream.hasBytesAvailable {
            if stream.read(&buffer, maxLength: buffer.count) <= 0 { break }
        }
    }

    private func redirect(url: URL, target: String) {
        guard let targetURL = URL(string: target), let response = HTTPURLResponse(
            url: url,
            statusCode: 307,
            httpVersion: "HTTP/1.1",
            headerFields: ["Location": target]
        ) else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        client?.urlProtocol(self, wasRedirectedTo: URLRequest(url: targetURL), redirectResponse: response)
    }

    private func respond(url: URL, status: Int, bodyBytes: Int) {
        guard let response = HTTPURLResponse(
            url: url,
            statusCode: status,
            httpVersion: "HTTP/1.1",
            headerFields: ["Server-Timing": "cfRequestDuration;dur=0"]
        ) else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        var remaining = bodyBytes
        while remaining > 0 {
            let chunk = min(remaining, 65_536)
            client?.urlProtocol(self, didLoad: Data(count: chunk))
            remaining -= chunk
        }
        client?.urlProtocolDidFinishLoading(self)
    }
}
