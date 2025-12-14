//
//  GranitePersistenceManager.swift
//  SmartNumbers
//
//  Handles saving and loading game data
//

import Foundation

/// Singleton manager for persisting game data
class GranitePersistenceManager {

    // MARK: - Singleton

    static let sharedVault = GranitePersistenceManager()

    private init() {
        loadAllData()
    }

    // MARK: - Properties

    /// Currently unlocked level (1-14)
    private(set) var unlockedLevelIndex: Int = 1

    /// Endless mode high scores
    private(set) var endlessScoreArchive: [QuartzScoreRecord] = []

    /// Target mode completion records
    private(set) var levelCompletionArchive: [Int: AmberLevelRecord] = [:]

    /// Saved endless game state
    private(set) var preservedEndlessGame: ObsidianGameBoard?

    /// Feedback history
    private(set) var feedbackLedger: [OpalFeedbackEntry] = []

    /// Sound enabled setting
    private(set) var acousticsEnabled: Bool = true

    /// Haptic enabled setting
    private(set) var tactileFeedbackEnabled: Bool = true

    // MARK: - User Defaults Access

    private let storageContainer = UserDefaults.standard

    // MARK: - Load Data

    private func loadAllData() {
        loadUnlockedLevel()
        loadEndlessScores()
        loadLevelRecords()
        loadSavedGame()
        loadFeedback()
        loadSettings()
    }

    private func loadUnlockedLevel() {
        let saved = storageContainer.integer(forKey: MosaicConstants.PersistenceKeys.unlockedLevelKey)
        unlockedLevelIndex = max(1, saved)
    }

    private func loadEndlessScores() {
        guard let data = storageContainer.data(forKey: MosaicConstants.PersistenceKeys.endlessHighScoresKey) else {
            endlessScoreArchive = []
            return
        }

        do {
            endlessScoreArchive = try JSONDecoder().decode([QuartzScoreRecord].self, from: data)
            endlessScoreArchive.sort { $0.totalPoints > $1.totalPoints }
        } catch {
            endlessScoreArchive = []
        }
    }

    private func loadLevelRecords() {
        guard let data = storageContainer.data(forKey: MosaicConstants.PersistenceKeys.targetModeRecordsKey) else {
            levelCompletionArchive = [:]
            return
        }

        do {
            levelCompletionArchive = try JSONDecoder().decode([Int: AmberLevelRecord].self, from: data)
        } catch {
            levelCompletionArchive = [:]
        }
    }

    private func loadSavedGame() {
        guard let data = storageContainer.data(forKey: MosaicConstants.PersistenceKeys.currentEndlessGameKey) else {
            preservedEndlessGame = nil
            return
        }

        do {
            preservedEndlessGame = try JSONDecoder().decode(ObsidianGameBoard.self, from: data)
        } catch {
            preservedEndlessGame = nil
        }
    }

    private func loadFeedback() {
        guard let data = storageContainer.data(forKey: MosaicConstants.PersistenceKeys.feedbackHistoryKey) else {
            feedbackLedger = []
            return
        }

        do {
            feedbackLedger = try JSONDecoder().decode([OpalFeedbackEntry].self, from: data)
        } catch {
            feedbackLedger = []
        }
    }

    private func loadSettings() {
        if storageContainer.object(forKey: MosaicConstants.PersistenceKeys.soundEnabledKey) != nil {
            acousticsEnabled = storageContainer.bool(forKey: MosaicConstants.PersistenceKeys.soundEnabledKey)
        }
        if storageContainer.object(forKey: MosaicConstants.PersistenceKeys.hapticEnabledKey) != nil {
            tactileFeedbackEnabled = storageContainer.bool(forKey: MosaicConstants.PersistenceKeys.hapticEnabledKey)
        }
    }

    // MARK: - Save Operations

    /// Unlock a new level
    func advanceUnlockedLevel(to level: Int) {
        guard level > unlockedLevelIndex && level <= MosaicConstants.totalLevelCount else { return }
        unlockedLevelIndex = level
        storageContainer.set(level, forKey: MosaicConstants.PersistenceKeys.unlockedLevelKey)
    }

    /// Add a new endless mode score
    func archiveEndlessScore(_ record: QuartzScoreRecord) {
        endlessScoreArchive.append(record)
        endlessScoreArchive.sort { $0.totalPoints > $1.totalPoints }

        // Keep only top 100 scores
        if endlessScoreArchive.count > 100 {
            endlessScoreArchive = Array(endlessScoreArchive.prefix(100))
        }

        saveEndlessScores()
    }

    private func saveEndlessScores() {
        do {
            let data = try JSONEncoder().encode(endlessScoreArchive)
            storageContainer.set(data, forKey: MosaicConstants.PersistenceKeys.endlessHighScoresKey)
        } catch {
            print("Failed to save endless scores: \(error)")
        }
    }

    /// Record level completion
    func chronicleLevelCompletion(_ record: AmberLevelRecord) {
        // Only save if it's a better record
        if let existing = levelCompletionArchive[record.levelNumber] {
            if record.movesExpended < existing.movesExpended {
                levelCompletionArchive[record.levelNumber] = record
            }
        } else {
            levelCompletionArchive[record.levelNumber] = record
        }

        // Unlock next level
        if record.levelNumber < MosaicConstants.totalLevelCount {
            advanceUnlockedLevel(to: record.levelNumber + 1)
        }

        saveLevelRecords()
    }

    private func saveLevelRecords() {
        do {
            let data = try JSONEncoder().encode(levelCompletionArchive)
            storageContainer.set(data, forKey: MosaicConstants.PersistenceKeys.targetModeRecordsKey)
        } catch {
            print("Failed to save level records: \(error)")
        }
    }

    /// Save current endless game state
    func preserveEndlessGame(_ board: ObsidianGameBoard) {
        preservedEndlessGame = board

        do {
            let data = try JSONEncoder().encode(board)
            storageContainer.set(data, forKey: MosaicConstants.PersistenceKeys.currentEndlessGameKey)
        } catch {
            print("Failed to save game: \(error)")
        }
    }

    /// Clear saved endless game
    func discardEndlessGame() {
        preservedEndlessGame = nil
        storageContainer.removeObject(forKey: MosaicConstants.PersistenceKeys.currentEndlessGameKey)
    }

    /// Submit feedback
    func logFeedback(_ entry: OpalFeedbackEntry) {
        feedbackLedger.append(entry)

        do {
            let data = try JSONEncoder().encode(feedbackLedger)
            storageContainer.set(data, forKey: MosaicConstants.PersistenceKeys.feedbackHistoryKey)
        } catch {
            print("Failed to save feedback: \(error)")
        }
    }

    /// Update sound setting
    func adjustAcoustics(enabled: Bool) {
        acousticsEnabled = enabled
        storageContainer.set(enabled, forKey: MosaicConstants.PersistenceKeys.soundEnabledKey)
    }

    /// Update haptic setting
    func adjustTactileFeedback(enabled: Bool) {
        tactileFeedbackEnabled = enabled
        storageContainer.set(enabled, forKey: MosaicConstants.PersistenceKeys.hapticEnabledKey)
    }

    // MARK: - Query Methods

    /// Check if a level is unlocked
    func isLevelAccessible(_ level: Int) -> Bool {
        return level <= unlockedLevelIndex
    }

    /// Get top N endless scores
    func retrieveTopEndlessScores(count: Int) -> [QuartzScoreRecord] {
        return Array(endlessScoreArchive.prefix(count))
    }

    /// Get best record for a level
    func retrieveLevelRecord(for level: Int) -> AmberLevelRecord? {
        return levelCompletionArchive[level]
    }

    /// Check if there's a saved endless game
    var hasSavedEndlessGame: Bool {
        return preservedEndlessGame != nil
    }

    // MARK: - Reset

    /// Reset all game data (for testing or user request)
    func purgeAllData() {
        unlockedLevelIndex = 1
        endlessScoreArchive = []
        levelCompletionArchive = [:]
        preservedEndlessGame = nil
        feedbackLedger = []

        let keys = [
            MosaicConstants.PersistenceKeys.unlockedLevelKey,
            MosaicConstants.PersistenceKeys.endlessHighScoresKey,
            MosaicConstants.PersistenceKeys.targetModeRecordsKey,
            MosaicConstants.PersistenceKeys.currentEndlessGameKey,
            MosaicConstants.PersistenceKeys.feedbackHistoryKey
        ]

        for key in keys {
            storageContainer.removeObject(forKey: key)
        }
    }
}
