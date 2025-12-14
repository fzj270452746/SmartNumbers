//
//  CeramicPalette.swift
//  SmartNumbers
//
//  Color theme and styling utilities for Mahjong theme
//

import UIKit

/// Color palette inspired by traditional Mahjong aesthetics
struct CeramicPalette {

    // MARK: - Primary Colors

    /// Deep jade green - primary accent
    static let jadeEmerald = UIColor(red: 0.18, green: 0.55, blue: 0.42, alpha: 1.0)

    /// Rich mahogany brown - board background
    static let rosewoodBrown = UIColor(red: 0.36, green: 0.20, blue: 0.15, alpha: 1.0)

    /// Ivory white - tile face
    static let ivoryWhite = UIColor(red: 0.98, green: 0.96, blue: 0.90, alpha: 1.0)

    /// Gold accent - highlights and scores
    static let imperialGold = UIColor(red: 0.85, green: 0.65, blue: 0.13, alpha: 1.0)

    /// Deep red - important actions
    static let cinnabarRed = UIColor(red: 0.80, green: 0.18, blue: 0.18, alpha: 1.0)

    // MARK: - Background Colors

    /// Main background gradient start
    static let bambooForestStart = UIColor(red: 0.12, green: 0.25, blue: 0.22, alpha: 1.0)

    /// Main background gradient end
    static let bambooForestEnd = UIColor(red: 0.08, green: 0.15, blue: 0.14, alpha: 1.0)

    /// Card/panel background
    static let parchmentBeige = UIColor(red: 0.95, green: 0.91, blue: 0.83, alpha: 1.0)

    /// Secondary background
    static let mistGray = UIColor(red: 0.88, green: 0.87, blue: 0.85, alpha: 1.0)

    // MARK: - Text Colors

    /// Primary text on dark backgrounds
    static let silkWhite = UIColor(red: 0.97, green: 0.95, blue: 0.92, alpha: 1.0)

    /// Primary text on light backgrounds
    static let inkBlack = UIColor(red: 0.12, green: 0.10, blue: 0.08, alpha: 1.0)

    /// Secondary text
    static let sageGray = UIColor(red: 0.45, green: 0.45, blue: 0.42, alpha: 1.0)

    // MARK: - Tile Colors

    /// Tile background base
    static let tileCream = UIColor(red: 0.96, green: 0.94, blue: 0.88, alpha: 1.0)

    /// Tile shadow color
    static let tileShadow = UIColor(red: 0.20, green: 0.15, blue: 0.12, alpha: 0.4)

    /// Tile border highlight
    static let tileHighlight = UIColor(red: 1.0, green: 1.0, blue: 0.98, alpha: 0.8)

    // MARK: - Button Colors

    /// Primary button gradient start
    static let buttonJadeStart = UIColor(red: 0.22, green: 0.62, blue: 0.48, alpha: 1.0)

    /// Primary button gradient end
    static let buttonJadeEnd = UIColor(red: 0.15, green: 0.48, blue: 0.36, alpha: 1.0)

    /// Secondary button
    static let buttonAmber = UIColor(red: 0.90, green: 0.70, blue: 0.20, alpha: 1.0)

    /// Danger button
    static let buttonCrimson = UIColor(red: 0.75, green: 0.22, blue: 0.22, alpha: 1.0)

    // MARK: - Level Progression Colors

    /// Colors for different tile levels (1-16)
    static func chromaticTint(forLevel level: Int) -> UIColor {
        let hueProgress = CGFloat(level - 1) / 15.0
        let hue = 0.10 + (hueProgress * 0.55) // From warm gold to deep purple
        let saturation: CGFloat = 0.25 + (hueProgress * 0.35)
        let brightness: CGFloat = 0.95 - (hueProgress * 0.15)
        return UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 1.0)
    }

    // MARK: - Gradient Helpers

    static func createVerticalGradient(colors: [UIColor], frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        return gradient
    }

    static func createDiagonalGradient(colors: [UIColor], frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        return gradient
    }
}

// MARK: - Shadow Configuration

struct VelvetShadow {
    let color: UIColor
    let opacity: Float
    let offset: CGSize
    let radius: CGFloat

    static let tileShadow = VelvetShadow(
        color: CeramicPalette.tileShadow,
        opacity: 0.5,
        offset: CGSize(width: 2, height: 4),
        radius: 6
    )

    static let cardShadow = VelvetShadow(
        color: CeramicPalette.inkBlack,
        opacity: 0.25,
        offset: CGSize(width: 0, height: 4),
        radius: 12
    )

    static let buttonShadow = VelvetShadow(
        color: CeramicPalette.inkBlack,
        opacity: 0.3,
        offset: CGSize(width: 0, height: 3),
        radius: 8
    )

    func applyTo(layer: CALayer) {
        layer.shadowColor = color.cgColor
        layer.shadowOpacity = opacity
        layer.shadowOffset = offset
        layer.shadowRadius = radius
    }
}
