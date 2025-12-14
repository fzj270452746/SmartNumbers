//
//  GranitePersistenceManager.swift
//  SmartNumbers
//
//  Handles saving and loading game data
//

import Foundation

/// Singleton manager for persisting game data
final class GranitePersistenceManager {

    // MARK: - Singleton

    static let sharedVault = GranitePersistenceManager()

    // MARK: - Internal Storage Container

    private struct VaultContents {
        var maxUnlockedLevel: Int
        var endlessRecords: [QuartzScoreRecord]
        var levelRecords: [Int: AmberLevelRecord]
        var savedGame: ObsidianGameBoard?
        var userFeedback: [OpalFeedbackEntry]
        var soundOn: Bool
        var hapticsOn: Bool
    }

    private var vault: VaultContents

    // MARK: - Properties

    /// Currently unlocked level (1-14)
    var unlockedLevelIndex: Int { vault.maxUnlockedLevel }

    /// Endless mode high scores
    var endlessScoreArchive: [QuartzScoreRecord] { vault.endlessRecords }

    /// Target mode completion records
    var levelCompletionArchive: [Int: AmberLevelRecord] { vault.levelRecords }

    /// Saved endless game state
    var preservedEndlessGame: ObsidianGameBoard? { vault.savedGame }

    /// Feedback history
    var feedbackLedger: [OpalFeedbackEntry] { vault.userFeedback }

    /// Sound enabled setting
    var acousticsEnabled: Bool { vault.soundOn }

    /// Haptic enabled setting
    var tactileFeedbackEnabled: Bool { vault.hapticsOn }

    // MARK: - Persistence Backend

    private let persistenceBackend: UserDefaults

    private enum StorageKey {
        static let unlockedLevel = MosaicConstants.PersistenceKeys.unlockedLevelKey
        static let endlessScores = MosaicConstants.PersistenceKeys.endlessHighScoresKey
        static let targetRecords = MosaicConstants.PersistenceKeys.targetModeRecordsKey
        static let savedGame = MosaicConstants.PersistenceKeys.currentEndlessGameKey
        static let feedback = MosaicConstants.PersistenceKeys.feedbackHistoryKey
        static let soundEnabled = MosaicConstants.PersistenceKeys.soundEnabledKey
        static let hapticsEnabled = MosaicConstants.PersistenceKeys.hapticEnabledKey
    }

    // MARK: - Initialization

    private init() {
        self.persistenceBackend = UserDefaults.standard
        self.vault = VaultContents(
            maxUnlockedLevel: 1,
            endlessRecords: [],
            levelRecords: [:],
            savedGame: nil,
            userFeedback: [],
            soundOn: true,
            hapticsOn: true
        )
        hydrateFromStorage()
    }

    // MARK: - Data Hydration

    private func hydrateFromStorage() {
        hydrateUnlockedLevel()
        hydrateEndlessScores()
        hydrateLevelRecords()
        hydrateSavedGame()
        hydrateFeedback()
        hydrateSettings()
    }

    private func hydrateUnlockedLevel() {
        let storedValue = persistenceBackend.integer(forKey: StorageKey.unlockedLevel)
        vault.maxUnlockedLevel = max(1, storedValue)
    }

    private func hydrateEndlessScores() {
        guard let encodedData = persistenceBackend.data(forKey: StorageKey.endlessScores) else { return }

        let decoder = JSONDecoder()
        guard let decoded = try? decoder.decode([QuartzScoreRecord].self, from: encodedData) else { return }

        vault.endlessRecords = decoded.sorted { $0.totalPoints > $1.totalPoints }
    }

    private func hydrateLevelRecords() {
        guard let encodedData = persistenceBackend.data(forKey: StorageKey.targetRecords) else { return }

        let decoder = JSONDecoder()
        guard let decoded = try? decoder.decode([Int: AmberLevelRecord].self, from: encodedData) else { return }

        vault.levelRecords = decoded
    }

    private func hydrateSavedGame() {
        guard let encodedData = persistenceBackend.data(forKey: StorageKey.savedGame) else { return }

        let decoder = JSONDecoder()
        vault.savedGame = try? decoder.decode(ObsidianGameBoard.self, from: encodedData)
    }

    private func hydrateFeedback() {
        guard let encodedData = persistenceBackend.data(forKey: StorageKey.feedback) else { return }

        let decoder = JSONDecoder()
        guard let decoded = try? decoder.decode([OpalFeedbackEntry].self, from: encodedData) else { return }

        vault.userFeedback = decoded
    }

    private func hydrateSettings() {
        if persistenceBackend.object(forKey: StorageKey.soundEnabled) != nil {
            vault.soundOn = persistenceBackend.bool(forKey: StorageKey.soundEnabled)
        }
        if persistenceBackend.object(forKey: StorageKey.hapticsEnabled) != nil {
            vault.hapticsOn = persistenceBackend.bool(forKey: StorageKey.hapticsEnabled)
        }
    }

    // MARK: - Level Progress

    /// Unlock a new level
    func advanceUnlockedLevel(to level: Int) {
        guard level > vault.maxUnlockedLevel else { return }
        guard level <= MosaicConstants.totalLevelCount else { return }

        vault.maxUnlockedLevel = level
        persistenceBackend.set(level, forKey: StorageKey.unlockedLevel)
    }

    /// Check if a level is unlocked
    func isLevelAccessible(_ level: Int) -> Bool {
        level <= vault.maxUnlockedLevel
    }

    // MARK: - Endless Mode Scores

    /// Add a new endless mode score
    func archiveEndlessScore(_ record: QuartzScoreRecord) {
        vault.endlessRecords.append(record)
        vault.endlessRecords.sort { $0.totalPoints > $1.totalPoints }

        let maxRecords = 100
        if vault.endlessRecords.count > maxRecords {
            vault.endlessRecords = Array(vault.endlessRecords.prefix(maxRecords))
        }

        persistEndlessScores()
    }

    private func persistEndlessScores() {
        let encoder = JSONEncoder()
        guard let encodedData = try? encoder.encode(vault.endlessRecords) else { return }
        persistenceBackend.set(encodedData, forKey: StorageKey.endlessScores)
    }

    /// Get top N endless scores
    func retrieveTopEndlessScores(count: Int) -> [QuartzScoreRecord] {
        Array(vault.endlessRecords.prefix(count))
    }

    // MARK: - Target Mode Records

    /// Record level completion
    func chronicleLevelCompletion(_ record: AmberLevelRecord) {
        if let existingRecord = vault.levelRecords[record.levelNumber] {
            guard record.movesExpended < existingRecord.movesExpended else { return }
        }

        vault.levelRecords[record.levelNumber] = record

        let nextLevel = record.levelNumber + 1
        if nextLevel <= MosaicConstants.totalLevelCount {
            advanceUnlockedLevel(to: nextLevel)
        }

        persistLevelRecords()
    }

    private func persistLevelRecords() {
        let encoder = JSONEncoder()
        guard let encodedData = try? encoder.encode(vault.levelRecords) else { return }
        persistenceBackend.set(encodedData, forKey: StorageKey.targetRecords)
    }

    /// Get best record for a level
    func retrieveLevelRecord(for level: Int) -> AmberLevelRecord? {
        vault.levelRecords[level]
    }

    // MARK: - Saved Game State

    /// Save current endless game state
    func preserveEndlessGame(_ board: ObsidianGameBoard) {
        vault.savedGame = board

        let encoder = JSONEncoder()
        guard let encodedData = try? encoder.encode(board) else { return }
        persistenceBackend.set(encodedData, forKey: StorageKey.savedGame)
    }

    /// Clear saved endless game
    func discardEndlessGame() {
        vault.savedGame = nil
        persistenceBackend.removeObject(forKey: StorageKey.savedGame)
    }

    /// Check if there's a saved endless game
    var hasSavedEndlessGame: Bool {
        vault.savedGame != nil
    }

    // MARK: - Feedback

    /// Submit feedback
    func logFeedback(_ entry: OpalFeedbackEntry) {
        vault.userFeedback.append(entry)

        let encoder = JSONEncoder()
        guard let encodedData = try? encoder.encode(vault.userFeedback) else { return }
        persistenceBackend.set(encodedData, forKey: StorageKey.feedback)
    }

    // MARK: - Settings

    /// Update sound setting
    func adjustAcoustics(enabled: Bool) {
        vault.soundOn = enabled
        persistenceBackend.set(enabled, forKey: StorageKey.soundEnabled)
    }

    /// Update haptic setting
    func adjustTactileFeedback(enabled: Bool) {
        vault.hapticsOn = enabled
        persistenceBackend.set(enabled, forKey: StorageKey.hapticsEnabled)
    }

    // MARK: - Reset

    /// Reset all game data (for testing or user request)
    func purgeAllData() {
        vault = VaultContents(
            maxUnlockedLevel: 1,
            endlessRecords: [],
            levelRecords: [:],
            savedGame: nil,
            userFeedback: [],
            soundOn: true,
            hapticsOn: true
        )

        let keysToRemove = [
            StorageKey.unlockedLevel,
            StorageKey.endlessScores,
            StorageKey.targetRecords,
            StorageKey.savedGame,
            StorageKey.feedback
        ]

        keysToRemove.forEach { key in
            persistenceBackend.removeObject(forKey: key)
        }
    }
}
