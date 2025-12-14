//
//  CeramicPalette.swift
//  SmartNumbers
//
//  Color theme and styling utilities for Mahjong theme
//

import UIKit

/// Color palette inspired by traditional Mahjong aesthetics
struct CeramicPalette {

    // MARK: - Color Factory Methods

    private static func constructColor(r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat = 1.0) -> UIColor {
        UIColor(red: r, green: g, blue: b, alpha: a)
    }

    private static func constructHSB(h: CGFloat, s: CGFloat, b: CGFloat, a: CGFloat = 1.0) -> UIColor {
        UIColor(hue: h, saturation: s, brightness: b, alpha: a)
    }

    // MARK: - Primary Palette

    /// Deep jade green - primary accent
    static var jadeEmerald: UIColor {
        constructColor(r: 0.18, g: 0.55, b: 0.42)
    }

    /// Rich mahogany brown - board background
    static var rosewoodBrown: UIColor {
        constructColor(r: 0.36, g: 0.20, b: 0.15)
    }

    /// Ivory white - tile face
    static var ivoryWhite: UIColor {
        constructColor(r: 0.98, g: 0.96, b: 0.90)
    }

    /// Gold accent - highlights and scores
    static var imperialGold: UIColor {
        constructColor(r: 0.85, g: 0.65, b: 0.13)
    }

    /// Deep red - important actions
    static var cinnabarRed: UIColor {
        constructColor(r: 0.80, g: 0.18, b: 0.18)
    }

    // MARK: - Background Variants

    /// Main background gradient start
    static var bambooForestStart: UIColor {
        constructColor(r: 0.12, g: 0.25, b: 0.22)
    }

    /// Main background gradient end
    static var bambooForestEnd: UIColor {
        constructColor(r: 0.08, g: 0.15, b: 0.14)
    }

    /// Card/panel background
    static var parchmentBeige: UIColor {
        constructColor(r: 0.95, g: 0.91, b: 0.83)
    }

    /// Secondary background
    static var mistGray: UIColor {
        constructColor(r: 0.88, g: 0.87, b: 0.85)
    }

    // MARK: - Typography Colors

    /// Primary text on dark backgrounds
    static var silkWhite: UIColor {
        constructColor(r: 0.97, g: 0.95, b: 0.92)
    }

    /// Primary text on light backgrounds
    static var inkBlack: UIColor {
        constructColor(r: 0.12, g: 0.10, b: 0.08)
    }

    /// Secondary text
    static var sageGray: UIColor {
        constructColor(r: 0.45, g: 0.45, b: 0.42)
    }

    // MARK: - Modern Theme Accent Colors

    /// Deep ocean blue - modern accent
    static var oceanDeep: UIColor {
        constructColor(r: 0.11, g: 0.18, b: 0.32)
    }

    /// Aurora purple - gradient accent
    static var auroraPurple: UIColor {
        constructColor(r: 0.42, g: 0.28, b: 0.58)
    }

    /// Sunset coral - warm highlight
    static var sunsetCoral: UIColor {
        constructColor(r: 0.95, g: 0.45, b: 0.38)
    }

    /// Midnight gradient start
    static var midnightStart: UIColor {
        constructColor(r: 0.08, g: 0.10, b: 0.20)
    }

    /// Midnight gradient middle
    static var midnightMiddle: UIColor {
        constructColor(r: 0.12, g: 0.16, b: 0.28)
    }

    /// Midnight gradient end
    static var midnightEnd: UIColor {
        constructColor(r: 0.18, g: 0.22, b: 0.35)
    }

    /// Frosted glass background
    static var frostedGlass: UIColor {
        constructColor(r: 1.0, g: 1.0, b: 1.0, a: 0.08)
    }

    /// Neon glow cyan
    static var neonCyan: UIColor {
        constructColor(r: 0.40, g: 0.85, b: 0.95)
    }

    /// Card glass effect
    static var glassWhite: UIColor {
        constructColor(r: 1.0, g: 1.0, b: 1.0, a: 0.12)
    }

    // MARK: - Tile Specific Colors

    /// Tile background base
    static var tileCream: UIColor {
        constructColor(r: 0.96, g: 0.94, b: 0.88)
    }

    /// Tile shadow color
    static var tileShadow: UIColor {
        constructColor(r: 0.20, g: 0.15, b: 0.12, a: 0.4)
    }

    /// Tile border highlight
    static var tileHighlight: UIColor {
        constructColor(r: 1.0, g: 1.0, b: 0.98, a: 0.8)
    }

    // MARK: - Button Gradients

    /// Primary button gradient start
    static var buttonJadeStart: UIColor {
        constructColor(r: 0.22, g: 0.62, b: 0.48)
    }

    /// Primary button gradient end
    static var buttonJadeEnd: UIColor {
        constructColor(r: 0.15, g: 0.48, b: 0.36)
    }

    /// Secondary button
    static var buttonAmber: UIColor {
        constructColor(r: 0.90, g: 0.70, b: 0.20)
    }

    /// Danger button
    static var buttonCrimson: UIColor {
        constructColor(r: 0.75, g: 0.22, b: 0.22)
    }

    // MARK: - Dynamic Level Colors

    /// Colors for different tile levels (1-16)
    static func chromaticTint(forLevel level: Int) -> UIColor {
        let clampedLevel = max(1, min(16, level))
        let progressRatio = CGFloat(clampedLevel - 1) / 15.0

        let hueValue = 0.10 + (progressRatio * 0.55)
        let saturationValue: CGFloat = 0.25 + (progressRatio * 0.35)
        let brightnessValue: CGFloat = 0.95 - (progressRatio * 0.15)

        return constructHSB(h: hueValue, s: saturationValue, b: brightnessValue)
    }

    // MARK: - Gradient Factory

    static func createVerticalGradient(colors: [UIColor], frame: CGRect) -> CAGradientLayer {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = frame
        gradientLayer.colors = colors.map(\.cgColor)
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        return gradientLayer
    }

    static func createDiagonalGradient(colors: [UIColor], frame: CGRect) -> CAGradientLayer {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = frame
        gradientLayer.colors = colors.map(\.cgColor)
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        return gradientLayer
    }

    static func createRadialGlow(centerColor: UIColor, frame: CGRect) -> CAGradientLayer {
        let glowLayer = CAGradientLayer()
        glowLayer.type = .radial
        glowLayer.frame = frame
        glowLayer.colors = [
            centerColor.withAlphaComponent(0.3).cgColor,
            centerColor.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor
        ]
        glowLayer.locations = [0, 0.5, 1]
        glowLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        glowLayer.endPoint = CGPoint(x: 1, y: 1)
        return glowLayer
    }
}

// MARK: - Shadow Configuration

struct VelvetShadow {

    private let shadowConfig: ShadowConfiguration

    struct ShadowConfiguration {
        let tint: UIColor
        let alpha: Float
        let displacement: CGSize
        let blur: CGFloat
    }

    var color: UIColor { shadowConfig.tint }
    var opacity: Float { shadowConfig.alpha }
    var offset: CGSize { shadowConfig.displacement }
    var radius: CGFloat { shadowConfig.blur }

    init(color: UIColor, opacity: Float, offset: CGSize, radius: CGFloat) {
        self.shadowConfig = ShadowConfiguration(
            tint: color,
            alpha: opacity,
            displacement: offset,
            blur: radius
        )
    }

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
        layer.shadowColor = shadowConfig.tint.cgColor
        layer.shadowOpacity = shadowConfig.alpha
        layer.shadowOffset = shadowConfig.displacement
        layer.shadowRadius = shadowConfig.blur
    }
}
