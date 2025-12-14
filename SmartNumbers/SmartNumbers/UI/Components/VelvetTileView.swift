//
//  VelvetTileView.swift
//  SmartNumbers
//
//  Custom view for displaying a single Mahjong tile
//

import UIKit

/// Custom view representing a single Mahjong tile
final class VelvetTileView: UIView {

    // MARK: - View Components Container

    private struct ViewComponents {
        let artwork: UIImageView
        let backdrop: UIView
        let luminousEdge: CAGradientLayer
    }

    // MARK: - Properties

    private(set) var tileData: JasperTilePiece?
    private var components: ViewComponents!

    /// The image view displaying the tile artwork
    private var artworkImageView: UIImageView { components.artwork }

    /// Background layer for the tile
    private var ceramicBackdrop: UIView { components.backdrop }

    /// Highlight layer for 3D effect
    private var luminousEdge: CAGradientLayer { components.luminousEdge }

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        initializeComponents()
        assembleSubviews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        initializeComponents()
        assembleSubviews()
    }

    private func initializeComponents() {
        let artwork = UIImageView()
        artwork.contentMode = .scaleAspectFit
        artwork.translatesAutoresizingMaskIntoConstraints = false

        let backdrop = UIView()
        backdrop.backgroundColor = CeramicPalette.tileCream
        backdrop.translatesAutoresizingMaskIntoConstraints = false

        let edge = CAGradientLayer()
        edge.colors = [
            UIColor.white.withAlphaComponent(0.4).cgColor,
            UIColor.clear.cgColor
        ]
        edge.startPoint = CGPoint(x: 0, y: 0)
        edge.endPoint = CGPoint(x: 1, y: 1)

        components = ViewComponents(artwork: artwork, backdrop: backdrop, luminousEdge: edge)
    }

    // MARK: - Setup

    private func assembleSubviews() {
        backgroundColor = .clear

        addSubview(ceramicBackdrop)
        ceramicBackdrop.addSubview(artworkImageView)

        let inset: CGFloat = 4

        NSLayoutConstraint.activate([
            ceramicBackdrop.topAnchor.constraint(equalTo: topAnchor),
            ceramicBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            ceramicBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            ceramicBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),

            artworkImageView.topAnchor.constraint(equalTo: ceramicBackdrop.topAnchor, constant: inset),
            artworkImageView.leadingAnchor.constraint(equalTo: ceramicBackdrop.leadingAnchor, constant: inset),
            artworkImageView.trailingAnchor.constraint(equalTo: ceramicBackdrop.trailingAnchor, constant: -inset),
            artworkImageView.bottomAnchor.constraint(equalTo: ceramicBackdrop.bottomAnchor, constant: -inset)
        ])

        applyTileAppearance()
    }

    private func applyTileAppearance() {
        let cornerRadius = MosaicConstants.LayoutMetrics.tileCornerRadius

        ceramicBackdrop.layer.cornerRadius = cornerRadius
        ceramicBackdrop.layer.borderWidth = 1
        ceramicBackdrop.layer.borderColor = CeramicPalette.tileHighlight.cgColor
        ceramicBackdrop.layer.masksToBounds = false

        VelvetShadow.tileShadow.applyTo(layer: ceramicBackdrop.layer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        luminousEdge.frame = ceramicBackdrop.bounds
        luminousEdge.cornerRadius = MosaicConstants.LayoutMetrics.tileCornerRadius
    }

    // MARK: - Configuration

    /// Configure the view with tile data
    func configurate(with tile: JasperTilePiece) {
        tileData = tile

        artworkImageView.image = UIImage(named: tile.artworkIdentifier)

        let tintColor = CeramicPalette.chromaticTint(forLevel: tile.denomination)
        ceramicBackdrop.backgroundColor = tintColor

        guard tile.recentlyFused else { return }
        performMergeAnimation()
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

        let timing = MosaicConstants.AnimationDurations.tileSpawnSpeed

        UIView.animate(
            withDuration: timing,
            delay: 0,
            usingSpringWithDamping: 0.6,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut
        ) {
            self.transform = .identity
            self.alpha = 1
        }
    }

    /// Animation when tiles merge
    func performMergeAnimation() {
        let timing = MosaicConstants.AnimationDurations.tilePopScale
        let scaleFactor: CGFloat = 1.15

        UIView.animate(withDuration: timing) {
            self.transform = CGAffineTransform(scaleX: scaleFactor, y: scaleFactor)
        } completion: { _ in
            UIView.animate(withDuration: timing) {
                self.transform = .identity
            }
        }
    }

    /// Animation when tile is eliminated (two char_16)
    func performEliminationAnimation(completion: @escaping () -> Void) {
        let timing = MosaicConstants.AnimationDurations.tileMergeSpeed
        let expandScale: CGFloat = 1.3
        let shrinkScale: CGFloat = 0.1

        UIView.animate(withDuration: timing) {
            self.transform = CGAffineTransform(scaleX: expandScale, y: expandScale)
            self.alpha = 0.5
        } completion: { _ in
            UIView.animate(withDuration: timing) {
                self.transform = CGAffineTransform(scaleX: shrinkScale, y: shrinkScale)
                self.alpha = 0
            } completion: { _ in
                completion()
            }
        }
    }

    // MARK: - Movement

    /// Animate movement to a new position
    func glideToPosition(_ point: CGPoint, duration: TimeInterval, completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: .curveEaseInOut
        ) {
            self.center = point
        } completion: { _ in
            completion?()
        }
    }
}
