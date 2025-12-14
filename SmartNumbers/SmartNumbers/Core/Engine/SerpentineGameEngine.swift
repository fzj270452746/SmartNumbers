//
//  SerpentineGameEngine.swift
//  SmartNumbers
//
//  Core game logic engine handling tile movements and merging
//

import Foundation

/// Protocol for receiving game engine events
protocol SerpentineEngineDelegate: AnyObject {
    func engineDidSpawnTile(_ tile: JasperTilePiece)
    func engineDidMoveTiles(_ movements: [TileDisplacement])
    func engineDidMergeTiles(_ merged: JasperTilePiece, from: [JasperTilePiece])
    func engineDidEliminateTiles(_ tiles: [JasperTilePiece])
    func engineDidUpdateScore(_ newScore: Int, multiplier: Double)
    func engineDidReachTarget(_ targetValue: Int)
    func engineDidTerminate(withVictory: Bool)
}

/// Core game engine handling all game logic
class SerpentineGameEngine {

    // MARK: - Properties

    /// The current game board
    private(set) var gameBoard: ObsidianGameBoard

    /// Delegate for engine events
    weak var engineDelegate: SerpentineEngineDelegate?

    /// Move history for potential undo feature
    private var moveChronicle: [ObsidianGameBoard] = []

    /// Maximum history size
    private let chronicleCapacity = 10

    // MARK: - Initialization

    init(gameBoard: ObsidianGameBoard) {
        self.gameBoard = gameBoard
    }

    convenience init(mode: PorcelainGameMode, targetLevel: Int = 3) {
        let board = ObsidianGameBoard(playMode: mode, targetLevel: targetLevel)
        self.init(gameBoard: board)
    }

    // MARK: - Game Setup

    /// Initialize a new game with starting tiles
    func commenceNewGame() {
        gameBoard.purgeAndReset()
        moveChronicle.removeAll()

        // Spawn initial tiles
        for _ in 0..<2 {
            if let newTile = gameBoard.spawnRandomTile() {
                engineDelegate?.engineDidSpawnTile(newTile)
            }
        }
    }

    /// Resume a saved game
    func resumeFromBoard(_ savedBoard: ObsidianGameBoard) {
        self.gameBoard = savedBoard
        moveChronicle.removeAll()
    }

    // MARK: - Move Execution

    /// Execute a swipe move in the given direction
    /// Returns true if any tiles moved
    @discardableResult
    func executeGlide(direction: GlideDirection) -> Bool {
        guard !gameBoard.isTerminated else { return false }

        // Save state for undo
        preserveCurrentState()

        // Process the move
        let moveResult = processGlideMovement(direction: direction)

        if moveResult.didMove {
            // Apply score changes
            for scoreGain in moveResult.scoreGains {
                gameBoard.appendScore(scoreGain)
            }

            // Notify delegate of movements
            if !moveResult.displacements.isEmpty {
                engineDelegate?.engineDidMoveTiles(moveResult.displacements)
            }

            // Notify of merges
            for merge in moveResult.mergeEvents {
                engineDelegate?.engineDidMergeTiles(merge.resultTile, from: merge.sourceTiles)
            }

            // Handle char_16 eliminations
            if moveResult.eliminationOccurred {
                gameBoard.amplifyScoreMultiplier()
                engineDelegate?.engineDidEliminateTiles(moveResult.eliminatedTiles)
            }

            // Update score display
            engineDelegate?.engineDidUpdateScore(gameBoard.accumulatedScore, multiplier: gameBoard.scoreAmplifier)

            // Check for target achievement (target mode) - only trigger once
            if gameBoard.playMode == .targetChallenge && !gameBoard.objectiveAchieved && gameBoard.hasReachedTarget() {
                gameBoard.achieveObjective()
                engineDelegate?.engineDidReachTarget(gameBoard.targetDenomination)
            }

            // Spawn new tile after move
            if let newTile = gameBoard.spawnRandomTile() {
                engineDelegate?.engineDidSpawnTile(newTile)
            }

            // Check for game over
            if !gameBoard.hasValidMoves() {
                gameBoard.terminateGame()
                engineDelegate?.engineDidTerminate(withVictory: gameBoard.objectiveAchieved)
            }
        }

        return moveResult.didMove
    }

    // MARK: - Move Processing

    private struct GlideMoveResult {
        var didMove: Bool = false
        var displacements: [TileDisplacement] = []
        var scoreGains: [Int] = []
        var mergeEvents: [MergeEvent] = []
        var eliminationOccurred: Bool = false
        var eliminatedTiles: [JasperTilePiece] = []
    }

    private struct MergeEvent {
        let resultTile: JasperTilePiece
        let sourceTiles: [JasperTilePiece]
    }

    private func processGlideMovement(direction: GlideDirection) -> GlideMoveResult {
        var result = GlideMoveResult()

        let size = gameBoard.gridDimension

        // Determine processing order based on direction
        let (rowRange, colRange, rowStep, colStep) = processingOrder(for: direction, gridSize: size)

        // Track which tiles have already merged this move
        var mergedTokens = Set<UUID>()

        // Track tiles to eliminate after processing
        var tilesToEliminate: [JasperTilePiece] = []

        // Process each line
        for primaryIndex in rowRange {
            for secondaryIndex in colRange {
                let (row, col) = coordinateFromIndices(
                    primary: primaryIndex,
                    secondary: secondaryIndex,
                    direction: direction
                )

                guard let tile = gameBoard.tileAt(row: row, column: col) else { continue }
                guard !mergedTokens.contains(tile.uniqueToken) else { continue }

                let originalPosition = GridCoordinate(row: row, column: col)

                // Find furthest position tile can move to
                let (targetRow, targetCol, mergeTile) = findTargetPosition(
                    for: tile,
                    direction: direction,
                    mergedTokens: mergedTokens
                )

                if targetRow != row || targetCol != col {
                    result.didMove = true

                    // Remove tile from current position
                    gameBoard.extractTile(tile)

                    if let mergeTile = mergeTile, tile.canUnifyWith(mergeTile) {
                        // Merge tiles
                        gameBoard.extractTile(mergeTile)

                        if let mergedTile = tile.fusedResult() {
                            var finalTile = mergedTile
                            finalTile.relocateTo(row: targetRow, column: targetCol)

                            // Check if merged to char_16 and another char_16 exists at merge spot
                            if finalTile.denomination == MosaicConstants.maximumTileValue {
                                // Check if we merged two char_16 (which would give char_17, impossible)
                                // This shouldn't happen, but handle elimination of two char_16
                                if tile.denomination == MosaicConstants.maximumTileValue {
                                    result.eliminationOccurred = true
                                    tilesToEliminate.append(tile)
                                    tilesToEliminate.append(mergeTile)
                                    result.eliminatedTiles = tilesToEliminate
                                } else {
                                    gameBoard.forceInsertTile(finalTile)
                                    mergedTokens.insert(finalTile.uniqueToken)

                                    result.mergeEvents.append(MergeEvent(
                                        resultTile: finalTile,
                                        sourceTiles: [tile, mergeTile]
                                    ))
                                }
                            } else {
                                gameBoard.forceInsertTile(finalTile)
                                mergedTokens.insert(finalTile.uniqueToken)

                                result.mergeEvents.append(MergeEvent(
                                    resultTile: finalTile,
                                    sourceTiles: [tile, mergeTile]
                                ))
                            }

                            // Calculate score
                            let score = MosaicConstants.calculateMergeScore(forLevel: tile.denomination)
                            result.scoreGains.append(score)
                        }

                        // Record displacement for both tiles
                        result.displacements.append(TileDisplacement(
                            piece: tile,
                            originCoordinate: originalPosition,
                            destinationCoordinate: GridCoordinate(row: targetRow, column: targetCol),
                            didMerge: true,
                            mergePartnerToken: mergeTile.uniqueToken
                        ))

                    } else {
                        // Just move tile
                        var movedTile = tile
                        movedTile.relocateTo(row: targetRow, column: targetCol)
                        gameBoard.insertTile(movedTile)

                        result.displacements.append(TileDisplacement(
                            piece: movedTile,
                            originCoordinate: originalPosition,
                            destinationCoordinate: GridCoordinate(row: targetRow, column: targetCol),
                            didMerge: false,
                            mergePartnerToken: nil
                        ))
                    }
                }
            }
        }

        return result
    }

    private func processingOrder(for direction: GlideDirection, gridSize: Int) -> (ClosedRange<Int>, ClosedRange<Int>, Int, Int) {
        switch direction {
        case .northward:
            return (0...(gridSize-1), 0...(gridSize-1), 1, 1)
        case .southward:
            return (0...(gridSize-1), 0...(gridSize-1), -1, 1)
        case .westward:
            return (0...(gridSize-1), 0...(gridSize-1), 1, 1)
        case .eastward:
            return (0...(gridSize-1), 0...(gridSize-1), 1, -1)
        }
    }

    private func coordinateFromIndices(primary: Int, secondary: Int, direction: GlideDirection) -> (Int, Int) {
        switch direction {
        case .northward:
            return (primary, secondary)
        case .southward:
            return (gameBoard.gridDimension - 1 - primary, secondary)
        case .westward:
            return (secondary, primary)
        case .eastward:
            return (secondary, gameBoard.gridDimension - 1 - primary)
        }
    }

    private func findTargetPosition(for tile: JasperTilePiece, direction: GlideDirection, mergedTokens: Set<UUID>) -> (Int, Int, JasperTilePiece?) {
        var currentRow = tile.rowIndex
        var currentCol = tile.columnIndex
        var mergeTile: JasperTilePiece? = nil

        let (rowDelta, colDelta) = movementDelta(for: direction)

        while true {
            let nextRow = currentRow + rowDelta
            let nextCol = currentCol + colDelta

            // Check bounds
            guard nextRow >= 0 && nextRow < gameBoard.gridDimension &&
                  nextCol >= 0 && nextCol < gameBoard.gridDimension else {
                break
            }

            if let blockingTile = gameBoard.tileAt(row: nextRow, column: nextCol) {
                // Check if can merge
                if tile.canUnifyWith(blockingTile) && !mergedTokens.contains(blockingTile.uniqueToken) {
                    mergeTile = blockingTile
                    currentRow = nextRow
                    currentCol = nextCol
                }
                break
            } else {
                // Empty space, continue moving
                currentRow = nextRow
                currentCol = nextCol
            }
        }

        return (currentRow, currentCol, mergeTile)
    }

    private func movementDelta(for direction: GlideDirection) -> (Int, Int) {
        switch direction {
        case .northward: return (-1, 0)
        case .southward: return (1, 0)
        case .westward: return (0, -1)
        case .eastward: return (0, 1)
        }
    }

    // MARK: - State Management

    private func preserveCurrentState() {
        let snapshot = gameBoard.duplicateState()
        moveChronicle.append(snapshot)

        if moveChronicle.count > chronicleCapacity {
            moveChronicle.removeFirst()
        }
    }

    /// Undo the last move
    func revertLastMove() -> Bool {
        guard let previousState = moveChronicle.popLast() else { return false }
        gameBoard = previousState
        return true
    }

    // MARK: - Game State Queries

    var currentScore: Int {
        return gameBoard.accumulatedScore
    }

    var scoreMultiplier: Double {
        return gameBoard.scoreAmplifier
    }

    var highestTileValue: Int {
        return gameBoard.peakDenomination
    }

    var isGameOver: Bool {
        return gameBoard.isTerminated
    }

    var didWin: Bool {
        return gameBoard.objectiveAchieved
    }

    var allTiles: [JasperTilePiece] {
        return gameBoard.activeTiles
    }
}
