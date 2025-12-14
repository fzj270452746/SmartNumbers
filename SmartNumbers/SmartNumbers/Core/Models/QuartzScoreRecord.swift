//
//  QuartzScoreRecord.swift
//  SmartNumbers
//
//  Model for storing game scores and records
//

import Foundation

/// Represents a single score entry for the leaderboard
struct QuartzScoreRecord: Codable, Comparable {

    // MARK: - Score Data Envelope

    private struct ScoreEnvelope: Codable {
        let points: Int
        let mode: PorcelainGameMode
        let timestamp: Date
        let maxTile: Int
        let level: Int?
        let alias: String
    }

    private let envelope: ScoreEnvelope

    // MARK: - Properties

    /// The score achieved
    var totalPoints: Int { envelope.points }

    /// The game mode
    var playMode: PorcelainGameMode { envelope.mode }

    /// When the score was achieved
    var achievementTimestamp: Date { envelope.timestamp }

    /// Highest tile reached (for display purposes)
    var peakTileValue: Int { envelope.maxTile }

    /// Level reached (for target mode)
    var levelAttained: Int? { envelope.level }

    /// Player identifier (can be customized later)
    var playerAlias: String { envelope.alias }

    // MARK: - Initialization

    init(totalPoints: Int, playMode: PorcelainGameMode, peakTileValue: Int, levelAttained: Int? = nil, playerAlias: String = "Player") {
        self.envelope = ScoreEnvelope(
            points: totalPoints,
            mode: playMode,
            timestamp: Date(),
            maxTile: peakTileValue,
            level: levelAttained,
            alias: playerAlias
        )
    }

    // MARK: - Formatted Display

    var formattedTimestamp: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        return dateFormatter.string(from: envelope.timestamp)
    }

    var formattedScore: String {
        let numFormatter = NumberFormatter()
        numFormatter.numberStyle = .decimal
        return numFormatter.string(from: NSNumber(value: envelope.points)) ?? "\(envelope.points)"
    }

    var peakTileName: String {
        MosaicConstants.tileDisplayName(forValue: envelope.maxTile)
    }

    // MARK: - Comparable

    static func < (lhs: QuartzScoreRecord, rhs: QuartzScoreRecord) -> Bool {
        lhs.envelope.points < rhs.envelope.points
    }

    static func == (lhs: QuartzScoreRecord, rhs: QuartzScoreRecord) -> Bool {
        lhs.envelope.points == rhs.envelope.points && lhs.envelope.timestamp == rhs.envelope.timestamp
    }
}

// MARK: - Level Completion Record

/// Records completion of a target mode level
struct AmberLevelRecord: Codable {

    // MARK: - Completion Data Container

    private struct CompletionData: Codable {
        let level: Int
        let completed: Date
        let moves: Int
        let elapsed: TimeInterval
    }

    private let data: CompletionData

    /// The level number (1-14)
    var levelNumber: Int { data.level }

    /// When the level was completed
    var completionTimestamp: Date { data.completed }

    /// Number of moves taken
    var movesExpended: Int { data.moves }

    /// Time taken to complete (in seconds)
    var durationSeconds: TimeInterval { data.elapsed }

    // MARK: - Initialization

    init(levelNumber: Int, completionTimestamp: Date, movesExpended: Int, durationSeconds: TimeInterval) {
        self.data = CompletionData(
            level: levelNumber,
            completed: completionTimestamp,
            moves: movesExpended,
            elapsed: durationSeconds
        )
    }

    // MARK: - Formatted Display

    var formattedDuration: String {
        let totalSeconds = Int(data.elapsed)
        let minutesPart = totalSeconds / 60
        let secondsPart = totalSeconds % 60
        return String(format: "%d:%02d", minutesPart, secondsPart)
    }

    var targetTileName: String {
        let targetValue = data.level + 2
        return MosaicConstants.tileDisplayName(forValue: targetValue)
    }
}

// MARK: - Feedback Entry

/// Represents user feedback submission
struct OpalFeedbackEntry: Codable {

    // MARK: - Feedback Payload

    private struct FeedbackPayload: Codable {
        let token: UUID
        let content: String
        let submitted: Date
        let contact: String?
    }

    private let payload: FeedbackPayload

    /// Unique identifier
    var entryToken: UUID { payload.token }

    /// The feedback content
    var feedbackContent: String { payload.content }

    /// When submitted
    var submissionTimestamp: Date { payload.submitted }

    /// Optional contact info
    var contactInfo: String? { payload.contact }

    init(feedbackContent: String, contactInfo: String? = nil) {
        self.payload = FeedbackPayload(
            token: UUID(),
            content: feedbackContent,
            submitted: Date(),
            contact: contactInfo
        )
    }

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: payload.submitted)
    }
}
