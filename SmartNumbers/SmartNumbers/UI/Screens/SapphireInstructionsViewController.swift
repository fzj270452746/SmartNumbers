
import UIKit

/// Game instructions screen
class SapphireInstructionsViewController: UIViewController {

    // MARK: - Properties

    private var ambientGradient: CAGradientLayer?

    /// Header container
    private let headerContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Back button
    private let retreatButton: OrbitalIconButton = {
        let button = OrbitalIconButton(iconName: "xmark", backdropColor: CeramicPalette.rosewoodBrown)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Title label
    private let screenTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "How to Play"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 24),
            weight: .bold
        )
        label.textColor = CeramicPalette.silkWhite
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Scroll view for content
    private let scrollContainer: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    /// Content stack view
    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
        populateInstructions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        ambientGradient?.frame = view.bounds
    }

    // MARK: - Interface Construction

    private func constructInterface() {
        applyBackgroundGradient()
        arrangeComponents()
        attachEventHandlers()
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

    private func arrangeComponents() {
        view.addSubview(headerContainer)
        headerContainer.addSubview(retreatButton)
        headerContainer.addSubview(screenTitleLabel)

        view.addSubview(scrollContainer)
        scrollContainer.addSubview(contentStack)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            headerContainer.heightAnchor.constraint(equalToConstant: 44),

            retreatButton.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            retreatButton.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),
            retreatButton.widthAnchor.constraint(equalToConstant: 44),
            retreatButton.heightAnchor.constraint(equalToConstant: 44),

            screenTitleLabel.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            screenTitleLabel.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),

            scrollContainer.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            scrollContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollContainer.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollContainer.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollContainer.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollContainer.bottomAnchor, constant: -40),
            contentStack.widthAnchor.constraint(equalTo: scrollContainer.widthAnchor, constant: -40)
        ])
    }

    private func attachEventHandlers() {
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)
    }

    // MARK: - Content Population

    private func populateInstructions() {
        // Basic gameplay section
        let basicSection = createInstructionCard(
            title: "Basic Gameplay",
            content: """
            • Swipe in any direction to move all tiles
            • Tiles with the same value merge when they collide
            • New tiles (1 Wan) appear after each move
            • Combine tiles to create higher values
            """,
            iconName: "hand.draw.fill"
        )
        contentStack.addArrangedSubview(basicSection)

        // Tile progression section
        let progressionSection = createTileProgressionCard()
        contentStack.addArrangedSubview(progressionSection)

        // Target mode section
        let targetSection = createInstructionCard(
            title: "Target Mode",
            content: """
            • 4×4 grid with 14 levels
            • Each level has a target tile to reach
            • Complete levels to unlock the next
            • Game ends when no moves remain
            """,
            iconName: "target"
        )
        contentStack.addArrangedSubview(targetSection)

        // Endless mode section
        let endlessSection = createInstructionCard(
            title: "Endless Mode",
            content: """
            • 5×5 grid for more space
            • Score points by merging tiles
            • Higher merges = more points
            • Eliminating two Dragons doubles your score!
            • Progress is saved automatically
            """,
            iconName: "infinity"
        )
        contentStack.addArrangedSubview(endlessSection)

        // Scoring section
        let scoringSection = createInstructionCard(
            title: "Scoring",
            content: """
            • 1 Wan + 1 Wan = 5 points
            • 2 Wan + 2 Wan = 10 points
            • Each level adds 5 points
            • Two Green Dragons = Score ×2!
            """,
            iconName: "star.fill"
        )
        contentStack.addArrangedSubview(scoringSection)

        // Tips section
        let tipsSection = createInstructionCard(
            title: "Tips & Strategies",
            content: """
            • Keep your highest tile in a corner
            • Build a chain of descending values
            • Plan several moves ahead
            • Don't spread tiles randomly
            • Save merges for bigger combos
            """,
            iconName: "lightbulb.fill"
        )
        contentStack.addArrangedSubview(tipsSection)
    }

    private func createInstructionCard(title: String, content: String, iconName: String) -> UIView {
        let card = UIView()
        card.backgroundColor = CeramicPalette.parchmentBeige
        card.layer.cornerRadius = MosaicConstants.LayoutMetrics.cardCornerRadius
        card.translatesAutoresizingMaskIntoConstraints = false

        VelvetShadow.cardShadow.applyTo(layer: card.layer)

        let iconContainer = UIView()
        iconContainer.backgroundColor = CeramicPalette.jadeEmerald
        iconContainer.layer.cornerRadius = 20
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        let iconImageView = UIImageView()
        if #available(iOS 13.0, *) {
            iconImageView.image = UIImage(systemName: iconName)
        }
        iconImageView.tintColor = CeramicPalette.silkWhite
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        titleLabel.textColor = CeramicPalette.inkBlack
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let contentLabel = UILabel()
        contentLabel.text = content
        contentLabel.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .regular
        )
        contentLabel.textColor = CeramicPalette.sageGray
        contentLabel.numberOfLines = 0
        contentLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        card.addSubview(titleLabel)
        card.addSubview(contentLabel)

        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            iconContainer.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            iconContainer.widthAnchor.constraint(equalToConstant: 40),
            iconContainer.heightAnchor.constraint(equalToConstant: 40),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            contentLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 12),
            contentLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            contentLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            contentLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])

        return card
    }

    private func createTileProgressionCard() -> UIView {
        let card = UIView()
        card.backgroundColor = CeramicPalette.parchmentBeige
        card.layer.cornerRadius = MosaicConstants.LayoutMetrics.cardCornerRadius
        card.translatesAutoresizingMaskIntoConstraints = false

        VelvetShadow.cardShadow.applyTo(layer: card.layer)

        let titleLabel = UILabel()
        titleLabel.text = "Tile Progression"
        titleLabel.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        titleLabel.textColor = CeramicPalette.inkBlack
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let descLabel = UILabel()
        descLabel.text = "Merge tiles to progress through:"
        descLabel.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .regular
        )
        descLabel.textColor = CeramicPalette.sageGray
        descLabel.translatesAutoresizingMaskIntoConstraints = false

        // Create tile showcase
        let tileShowcase = UIStackView()
        tileShowcase.axis = .horizontal
        tileShowcase.spacing = 8
        tileShowcase.distribution = .equalSpacing
        tileShowcase.translatesAutoresizingMaskIntoConstraints = false

        // Show sample progression tiles
        let sampleTiles = [1, 3, 5, 9, 14, 16]
        for tileValue in sampleTiles {
            let tileImage = UIImageView()
            tileImage.image = UIImage(named: MosaicConstants.tileAssetName(forValue: tileValue))
            tileImage.contentMode = .scaleAspectFit
            tileImage.translatesAutoresizingMaskIntoConstraints = false

            tileImage.widthAnchor.constraint(equalToConstant: 40).isActive = true
            tileImage.heightAnchor.constraint(equalToConstant: 55).isActive = true

            tileShowcase.addArrangedSubview(tileImage)
        }

        let noteLabel = UILabel()
        noteLabel.text = "1-9 Wan → East, South, West, North → Red, White, Green Dragon"
        noteLabel.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 12),
            weight: .medium
        )
        noteLabel.textColor = CeramicPalette.jadeEmerald
        noteLabel.textAlignment = .center
        noteLabel.numberOfLines = 0
        noteLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(titleLabel)
        card.addSubview(descLabel)
        card.addSubview(tileShowcase)
        card.addSubview(noteLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),

            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            descLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),

            tileShowcase.topAnchor.constraint(equalTo: descLabel.bottomAnchor, constant: 16),
            tileShowcase.centerXAnchor.constraint(equalTo: card.centerXAnchor),

            noteLabel.topAnchor.constraint(equalTo: tileShowcase.bottomAnchor, constant: 12),
            noteLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            noteLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            noteLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])

        return card
    }

    // MARK: - Actions

    @objc private func retreatTapped() {
        dismiss(animated: true)
    }
}
