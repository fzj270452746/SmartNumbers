//
//  VelvetTileView.swift
//  SmartNumbers
//
//  Custom view for displaying a single Mahjong tile
//

import UIKit

/// Custom view representing a single Mahjong tile
class VelvetTileView: UIView {

    // MARK: - Properties

    /// The tile data this view represents
    private(set) var tileData: JasperTilePiece?

    /// The image view displaying the tile artwork
    private let artworkImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    /// Background layer for the tile
    private let ceramicBackdrop: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.tileCream
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Highlight layer for 3D effect
    private let luminousEdge: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor.white.withAlphaComponent(0.4).cgColor,
            UIColor.clear.cgColor
        ]
        layer.startPoint = CGPoint(x: 0, y: 0)
        layer.endPoint = CGPoint(x: 1, y: 1)
        return layer
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleSubviews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleSubviews()
    }

    // MARK: - Setup

    private func assembleSubviews() {
        backgroundColor = .clear

        addSubview(ceramicBackdrop)
        ceramicBackdrop.addSubview(artworkImageView)

        NSLayoutConstraint.activate([
            ceramicBackdrop.topAnchor.constraint(equalTo: topAnchor),
            ceramicBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            ceramicBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            ceramicBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),

            artworkImageView.topAnchor.constraint(equalTo: ceramicBackdrop.topAnchor, constant: 4),
            artworkImageView.leadingAnchor.constraint(equalTo: ceramicBackdrop.leadingAnchor, constant: 4),
            artworkImageView.trailingAnchor.constraint(equalTo: ceramicBackdrop.trailingAnchor, constant: -4),
            artworkImageView.bottomAnchor.constraint(equalTo: ceramicBackdrop.bottomAnchor, constant: -4)
        ])

        applyTileAppearance()
    }

    private func applyTileAppearance() {
        ceramicBackdrop.layer.cornerRadius = MosaicConstants.LayoutMetrics.tileCornerRadius
        ceramicBackdrop.layer.borderWidth = 1
        ceramicBackdrop.layer.borderColor = CeramicPalette.tileHighlight.cgColor

        // Apply shadow
        VelvetShadow.tileShadow.applyTo(layer: ceramicBackdrop.layer)
        ceramicBackdrop.layer.masksToBounds = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        luminousEdge.frame = ceramicBackdrop.bounds
        luminousEdge.cornerRadius = MosaicConstants.LayoutMetrics.tileCornerRadius
    }

    // MARK: - Configuration

    /// Configure the view with tile data
    func configurate(with tile: JasperTilePiece) {
        self.tileData = tile

        // Load the tile image
        artworkImageView.image = UIImage(named: tile.artworkIdentifier)

        // Apply tint based on tile value
        let tintColor = CeramicPalette.chromaticTint(forLevel: tile.denomination)
        ceramicBackdrop.backgroundColor = tintColor

        // Animate if recently merged
        if tile.recentlyFused {
            performMergeAnimation()
        }
    }

    /// Clear the tile view
    func vacate() {
        tileData = nil
        artworkImageView.image = nil
        ceramicBackdrop.backgroundColor = CeramicPalette.tileCream
    }

    /// Update the tile's position in data (for sync with board state)
    func updatePosition(row: Int, column: Int) {
        tileData?.rowIndex = row
        tileData?.columnIndex = column
    }

    // MARK: - Animations

    /// Animation when tile spawns
    func performSpawnAnimation() {
        transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        alpha = 0

        UIView.animate(
            withDuration: MosaicConstants.AnimationDurations.tileSpawnSpeed,
            delay: 0,
            usingSpringWithDamping: 0.6,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut,
            animations: {
                self.transform = .identity
                self.alpha = 1
            },
            completion: nil
        )
    }

    /// Animation when tiles merge
    func performMergeAnimation() {
        UIView.animate(
            withDuration: MosaicConstants.AnimationDurations.tilePopScale,
            animations: {
                self.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: MosaicConstants.AnimationDurations.tilePopScale,
                    animations: {
                        self.transform = .identity
                    }
                )
            }
        )
    }

    /// Animation when tile is eliminated (two char_16)
    func performEliminationAnimation(completion: @escaping () -> Void) {
        UIView.animate(
            withDuration: MosaicConstants.AnimationDurations.tileMergeSpeed,
            animations: {
                self.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
                self.alpha = 0.5
            },
            completion: { _ in
                UIView.animate(
                    withDuration: MosaicConstants.AnimationDurations.tileMergeSpeed,
                    animations: {
                        self.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                        self.alpha = 0
                    },
                    completion: { _ in
                        completion()
                    }
                )
            }
        )
    }

    // MARK: - Movement

    /// Animate movement to a new position
    func glideToPosition(_ point: CGPoint, duration: TimeInterval, completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: .curveEaseInOut,
            animations: {
                self.center = point
            },
            completion: { _ in
                completion?()
            }
        )
    }
}
