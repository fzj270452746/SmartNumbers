//
//  PorcelainPopupView.swift
//  SmartNumbers
//
//  Custom popup/dialog system with modern glass theme
//

import UIKit

/// Types of popup presentations
enum PorcelainPopupType {
    case alert
    case gameOver
    case levelComplete
    case confirmation
    case custom
}

/// Protocol for popup events
protocol PorcelainPopupDelegate: AnyObject {
    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView)
    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView)
    func popupDidDismiss(_ popup: PorcelainPopupView)
}

/// Custom themed popup view with glassmorphism
final class PorcelainPopupView: UIView {

    // MARK: - View Components Container

    private struct PopupComponents {
        let backdrop: UIView
        let container: UIView
        let glassEffect: UIVisualEffectView
        let headerRibbon: UIView
        let titleLabel: UILabel
        let messageLabel: UILabel
        let imageView: UIImageView
        let scoreLabel: UILabel
        let primaryButton: UIButton
        let secondaryButton: UIButton
        let buttonStack: UIStackView
        let customHolder: UIView
    }

    // MARK: - Properties

    weak var popupDelegate: PorcelainPopupDelegate?

    private let popupType: PorcelainPopupType
    private var components: PopupComponents!

    // MARK: - Initialization

    init(type: PorcelainPopupType) {
        self.popupType = type
        super.init(frame: .zero)
        initializeComponents()
        assemblePopup()
    }

    required init?(coder: NSCoder) {
        self.popupType = .alert
        super.init(coder: coder)
        initializeComponents()
        assemblePopup()
    }

    private func initializeComponents() {
        let backdrop = UIView()
        backdrop.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        backdrop.alpha = 0

        let container = UIView()
        container.layer.cornerRadius = 24
        container.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        container.alpha = 0

        let blur = UIBlurEffect(style: .dark)
        let glassEffect = UIVisualEffectView(effect: blur)
        glassEffect.layer.cornerRadius = 24
        glassEffect.clipsToBounds = true
        glassEffect.translatesAutoresizingMaskIntoConstraints = false

        let headerRibbon = UIView()
        headerRibbon.backgroundColor = CeramicPalette.neonCyan
        headerRibbon.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = createTitleLabel()
        let messageLabel = createMessageLabel()
        let imageView = createImageView()
        let scoreLabel = createScoreLabel()
        let primaryButton = createPrimaryButton()
        let secondaryButton = createSecondaryButton()
        let buttonStack = createButtonStack()
        let customHolder = UIView()
        customHolder.translatesAutoresizingMaskIntoConstraints = false

        components = PopupComponents(
            backdrop: backdrop,
            container: container,
            glassEffect: glassEffect,
            headerRibbon: headerRibbon,
            titleLabel: titleLabel,
            messageLabel: messageLabel,
            imageView: imageView,
            scoreLabel: scoreLabel,
            primaryButton: primaryButton,
            secondaryButton: secondaryButton,
            buttonStack: buttonStack,
            customHolder: customHolder
        )
    }

    private func createTitleLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 20), weight: .bold)
        label.textColor = CeramicPalette.midnightStart
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func createMessageLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 16), weight: .regular)
        label.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func createImageView() -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }

    private func createScoreLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 36), weight: .heavy)
        label.textColor = CeramicPalette.neonCyan
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func createPrimaryButton() -> UIButton {
        let button = UIButton(type: .system)
        button.titleLabel?.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 16), weight: .bold)
        button.setTitleColor(CeramicPalette.midnightStart, for: .normal)
        button.backgroundColor = CeramicPalette.neonCyan
        button.layer.cornerRadius = 14
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }

    private func createSecondaryButton() -> UIButton {
        let button = UIButton(type: .system)
        button.titleLabel?.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 16), weight: .semibold)
        button.setTitleColor(CeramicPalette.silkWhite.withAlphaComponent(0.8), for: .normal)
        button.backgroundColor = CeramicPalette.glassWhite
        button.layer.cornerRadius = 14
        button.layer.borderWidth = 1
        button.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.2).cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }

    private func createButtonStack() -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }

    // MARK: - Setup

    private func assemblePopup() {
        addSubview(components.backdrop)
        addSubview(components.container)

        components.backdrop.frame = bounds
        components.backdrop.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        configureContainerAppearance()
        configureGestures()
        setupLayoutForType()
    }

    private func configureContainerAppearance() {
        components.container.layer.borderWidth = 1
        components.container.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.15).cgColor
        components.container.layer.shadowColor = UIColor.black.cgColor
        components.container.layer.shadowOffset = CGSize(width: 0, height: 10)
        components.container.layer.shadowRadius = 30
        components.container.layer.shadowOpacity = 0.5
    }

    private func configureGestures() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backdropTapped))
        components.backdrop.addGestureRecognizer(tapGesture)

        components.primaryButton.addTarget(self, action: #selector(primaryButtonTapped), for: .touchUpInside)
        components.secondaryButton.addTarget(self, action: #selector(secondaryButtonTapped), for: .touchUpInside)
    }

    private func setupLayoutForType() {
        components.container.translatesAutoresizingMaskIntoConstraints = false
        components.container.addSubview(components.glassEffect)

        NSLayoutConstraint.activate([
            components.container.centerXAnchor.constraint(equalTo: centerXAnchor),
            components.container.centerYAnchor.constraint(equalTo: centerYAnchor),
            components.container.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.85),
            components.container.widthAnchor.constraint(lessThanOrEqualToConstant: 340),

            components.glassEffect.topAnchor.constraint(equalTo: components.container.topAnchor),
            components.glassEffect.leadingAnchor.constraint(equalTo: components.container.leadingAnchor),
            components.glassEffect.trailingAnchor.constraint(equalTo: components.container.trailingAnchor),
            components.glassEffect.bottomAnchor.constraint(equalTo: components.container.bottomAnchor)
        ])

        setupHeaderRibbon()

        switch popupType {
        case .alert, .confirmation:
            setupAlertLayout()
        case .gameOver:
            setupGameOverLayout()
        case .levelComplete:
            setupLevelCompleteLayout()
        case .custom:
            setupCustomLayout()
        }
    }

    private func setupHeaderRibbon() {
        components.container.addSubview(components.headerRibbon)
        components.headerRibbon.addSubview(components.titleLabel)

        components.headerRibbon.layer.cornerRadius = 24
        components.headerRibbon.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]

        NSLayoutConstraint.activate([
            components.headerRibbon.topAnchor.constraint(equalTo: components.container.topAnchor),
            components.headerRibbon.leadingAnchor.constraint(equalTo: components.container.leadingAnchor),
            components.headerRibbon.trailingAnchor.constraint(equalTo: components.container.trailingAnchor),
            components.headerRibbon.heightAnchor.constraint(equalToConstant: 56),

            components.titleLabel.centerXAnchor.constraint(equalTo: components.headerRibbon.centerXAnchor),
            components.titleLabel.centerYAnchor.constraint(equalTo: components.headerRibbon.centerYAnchor)
        ])
    }

    private func setupAlertLayout() {
        components.container.addSubview(components.messageLabel)
        components.container.addSubview(components.buttonStack)

        components.buttonStack.addArrangedSubview(components.secondaryButton)
        components.buttonStack.addArrangedSubview(components.primaryButton)

        NSLayoutConstraint.activate([
            components.messageLabel.topAnchor.constraint(equalTo: components.headerRibbon.bottomAnchor, constant: 24),
            components.messageLabel.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.messageLabel.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),

            components.buttonStack.topAnchor.constraint(equalTo: components.messageLabel.bottomAnchor, constant: 24),
            components.buttonStack.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.buttonStack.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),
            components.buttonStack.bottomAnchor.constraint(equalTo: components.container.bottomAnchor, constant: -20),
            components.buttonStack.heightAnchor.constraint(equalToConstant: 50)
        ])

        if popupType == .alert {
            components.secondaryButton.isHidden = true
            components.buttonStack.distribution = .fill
        }
    }

    private func setupGameOverLayout() {
        components.headerRibbon.backgroundColor = CeramicPalette.sunsetCoral
        components.titleLabel.textColor = CeramicPalette.silkWhite

        components.container.addSubview(components.imageView)
        components.container.addSubview(components.scoreLabel)
        components.container.addSubview(components.messageLabel)
        components.container.addSubview(components.buttonStack)

        components.buttonStack.addArrangedSubview(components.secondaryButton)
        components.buttonStack.addArrangedSubview(components.primaryButton)

        NSLayoutConstraint.activate([
            components.imageView.topAnchor.constraint(equalTo: components.headerRibbon.bottomAnchor, constant: 20),
            components.imageView.centerXAnchor.constraint(equalTo: components.container.centerXAnchor),
            components.imageView.widthAnchor.constraint(equalToConstant: 80),
            components.imageView.heightAnchor.constraint(equalToConstant: 100),

            components.scoreLabel.topAnchor.constraint(equalTo: components.imageView.bottomAnchor, constant: 12),
            components.scoreLabel.centerXAnchor.constraint(equalTo: components.container.centerXAnchor),

            components.messageLabel.topAnchor.constraint(equalTo: components.scoreLabel.bottomAnchor, constant: 8),
            components.messageLabel.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.messageLabel.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),

            components.buttonStack.topAnchor.constraint(equalTo: components.messageLabel.bottomAnchor, constant: 24),
            components.buttonStack.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.buttonStack.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),
            components.buttonStack.bottomAnchor.constraint(equalTo: components.container.bottomAnchor, constant: -20),
            components.buttonStack.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func setupLevelCompleteLayout() {
        components.headerRibbon.backgroundColor = CeramicPalette.imperialGold
        components.titleLabel.textColor = CeramicPalette.midnightStart

        components.container.addSubview(components.imageView)
        components.container.addSubview(components.messageLabel)
        components.container.addSubview(components.primaryButton)

        NSLayoutConstraint.activate([
            components.imageView.topAnchor.constraint(equalTo: components.headerRibbon.bottomAnchor, constant: 20),
            components.imageView.centerXAnchor.constraint(equalTo: components.container.centerXAnchor),
            components.imageView.widthAnchor.constraint(equalToConstant: 100),
            components.imageView.heightAnchor.constraint(equalToConstant: 130),

            components.messageLabel.topAnchor.constraint(equalTo: components.imageView.bottomAnchor, constant: 16),
            components.messageLabel.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.messageLabel.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),

            components.primaryButton.topAnchor.constraint(equalTo: components.messageLabel.bottomAnchor, constant: 24),
            components.primaryButton.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.primaryButton.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),
            components.primaryButton.bottomAnchor.constraint(equalTo: components.container.bottomAnchor, constant: -20),
            components.primaryButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func setupCustomLayout() {
        components.container.addSubview(components.customHolder)
        components.container.addSubview(components.primaryButton)

        NSLayoutConstraint.activate([
            components.customHolder.topAnchor.constraint(equalTo: components.headerRibbon.bottomAnchor, constant: 16),
            components.customHolder.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 16),
            components.customHolder.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -16),

            components.primaryButton.topAnchor.constraint(equalTo: components.customHolder.bottomAnchor, constant: 16),
            components.primaryButton.leadingAnchor.constraint(equalTo: components.container.leadingAnchor, constant: 20),
            components.primaryButton.trailingAnchor.constraint(equalTo: components.container.trailingAnchor, constant: -20),
            components.primaryButton.bottomAnchor.constraint(equalTo: components.container.bottomAnchor, constant: -20),
            components.primaryButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    // MARK: - Configuration

    /// Configure alert popup
    func configureAlert(title: String, message: String, buttonTitle: String = "OK") {
        components.titleLabel.text = title
        components.messageLabel.text = message
        components.primaryButton.setTitle(buttonTitle, for: .normal)
    }

    /// Configure confirmation popup
    func configureConfirmation(title: String, message: String, confirmTitle: String = "Confirm", cancelTitle: String = "Cancel") {
        components.titleLabel.text = title
        components.messageLabel.text = message
        components.primaryButton.setTitle(confirmTitle, for: .normal)
        components.secondaryButton.setTitle(cancelTitle, for: .normal)
    }

    /// Configure game over popup
    func configureGameOver(score: Int, highestTile: Int, isVictory: Bool = false) {
        components.titleLabel.text = isVictory ? "Victory!" : "Game Over"

        if isVictory {
            components.headerRibbon.backgroundColor = CeramicPalette.imperialGold
            components.titleLabel.textColor = CeramicPalette.midnightStart
            components.scoreLabel.textColor = CeramicPalette.imperialGold
        } else {
            components.headerRibbon.backgroundColor = CeramicPalette.sunsetCoral
            components.titleLabel.textColor = CeramicPalette.silkWhite
            components.scoreLabel.textColor = CeramicPalette.neonCyan
        }

        components.scoreLabel.text = "\(score)"

        let tileName = MosaicConstants.tileDisplayName(forValue: highestTile)
        components.messageLabel.text = "Highest tile: \(tileName)"

        components.imageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: highestTile))

        components.primaryButton.setTitle("Play Again", for: .normal)
        components.secondaryButton.setTitle("Home", for: .normal)
    }

    /// Configure level complete popup
    func configureLevelComplete(level: Int, nextLevel: Int?) {
        components.titleLabel.text = "Level Complete!"

        let targetTile = level + 2
        components.imageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTile))

        if let next = nextLevel, next <= MosaicConstants.totalLevelCount {
            let nextTileName = MosaicConstants.tileDisplayName(forValue: next + 2)
            components.messageLabel.text = "Next target: \(nextTileName)"
            components.primaryButton.setTitle("Next Level", for: .normal)
        } else {
            components.messageLabel.text = "Congratulations! You've completed all levels!"
            components.primaryButton.setTitle("Home", for: .normal)
        }
    }

    /// Set custom content view
    func embedCustomContent(_ view: UIView) {
        components.customHolder.subviews.forEach { $0.removeFromSuperview() }
        components.customHolder.addSubview(view)
        view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: components.customHolder.topAnchor),
            view.leadingAnchor.constraint(equalTo: components.customHolder.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: components.customHolder.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: components.customHolder.bottomAnchor)
        ])
    }

    func setCustomTitle(_ title: String) {
        components.titleLabel.text = title
    }

    func setPrimaryButtonTitle(_ title: String) {
        components.primaryButton.setTitle(title, for: .normal)
    }

    // MARK: - Presentation

    /// Show the popup with animation
    func presentPopup(in parentView: UIView) {
        frame = parentView.bounds
        parentView.addSubview(self)

        let timing = MosaicConstants.AnimationDurations.popupAppear

        UIView.animate(
            withDuration: timing,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut
        ) {
            self.components.backdrop.alpha = 1
            self.components.container.transform = .identity
            self.components.container.alpha = 1
        }
    }

    /// Dismiss the popup with animation
    func dismissPopup(completion: (() -> Void)? = nil) {
        let timing = MosaicConstants.AnimationDurations.popupAppear

        UIView.animate(withDuration: timing) {
            self.components.backdrop.alpha = 0
            self.components.container.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            self.components.container.alpha = 0
        } completion: { _ in
            self.removeFromSuperview()
            self.popupDelegate?.popupDidDismiss(self)
            completion?()
        }
    }

    // MARK: - Actions

    @objc private func primaryButtonTapped() {
        popupDelegate?.popupDidSelectPrimaryAction(self)
    }

    @objc private func secondaryButtonTapped() {
        popupDelegate?.popupDidSelectSecondaryAction(self)
    }

    @objc private func backdropTapped() {
        guard popupType == .alert else { return }
        dismissPopup()
    }
}
