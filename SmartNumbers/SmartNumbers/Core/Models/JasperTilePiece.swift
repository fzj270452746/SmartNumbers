//
//  JasperTilePiece.swift
//  SmartNumbers
//
//  Model representing a single Mahjong tile piece
//

import Foundation

/// Represents a single tile on the game board
struct JasperTilePiece: Codable, Equatable {

    // MARK: - Core Attributes

    private let valueStorage: Int
    private let tokenStorage: UUID
    private var coordinateStorage: TileCoordinatePair
    private var fusionFlag: Bool

    /// The numeric value of the tile (1-16)
    var denomination: Int { valueStorage }

    /// Unique identifier for tracking during animations
    var uniqueToken: UUID { tokenStorage }

    /// Row position on the board
    var rowIndex: Int {
        get { coordinateStorage.vertical }
        set { coordinateStorage.vertical = newValue }
    }

    /// Column position on the board
    var columnIndex: Int {
        get { coordinateStorage.horizontal }
        set { coordinateStorage.horizontal = newValue }
    }

    /// Whether this tile was just merged (for animation purposes)
    var recentlyFused: Bool {
        get { fusionFlag }
        set { fusionFlag = newValue }
    }

    // MARK: - Coordinate Storage

    private struct TileCoordinatePair: Codable {
        var vertical: Int
        var horizontal: Int
    }

    // MARK: - Initialization

    init(denomination: Int, rowIndex: Int, columnIndex: Int) {
        self.valueStorage = denomination
        self.tokenStorage = UUID()
        self.coordinateStorage = TileCoordinatePair(vertical: rowIndex, horizontal: columnIndex)
        self.fusionFlag = false
    }

    init(denomination: Int, rowIndex: Int, columnIndex: Int, uniqueToken: UUID) {
        self.valueStorage = denomination
        self.tokenStorage = uniqueToken
        self.coordinateStorage = TileCoordinatePair(vertical: rowIndex, horizontal: columnIndex)
        self.fusionFlag = false
    }

    // MARK: - Computed Properties

    /// The asset name for this tile's image
    var artworkIdentifier: String {
        MosaicConstants.tileAssetName(forValue: valueStorage)
    }

    /// Human-readable name for this tile
    var exhibitName: String {
        MosaicConstants.tileDisplayName(forValue: valueStorage)
    }

    /// Whether this tile can merge with another tile
    func canUnifyWith(_ other: JasperTilePiece) -> Bool {
        guard valueStorage == other.valueStorage else { return false }
        return valueStorage < MosaicConstants.maximumTileValue
    }

    /// Whether this is a special tile (winds and dragons)
    var isHonorTile: Bool {
        valueStorage >= 10
    }

    /// Whether this is a numbered tile (1-9 wan)
    var isNumeralTile: Bool {
        (1...9).contains(valueStorage)
    }

    /// Create a new tile representing the merge result
    func fusedResult() -> JasperTilePiece? {
        guard valueStorage < MosaicConstants.maximumTileValue else { return nil }

        var resultPiece = JasperTilePiece(
            denomination: valueStorage + 1,
            rowIndex: coordinateStorage.vertical,
            columnIndex: coordinateStorage.horizontal
        )
        resultPiece.fusionFlag = true
        return resultPiece
    }

    // MARK: - Position

    var gridPosition: GridCoordinate {
        GridCoordinate(row: coordinateStorage.vertical, column: coordinateStorage.horizontal)
    }

    mutating func relocateTo(row: Int, column: Int) {
        coordinateStorage.vertical = row
        coordinateStorage.horizontal = column
    }

    // MARK: - Equatable

    static func == (lhs: JasperTilePiece, rhs: JasperTilePiece) -> Bool {
        lhs.tokenStorage == rhs.tokenStorage
    }
}

// MARK: - Grid Coordinate

/// Represents a position on the game board
struct GridCoordinate: Codable, Equatable, Hashable {

    private var positionData: (row: Int, col: Int)

    var row: Int { positionData.row }
    var column: Int { positionData.col }

    init(row: Int, column: Int) {
        self.positionData = (row, column)
    }

    // MARK: - Codable

    enum CodingKeys: String, CodingKey {
        case row, column
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let r = try container.decode(Int.self, forKey: .row)
        let c = try container.decode(Int.self, forKey: .column)
        self.positionData = (r, c)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(positionData.row, forKey: .row)
        try container.encode(positionData.col, forKey: .column)
    }

    func adjacentCoordinate(direction: GlideDirection) -> GridCoordinate {
        let delta = direction.movementOffset
        return GridCoordinate(
            row: positionData.row + delta.rowDelta,
            column: positionData.col + delta.colDelta
        )
    }

    func isWithinBounds(gridSize: Int) -> Bool {
        let validRange = 0..<gridSize
        return validRange.contains(positionData.row) && validRange.contains(positionData.col)
    }

    // MARK: - Hashable

    func hash(into hasher: inout Hasher) {
        hasher.combine(positionData.row)
        hasher.combine(positionData.col)
    }

    static func == (lhs: GridCoordinate, rhs: GridCoordinate) -> Bool {
        lhs.positionData == rhs.positionData
    }
}

// MARK: - Tile Movement Record

/// Records a tile's movement for animation purposes
struct TileDisplacement {

    private let movementData: MovementPayload

    struct MovementPayload {
        let movedPiece: JasperTilePiece
        let startPoint: GridCoordinate
        let endPoint: GridCoordinate
        let wasMerged: Bool
        let partnerToken: UUID?
    }

    init(piece: JasperTilePiece, originCoordinate: GridCoordinate, destinationCoordinate: GridCoordinate, didMerge: Bool, mergePartnerToken: UUID?) {
        self.movementData = MovementPayload(
            movedPiece: piece,
            startPoint: originCoordinate,
            endPoint: destinationCoordinate,
            wasMerged: didMerge,
            partnerToken: mergePartnerToken
        )
    }

    var piece: JasperTilePiece { movementData.movedPiece }
    var originCoordinate: GridCoordinate { movementData.startPoint }
    var destinationCoordinate: GridCoordinate { movementData.endPoint }
    var didMerge: Bool { movementData.wasMerged }
    var mergePartnerToken: UUID? { movementData.partnerToken }

    var traversalDistance: Int {
        let rowDiff = abs(movementData.endPoint.row - movementData.startPoint.row)
        let colDiff = abs(movementData.endPoint.column - movementData.startPoint.column)
        return rowDiff + colDiff
    }
}
