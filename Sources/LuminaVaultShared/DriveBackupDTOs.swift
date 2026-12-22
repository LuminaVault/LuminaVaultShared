import Foundation

// Wire types for `/v1/me/backup/drive*`: the scheduled backup to the user's
// Google Drive. The routes are a 404 when the server has the backup turned off.
// `POST /v1/me/backup/drive/connect` reuses `CalendarConnectStartResponse`.

/// `GET` and `PUT /v1/me/backup/drive`: settings and the last run.
public struct DriveBackupStatusDTO: Codable, Sendable, Equatable {
    /// The scheduled backup is on.
    public let enabled: Bool
    /// Days between scheduled backups: 1, 7 or 30. An `Int` so an older app
    /// still decodes a value added later.
    public let intervalDays: Int
    /// The Google grant is live and includes `drive.file`.
    public let connected: Bool
    /// Google rejected the refresh token. Offer a reconnect when this is true
    /// or `lastStatus` is `needs_reauth`: either can be so without the other.
    public let needsReauth: Bool
    public let accountEmail: String?
    /// The last run, whatever came of it.
    public let lastRunAt: Date?
    /// How the last run ended: `ok`, `needs_reauth`, `not_connected`, `quota`,
    /// `too_large` or `failed`. A `String` so an older app still decodes a
    /// value added later.
    public let lastStatus: String?
    /// The last successful backup. A failed run keeps it.
    public let lastOkAt: Date?
    /// Size of the last successful backup, the one at `lastOkAt`.
    public let lastBytes: Int64?

    public init(
        enabled: Bool,
        intervalDays: Int,
        connected: Bool,
        needsReauth: Bool,
        accountEmail: String? = nil,
        lastRunAt: Date? = nil,
        lastStatus: String? = nil,
        lastOkAt: Date? = nil,
        lastBytes: Int64? = nil
    ) {
        self.enabled = enabled
        self.intervalDays = intervalDays
        self.connected = connected
        self.needsReauth = needsReauth
        self.accountEmail = accountEmail
        self.lastRunAt = lastRunAt
        self.lastStatus = lastStatus
        self.lastOkAt = lastOkAt
        self.lastBytes = lastBytes
    }
}

/// `PUT /v1/me/backup/drive` body (`DriveBackupSettingsRequest` in
/// `openapi.yaml`): turn the schedule on or off and pick its interval.
public struct DriveBackupPutRequest: Codable, Sendable, Equatable {
    public let enabled: Bool
    /// 1, 7 or 30; the server rejects anything else.
    public let intervalDays: Int

    public init(enabled: Bool, intervalDays: Int) {
        self.enabled = enabled
        self.intervalDays = intervalDays
    }
}

/// `POST /v1/me/backup/drive/run`: back up now.
public struct DriveBackupRunResponse: Codable, Sendable, Equatable {
    /// False when a run asked for or scheduled within the hour already covers
    /// this one.
    public let queued: Bool

    public init(queued: Bool) {
        self.queued = queued
    }
}
