//
//  MosaicConstants.swift
//  SmartNumbers
//
//  Game constants and configuration values
//

import UIKit

/// Global constants for the Mahjong Number game
struct MosaicConstants {

    // MARK: - Configuration Bundles

    private struct GridConfig {
        static let targetSize = 4
        static let endlessSize = 5
        static let levels = 14
        static let maxTile = 16
        static let minTile = 1
    }

    private struct ScoreConfig {
        static let baseMultiplier = 5
        static let bonusMultiplier = 2.0
    }

    // MARK: - Grid Configuration

    /// Grid size for Target Mode
    static var targetModeGridSize: Int { GridConfig.targetSize }

    /// Grid size for Endless Mode
    static var endlessModeGridSize: Int { GridConfig.endlessSize }

    /// Total number of levels in Target Mode
    static var totalLevelCount: Int { GridConfig.levels }

    /// Maximum tile value (char_16)
    static var maximumTileValue: Int { GridConfig.maxTile }

    /// Minimum tile value (char_1)
    static var minimumTileValue: Int { GridConfig.minTile }

    /// Score per merge level
    static var scorePerMergeLevel: Int { ScoreConfig.baseMultiplier }

    /// Elimination bonus multiplier
    static var eliminationBonusMultiplier: Double { ScoreConfig.bonusMultiplier }

    /// Undo history limit
    static var undoHistoryLimit: Int { 10 }

    // MARK: - Score Calculation

    /// Calculate score for combining tiles at a given level
    static func calculateMergeScore(forLevel level: Int) -> Int {
        level * ScoreConfig.baseMultiplier
    }

    // MARK: - Animation Durations

    struct AnimationDurations {
        private static let timingConfig: [String: TimeInterval] = [
            "move": 0.15,
            "merge": 0.12,
            "spawn": 0.18,
            "pop": 0.10,
            "transition": 0.35,
            "popup": 0.28,
            "button": 0.08
        ]

        static var tileMoveSpeed: TimeInterval { timingConfig["move"]! }
        static var tileMergeSpeed: TimeInterval { timingConfig["merge"]! }
        static var tileSpawnSpeed: TimeInterval { timingConfig["spawn"]! }
        static var tilePopScale: TimeInterval { timingConfig["pop"]! }
        static var screenTransition: TimeInterval { timingConfig["transition"]! }
        static var popupAppear: TimeInterval { timingConfig["popup"]! }
        static var buttonPress: TimeInterval { timingConfig["button"]! }
    }

    // MARK: - Layout Constants

    struct LayoutMetrics {
        private static let radiusValues: [String: CGFloat] = [
            "tile": 8.0,
            "board": 12.0,
            "button": 16.0,
            "card": 20.0
        ]

        private static let spacingValues: [String: CGFloat] = [
            "tileGap": 8.0,
            "boardPad": 12.0,
            "standard": 20.0,
            "compact": 12.0
        ]

        static var tileCornerRadius: CGFloat { radiusValues["tile"]! }
        static var boardCornerRadius: CGFloat { radiusValues["board"]! }
        static var buttonCornerRadius: CGFloat { radiusValues["button"]! }
        static var cardCornerRadius: CGFloat { radiusValues["card"]! }
        static var tileSpacing: CGFloat { spacingValues["tileGap"]! }
        static var boardPadding: CGFloat { spacingValues["boardPad"]! }
        static var standardMargin: CGFloat { spacingValues["standard"]! }
        static var compactMargin: CGFloat { spacingValues["compact"]! }
    }

    // MARK: - User Defaults Keys

    struct PersistenceKeys {
        private static let keyPrefix = "com.smartnumbers."

        static var unlockedLevelKey: String { "\(keyPrefix)unlockedLevel" }
        static var endlessHighScoresKey: String { "\(keyPrefix)endlessHighScores" }
        static var targetModeRecordsKey: String { "\(keyPrefix)targetRecords" }
        static var currentEndlessGameKey: String { "\(keyPrefix)currentEndlessGame" }
        static var feedbackHistoryKey: String { "\(keyPrefix)feedbackHistory" }
        static var soundEnabledKey: String { "\(keyPrefix)soundEnabled" }
        static var hapticEnabledKey: String { "\(keyPrefix)hapticEnabled" }
    }

    // MARK: - Tile Naming

    private static let numeralNames = ["", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
    private static let windNames = ["East", "South", "West", "North"]
    private static let dragonNames = ["Red Dragon", "White Dragon", "Green Dragon"]

    /// Get the display name for a level's target tile
    static func tileDisplayName(forValue value: Int) -> String {
        switch value {
        case 1...9:
            return "\(numeralNames[value]) Wan"
        case 10...13:
            return windNames[value - 10]
        case 14...16:
            return dragonNames[value - 14]
        default:
            return "Unknown"
        }
    }

    /// Get the asset name for a tile value
    static func tileAssetName(forValue value: Int) -> String {
        "char_\(value)"
    }

    // MARK: - Screen Adaptation

    /// Calculate appropriate tile size based on screen width and grid size
    static func calculateTileSize(screenWidth: CGFloat, gridSize: Int) -> CGFloat {
        let horizontalInsets = LayoutMetrics.standardMargin * 2
        let boardInsets = LayoutMetrics.boardPadding * 2
        let usableWidth = screenWidth - horizontalInsets - boardInsets

        let gapCount = gridSize - 1
        let totalGapWidth = LayoutMetrics.tileSpacing * CGFloat(gapCount)

        return (usableWidth - totalGapWidth) / CGFloat(gridSize)
    }

    /// Check if device has a compact screen
    static var isCompactDevice: Bool {
        let screenWidth = UIScreen.main.bounds.width
        let compactThreshold: CGFloat = 375
        return screenWidth < compactThreshold
    }

    /// Adaptive font size based on screen size
    static func adaptiveFontSize(base: CGFloat) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let referenceWidth: CGFloat = 375.0
        let maxScaleFactor: CGFloat = 1.3

        let scaleFactor = min(screenWidth / referenceWidth, maxScaleFactor)
        return base * scaleFactor
    }
}
