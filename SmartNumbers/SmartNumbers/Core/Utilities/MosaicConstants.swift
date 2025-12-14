//
//  MosaicConstants.swift
//  SmartNumbers
//
//  Game constants and configuration values
//

import UIKit

/// Global constants for the Mahjong Number game
struct MosaicConstants {

    // MARK: - Grid Configuration

    /// Grid size for Target Mode
    static let targetModeGridSize = 4

    /// Grid size for Endless Mode
    static let endlessModeGridSize = 5

    /// Total number of levels in Target Mode
    static let totalLevelCount = 14

    /// Maximum tile value (char_16)
    static let maximumTileValue = 16

    /// Minimum tile value (char_1)
    static let minimumTileValue = 1

    // MARK: - Scoring

    /// Base score multiplier for combining tiles
    static let scoringBaseMultiplier = 5

    /// Score multiplier when two char_16 tiles are eliminated
    static let eliminationBonusMultiplier = 2.0

    /// Calculate score for combining tiles at a given level
    static func calculateMergeScore(forLevel level: Int) -> Int {
        return level * scoringBaseMultiplier
    }

    // MARK: - Animation Durations

    struct AnimationDurations {
        static let tileMoveSpeed: TimeInterval = 0.15
        static let tileMergeSpeed: TimeInterval = 0.12
        static let tileSpawnSpeed: TimeInterval = 0.18
        static let tilePopScale: TimeInterval = 0.10
        static let screenTransition: TimeInterval = 0.35
        static let popupAppear: TimeInterval = 0.28
        static let buttonPress: TimeInterval = 0.08
    }

    // MARK: - Layout Constants

    struct LayoutMetrics {
        static let tileCornerRadius: CGFloat = 8.0
        static let boardCornerRadius: CGFloat = 12.0
        static let buttonCornerRadius: CGFloat = 16.0
        static let cardCornerRadius: CGFloat = 20.0
        static let tileSpacing: CGFloat = 8.0
        static let boardPadding: CGFloat = 12.0
        static let standardMargin: CGFloat = 20.0
        static let compactMargin: CGFloat = 12.0
    }

    // MARK: - User Defaults Keys

    struct PersistenceKeys {
        static let unlockedLevelKey = "com.smartnumbers.unlockedLevel"
        static let endlessHighScoresKey = "com.smartnumbers.endlessHighScores"
        static let targetModeRecordsKey = "com.smartnumbers.targetRecords"
        static let currentEndlessGameKey = "com.smartnumbers.currentEndlessGame"
        static let feedbackHistoryKey = "com.smartnumbers.feedbackHistory"
        static let soundEnabledKey = "com.smartnumbers.soundEnabled"
        static let hapticEnabledKey = "com.smartnumbers.hapticEnabled"
    }

    // MARK: - Level Names

    /// Get the display name for a level's target tile
    static func tileDisplayName(forValue value: Int) -> String {
        switch value {
        case 1...9:
            return "\(value) Wan"
        case 10:
            return "East"
        case 11:
            return "South"
        case 12:
            return "West"
        case 13:
            return "North"
        case 14:
            return "Red Dragon"
        case 15:
            return "White Dragon"
        case 16:
            return "Green Dragon"
        default:
            return "Unknown"
        }
    }

    /// Get the asset name for a tile value
    static func tileAssetName(forValue value: Int) -> String {
        return "char_\(value)"
    }

    // MARK: - Screen Adaptation

    /// Calculate appropriate tile size based on screen width and grid size
    static func calculateTileSize(screenWidth: CGFloat, gridSize: Int) -> CGFloat {
        let availableWidth = screenWidth - (LayoutMetrics.standardMargin * 2) - (LayoutMetrics.boardPadding * 2)
        let totalSpacing = LayoutMetrics.tileSpacing * CGFloat(gridSize - 1)
        return (availableWidth - totalSpacing) / CGFloat(gridSize)
    }

    /// Check if device has a compact screen
    static var isCompactDevice: Bool {
        return UIScreen.main.bounds.width < 375
    }

    /// Adaptive font size based on screen size
    static func adaptiveFontSize(base: CGFloat) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let scaleFactor = min(screenWidth / 375.0, 1.3)
        return base * scaleFactor
    }
}

// MARK: - Game Mode Enumeration

enum PorcelainGameMode: Int, Codable {
    case targetChallenge = 0
    case endlessVoyage = 1

    var gridDimension: Int {
        switch self {
        case .targetChallenge:
            return MosaicConstants.targetModeGridSize
        case .endlessVoyage:
            return MosaicConstants.endlessModeGridSize
        }
    }

    var displayTitle: String {
        switch self {
        case .targetChallenge:
            return "Target Mode"
        case .endlessVoyage:
            return "Endless Mode"
        }
    }

    var briefDescription: String {
        switch self {
        case .targetChallenge:
            return "Complete 14 levels by reaching target tiles"
        case .endlessVoyage:
            return "Score as high as possible without limits"
        }
    }
}

// MARK: - Swipe Direction

enum GlideDirection: Int {
    case northward = 0
    case southward = 1
    case westward = 2
    case eastward = 3

    var opposite: GlideDirection {
        switch self {
        case .northward: return .southward
        case .southward: return .northward
        case .westward: return .eastward
        case .eastward: return .westward
        }
    }
}
