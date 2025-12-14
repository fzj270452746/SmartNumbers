//
//  LacquerButton.swift
//  SmartNumbers
//
//  Custom styled button with Mahjong theme
//

import UIKit

/// Style variants for lacquer buttons
enum LacquerButtonStyle {
    case primary
    case secondary
    case danger
    case subtle
    case locked
}

/// Custom themed button for the game
final class LacquerButton: UIButton {

    // MARK: - Internal State

    private struct ButtonState {
        var style: LacquerButtonStyle
        var depressed: Bool
    }

    // MARK: - Properties

    private var buttonState: ButtonState
    private var gradientLayer: CAGradientLayer?

    var buttonStyle: LacquerButtonStyle { buttonState.style }

    private lazy var emblemImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = CeramicPalette.silkWhite
        return imageView
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        self.buttonState = ButtonState(style: .primary, depressed: false)
        super.init(frame: frame)
        assembleButton()
    }

    required init?(coder: NSCoder) {
        self.buttonState = ButtonState(style: .primary, depressed: false)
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
        buttonState.style = style

        gradientLayer?.removeFromSuperlayer()
        gradientLayer = nil

        let styleApplicator: [LacquerButtonStyle: () -> Void] = [
            .primary: applyPrimaryStyle,
            .secondary: applySecondaryStyle,
            .danger: applyDangerStyle,
            .subtle: applySubtleStyle,
            .locked: applyLockedStyle
        ]

        styleApplicator[style]?()
        VelvetShadow.buttonShadow.applyTo(layer: layer)
    }

    private func applyPrimaryStyle() {
        let gradient = createGradientLayer(
            colors: [CeramicPalette.buttonJadeStart, CeramicPalette.buttonJadeEnd]
        )
        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient

        setTitleColor(CeramicPalette.silkWhite, for: .normal)
        setTitleColor(CeramicPalette.silkWhite.withAlphaComponent(0.7), for: .highlighted)
        layer.borderWidth = 0
    }

    private func applySecondaryStyle() {
        let gradient = createGradientLayer(
            colors: [CeramicPalette.imperialGold, CeramicPalette.buttonAmber]
        )
        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient

        setTitleColor(CeramicPalette.inkBlack, for: .normal)
        setTitleColor(CeramicPalette.inkBlack.withAlphaComponent(0.7), for: .highlighted)
        layer.borderWidth = 0
    }

    private func applyDangerStyle() {
        let gradient = createGradientLayer(
            colors: [CeramicPalette.cinnabarRed, CeramicPalette.buttonCrimson]
        )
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

    private func createGradientLayer(colors: [UIColor]) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.colors = colors.map(\.cgColor)
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradient.cornerRadius = MosaicConstants.LayoutMetrics.buttonCornerRadius
        return gradient
    }

    // MARK: - Icon Support

    /// Set an icon for the button
    func attachEmblem(_ image: UIImage?, position: NSDirectionalRectEdge = .leading) {
        guard let image = image else {
            emblemImageView.removeFromSuperview()
            return
        }

        emblemImageView.image = image.withRenderingMode(.alwaysTemplate)

        guard emblemImageView.superview == nil else { return }

        addSubview(emblemImageView)

        let iconSize: CGFloat = 24
        let horizontalInset: CGFloat = 16

        NSLayoutConstraint.activate([
            emblemImageView.widthAnchor.constraint(equalToConstant: iconSize),
            emblemImageView.heightAnchor.constraint(equalToConstant: iconSize),
            emblemImageView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        if position == .leading {
            emblemImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: horizontalInset).isActive = true
        } else {
            emblemImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -horizontalInset).isActive = true
        }
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }

    // MARK: - Touch Handling

    @objc private func buttonTouchDown() {
        buttonState.depressed = true
        animatePress(pressed: true)
    }

    @objc private func buttonTouchUp() {
        buttonState.depressed = false
        animatePress(pressed: false)
    }

    private func animatePress(pressed: Bool) {
        let timing = MosaicConstants.AnimationDurations.buttonPress
        let scaleFactor: CGFloat = pressed ? 0.96 : 1.0
        let alphaValue: CGFloat = pressed ? 0.9 : 1.0

        UIView.animate(withDuration: timing, delay: 0, options: .curveEaseInOut) {
            self.transform = CGAffineTransform(scaleX: scaleFactor, y: scaleFactor)
            self.alpha = alphaValue
        }
    }

    // MARK: - State Management

    /// Enable or disable the button with appropriate styling
    func setActivated(_ activated: Bool) {
        if activated && buttonState.style == .locked {
            applyStyle(.primary)
        } else if !activated {
            applyStyle(.locked)
        }
        isUserInteractionEnabled = activated
    }
}

// MARK: - Circular Icon Button

/// Circular button with just an icon
final class OrbitalIconButton: UIButton {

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
        let timing: TimeInterval = 0.08
        UIView.animate(withDuration: timing) {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            self.alpha = 0.8
        }
    }

    @objc private func touchUp() {
        let timing: TimeInterval = 0.08
        UIView.animate(withDuration: timing) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
}
