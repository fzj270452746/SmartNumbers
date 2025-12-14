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
final class MarbleBoardView: UIView {

    // MARK: - Internal State

    private struct BoardState {
        var dimension: Int
        var tileViews: [UUID: VelvetTileView]
        var cellViews: [[UIView]]
        var tileSize: CGFloat
    }

    // MARK: - Properties

    weak var boardDelegate: MarbleBoardViewDelegate?

    private var state: BoardState

    /// Grid dimension (4 or 5)
    var gridDimension: Int { state.dimension }

    private let boardInset: CGFloat = MosaicConstants.LayoutMetrics.boardPadding
    private let tileGap: CGFloat = MosaicConstants.LayoutMetrics.tileSpacing

    // MARK: - Computed Properties

    private var computedTileSize: CGFloat {
        get { state.tileSize }
        set { state.tileSize = newValue }
    }

    private var activeTileViews: [UUID: VelvetTileView] {
        get { state.tileViews }
        set { state.tileViews = newValue }
    }

    private var gridCellViews: [[UIView]] {
        get { state.cellViews }
        set { state.cellViews = newValue }
    }

    // MARK: - Initialization

    override init(frame: CGRect) {
        self.state = BoardState(dimension: 4, tileViews: [:], cellViews: [], tileSize: 0)
        super.init(frame: frame)
        assembleBoard()
    }

    required init?(coder: NSCoder) {
        self.state = BoardState(dimension: 4, tileViews: [:], cellViews: [], tileSize: 0)
        super.init(coder: coder)
        assembleBoard()
    }

    convenience init(gridSize: Int) {
        self.init(frame: .zero)
        state.dimension = gridSize
    }

    // MARK: - Setup

    private func assembleBoard() {
        backgroundColor = CeramicPalette.midnightMiddle
        layer.cornerRadius = MosaicConstants.LayoutMetrics.boardCornerRadius
        layer.borderWidth = 1
        layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 12
        layer.shadowOpacity = 0.3

        configureGestureRecognizers()
    }

    private func configureGestureRecognizers() {
        let swipeDirections: [UISwipeGestureRecognizer.Direction] = [.up, .down, .left, .right]

        swipeDirections.forEach { direction in
            let gesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture(_:)))
            gesture.direction = direction
            addGestureRecognizer(gesture)
        }
    }

    @objc private func handleSwipeGesture(_ gesture: UISwipeGestureRecognizer) {
        let glideDirection: GlideDirection
        switch gesture.direction {
        case .up:
            glideDirection = .northward
        case .down:
            glideDirection = .southward
        case .left:
            glideDirection = .westward
        case .right:
            glideDirection = .eastward
        default:
            return
        }
        boardDelegate?.boardDidReceiveSwipe(direction: glideDirection)
    }

    // MARK: - Configuration

    /// Configure the board with a specific grid size
    func configureForGridSize(_ size: Int) {
        clearAllViews()
        state.dimension = size

        guard bounds.width > 0 else { return }

        computeTileSize()
        createGridBackground()
    }

    private func clearAllViews() {
        activeTileViews.values.forEach { $0.removeFromSuperview() }
        activeTileViews.removeAll()

        gridCellViews.flatMap { $0 }.forEach { $0.removeFromSuperview() }
        gridCellViews.removeAll()
    }

    private func computeTileSize() {
        guard bounds.width > 0, state.dimension > 0 else {
            computedTileSize = 0
            return
        }

        let availableWidth = bounds.width - (boardInset * 2)
        let totalSpacing = tileGap * CGFloat(state.dimension - 1)
        computedTileSize = (availableWidth - totalSpacing) / CGFloat(state.dimension)
    }

    private func createGridBackground() {
        gridCellViews.flatMap { $0 }.forEach { $0.removeFromSuperview() }
        gridCellViews.removeAll()

        (0..<state.dimension).forEach { row in
            var rowViews = [UIView]()
            (0..<state.dimension).forEach { col in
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
        cell.backgroundColor = CeramicPalette.midnightStart.withAlphaComponent(0.6)
        cell.layer.cornerRadius = MosaicConstants.LayoutMetrics.tileCornerRadius
        cell.layer.borderWidth = 1
        cell.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.05).cgColor
        return cell
    }

    private func calculateCellPosition(row: Int, column: Int) -> CGPoint {
        let xPos = boardInset + CGFloat(column) * (computedTileSize + tileGap)
        let yPos = boardInset + CGFloat(row) * (computedTileSize + tileGap)
        return CGPoint(x: xPos, y: yPos)
    }

    private func calculateCellCenter(row: Int, column: Int) -> CGPoint {
        let position = calculateCellPosition(row: row, column: column)
        let halfTile = computedTileSize / 2
        return CGPoint(x: position.x + halfTile, y: position.y + halfTile)
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()

        guard bounds.width > 0, state.dimension > 0 else { return }

        computeTileSize()

        if gridCellViews.isEmpty {
            createGridBackground()
        } else {
            updateGridCellPositions()
        }

        updateTileViewPositions()
    }

    private func updateGridCellPositions() {
        gridCellViews.enumerated().forEach { rowIndex, rowViews in
            rowViews.enumerated().forEach { colIndex, cellView in
                let position = calculateCellPosition(row: rowIndex, column: colIndex)
                cellView.frame = CGRect(
                    x: position.x,
                    y: position.y,
                    width: computedTileSize,
                    height: computedTileSize
                )
            }
        }
    }

    private func updateTileViewPositions() {
        activeTileViews.values.forEach { tileView in
            guard let tile = tileView.tileData else { return }
            let center = calculateCellCenter(row: tile.rowIndex, column: tile.columnIndex)
            tileView.bounds = CGRect(x: 0, y: 0, width: computedTileSize, height: computedTileSize)
            tileView.center = center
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

        guard animated else { return }
        tileView.performSpawnAnimation()
    }

    /// Remove a tile from the board
    func extractTileView(token: UUID, animated: Bool = false, completion: (() -> Void)? = nil) {
        guard let tileView = activeTileViews[token] else {
            completion?()
            return
        }

        let removeAction = {
            tileView.removeFromSuperview()
            self.activeTileViews.removeValue(forKey: token)
            completion?()
        }

        guard animated else {
            removeAction()
            return
        }

        tileView.performEliminationAnimation {
            removeAction()
        }
    }

    /// Update tile position with animation
    func relocateTileView(token: UUID, toRow row: Int, column: Int, duration: TimeInterval, completion: (() -> Void)? = nil) {
        guard let tileView = activeTileViews[token] else {
            completion?()
            return
        }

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
        activeTileViews.values.forEach { $0.removeFromSuperview() }
        activeTileViews.removeAll()
    }

    /// Get tile view by token
    func tileView(forToken token: UUID) -> VelvetTileView? {
        activeTileViews[token]
    }

    /// Synchronize board with game state
    func synchronizeWithTiles(_ tiles: [JasperTilePiece]) {
        let currentTokens = Set(tiles.map(\.uniqueToken))
        let viewTokens = Set(activeTileViews.keys)
        let tokensToRemove = viewTokens.subtracting(currentTokens)

        tokensToRemove.forEach { extractTileView(token: $0, animated: false) }

        tiles.forEach { tile in
            if activeTileViews[tile.uniqueToken] != nil {
                relocateTileView(
                    token: tile.uniqueToken,
                    toRow: tile.rowIndex,
                    column: tile.columnIndex,
                    duration: 0
                )
            } else {
                insertTileView(for: tile, animated: false)
            }
        }
    }

    // MARK: - Debug

    /// Debug method to get all active tile tokens
    func debugActiveTileTokens() -> String {
        let tokens = activeTileViews.map { token, view -> String in
            guard let tile = view.tileData else {
                return "[nil:\(String(token.uuidString.prefix(4)))]"
            }
            return "[\(tile.denomination)@(\(tile.rowIndex),\(tile.columnIndex)):\(String(token.uuidString.prefix(4)))]"
        }
        return "Count=\(activeTileViews.count) \(tokens.joined(separator: ", "))"
    }

    /// Debug method to count actual subviews that are tile views
    func debugSubviewCount() -> Int {
        subviews.filter { $0 is VelvetTileView }.count
    }
}
