//
//  PorcelainPopupView.swift
//  SmartNumbers
//
//  Custom popup/dialog system with Mahjong theme
//

import UIKit

/// Types of popup presentations
enum PorcelainPopupType {
    case alert          // Simple message with buttons
    case gameOver       // Game over screen
    case levelComplete  // Level completion celebration
    case confirmation   // Yes/No confirmation
    case custom         // Custom content view
}

/// Protocol for popup events
protocol PorcelainPopupDelegate: AnyObject {
    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView)
    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView)
    func popupDidDismiss(_ popup: PorcelainPopupView)
}

/// Custom themed popup view
class PorcelainPopupView: UIView {

    // MARK: - Properties

    weak var popupDelegate: PorcelainPopupDelegate?

    private let popupType: PorcelainPopupType

    /// Dimmed background
    private let obscuredBackdrop: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        view.alpha = 0
        return view
    }()

    /// Main popup container
    private let porcelainContainer: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.parchmentBeige
        view.layer.cornerRadius = MosaicConstants.LayoutMetrics.cardCornerRadius
        view.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        view.alpha = 0
        return view
    }()

    /// Decorative header bar
    private let headerRibbon: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.jadeEmerald
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Title label
    private let inscriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 22),
            weight: .bold
        )
        label.textColor = CeramicPalette.silkWhite
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Message label
    private let narrativeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        label.textColor = CeramicPalette.inkBlack
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Icon/Image view
    private let emblematicImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    /// Primary action button
    private let primaryActionButton: LacquerButton = {
        let button = LacquerButton(style: .primary)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Secondary action button
    private let secondaryActionButton: LacquerButton = {
        let button = LacquerButton(style: .subtle)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Stack for buttons
    private let actionStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    /// Custom content container
    private let customContentHolder: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Score display for game over
    private let scoreDisplayLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 36),
            weight: .heavy
        )
        label.textColor = CeramicPalette.imperialGold
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Initialization

    init(type: PorcelainPopupType) {
        self.popupType = type
        super.init(frame: .zero)
        assemblePopup()
    }

    required init?(coder: NSCoder) {
        self.popupType = .alert
        super.init(coder: coder)
        assemblePopup()
    }

    // MARK: - Setup

    private func assemblePopup() {
        addSubview(obscuredBackdrop)
        addSubview(porcelainContainer)

        obscuredBackdrop.frame = bounds
        obscuredBackdrop.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        VelvetShadow.cardShadow.applyTo(layer: porcelainContainer.layer)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backdropTapped))
        obscuredBackdrop.addGestureRecognizer(tapGesture)

        primaryActionButton.addTarget(self, action: #selector(primaryButtonTapped), for: .touchUpInside)
        secondaryActionButton.addTarget(self, action: #selector(secondaryButtonTapped), for: .touchUpInside)

        setupLayoutForType()
    }

    private func setupLayoutForType() {
        porcelainContainer.translatesAutoresizingMaskIntoConstraints = false

        // Base container constraints
        NSLayoutConstraint.activate([
            porcelainContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            porcelainContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            porcelainContainer.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.85),
            porcelainContainer.widthAnchor.constraint(lessThanOrEqualToConstant: 340)
        ])

        // Add header ribbon
        porcelainContainer.addSubview(headerRibbon)
        headerRibbon.addSubview(inscriptionLabel)

        headerRibbon.layer.cornerRadius = MosaicConstants.LayoutMetrics.cardCornerRadius
        headerRibbon.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]

        NSLayoutConstraint.activate([
            headerRibbon.topAnchor.constraint(equalTo: porcelainContainer.topAnchor),
            headerRibbon.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor),
            headerRibbon.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor),
            headerRibbon.heightAnchor.constraint(equalToConstant: 56),

            inscriptionLabel.centerXAnchor.constraint(equalTo: headerRibbon.centerXAnchor),
            inscriptionLabel.centerYAnchor.constraint(equalTo: headerRibbon.centerYAnchor)
        ])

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

    private func setupAlertLayout() {
        porcelainContainer.addSubview(narrativeLabel)
        porcelainContainer.addSubview(actionStack)

        actionStack.addArrangedSubview(secondaryActionButton)
        actionStack.addArrangedSubview(primaryActionButton)

        NSLayoutConstraint.activate([
            narrativeLabel.topAnchor.constraint(equalTo: headerRibbon.bottomAnchor, constant: 24),
            narrativeLabel.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            narrativeLabel.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),

            actionStack.topAnchor.constraint(equalTo: narrativeLabel.bottomAnchor, constant: 24),
            actionStack.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            actionStack.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),
            actionStack.bottomAnchor.constraint(equalTo: porcelainContainer.bottomAnchor, constant: -20),
            actionStack.heightAnchor.constraint(equalToConstant: 50)
        ])

        if popupType == .alert {
            secondaryActionButton.isHidden = true
            actionStack.distribution = .fill
        }
    }

    private func setupGameOverLayout() {
        headerRibbon.backgroundColor = CeramicPalette.cinnabarRed

        porcelainContainer.addSubview(emblematicImageView)
        porcelainContainer.addSubview(scoreDisplayLabel)
        porcelainContainer.addSubview(narrativeLabel)
        porcelainContainer.addSubview(actionStack)

        actionStack.addArrangedSubview(secondaryActionButton)
        actionStack.addArrangedSubview(primaryActionButton)

        NSLayoutConstraint.activate([
            emblematicImageView.topAnchor.constraint(equalTo: headerRibbon.bottomAnchor, constant: 20),
            emblematicImageView.centerXAnchor.constraint(equalTo: porcelainContainer.centerXAnchor),
            emblematicImageView.widthAnchor.constraint(equalToConstant: 80),
            emblematicImageView.heightAnchor.constraint(equalToConstant: 80),

            scoreDisplayLabel.topAnchor.constraint(equalTo: emblematicImageView.bottomAnchor, constant: 12),
            scoreDisplayLabel.centerXAnchor.constraint(equalTo: porcelainContainer.centerXAnchor),

            narrativeLabel.topAnchor.constraint(equalTo: scoreDisplayLabel.bottomAnchor, constant: 8),
            narrativeLabel.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            narrativeLabel.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),

            actionStack.topAnchor.constraint(equalTo: narrativeLabel.bottomAnchor, constant: 24),
            actionStack.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            actionStack.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),
            actionStack.bottomAnchor.constraint(equalTo: porcelainContainer.bottomAnchor, constant: -20),
            actionStack.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func setupLevelCompleteLayout() {
        headerRibbon.backgroundColor = CeramicPalette.imperialGold

        porcelainContainer.addSubview(emblematicImageView)
        porcelainContainer.addSubview(narrativeLabel)
        porcelainContainer.addSubview(primaryActionButton)

        NSLayoutConstraint.activate([
            emblematicImageView.topAnchor.constraint(equalTo: headerRibbon.bottomAnchor, constant: 20),
            emblematicImageView.centerXAnchor.constraint(equalTo: porcelainContainer.centerXAnchor),
            emblematicImageView.widthAnchor.constraint(equalToConstant: 100),
            emblematicImageView.heightAnchor.constraint(equalToConstant: 100),

            narrativeLabel.topAnchor.constraint(equalTo: emblematicImageView.bottomAnchor, constant: 16),
            narrativeLabel.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            narrativeLabel.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),

            primaryActionButton.topAnchor.constraint(equalTo: narrativeLabel.bottomAnchor, constant: 24),
            primaryActionButton.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            primaryActionButton.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),
            primaryActionButton.bottomAnchor.constraint(equalTo: porcelainContainer.bottomAnchor, constant: -20),
            primaryActionButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func setupCustomLayout() {
        porcelainContainer.addSubview(customContentHolder)
        porcelainContainer.addSubview(primaryActionButton)

        NSLayoutConstraint.activate([
            customContentHolder.topAnchor.constraint(equalTo: headerRibbon.bottomAnchor, constant: 16),
            customContentHolder.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 16),
            customContentHolder.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -16),

            primaryActionButton.topAnchor.constraint(equalTo: customContentHolder.bottomAnchor, constant: 16),
            primaryActionButton.leadingAnchor.constraint(equalTo: porcelainContainer.leadingAnchor, constant: 20),
            primaryActionButton.trailingAnchor.constraint(equalTo: porcelainContainer.trailingAnchor, constant: -20),
            primaryActionButton.bottomAnchor.constraint(equalTo: porcelainContainer.bottomAnchor, constant: -20),
            primaryActionButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    // MARK: - Configuration

    /// Configure alert popup
    func configureAlert(title: String, message: String, buttonTitle: String = "OK") {
        inscriptionLabel.text = title
        narrativeLabel.text = message
        primaryActionButton.setTitle(buttonTitle, for: .normal)
    }

    /// Configure confirmation popup
    func configureConfirmation(title: String, message: String, confirmTitle: String = "Confirm", cancelTitle: String = "Cancel") {
        inscriptionLabel.text = title
        narrativeLabel.text = message
        primaryActionButton.setTitle(confirmTitle, for: .normal)
        secondaryActionButton.setTitle(cancelTitle, for: .normal)
    }

    /// Configure game over popup
    func configureGameOver(score: Int, highestTile: Int, isVictory: Bool = false) {
        inscriptionLabel.text = isVictory ? "Victory!" : "Game Over"

        if isVictory {
            headerRibbon.backgroundColor = CeramicPalette.imperialGold
        }

        scoreDisplayLabel.text = "\(score)"

        let tileName = MosaicConstants.tileDisplayName(forValue: highestTile)
        narrativeLabel.text = "Highest tile: \(tileName)"

        emblematicImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: highestTile))

        primaryActionButton.setTitle("Play Again", for: .normal)
        secondaryActionButton.setTitle("Home", for: .normal)
    }

    /// Configure level complete popup
    func configureLevelComplete(level: Int, nextLevel: Int?) {
        inscriptionLabel.text = "Level Complete!"

        let targetTile = level + 2
        emblematicImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTile))

        if let next = nextLevel, next <= MosaicConstants.totalLevelCount {
            let nextTileName = MosaicConstants.tileDisplayName(forValue: next + 2)
            narrativeLabel.text = "Next target: \(nextTileName)"
            primaryActionButton.setTitle("Next Level", for: .normal)
        } else {
            narrativeLabel.text = "Congratulations! You've completed all levels!"
            primaryActionButton.setTitle("Home", for: .normal)
        }
    }

    /// Set custom content view
    func embedCustomContent(_ view: UIView) {
        customContentHolder.subviews.forEach { $0.removeFromSuperview() }
        customContentHolder.addSubview(view)
        view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: customContentHolder.topAnchor),
            view.leadingAnchor.constraint(equalTo: customContentHolder.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: customContentHolder.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: customContentHolder.bottomAnchor)
        ])
    }

    func setCustomTitle(_ title: String) {
        inscriptionLabel.text = title
    }

    func setPrimaryButtonTitle(_ title: String) {
        primaryActionButton.setTitle(title, for: .normal)
    }

    // MARK: - Presentation

    /// Show the popup with animation
    func presentPopup(in parentView: UIView) {
        frame = parentView.bounds
        parentView.addSubview(self)

        UIView.animate(
            withDuration: MosaicConstants.AnimationDurations.popupAppear,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut,
            animations: {
                self.obscuredBackdrop.alpha = 1
                self.porcelainContainer.transform = .identity
                self.porcelainContainer.alpha = 1
            },
            completion: nil
        )
    }

    /// Dismiss the popup with animation
    func dismissPopup(completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: MosaicConstants.AnimationDurations.popupAppear,
            animations: {
                self.obscuredBackdrop.alpha = 0
                self.porcelainContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
                self.porcelainContainer.alpha = 0
            },
            completion: { _ in
                self.removeFromSuperview()
                self.popupDelegate?.popupDidDismiss(self)
                completion?()
            }
        )
    }

    // MARK: - Actions

    @objc private func primaryButtonTapped() {
        popupDelegate?.popupDidSelectPrimaryAction(self)
    }

    @objc private func secondaryButtonTapped() {
        popupDelegate?.popupDidSelectSecondaryAction(self)
    }

    @objc private func backdropTapped() {
        // Only dismiss on backdrop tap for alerts
        if popupType == .alert {
            dismissPopup()
        }
    }
}
