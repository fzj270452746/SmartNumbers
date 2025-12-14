//
//  SerpentineGameEngine.swift
//  SmartNumbers
//
//  Core game engine handling all game logic
//

import Foundation

/// Protocol for engine events
protocol SerpentineEngineDelegate: AnyObject {
    func engineDidSpawnTile(_ tile: JasperTilePiece)
    func engineDidMoveTiles(_ movements: [TileDisplacement])
    func engineDidMergeTiles(_ merged: JasperTilePiece, from: [JasperTilePiece])
    func engineDidEliminateTiles(_ tiles: [JasperTilePiece])
    func engineDidUpdateScore(_ newScore: Int, multiplier: Double)
    func engineDidReachTarget(_ targetValue: Int)
    func engineDidTerminate(withVictory: Bool)
}

/// Main game logic controller
final class SerpentineGameEngine {

    // MARK: - Types

    private typealias MergeCandidate = (source: JasperTilePiece, target: JasperTilePiece)

    private struct ProcessingResult {
        var anyMovement: Bool
        var displacements: [TileDisplacement]
        var merges: [MergeEvent]
        var pointsEarned: Int
        var eliminatedTiles: [JasperTilePiece]
    }

    private struct MergeEvent {
        let resultTile: JasperTilePiece
        let sourceTiles: [JasperTilePiece]
    }

    // MARK: - Properties

    weak var engineDelegate: SerpentineEngineDelegate?

    private(set) var gameBoard: ObsidianGameBoard
    private var historyStack: [ObsidianGameBoard]
    private let historyCapacity: Int

    /// All tiles currently on the board
    var allTiles: [JasperTilePiece] { gameBoard.activeTiles }

    /// Current game score
    var currentScore: Int { gameBoard.accumulatedScore }

    /// Current score multiplier
    var scoreMultiplier: Double { gameBoard.scoreAmplifier }

    /// Highest tile value on the board
    var highestTileValue: Int { gameBoard.peakDenomination }

    /// Whether the game has ended
    var isGameOver: Bool { gameBoard.isTerminated }

    // MARK: - Initialization

    init(mode: PorcelainGameMode, targetLevel: Int = 3) {
        self.gameBoard = ObsidianGameBoard(playMode: mode, targetLevel: targetLevel)
        self.historyStack = []
        self.historyCapacity = MosaicConstants.undoHistoryLimit
    }

    init(gameBoard: ObsidianGameBoard) {
        self.gameBoard = gameBoard
        self.historyStack = []
        self.historyCapacity = MosaicConstants.undoHistoryLimit
    }

    // MARK: - Game Flow

    /// Start a new game
    func commenceNewGame() {
        gameBoard.purgeAndReset()
        historyStack.removeAll()

        spawnInitialTiles()
    }

    private func spawnInitialTiles() {
        let firstTile = gameBoard.spawnRandomTile()
        let secondTile = gameBoard.spawnRandomTile()

        [firstTile, secondTile].compactMap { $0 }.forEach { piece in
            engineDelegate?.engineDidSpawnTile(piece)
        }
    }

    /// Resume from a saved board
    func resumeFromBoard(_ savedBoard: ObsidianGameBoard) {
        self.gameBoard = savedBoard
        historyStack.removeAll()
    }

    // MARK: - Move Processing

    /// Execute a glide in the specified direction
    @discardableResult
    func executeGlide(direction: GlideDirection) -> Bool {
        guard !gameBoard.isTerminated else { return false }

        preserveStateForUndo()

        let processingOutcome = processBoardMovement(direction: direction)

        guard processingOutcome.anyMovement else {
            discardLastHistoryEntry()
            return false
        }

        applyProcessingResults(processingOutcome)
        spawnPostMoveNewTile()
        evaluateGameEndConditions()

        return true
    }

    private func processBoardMovement(direction: GlideDirection) -> ProcessingResult {
        let traversalSequence = buildTraversalSequence(direction: direction)
        var movementRecords = [TileDisplacement]()
        var mergeEvents = [MergeEvent]()
        var mergedTokens = Set<UUID>()
        var anyMovement = false
        var totalPoints = 0
        var eliminatedTiles = [JasperTilePiece]()

        for coordinate in traversalSequence {
            guard let currentTile = gameBoard.tileAt(coordinate: coordinate) else { continue }
            guard !mergedTokens.contains(currentTile.uniqueToken) else { continue }

            let startPosition = currentTile.gridPosition
            let slideOutcome = calculateSlideDestination(
                tile: currentTile,
                direction: direction,
                mergedTokens: mergedTokens
            )

            guard slideOutcome.finalPosition != startPosition || slideOutcome.mergeTarget != nil else { continue }

            anyMovement = true

            gameBoard.extractTile(currentTile)

            if let targetTile = slideOutcome.mergeTarget {
                gameBoard.extractTile(targetTile)

                if let fusedTile = currentTile.fusedResult() {
                    var resultTile = fusedTile
                    resultTile.relocateTo(row: slideOutcome.finalPosition.row, column: slideOutcome.finalPosition.column)

                    if resultTile.denomination == MosaicConstants.maximumTileValue {
                        gameBoard.forceInsertTile(resultTile)
                        eliminatedTiles.append(resultTile)
                    } else {
                        gameBoard.forceInsertTile(resultTile)
                    }

                    mergedTokens.insert(resultTile.uniqueToken)
                    totalPoints += MosaicConstants.calculateMergeScore(forLevel: currentTile.denomination)

                    mergeEvents.append(MergeEvent(resultTile: resultTile, sourceTiles: [currentTile, targetTile]))
                }

                movementRecords.append(TileDisplacement(
                    piece: currentTile,
                    originCoordinate: startPosition,
                    destinationCoordinate: slideOutcome.finalPosition,
                    didMerge: true,
                    mergePartnerToken: targetTile.uniqueToken
                ))
            } else {
                var movedTile = currentTile
                movedTile.relocateTo(row: slideOutcome.finalPosition.row, column: slideOutcome.finalPosition.column)
                gameBoard.insertTile(movedTile)

                movementRecords.append(TileDisplacement(
                    piece: movedTile,
                    originCoordinate: startPosition,
                    destinationCoordinate: slideOutcome.finalPosition,
                    didMerge: false,
                    mergePartnerToken: nil
                ))
            }
        }

        return ProcessingResult(
            anyMovement: anyMovement,
            displacements: movementRecords,
            merges: mergeEvents,
            pointsEarned: totalPoints,
            eliminatedTiles: eliminatedTiles
        )
    }

    private struct SlideDestinationResult {
        let finalPosition: GridCoordinate
        let mergeTarget: JasperTilePiece?
    }

    private func calculateSlideDestination(tile: JasperTilePiece, direction: GlideDirection, mergedTokens: Set<UUID>) -> SlideDestinationResult {
        var currentPos = tile.gridPosition
        var finalDestination = currentPos
        var potentialMergeTarget: JasperTilePiece?

        while true {
            let nextPos = currentPos.adjacentCoordinate(direction: direction)

            guard nextPos.isWithinBounds(gridSize: gameBoard.gridDimension) else { break }

            if let blockingTile = gameBoard.tileAt(coordinate: nextPos) {
                if tile.canUnifyWith(blockingTile) && !mergedTokens.contains(blockingTile.uniqueToken) {
                    finalDestination = nextPos
                    potentialMergeTarget = blockingTile
                }
                break
            }

            finalDestination = nextPos
            currentPos = nextPos
        }

        return SlideDestinationResult(finalPosition: finalDestination, mergeTarget: potentialMergeTarget)
    }

    // MARK: - Traversal Sequence

    private func buildTraversalSequence(direction: GlideDirection) -> [GridCoordinate] {
        let dimension = gameBoard.gridDimension
        var sequence = [GridCoordinate]()

        switch direction {
        case .northward:
            for rowIdx in 0..<dimension {
                for colIdx in 0..<dimension {
                    sequence.append(GridCoordinate(row: rowIdx, column: colIdx))
                }
            }

        case .southward:
            for rowIdx in stride(from: dimension - 1, through: 0, by: -1) {
                for colIdx in 0..<dimension {
                    sequence.append(GridCoordinate(row: rowIdx, column: colIdx))
                }
            }

        case .westward:
            for colIdx in 0..<dimension {
                for rowIdx in 0..<dimension {
                    sequence.append(GridCoordinate(row: rowIdx, column: colIdx))
                }
            }

        case .eastward:
            for colIdx in stride(from: dimension - 1, through: 0, by: -1) {
                for rowIdx in 0..<dimension {
                    sequence.append(GridCoordinate(row: rowIdx, column: colIdx))
                }
            }
        }

        return sequence
    }

    // MARK: - Post-Move Handling

    private func applyProcessingResults(_ result: ProcessingResult) {
        gameBoard.appendScore(result.pointsEarned)

        if !result.displacements.isEmpty {
            engineDelegate?.engineDidMoveTiles(result.displacements)
        }

        for mergeEvent in result.merges {
            engineDelegate?.engineDidMergeTiles(mergeEvent.resultTile, from: mergeEvent.sourceTiles)
        }

        if result.eliminatedTiles.count >= 2 {
            gameBoard.amplifyScoreMultiplier()

            for tile in result.eliminatedTiles {
                gameBoard.extractTile(tile)
            }

            engineDelegate?.engineDidEliminateTiles(result.eliminatedTiles)
        }

        engineDelegate?.engineDidUpdateScore(currentScore, multiplier: scoreMultiplier)

        if gameBoard.playMode == .targetChallenge && !gameBoard.objectiveAchieved && gameBoard.hasReachedTarget() {
            gameBoard.achieveObjective()
            engineDelegate?.engineDidReachTarget(gameBoard.targetDenomination)
        }
    }

    private func spawnPostMoveNewTile() {
        guard let newTile = gameBoard.spawnRandomTile() else { return }
        engineDelegate?.engineDidSpawnTile(newTile)
    }

    private func evaluateGameEndConditions() {
        if gameBoard.objectiveAchieved {
            gameBoard.terminateGame()
            engineDelegate?.engineDidTerminate(withVictory: true)
            return
        }

        guard !gameBoard.hasValidMoves() else { return }

        gameBoard.terminateGame()
        engineDelegate?.engineDidTerminate(withVictory: false)
    }

    // MARK: - Undo Support

    private func preserveStateForUndo() {
        let snapshot = gameBoard.duplicateState()
        historyStack.append(snapshot)

        while historyStack.count > historyCapacity {
            historyStack.removeFirst()
        }
    }

    private func discardLastHistoryEntry() {
        guard !historyStack.isEmpty else { return }
        historyStack.removeLast()
    }

    /// Revert to the previous move
    @discardableResult
    func revertLastMove() -> Bool {
        guard let previousState = historyStack.popLast() else { return false }
        gameBoard = previousState
        return true
    }

    /// Number of undo steps available
    var undoStepsAvailable: Int { historyStack.count }

    // MARK: - State Access

    var moveChronicle: [ObsidianGameBoard] { historyStack }
}

// MARK: - Game Mode

/// The two available game modes
enum PorcelainGameMode: String, Codable {
    case targetChallenge
    case endlessVoyage

    /// Grid size for this mode (4 for target, 5 for endless)
    var gridDimension: Int {
        switch self {
        case .targetChallenge: return 4
        case .endlessVoyage: return 5
        }
    }

    var displayName: String {
        switch self {
        case .targetChallenge: return "Target Mode"
        case .endlessVoyage: return "Endless Mode"
        }
    }

    var displayTitle: String {
        switch self {
        case .targetChallenge: return "Target Mode"
        case .endlessVoyage: return "Endless Mode"
        }
    }

    var briefDescription: String {
        switch self {
        case .targetChallenge: return "Complete levels by reaching target tiles"
        case .endlessVoyage: return "Play forever and chase high scores"
        }
    }
}

// MARK: - Glide Direction

/// The four cardinal directions for swiping
enum GlideDirection: String, Codable {
    case northward
    case southward
    case westward
    case eastward

    struct DirectionOffset {
        let rowDelta: Int
        let colDelta: Int
    }

    /// The row/column offset for moving in this direction
    var movementOffset: DirectionOffset {
        switch self {
        case .northward: return DirectionOffset(rowDelta: -1, colDelta: 0)
        case .southward: return DirectionOffset(rowDelta: 1, colDelta: 0)
        case .westward: return DirectionOffset(rowDelta: 0, colDelta: -1)
        case .eastward: return DirectionOffset(rowDelta: 0, colDelta: 1)
        }
    }

    /// The opposite direction
    var inverted: GlideDirection {
        switch self {
        case .northward: return .southward
        case .southward: return .northward
        case .westward: return .eastward
        case .eastward: return .westward
        }
    }
}
