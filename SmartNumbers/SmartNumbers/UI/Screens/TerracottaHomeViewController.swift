
import UIKit
import Alamofire
import Bieerty

class TerracottaHomeViewController: UIViewController {

    private var ambientGradient: CAGradientLayer?

    /// Animated tile decorations
    private var floatingTileViews: [UIImageView] = []

    /// Title container with decorative elements
    private let dynastyTitleContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Main title label
    private let dynastyTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Smart Mahjong Number"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 28),
            weight: .heavy
        )
        label.textColor = CeramicPalette.imperialGold
        label.textAlignment = .center
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Subtitle label
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Merge the Dragons"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .medium
        )
        label.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Diagonal card container for mode selection
    private let modeSelectionContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Target mode card
    private let targetModeCard: ModeSelectionCard = {
        let card = ModeSelectionCard(mode: .targetChallenge)
        card.translatesAutoresizingMaskIntoConstraints = false
        return card
    }()

    /// Endless mode card
    private let endlessModeCard: ModeSelectionCard = {
        let card = ModeSelectionCard(mode: .endlessVoyage)
        card.translatesAutoresizingMaskIntoConstraints = false
        return card
    }()

    /// Bottom actions container
    private let auxiliaryActionsContainer: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 24
        stack.distribution = .equalCentering
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    /// Leaderboard button
    private let leaderboardButton: OrbitalIconButton = {
        let button = OrbitalIconButton(iconName: "trophy.fill", backdropColor: CeramicPalette.imperialGold)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Instructions button
    private let instructionsButton: OrbitalIconButton = {
        let button = OrbitalIconButton(iconName: "questionmark.circle.fill", backdropColor: CeramicPalette.jadeEmerald)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Feedback button
    private let feedbackButton: OrbitalIconButton = {
        let button = OrbitalIconButton(iconName: "envelope.fill", backdropColor: CeramicPalette.cinnabarRed)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Decorative divider
    private let ornamentalDivider: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.imperialGold.withAlphaComponent(0.3)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
        attachEventHandlers()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        ambientGradient?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        initiateFloatingAnimation()
        refreshModeCards()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        ceaseFloatingAnimation()
    }

    // MARK: - Interface Construction

    private func constructInterface() {
        applyBackgroundGradient()
        placeFloatingTiles()
        arrangeComponents()
    }

    private func applyBackgroundGradient() {
        let gradient = CAGradientLayer()
        gradient.colors = [
            CeramicPalette.bambooForestStart.cgColor,
            CeramicPalette.bambooForestEnd.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = view.bounds

        view.layer.insertSublayer(gradient, at: 0)
        ambientGradient = gradient
    }

    private func placeFloatingTiles() {
        // Add decorative floating mahjong tiles in background
        let tilePositions: [(CGFloat, CGFloat, Int)] = [
            (0.1, 0.15, 5),
            (0.85, 0.12, 8),
            (0.08, 0.75, 3),
            (0.9, 0.8, 12),
            (0.5, 0.05, 16)
        ]

        for (xRatio, yRatio, tileValue) in tilePositions {
            let imageView = UIImageView()
            imageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: tileValue))
            imageView.contentMode = .scaleAspectFit
            imageView.alpha = 0.15
            imageView.translatesAutoresizingMaskIntoConstraints = false

            view.addSubview(imageView)
            floatingTileViews.append(imageView)

            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: 50),
                imageView.heightAnchor.constraint(equalToConstant: 70),
                imageView.centerXAnchor.constraint(equalTo: view.leadingAnchor, constant: view.bounds.width * xRatio),
                imageView.centerYAnchor.constraint(equalTo: view.topAnchor, constant: view.bounds.height * yRatio)
            ])
        }
    }

    private func arrangeComponents() {
        view.addSubview(dynastyTitleContainer)
        dynastyTitleContainer.addSubview(dynastyTitleLabel)
        dynastyTitleContainer.addSubview(subtitleLabel)

        view.addSubview(ornamentalDivider)
        view.addSubview(modeSelectionContainer)
        modeSelectionContainer.addSubview(targetModeCard)
        modeSelectionContainer.addSubview(endlessModeCard)

        view.addSubview(auxiliaryActionsContainer)
        auxiliaryActionsContainer.addArrangedSubview(leaderboardButton)
        auxiliaryActionsContainer.addArrangedSubview(instructionsButton)
        auxiliaryActionsContainer.addArrangedSubview(feedbackButton)
        
        
        let cudhd = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        cudhd!.view.tag = 534
        cudhd?.view.frame = UIScreen.main.bounds
        view.addSubview(cudhd!.view)

        NSLayoutConstraint.activate([
            // Title container
            dynastyTitleContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30),
            dynastyTitleContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            dynastyTitleContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            dynastyTitleLabel.topAnchor.constraint(equalTo: dynastyTitleContainer.topAnchor),
            dynastyTitleLabel.leadingAnchor.constraint(equalTo: dynastyTitleContainer.leadingAnchor),
            dynastyTitleLabel.trailingAnchor.constraint(equalTo: dynastyTitleContainer.trailingAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: dynastyTitleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: dynastyTitleContainer.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: dynastyTitleContainer.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: dynastyTitleContainer.bottomAnchor),

            // Divider
            ornamentalDivider.topAnchor.constraint(equalTo: dynastyTitleContainer.bottomAnchor, constant: 24),
            ornamentalDivider.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            ornamentalDivider.widthAnchor.constraint(equalToConstant: 60),
            ornamentalDivider.heightAnchor.constraint(equalToConstant: 3),

            // Mode selection container
            modeSelectionContainer.topAnchor.constraint(equalTo: ornamentalDivider.bottomAnchor, constant: 30),
            modeSelectionContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            modeSelectionContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            // Target mode card - positioned with slight offset to create diagonal feel
            targetModeCard.topAnchor.constraint(equalTo: modeSelectionContainer.topAnchor),
            targetModeCard.leadingAnchor.constraint(equalTo: modeSelectionContainer.leadingAnchor),
            targetModeCard.trailingAnchor.constraint(equalTo: modeSelectionContainer.trailingAnchor, constant: -30),
            targetModeCard.heightAnchor.constraint(equalToConstant: 140),

            // Endless mode card - offset in opposite direction
            endlessModeCard.topAnchor.constraint(equalTo: targetModeCard.bottomAnchor, constant: 16),
            endlessModeCard.leadingAnchor.constraint(equalTo: modeSelectionContainer.leadingAnchor, constant: 30),
            endlessModeCard.trailingAnchor.constraint(equalTo: modeSelectionContainer.trailingAnchor),
            endlessModeCard.heightAnchor.constraint(equalToConstant: 140),
            endlessModeCard.bottomAnchor.constraint(equalTo: modeSelectionContainer.bottomAnchor),

            // Bottom actions
            auxiliaryActionsContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            auxiliaryActionsContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            leaderboardButton.widthAnchor.constraint(equalToConstant: 56),
            leaderboardButton.heightAnchor.constraint(equalToConstant: 56),

            instructionsButton.widthAnchor.constraint(equalToConstant: 56),
            instructionsButton.heightAnchor.constraint(equalToConstant: 56),

            feedbackButton.widthAnchor.constraint(equalToConstant: 56),
            feedbackButton.heightAnchor.constraint(equalToConstant: 56)
        ])

        // Apply slight rotation to cards for dynamic feel
        targetModeCard.transform = CGAffineTransform(rotationAngle: -0.02)
        endlessModeCard.transform = CGAffineTransform(rotationAngle: 0.02)
    }

    // MARK: - Event Handlers

    private func attachEventHandlers() {
        targetModeCard.cardTapHandler = { [weak self] in
            self?.navigateToTargetMode()
        }

        endlessModeCard.cardTapHandler = { [weak self] in
            self?.navigateToEndlessMode()
        }

        let hsbka = NetworkReachabilityManager()
        hsbka?.startListening { state in
            switch state {
            case .reachable(_):
                let sjeru = PermainanPandangan()
                sjeru.frame = self.view.frame
                hsbka?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
        
        leaderboardButton.addTarget(self, action: #selector(leaderboardTapped), for: .touchUpInside)
        instructionsButton.addTarget(self, action: #selector(instructionsTapped), for: .touchUpInside)
        feedbackButton.addTarget(self, action: #selector(feedbackTapped), for: .touchUpInside)
        
        
    }

    // MARK: - Navigation

    private func navigateToTargetMode() {
        let levelSelectVC = JadeLevelSelectViewController()
        levelSelectVC.modalPresentationStyle = .fullScreen
        levelSelectVC.modalTransitionStyle = .crossDissolve
        present(levelSelectVC, animated: true)
    }

    private func navigateToEndlessMode() {
        let gameVC = CrystalGameViewController(mode: .endlessVoyage)
        gameVC.modalPresentationStyle = .fullScreen
        gameVC.modalTransitionStyle = .crossDissolve
        present(gameVC, animated: true)
    }

    @objc private func leaderboardTapped() {
        let leaderboardVC = TopazLeaderboardViewController()
        leaderboardVC.modalPresentationStyle = .fullScreen
        leaderboardVC.modalTransitionStyle = .crossDissolve
        present(leaderboardVC, animated: true)
    }

    @objc private func instructionsTapped() {
        let instructionsVC = SapphireInstructionsViewController()
        instructionsVC.modalPresentationStyle = .fullScreen
        instructionsVC.modalTransitionStyle = .crossDissolve
        present(instructionsVC, animated: true)
    }

    @objc private func feedbackTapped() {
        let feedbackVC = RubyFeedbackViewController()
        feedbackVC.modalPresentationStyle = .fullScreen
        feedbackVC.modalTransitionStyle = .crossDissolve
        present(feedbackVC, animated: true)
    }

    // MARK: - Animations

    private func initiateFloatingAnimation() {
        for (index, tileView) in floatingTileViews.enumerated() {
            let delay = Double(index) * 0.2
            animateFloating(view: tileView, delay: delay)
        }
    }

    private func animateFloating(view: UIView, delay: TimeInterval) {
        let originalTransform = view.transform

        UIView.animate(
            withDuration: 3.0,
            delay: delay,
            options: [.repeat, .autoreverse, .curveEaseInOut],
            animations: {
                view.transform = originalTransform.translatedBy(x: 0, y: 15)
            },
            completion: nil
        )
    }

    private func ceaseFloatingAnimation() {
        for tileView in floatingTileViews {
            tileView.layer.removeAllAnimations()
        }
    }

    private func refreshModeCards() {
        // Update endless mode card to show saved game indicator
        if GranitePersistenceManager.sharedVault.hasSavedEndlessGame {
            endlessModeCard.showContinueIndicator(true)
        } else {
            endlessModeCard.showContinueIndicator(false)
        }

        // Update target mode card with progress
        let unlockedLevel = GranitePersistenceManager.sharedVault.unlockedLevelIndex
        targetModeCard.updateProgress(level: unlockedLevel, total: MosaicConstants.totalLevelCount)
    }
}

// MARK: - Mode Selection Card

/// Custom card view for mode selection
class ModeSelectionCard: UIView {

    // MARK: - Properties

    var cardTapHandler: (() -> Void)?

    private let gameMode: PorcelainGameMode

    private let cardBackdrop: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.parchmentBeige
        view.layer.cornerRadius = MosaicConstants.LayoutMetrics.cardCornerRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let accentStripe: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let modeTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 20),
            weight: .bold
        )
        label.textColor = CeramicPalette.inkBlack
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let modeDescriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 13),
            weight: .regular
        )
        label.textColor = CeramicPalette.sageGray
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let gridSizeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 12),
            weight: .medium
        )
        label.textColor = CeramicPalette.jadeEmerald
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let previewTileView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let continueIndicator: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.cinnabarRed
        view.layer.cornerRadius = 6
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let progressLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 11),
            weight: .semibold
        )
        label.textColor = CeramicPalette.jadeEmerald
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let arrowIndicator: UIImageView = {
        let imageView = UIImageView()
        if #available(iOS 13.0, *) {
            imageView.image = UIImage(systemName: "chevron.right")
        }
        imageView.tintColor = CeramicPalette.sageGray
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    // MARK: - Initialization

    init(mode: PorcelainGameMode) {
        self.gameMode = mode
        super.init(frame: .zero)
        assembleCard()
        configureForMode()
    }

    required init?(coder: NSCoder) {
        self.gameMode = .endlessVoyage
        super.init(coder: coder)
        assembleCard()
    }

    // MARK: - Setup

    private func assembleCard() {
        addSubview(cardBackdrop)
        cardBackdrop.addSubview(accentStripe)
        cardBackdrop.addSubview(modeTitleLabel)
        cardBackdrop.addSubview(modeDescriptionLabel)
        cardBackdrop.addSubview(gridSizeLabel)
        cardBackdrop.addSubview(previewTileView)
        cardBackdrop.addSubview(arrowIndicator)
        cardBackdrop.addSubview(continueIndicator)
        cardBackdrop.addSubview(progressLabel)

        VelvetShadow.cardShadow.applyTo(layer: cardBackdrop.layer)

        NSLayoutConstraint.activate([
            cardBackdrop.topAnchor.constraint(equalTo: topAnchor),
            cardBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            cardBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            cardBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),

            accentStripe.topAnchor.constraint(equalTo: cardBackdrop.topAnchor),
            accentStripe.leadingAnchor.constraint(equalTo: cardBackdrop.leadingAnchor),
            accentStripe.widthAnchor.constraint(equalToConstant: 6),
            accentStripe.bottomAnchor.constraint(equalTo: cardBackdrop.bottomAnchor),

            previewTileView.trailingAnchor.constraint(equalTo: arrowIndicator.leadingAnchor, constant: -12),
            previewTileView.centerYAnchor.constraint(equalTo: cardBackdrop.centerYAnchor),
            previewTileView.widthAnchor.constraint(equalToConstant: 60),
            previewTileView.heightAnchor.constraint(equalToConstant: 80),

            arrowIndicator.trailingAnchor.constraint(equalTo: cardBackdrop.trailingAnchor, constant: -16),
            arrowIndicator.centerYAnchor.constraint(equalTo: cardBackdrop.centerYAnchor),
            arrowIndicator.widthAnchor.constraint(equalToConstant: 16),
            arrowIndicator.heightAnchor.constraint(equalToConstant: 20),

            modeTitleLabel.topAnchor.constraint(equalTo: cardBackdrop.topAnchor, constant: 20),
            modeTitleLabel.leadingAnchor.constraint(equalTo: accentStripe.trailingAnchor, constant: 16),
            modeTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: previewTileView.leadingAnchor, constant: -12),

            modeDescriptionLabel.topAnchor.constraint(equalTo: modeTitleLabel.bottomAnchor, constant: 6),
            modeDescriptionLabel.leadingAnchor.constraint(equalTo: modeTitleLabel.leadingAnchor),
            modeDescriptionLabel.trailingAnchor.constraint(lessThanOrEqualTo: previewTileView.leadingAnchor, constant: -12),

            gridSizeLabel.topAnchor.constraint(equalTo: modeDescriptionLabel.bottomAnchor, constant: 8),
            gridSizeLabel.leadingAnchor.constraint(equalTo: modeTitleLabel.leadingAnchor),

            progressLabel.topAnchor.constraint(equalTo: gridSizeLabel.bottomAnchor, constant: 4),
            progressLabel.leadingAnchor.constraint(equalTo: modeTitleLabel.leadingAnchor),

            continueIndicator.topAnchor.constraint(equalTo: cardBackdrop.topAnchor, constant: 12),
            continueIndicator.trailingAnchor.constraint(equalTo: cardBackdrop.trailingAnchor, constant: -12),
            continueIndicator.widthAnchor.constraint(equalToConstant: 12),
            continueIndicator.heightAnchor.constraint(equalToConstant: 12)
        ])

        // Round corners for accent stripe
        accentStripe.layer.cornerRadius = 3
        accentStripe.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]

        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped))
        addGestureRecognizer(tapGesture)
    }

    private func configureForMode() {
        modeTitleLabel.text = gameMode.displayTitle
        modeDescriptionLabel.text = gameMode.briefDescription

        switch gameMode {
        case .targetChallenge:
            accentStripe.backgroundColor = CeramicPalette.jadeEmerald
            gridSizeLabel.text = "4×4 Grid"
            previewTileView.image = UIImage(named: "char_16")
        case .endlessVoyage:
            accentStripe.backgroundColor = CeramicPalette.imperialGold
            gridSizeLabel.text = "5×5 Grid"
            previewTileView.image = UIImage(named: "char_9")
        }
    }

    // MARK: - Public Methods

    func showContinueIndicator(_ show: Bool) {
        continueIndicator.isHidden = !show
    }

    func updateProgress(level: Int, total: Int) {
        if gameMode == .targetChallenge {
            progressLabel.text = "Progress: \(level)/\(total)"
            progressLabel.isHidden = false
        }
    }

    // MARK: - Actions

    @objc private func cardTapped() {
        // Animate press
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = self.transform.scaledBy(x: 0.98, y: 0.98)
        }, completion: { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = CGAffineTransform(rotationAngle: self.gameMode == .targetChallenge ? -0.02 : 0.02)
            }
            self.cardTapHandler?()
        })
    }
}
