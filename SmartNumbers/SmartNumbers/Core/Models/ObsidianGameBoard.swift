//
//  ObsidianGameBoard.swift
//  SmartNumbers
//
//  Model representing the game board state
//

import Foundation

/// Represents the complete state of a game board
final class ObsidianGameBoard: Codable {

    // MARK: - Properties

    /// The size of the grid (4 for target mode, 5 for endless)
    let gridDimension: Int

    /// All tiles currently on the board
    private(set) var activeTiles: [JasperTilePiece]

    /// The current game mode
    let playMode: PorcelainGameMode

    /// Current score (for endless mode)
    private(set) var accumulatedScore: Int = 0

    /// Score multiplier (doubles when two char_16 are eliminated)
    private(set) var scoreAmplifier: Double = 1.0

    /// Target level (for target mode)
    var targetDenomination: Int = 3

    /// Whether the game is over
    private(set) var isTerminated: Bool = false

    /// Whether the target was achieved (for target mode)
    private(set) var objectiveAchieved: Bool = false

    // MARK: - Initialization

    init(playMode: PorcelainGameMode, targetLevel: Int = 3) {
        self.playMode = playMode
        self.gridDimension = playMode.gridDimension
        self.activeTiles = []
        self.targetDenomination = targetLevel
        self.accumulatedScore = 0
        self.scoreAmplifier = 1.0
    }

    // MARK: - Grid Access

    /// Get tile at specific position
    func tileAt(row: Int, column: Int) -> JasperTilePiece? {
        return activeTiles.first { $0.rowIndex == row && $0.columnIndex == column }
    }

    /// Get tile at coordinate
    func tileAt(coordinate: GridCoordinate) -> JasperTilePiece? {
        return tileAt(row: coordinate.row, column: coordinate.column)
    }

    /// Check if position is empty
    func isVacant(row: Int, column: Int) -> Bool {
        return tileAt(row: row, column: column) == nil
    }

    /// Get all empty positions
    func vacantCoordinates() -> [GridCoordinate] {
        var empties: [GridCoordinate] = []
        for row in 0..<gridDimension {
            for col in 0..<gridDimension {
                if isVacant(row: row, column: col) {
                    empties.append(GridCoordinate(row: row, column: col))
                }
            }
        }
        return empties
    }

    /// Check if board is completely full
    var isCompletelyFilled: Bool {
        return activeTiles.count >= gridDimension * gridDimension
    }

    // MARK: - Tile Management

    /// Place a new tile on the board
    @discardableResult
    func insertTile(_ tile: JasperTilePiece) -> Bool {
        guard isVacant(row: tile.rowIndex, column: tile.columnIndex) else { return false }
        activeTiles.append(tile)
        return true
    }

    /// Force insert a tile (used for merged tiles)
    func forceInsertTile(_ tile: JasperTilePiece) {
        activeTiles.append(tile)
    }

    /// Remove a tile from the board
    func extractTile(at coordinate: GridCoordinate) {
        activeTiles.removeAll { $0.rowIndex == coordinate.row && $0.columnIndex == coordinate.column }
    }

    /// Remove tile by reference
    func extractTile(_ tile: JasperTilePiece) {
        activeTiles.removeAll { $0.uniqueToken == tile.uniqueToken }
    }

    /// Spawn a new tile at a random empty position
    @discardableResult
    func spawnRandomTile() -> JasperTilePiece? {
        let empties = vacantCoordinates()
        guard !empties.isEmpty else { return nil }

        let randomPosition = empties.randomElement()!
        let newTile = JasperTilePiece(
            denomination: MosaicConstants.minimumTileValue,
            rowIndex: randomPosition.row,
            columnIndex: randomPosition.column
        )
        insertTile(newTile)
        return newTile
    }

    // MARK: - Score Management

    /// Add points to the score
    func appendScore(_ points: Int) {
        let amplifiedPoints = Int(Double(points) * scoreAmplifier)
        accumulatedScore += amplifiedPoints
    }

    /// Double the score multiplier (when two char_16 eliminated)
    func amplifyScoreMultiplier() {
        scoreAmplifier *= Double(MosaicConstants.eliminationBonusMultiplier)
        // Also double the current score
        accumulatedScore *= Int(MosaicConstants.eliminationBonusMultiplier)
    }

    // MARK: - Game State

    /// Mark the game as over
    func terminateGame() {
        isTerminated = true
    }

    /// Mark target as achieved
    func achieveObjective() {
        objectiveAchieved = true
    }

    /// Check if any moves are possible
    func hasValidMoves() -> Bool {
        // If there are empty spaces, moves are possible
        if !isCompletelyFilled { return true }

        // Check if any adjacent tiles can merge
        for tile in activeTiles {
            let adjacentDirections: [GlideDirection] = [.northward, .southward, .westward, .eastward]
            for direction in adjacentDirections {
                let adjacentCoord = tile.gridPosition.adjacentCoordinate(direction: direction)
                if adjacentCoord.isWithinBounds(gridSize: gridDimension),
                   let adjacentTile = tileAt(coordinate: adjacentCoord),
                   tile.canUnifyWith(adjacentTile) {
                    return true
                }
            }
        }

        return false
    }

    /// Get the highest tile value on the board
    var peakDenomination: Int {
        return activeTiles.map { $0.denomination }.max() ?? 0
    }

    /// Check if target is reached (for target mode)
    func hasReachedTarget() -> Bool {
        return peakDenomination >= targetDenomination
    }

    // MARK: - Reset

    /// Clear the board and reset state
    func purgeAndReset() {
        activeTiles.removeAll()
        accumulatedScore = 0
        scoreAmplifier = 1.0
        isTerminated = false
        objectiveAchieved = false
    }

    // MARK: - Deep Copy

    func duplicateState() -> ObsidianGameBoard {
        let copy = ObsidianGameBoard(playMode: playMode, targetLevel: targetDenomination)
        copy.activeTiles = activeTiles.map { tile in
            JasperTilePiece(
                denomination: tile.denomination,
                rowIndex: tile.rowIndex,
                columnIndex: tile.columnIndex,
                uniqueToken: tile.uniqueToken
            )
        }
        copy.accumulatedScore = accumulatedScore
        copy.scoreAmplifier = scoreAmplifier
        copy.isTerminated = isTerminated
        copy.objectiveAchieved = objectiveAchieved
        return copy
    }
}

// MARK: - Codable Support

extension ObsidianGameBoard {

    enum CodingKeys: String, CodingKey {
        case gridDimension
        case activeTiles
        case playMode
        case accumulatedScore
        case scoreAmplifier
        case targetDenomination
        case isTerminated
        case objectiveAchieved
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(gridDimension, forKey: .gridDimension)
        try container.encode(activeTiles, forKey: .activeTiles)
        try container.encode(playMode, forKey: .playMode)
        try container.encode(accumulatedScore, forKey: .accumulatedScore)
        try container.encode(scoreAmplifier, forKey: .scoreAmplifier)
        try container.encode(targetDenomination, forKey: .targetDenomination)
        try container.encode(isTerminated, forKey: .isTerminated)
        try container.encode(objectiveAchieved, forKey: .objectiveAchieved)
    }

    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let mode = try container.decode(PorcelainGameMode.self, forKey: .playMode)
        let target = try container.decode(Int.self, forKey: .targetDenomination)
        self.init(playMode: mode, targetLevel: target)

        self.activeTiles = try container.decode([JasperTilePiece].self, forKey: .activeTiles)
        self.accumulatedScore = try container.decode(Int.self, forKey: .accumulatedScore)
        self.scoreAmplifier = try container.decode(Double.self, forKey: .scoreAmplifier)
        self.isTerminated = try container.decode(Bool.self, forKey: .isTerminated)
        self.objectiveAchieved = try container.decode(Bool.self, forKey: .objectiveAchieved)
    }
}
