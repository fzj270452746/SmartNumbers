//
//  QuartzScoreRecord.swift
//  SmartNumbers
//
//  Model for storing game scores and records
//

import Foundation

/// Represents a single score entry for the leaderboard
struct QuartzScoreRecord: Codable, Comparable {

    // MARK: - Properties

    /// The score achieved
    let totalPoints: Int

    /// The game mode
    let playMode: PorcelainGameMode

    /// When the score was achieved
    let achievementTimestamp: Date

    /// Highest tile reached (for display purposes)
    let peakTileValue: Int

    /// Level reached (for target mode)
    let levelAttained: Int?

    /// Player identifier (can be customized later)
    let playerAlias: String

    // MARK: - Initialization

    init(totalPoints: Int, playMode: PorcelainGameMode, peakTileValue: Int, levelAttained: Int? = nil, playerAlias: String = "Player") {
        self.totalPoints = totalPoints
        self.playMode = playMode
        self.achievementTimestamp = Date()
        self.peakTileValue = peakTileValue
        self.levelAttained = levelAttained
        self.playerAlias = playerAlias
    }

    // MARK: - Formatted Display

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: achievementTimestamp)
    }

    var formattedScore: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: totalPoints)) ?? "\(totalPoints)"
    }

    var peakTileName: String {
        return MosaicConstants.tileDisplayName(forValue: peakTileValue)
    }

    // MARK: - Comparable

    static func < (lhs: QuartzScoreRecord, rhs: QuartzScoreRecord) -> Bool {
        return lhs.totalPoints < rhs.totalPoints
    }

    static func == (lhs: QuartzScoreRecord, rhs: QuartzScoreRecord) -> Bool {
        return lhs.totalPoints == rhs.totalPoints && lhs.achievementTimestamp == rhs.achievementTimestamp
    }
}

// MARK: - Level Completion Record

/// Records completion of a target mode level
struct AmberLevelRecord: Codable {

    /// The level number (1-14)
    let levelNumber: Int

    /// When the level was completed
    let completionTimestamp: Date

    /// Number of moves taken
    let movesExpended: Int

    /// Time taken to complete (in seconds)
    let durationSeconds: TimeInterval

    // MARK: - Formatted Display

    var formattedDuration: String {
        let minutes = Int(durationSeconds) / 60
        let seconds = Int(durationSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var targetTileName: String {
        // Level 1 targets char_3, level 2 targets char_4, etc.
        let targetValue = levelNumber + 2
        return MosaicConstants.tileDisplayName(forValue: targetValue)
    }
}

// MARK: - Feedback Entry

/// Represents user feedback submission
struct OpalFeedbackEntry: Codable {

    /// Unique identifier
    let entryToken: UUID

    /// The feedback content
    let feedbackContent: String

    /// When submitted
    let submissionTimestamp: Date

    /// Optional contact info
    let contactInfo: String?

    init(feedbackContent: String, contactInfo: String? = nil) {
        self.entryToken = UUID()
        self.feedbackContent = feedbackContent
        self.submissionTimestamp = Date()
        self.contactInfo = contactInfo
    }

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: submissionTimestamp)
    }
}
