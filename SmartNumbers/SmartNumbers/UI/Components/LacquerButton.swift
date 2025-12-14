//
//  LacquerButton.swift
//  SmartNumbers
//
//  Custom styled button with Mahjong theme
//

import UIKit

/// Style variants for lacquer buttons
enum LacquerButtonStyle {
    case primary      // Jade green
    case secondary    // Gold/amber
    case danger       // Red
    case subtle       // Transparent with border
    case locked       // Grayed out
}

/// Custom themed button for the game
class LacquerButton: UIButton {

    // MARK: - Properties

    /// Current button style
    private(set) var buttonStyle: LacquerButtonStyle = .primary

    /// Gradient layer for background
    private var gradientLayer: CAGradientLayer?

    /// Whether the button shows a pressed state
    private var isDepressed: Bool = false

    /// Icon image view (optional)
    private let emblemImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = CeramicPalette.silkWhite
        return imageView
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleButton()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleButton()
    }

    convenience init(style: LacquerButtonStyle, title: String? = nil) {
        self.init(frame: .zero)
        setTitle(title, for: .normal)
        applyStyle(style)
    }

    // MARK: - Setup

    private func assembleButton() {
        layer.cornerRadius = MosaicConstants.LayoutMetrics.buttonCornerRadius
        clipsToBounds = false

        titleLabel?.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 17),
            weight: .semibold
        )

        addTarget(self, action: #selector(buttonTouchDown), for: .touchDown)
        addTarget(self, action: #selector(buttonTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        applyStyle(.primary)
    }

    // MARK: - Style Application

    /// Apply a style to the button
    func applyStyle(_ style: LacquerButtonStyle) {
        self.buttonStyle = style

        // Remove existing gradient
        gradientLayer?.removeFromSuperlayer()
        gradientLayer = nil

        switch style {
        case .primary:
            applyPrimaryStyle()
        case .secondary:
            applySecondaryStyle()
        case .danger:
            applyDangerStyle()
        case .subtle:
            applySubtleStyle()
        case .locked:
            applyLockedStyle()
        }

        VelvetShadow.buttonShadow.applyTo(layer: layer)
    }

    private func applyPrimaryStyle() {
        let gradient = CAGradientLayer()
        gradient.colors = [
            CeramicPalette.buttonJadeStart.cgColor,
            CeramicPalette.buttonJadeEnd.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradient.cornerRadius = MosaicConstants.LayoutMetrics.buttonCornerRadius

        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient

        setTitleColor(CeramicPalette.silkWhite, for: .normal)
        setTitleColor(CeramicPalette.silkWhite.withAlphaComponent(0.7), for: .highlighted)

        layer.borderWidth = 0
    }

    private func applySecondaryStyle() {
        let gradient = CAGradientLayer()
        gradient.colors = [
            CeramicPalette.imperialGold.cgColor,
            CeramicPalette.buttonAmber.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradient.cornerRadius = MosaicConstants.LayoutMetrics.buttonCornerRadius

        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient

        setTitleColor(CeramicPalette.inkBlack, for: .normal)
        setTitleColor(CeramicPalette.inkBlack.withAlphaComponent(0.7), for: .highlighted)

        layer.borderWidth = 0
    }

    private func applyDangerStyle() {
        let gradient = CAGradientLayer()
        gradient.colors = [
            CeramicPalette.cinnabarRed.cgColor,
            CeramicPalette.buttonCrimson.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradient.cornerRadius = MosaicConstants.LayoutMetrics.buttonCornerRadius

        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient

        setTitleColor(CeramicPalette.silkWhite, for: .normal)
        setTitleColor(CeramicPalette.silkWhite.withAlphaComponent(0.7), for: .highlighted)

        layer.borderWidth = 0
    }

    private func applySubtleStyle() {
        backgroundColor = UIColor.clear

        setTitleColor(CeramicPalette.silkWhite, for: .normal)
        setTitleColor(CeramicPalette.silkWhite.withAlphaComponent(0.5), for: .highlighted)

        layer.borderWidth = 2
        layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.5).cgColor
    }

    private func applyLockedStyle() {
        backgroundColor = CeramicPalette.mistGray.withAlphaComponent(0.5)

        setTitleColor(CeramicPalette.sageGray, for: .normal)
        setTitleColor(CeramicPalette.sageGray.withAlphaComponent(0.5), for: .highlighted)

        layer.borderWidth = 1
        layer.borderColor = CeramicPalette.sageGray.withAlphaComponent(0.3).cgColor

        isUserInteractionEnabled = false
    }

    // MARK: - Icon Support

    /// Set an icon for the button
    func attachEmblem(_ image: UIImage?, position: NSDirectionalRectEdge = .leading) {
        guard let image = image else {
            emblemImageView.removeFromSuperview()
            return
        }

        emblemImageView.image = image.withRenderingMode(.alwaysTemplate)

        if emblemImageView.superview == nil {
            addSubview(emblemImageView)

            NSLayoutConstraint.activate([
                emblemImageView.widthAnchor.constraint(equalToConstant: 24),
                emblemImageView.heightAnchor.constraint(equalToConstant: 24),
                emblemImageView.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])

            if position == .leading {
                emblemImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16).isActive = true
            } else {
                emblemImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16).isActive = true
            }
        }
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }

    // MARK: - Touch Handling

    @objc private func buttonTouchDown() {
        isDepressed = true
        animatePress(pressed: true)
    }

    @objc private func buttonTouchUp() {
        isDepressed = false
        animatePress(pressed: false)
    }

    private func animatePress(pressed: Bool) {
        UIView.animate(
            withDuration: MosaicConstants.AnimationDurations.buttonPress,
            delay: 0,
            options: .curveEaseInOut,
            animations: {
                self.transform = pressed ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
                self.alpha = pressed ? 0.9 : 1.0
            },
            completion: nil
        )
    }

    // MARK: - State Management

    /// Enable or disable the button with appropriate styling
    func setActivated(_ activated: Bool) {
        if activated && buttonStyle == .locked {
            applyStyle(.primary)
        } else if !activated {
            applyStyle(.locked)
        }
        isUserInteractionEnabled = activated
    }
}

// MARK: - Circular Icon Button

/// Circular button with just an icon
class OrbitalIconButton: UIButton {

    // MARK: - Properties

    private var backdropColor: UIColor = CeramicPalette.jadeEmerald

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleButton()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleButton()
    }

    convenience init(iconName: String, backdropColor: UIColor = CeramicPalette.jadeEmerald) {
        self.init(frame: .zero)
        self.backdropColor = backdropColor

        if #available(iOS 13.0, *) {
            let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
            let image = UIImage(systemName: iconName, withConfiguration: config)
            setImage(image, for: .normal)
        }

        applyAppearance()
    }

    // MARK: - Setup

    private func assembleButton() {
        applyAppearance()

        addTarget(self, action: #selector(touchDown), for: .touchDown)
        addTarget(self, action: #selector(touchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    private func applyAppearance() {
        backgroundColor = backdropColor
        tintColor = CeramicPalette.silkWhite
        VelvetShadow.buttonShadow.applyTo(layer: layer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }

    // MARK: - Touch Handling

    @objc private func touchDown() {
        UIView.animate(withDuration: 0.08) {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            self.alpha = 0.8
        }
    }

    @objc private func touchUp() {
        UIView.animate(withDuration: 0.08) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
}
