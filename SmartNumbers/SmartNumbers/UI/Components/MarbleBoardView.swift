//
//  MarbleBoardView.swift
//  SmartNumbers
//
//  Custom view for the game board grid
//

import UIKit

/// Protocol for board view events
protocol MarbleBoardViewDelegate: AnyObject {
    func boardDidReceiveSwipe(direction: GlideDirection)
}

/// Custom view representing the game board
class MarbleBoardView: UIView {

    // MARK: - Properties

    weak var boardDelegate: MarbleBoardViewDelegate?

    /// Grid dimension (4 or 5)
    private(set) var gridDimension: Int = 4

    /// All tile views currently on the board
    private var activeTileViews: [UUID: VelvetTileView] = [:]

    /// Background grid cells
    private var gridCellViews: [[UIView]] = []

    /// Calculated tile size
    private var computedTileSize: CGFloat = 0

    /// Board padding
    private let boardInset: CGFloat = MosaicConstants.LayoutMetrics.boardPadding

    /// Tile spacing
    private let tileGap: CGFloat = MosaicConstants.LayoutMetrics.tileSpacing

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleBoard()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleBoard()
    }

    convenience init(gridSize: Int) {
        self.init(frame: .zero)
        self.gridDimension = gridSize
    }

    // MARK: - Setup

    private func assembleBoard() {
        backgroundColor = CeramicPalette.rosewoodBrown
        layer.cornerRadius = MosaicConstants.LayoutMetrics.boardCornerRadius
        VelvetShadow.cardShadow.applyTo(layer: layer)

        configureGestureRecognizers()
    }

    private func configureGestureRecognizers() {
        let directions: [UISwipeGestureRecognizer.Direction] = [.up, .down, .left, .right]

        for direction in directions {
            let swipeGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture(_:)))
            swipeGesture.direction = direction
            addGestureRecognizer(swipeGesture)
        }
    }

    @objc private func handleSwipeGesture(_ gesture: UISwipeGestureRecognizer) {
        let direction: GlideDirection

        switch gesture.direction {
        case .up:
            direction = .northward
        case .down:
            direction = .southward
        case .left:
            direction = .westward
        case .right:
            direction = .eastward
        default:
            return
        }

        boardDelegate?.boardDidReceiveSwipe(direction: direction)
    }

    // MARK: - Configuration

    /// Configure the board with a specific grid size
    func configureForGridSize(_ size: Int) {
        // Clear everything first
        clearAllViews()

        gridDimension = size

        // Only create grid if we have valid bounds
        guard bounds.width > 0 else { return }

        computeTileSize()
        createGridBackground()
    }

    /// Clear all views including grid cells
    private func clearAllViews() {
        // Clear tile views
        for (_, tileView) in activeTileViews {
            tileView.removeFromSuperview()
        }
        activeTileViews.removeAll()

        // Clear grid cells
        for row in gridCellViews {
            for cell in row {
                cell.removeFromSuperview()
            }
        }
        gridCellViews.removeAll()
    }

    private func computeTileSize() {
        guard bounds.width > 0 && gridDimension > 0 else {
            computedTileSize = 0
            return
        }
        let availableWidth = bounds.width - (boardInset * 2)
        let totalSpacing = tileGap * CGFloat(gridDimension - 1)
        computedTileSize = (availableWidth - totalSpacing) / CGFloat(gridDimension)
    }

    private func createGridBackground() {
        // Remove existing grid cells
        gridCellViews.forEach { row in
            row.forEach { $0.removeFromSuperview() }
        }
        gridCellViews.removeAll()

        // Create new grid cells
        for row in 0..<gridDimension {
            var rowViews: [UIView] = []
            for col in 0..<gridDimension {
                let cellView = createGridCell()
                let position = calculateCellPosition(row: row, column: col)
                cellView.frame = CGRect(
                    x: position.x,
                    y: position.y,
                    width: computedTileSize,
                    height: computedTileSize
                )
                addSubview(cellView)
                rowViews.append(cellView)
            }
            gridCellViews.append(rowViews)
        }
    }

    private func createGridCell() -> UIView {
        let cell = UIView()
        cell.backgroundColor = CeramicPalette.rosewoodBrown.withAlphaComponent(0.7)
        cell.layer.cornerRadius = MosaicConstants.LayoutMetrics.tileCornerRadius
        cell.layer.borderWidth = 1
        cell.layer.borderColor = UIColor.black.withAlphaComponent(0.1).cgColor
        return cell
    }

    private func calculateCellPosition(row: Int, column: Int) -> CGPoint {
        let x = boardInset + CGFloat(column) * (computedTileSize + tileGap)
        let y = boardInset + CGFloat(row) * (computedTileSize + tileGap)
        return CGPoint(x: x, y: y)
    }

    private func calculateCellCenter(row: Int, column: Int) -> CGPoint {
        let position = calculateCellPosition(row: row, column: column)
        return CGPoint(
            x: position.x + computedTileSize / 2,
            y: position.y + computedTileSize / 2
        )
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()

        guard bounds.width > 0 && gridDimension > 0 else { return }

        computeTileSize()

        // Create grid if not exists
        if gridCellViews.isEmpty {
            createGridBackground()
        } else {
            // Update grid cells positions
            for (row, rowViews) in gridCellViews.enumerated() {
                for (col, cellView) in rowViews.enumerated() {
                    let position = calculateCellPosition(row: row, column: col)
                    cellView.frame = CGRect(
                        x: position.x,
                        y: position.y,
                        width: computedTileSize,
                        height: computedTileSize
                    )
                }
            }
        }

        // Update tile views
        for (_, tileView) in activeTileViews {
            if let tile = tileView.tileData {
                let center = calculateCellCenter(row: tile.rowIndex, column: tile.columnIndex)
                tileView.bounds = CGRect(x: 0, y: 0, width: computedTileSize, height: computedTileSize)
                tileView.center = center
            }
        }
    }

    // MARK: - Tile Management

    /// Add a new tile to the board
    func insertTileView(for tile: JasperTilePiece, animated: Bool = true) {
        let tileView = VelvetTileView()
        tileView.bounds = CGRect(x: 0, y: 0, width: computedTileSize, height: computedTileSize)
        tileView.center = calculateCellCenter(row: tile.rowIndex, column: tile.columnIndex)
        tileView.configurate(with: tile)

        addSubview(tileView)
        activeTileViews[tile.uniqueToken] = tileView

        if animated {
            tileView.performSpawnAnimation()
        }
    }

    /// Remove a tile from the board
    func extractTileView(token: UUID, animated: Bool = false, completion: (() -> Void)? = nil) {
        guard let tileView = activeTileViews[token] else {
            completion?()
            return
        }

        if animated {
            tileView.performEliminationAnimation {
                tileView.removeFromSuperview()
                self.activeTileViews.removeValue(forKey: token)
                completion?()
            }
        } else {
            tileView.removeFromSuperview()
            activeTileViews.removeValue(forKey: token)
            completion?()
        }
    }

    /// Update tile position with animation
    func relocateTileView(token: UUID, toRow row: Int, column: Int, duration: TimeInterval, completion: (() -> Void)? = nil) {
        guard let tileView = activeTileViews[token] else {
            completion?()
            return
        }

        // Update the tile's position data immediately so layoutSubviews doesn't reset it
        tileView.updatePosition(row: row, column: column)

        let targetCenter = calculateCellCenter(row: row, column: column)
        tileView.glideToPosition(targetCenter, duration: duration, completion: completion)
    }

    /// Update a tile's appearance after merge
    func refreshTileView(token: UUID, with newTile: JasperTilePiece) {
        guard let tileView = activeTileViews[token] else { return }
        tileView.configurate(with: newTile)
    }

    /// Clear all tiles from the board
    func clearBoard() {
        for (_, tileView) in activeTileViews {
            tileView.removeFromSuperview()
        }
        activeTileViews.removeAll()
    }

    /// Get tile view by token
    func tileView(forToken token: UUID) -> VelvetTileView? {
        return activeTileViews[token]
    }

    /// Synchronize board with game state
    func synchronizeWithTiles(_ tiles: [JasperTilePiece]) {
        // Remove tiles that no longer exist
        let currentTokens = Set(tiles.map { $0.uniqueToken })
        let viewTokens = Set(activeTileViews.keys)
        let tokensToRemove = viewTokens.subtracting(currentTokens)

        for token in tokensToRemove {
            extractTileView(token: token, animated: false)
        }

        // Add or update tiles
        for tile in tiles {
            if activeTileViews[tile.uniqueToken] != nil {
                // Update existing tile
                relocateTileView(
                    token: tile.uniqueToken,
                    toRow: tile.rowIndex,
                    column: tile.columnIndex,
                    duration: 0
                )
            } else {
                // Add new tile
                insertTileView(for: tile, animated: false)
            }
        }
    }

    // MARK: - Debug

    /// Debug method to get all active tile tokens
    func debugActiveTileTokens() -> String {
        let tokens = activeTileViews.map { (token, view) -> String in
            if let tile = view.tileData {
                return "[\(tile.denomination)@(\(tile.rowIndex),\(tile.columnIndex)):\(String(token.uuidString.prefix(4)))]"
            } else {
                return "[nil:\(String(token.uuidString.prefix(4)))]"
            }
        }
        return "Count=\(activeTileViews.count) \(tokens.joined(separator: ", "))"
    }

    /// Debug method to count actual subviews that are tile views
    func debugSubviewCount() -> Int {
        return subviews.filter { $0 is VelvetTileView }.count
    }
}
