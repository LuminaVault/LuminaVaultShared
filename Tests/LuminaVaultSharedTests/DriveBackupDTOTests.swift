import Foundation
import Testing
@testable import LuminaVaultShared

@Suite("Drive backup contracts")
struct DriveBackupDTOTests {
    private static let fullJSON = """
    {
      "enabled": true,
      "intervalDays": 7,
      "connected": true,
      "needsReauth": false,
      "accountEmail": "ana@example.com",
      "lastRunAt": "2026-11-11T10:00:00Z",
      "lastStatus": "quota",
      "lastOkAt": "2026-11-04T10:00:00Z",
      "lastBytes": 5000000000
    }
    """

    private static let requiredJSON = """
    {"enabled": false, "intervalDays": 7, "connected": false, "needsReauth": false}
    """

    private func decode<T: Decodable>(_: T.Type, _ json: String) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: #require(json.data(using: .utf8)))
    }

    private func roundTrip<T: Codable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: encoder.encode(value))
    }

    private func keys(_ value: some Encodable) throws -> Set<String> {
        let data = try JSONEncoder().encode(value)
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        return Set(object.keys)
    }

    @Test("a full status decodes and round trips")
    func fullStatus() throws {
        let status = try decode(DriveBackupStatusDTO.self, Self.fullJSON)
        #expect(status.enabled)
        #expect(status.intervalDays == 7)
        #expect(status.connected)
        #expect(status.needsReauth == false)
        #expect(status.accountEmail == "ana@example.com")
        #expect(status.lastRunAt == Date(timeIntervalSince1970: 1_794_391_200))
        #expect(status.lastStatus == "quota")
        #expect(status.lastOkAt == Date(timeIntervalSince1970: 1_793_786_400))
        #expect(status.lastBytes == 5_000_000_000)
        #expect(try roundTrip(status) == status)
        let required: Set = ["enabled", "intervalDays", "connected", "needsReauth"]
        let optional: Set = ["accountEmail", "lastRunAt", "lastStatus", "lastOkAt", "lastBytes"]
        #expect(try keys(status) == required.union(optional))
    }

    @Test("a status with only the required keys decodes and round trips")
    func requiredOnlyStatus() throws {
        let status = try decode(DriveBackupStatusDTO.self, Self.requiredJSON)
        #expect(status == DriveBackupStatusDTO(enabled: false, intervalDays: 7, connected: false, needsReauth: false))
        #expect(status.accountEmail == nil)
        #expect(status.lastRunAt == nil)
        #expect(status.lastStatus == nil)
        #expect(status.lastOkAt == nil)
        #expect(status.lastBytes == nil)
        #expect(try roundTrip(status) == status)
    }

    @Test("values added later still decode")
    func unknownValues() throws {
        let json = """
        {"enabled": true, "intervalDays": 14, "connected": true, "needsReauth": false, "lastStatus": "paused"}
        """
        let status = try decode(DriveBackupStatusDTO.self, json)
        #expect(status.intervalDays == 14)
        #expect(status.lastStatus == "paused")
        #expect(try roundTrip(status) == status)
    }

    @Test("the settings request encodes exactly the spec's keys")
    func putRequest() throws {
        let request = DriveBackupPutRequest(enabled: true, intervalDays: 30)
        #expect(try keys(request) == ["enabled", "intervalDays"])
        #expect(try decode(DriveBackupPutRequest.self, #"{"enabled":true,"intervalDays":30}"#) == request)
        #expect(try roundTrip(request) == request)
    }

    @Test("the run response decodes and round trips")
    func runResponse() throws {
        let response = try decode(DriveBackupRunResponse.self, #"{"queued":false}"#)
        #expect(response == DriveBackupRunResponse(queued: false))
        #expect(try roundTrip(response) == response)
    }

    @Test("every public type is Sendable")
    func sendable() {
        func requireSendable<T: Sendable>(_: T.Type) {}
        requireSendable(DriveBackupStatusDTO.self)
        requireSendable(DriveBackupPutRequest.self)
        requireSendable(DriveBackupRunResponse.self)
    }
}
