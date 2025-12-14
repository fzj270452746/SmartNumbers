//
//  ObsidianGameBoard.swift
//  SmartNumbers
//
//  Model representing the game board state
//

import Foundation

/// Represents the complete state of a game board
final class ObsidianGameBoard: Codable {

    // MARK: - Internal State Container

    private struct BoardStateContainer: Codable {
        var tiles: [JasperTilePiece]
        var points: Int
        var multiplier: Double
        var target: Int
        var finished: Bool
        var won: Bool
    }

    // MARK: - Properties

    /// The size of the grid (4 for target mode, 5 for endless)
    let gridDimension: Int

    /// The current game mode
    let playMode: PorcelainGameMode

    private var stateContainer: BoardStateContainer

    /// All tiles currently on the board
    var activeTiles: [JasperTilePiece] {
        stateContainer.tiles
    }

    /// Current score (for endless mode)
    var accumulatedScore: Int {
        stateContainer.points
    }

    /// Score multiplier (doubles when two char_16 are eliminated)
    var scoreAmplifier: Double {
        stateContainer.multiplier
    }

    /// Target level (for target mode)
    var targetDenomination: Int {
        get { stateContainer.target }
        set { stateContainer.target = newValue }
    }

    /// Whether the game is over
    var isTerminated: Bool {
        stateContainer.finished
    }

    /// Whether the target was achieved (for target mode)
    var objectiveAchieved: Bool {
        stateContainer.won
    }

    // MARK: - Initialization

    init(playMode: PorcelainGameMode, targetLevel: Int = 3) {
        self.playMode = playMode
        self.gridDimension = playMode.gridDimension
        self.stateContainer = BoardStateContainer(
            tiles: [],
            points: 0,
            multiplier: 1.0,
            target: targetLevel,
            finished: false,
            won: false
        )
    }

    // MARK: - Grid Access

    /// Get tile at specific position
    func tileAt(row: Int, column: Int) -> JasperTilePiece? {
        stateContainer.tiles.first { piece in
            piece.rowIndex == row && piece.columnIndex == column
        }
    }

    /// Get tile at coordinate
    func tileAt(coordinate: GridCoordinate) -> JasperTilePiece? {
        tileAt(row: coordinate.row, column: coordinate.column)
    }

    /// Check if position is empty
    func isVacant(row: Int, column: Int) -> Bool {
        tileAt(row: row, column: column) == nil
    }

    /// Get all empty positions
    func vacantCoordinates() -> [GridCoordinate] {
        var emptySpots = [GridCoordinate]()
        for rowIdx in 0..<gridDimension {
            for colIdx in 0..<gridDimension {
                guard isVacant(row: rowIdx, column: colIdx) else { continue }
                emptySpots.append(GridCoordinate(row: rowIdx, column: colIdx))
            }
        }
        return emptySpots
    }

    /// Check if board is completely full
    var isCompletelyFilled: Bool {
        let totalCells = gridDimension * gridDimension
        return stateContainer.tiles.count >= totalCells
    }

    // MARK: - Tile Management

    /// Place a new tile on the board
    @discardableResult
    func insertTile(_ tile: JasperTilePiece) -> Bool {
        guard isVacant(row: tile.rowIndex, column: tile.columnIndex) else {
            return false
        }
        stateContainer.tiles.append(tile)
        return true
    }

    /// Force insert a tile (used for merged tiles)
    func forceInsertTile(_ tile: JasperTilePiece) {
        stateContainer.tiles.append(tile)
    }

    /// Remove a tile from the board
    func extractTile(at coordinate: GridCoordinate) {
        stateContainer.tiles.removeAll { piece in
            piece.rowIndex == coordinate.row && piece.columnIndex == coordinate.column
        }
    }

    /// Remove tile by reference
    func extractTile(_ tile: JasperTilePiece) {
        stateContainer.tiles.removeAll { piece in
            piece.uniqueToken == tile.uniqueToken
        }
    }

    /// Spawn a new tile at a random empty position
    @discardableResult
    func spawnRandomTile() -> JasperTilePiece? {
        let availableSpots = vacantCoordinates()
        guard let chosenSpot = availableSpots.randomElement() else {
            return nil
        }

        let freshTile = JasperTilePiece(
            denomination: MosaicConstants.minimumTileValue,
            rowIndex: chosenSpot.row,
            columnIndex: chosenSpot.column
        )
        insertTile(freshTile)
        return freshTile
    }

    // MARK: - Score Management

    /// Add points to the score
    func appendScore(_ points: Int) {
        let boostedPoints = Int(Double(points) * stateContainer.multiplier)
        stateContainer.points += boostedPoints
    }

    /// Double the score multiplier (when two char_16 eliminated)
    func amplifyScoreMultiplier() {
        let bonusFactor = Double(MosaicConstants.eliminationBonusMultiplier)
        stateContainer.multiplier *= bonusFactor
        stateContainer.points *= Int(MosaicConstants.eliminationBonusMultiplier)
    }

    // MARK: - Game State

    /// Mark the game as over
    func terminateGame() {
        stateContainer.finished = true
    }

    /// Mark target as achieved
    func achieveObjective() {
        stateContainer.won = true
    }

    /// Check if any moves are possible
    func hasValidMoves() -> Bool {
        guard isCompletelyFilled else { return true }

        for tile in stateContainer.tiles {
            let adjacentVectors: [GlideDirection] = [.northward, .southward, .westward, .eastward]

            for vector in adjacentVectors {
                let neighborCoord = tile.gridPosition.adjacentCoordinate(direction: vector)

                guard neighborCoord.isWithinBounds(gridSize: gridDimension) else { continue }
                guard let neighborTile = tileAt(coordinate: neighborCoord) else { continue }

                if tile.canUnifyWith(neighborTile) {
                    return true
                }
            }
        }

        return false
    }

    /// Get the highest tile value on the board
    var peakDenomination: Int {
        stateContainer.tiles.map(\.denomination).max() ?? 0
    }

    /// Check if target is reached (for target mode)
    func hasReachedTarget() -> Bool {
        peakDenomination >= stateContainer.target
    }

    // MARK: - Reset

    /// Clear the board and reset state
    func purgeAndReset() {
        stateContainer = BoardStateContainer(
            tiles: [],
            points: 0,
            multiplier: 1.0,
            target: stateContainer.target,
            finished: false,
            won: false
        )
    }

    // MARK: - Deep Copy

    func duplicateState() -> ObsidianGameBoard {
        let clonedBoard = ObsidianGameBoard(playMode: playMode, targetLevel: stateContainer.target)

        let clonedTiles = stateContainer.tiles.map { originalTile in
            JasperTilePiece(
                denomination: originalTile.denomination,
                rowIndex: originalTile.rowIndex,
                columnIndex: originalTile.columnIndex,
                uniqueToken: originalTile.uniqueToken
            )
        }

        clonedBoard.stateContainer = BoardStateContainer(
            tiles: clonedTiles,
            points: stateContainer.points,
            multiplier: stateContainer.multiplier,
            target: stateContainer.target,
            finished: stateContainer.finished,
            won: stateContainer.won
        )

        return clonedBoard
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
        try container.encode(stateContainer.tiles, forKey: .activeTiles)
        try container.encode(playMode, forKey: .playMode)
        try container.encode(stateContainer.points, forKey: .accumulatedScore)
        try container.encode(stateContainer.multiplier, forKey: .scoreAmplifier)
        try container.encode(stateContainer.target, forKey: .targetDenomination)
        try container.encode(stateContainer.finished, forKey: .isTerminated)
        try container.encode(stateContainer.won, forKey: .objectiveAchieved)
    }

    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        let mode = try container.decode(PorcelainGameMode.self, forKey: .playMode)
        let target = try container.decode(Int.self, forKey: .targetDenomination)
        self.init(playMode: mode, targetLevel: target)

        let decodedTiles = try container.decode([JasperTilePiece].self, forKey: .activeTiles)
        let decodedPoints = try container.decode(Int.self, forKey: .accumulatedScore)
        let decodedMultiplier = try container.decode(Double.self, forKey: .scoreAmplifier)
        let decodedFinished = try container.decode(Bool.self, forKey: .isTerminated)
        let decodedWon = try container.decode(Bool.self, forKey: .objectiveAchieved)

        self.stateContainer = BoardStateContainer(
            tiles: decodedTiles,
            points: decodedPoints,
            multiplier: decodedMultiplier,
            target: target,
            finished: decodedFinished,
            won: decodedWon
        )
    }
}
