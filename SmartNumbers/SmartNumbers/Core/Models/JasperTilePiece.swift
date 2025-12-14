//
//  JasperTilePiece.swift
//  SmartNumbers
//
//  Model representing a single Mahjong tile piece
//

import Foundation

/// Represents a single tile on the game board
struct JasperTilePiece: Codable, Equatable {

    // MARK: - Properties

    /// The numeric value of the tile (1-16)
    let denomination: Int

    /// Unique identifier for tracking during animations
    let uniqueToken: UUID

    /// Row position on the board
    var rowIndex: Int

    /// Column position on the board
    var columnIndex: Int

    /// Whether this tile was just merged (for animation purposes)
    var recentlyFused: Bool = false

    // MARK: - Initialization

    init(denomination: Int, rowIndex: Int, columnIndex: Int) {
        self.denomination = denomination
        self.uniqueToken = UUID()
        self.rowIndex = rowIndex
        self.columnIndex = columnIndex
        self.recentlyFused = false
    }

    init(denomination: Int, rowIndex: Int, columnIndex: Int, uniqueToken: UUID) {
        self.denomination = denomination
        self.uniqueToken = uniqueToken
        self.rowIndex = rowIndex
        self.columnIndex = columnIndex
        self.recentlyFused = false
    }

    // MARK: - Computed Properties

    /// The asset name for this tile's image
    var artworkIdentifier: String {
        return MosaicConstants.tileAssetName(forValue: denomination)
    }

    /// Human-readable name for this tile
    var exhibitName: String {
        return MosaicConstants.tileDisplayName(forValue: denomination)
    }

    /// Whether this tile can merge with another tile
    func canUnifyWith(_ other: JasperTilePiece) -> Bool {
        return self.denomination == other.denomination && self.denomination < MosaicConstants.maximumTileValue
    }

    /// Whether this is a special tile (winds and dragons)
    var isHonorTile: Bool {
        return denomination >= 10
    }

    /// Whether this is a numbered tile (1-9 wan)
    var isNumeralTile: Bool {
        return denomination >= 1 && denomination <= 9
    }

    /// Create a new tile representing the merge result
    func fusedResult() -> JasperTilePiece? {
        guard denomination < MosaicConstants.maximumTileValue else { return nil }
        var merged = JasperTilePiece(denomination: denomination + 1, rowIndex: rowIndex, columnIndex: columnIndex)
        merged.recentlyFused = true
        return merged
    }

    // MARK: - Position

    var gridPosition: GridCoordinate {
        return GridCoordinate(row: rowIndex, column: columnIndex)
    }

    mutating func relocateTo(row: Int, column: Int) {
        self.rowIndex = row
        self.columnIndex = column
    }

    // MARK: - Equatable

    static func == (lhs: JasperTilePiece, rhs: JasperTilePiece) -> Bool {
        return lhs.uniqueToken == rhs.uniqueToken
    }
}

// MARK: - Grid Coordinate

/// Represents a position on the game board
struct GridCoordinate: Codable, Equatable, Hashable {
    let row: Int
    let column: Int

    func adjacentCoordinate(direction: GlideDirection) -> GridCoordinate {
        switch direction {
        case .northward:
            return GridCoordinate(row: row - 1, column: column)
        case .southward:
            return GridCoordinate(row: row + 1, column: column)
        case .westward:
            return GridCoordinate(row: row, column: column - 1)
        case .eastward:
            return GridCoordinate(row: row, column: column + 1)
        }
    }

    func isWithinBounds(gridSize: Int) -> Bool {
        return row >= 0 && row < gridSize && column >= 0 && column < gridSize
    }
}

// MARK: - Tile Movement Record

/// Records a tile's movement for animation purposes
struct TileDisplacement {
    let piece: JasperTilePiece
    let originCoordinate: GridCoordinate
    let destinationCoordinate: GridCoordinate
    let didMerge: Bool
    let mergePartnerToken: UUID?

    var traversalDistance: Int {
        return abs(destinationCoordinate.row - originCoordinate.row) +
               abs(destinationCoordinate.column - originCoordinate.column)
    }
}
