//
//  SapphireInstructionsViewController.swift
//  SmartNumbers
//
//  Game instructions screen
//

import UIKit

/// Game instructions screen
class SapphireInstructionsViewController: UIViewController {

    // MARK: - Visual Ambience Container

    private struct AmbientVisuals {
        var gradientBackdrop: CAGradientLayer?
        var driftingMotes: [UIView]
    }

    // MARK: - Interface Elements Container

    private struct InterfaceElements {
        let headerGlassPane: UIVisualEffectView
        let headerRegion: UIView
        let retreatTrigger: ModernCloseButton
        let screenCaption: UILabel
        let guideEmblem: UIImageView
        let scrollRegion: UIScrollView
        let contentArrangement: UIStackView
    }

    // MARK: - Properties

    private var ambience: AmbientVisuals
    private var elements: InterfaceElements!

    // MARK: - Computed Accessors

    private var backgroundGradient: CAGradientLayer? {
        get { ambience.gradientBackdrop }
        set { ambience.gradientBackdrop = newValue }
    }

    private var floatingParticleViews: [UIView] {
        get { ambience.driftingMotes }
        set { ambience.driftingMotes = newValue }
    }

    // MARK: - Initialization

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        self.ambience = AmbientVisuals(gradientBackdrop: nil, driftingMotes: [])
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    required init?(coder: NSCoder) {
        self.ambience = AmbientVisuals(gradientBackdrop: nil, driftingMotes: [])
        super.init(coder: coder)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        fabricateInterfaceElements()
        populateInstructionContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        activateParticleMotion()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        suspendParticleMotion()
    }

    // MARK: - Interface Fabrication

    private func fabricateInterfaceElements() {
        elements = InterfaceElements(
            headerGlassPane: assembleHeaderGlassPane(),
            headerRegion: assembleHeaderRegion(),
            retreatTrigger: assembleRetreatTrigger(),
            screenCaption: assembleScreenCaption(),
            guideEmblem: assembleGuideEmblem(),
            scrollRegion: assembleScrollRegion(),
            contentArrangement: assembleContentArrangement()
        )

        establishBackgroundAmbience()
        disperseFloatingMotes()
        arrangeInterfaceHierarchy()
        wireInteractionHandlers()
        applyGlassmorphicStyling()
    }

    private func assembleHeaderGlassPane() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let glassPane = UIVisualEffectView(effect: blurStyle)
        glassPane.layer.cornerRadius = 20
        glassPane.clipsToBounds = true
        glassPane.translatesAutoresizingMaskIntoConstraints = false
        return glassPane
    }

    private func assembleHeaderRegion() -> UIView {
        let region = UIView()
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleRetreatTrigger() -> ModernCloseButton {
        let trigger = ModernCloseButton()
        trigger.translatesAutoresizingMaskIntoConstraints = false
        return trigger
    }

    private func assembleScreenCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "HOW TO PLAY"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 20),
            weight: .bold
        )
        caption.textColor = CeramicPalette.silkWhite
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleGuideEmblem() -> UIImageView {
        let emblem = UIImageView()
        if #available(iOS 13.0, *) {
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
            emblem.image = UIImage(systemName: "book.fill", withConfiguration: symbolConfig)
        }
        emblem.tintColor = CeramicPalette.neonCyan
        emblem.contentMode = .scaleAspectFit
        emblem.translatesAutoresizingMaskIntoConstraints = false
        return emblem
    }

    private func assembleScrollRegion() -> UIScrollView {
        let region = UIScrollView()
        region.showsVerticalScrollIndicator = false
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleContentArrangement() -> UIStackView {
        let arrangement = UIStackView()
        arrangement.axis = .vertical
        arrangement.spacing = 16
        arrangement.translatesAutoresizingMaskIntoConstraints = false
        return arrangement
    }

    // MARK: - Background Ambience

    private func establishBackgroundAmbience() {
        let gradientOverlay = CAGradientLayer()
        gradientOverlay.colors = [
            CeramicPalette.midnightStart.cgColor,
            CeramicPalette.midnightMiddle.cgColor,
            CeramicPalette.midnightEnd.cgColor
        ]
        gradientOverlay.locations = [0.0, 0.5, 1.0]
        gradientOverlay.startPoint = CGPoint(x: 0.5, y: 0)
        gradientOverlay.endPoint = CGPoint(x: 0.5, y: 1)
        gradientOverlay.frame = view.bounds

        view.layer.insertSublayer(gradientOverlay, at: 0)
        backgroundGradient = gradientOverlay
    }

    private func disperseFloatingMotes() {
        let moteQuantity = 8

        (0..<moteQuantity).forEach { _ in
            let mote = UIView()
            let diameter = CGFloat.random(in: 2...5)
            mote.frame = CGRect(origin: .zero, size: CGSize(width: diameter, height: diameter))
            mote.backgroundColor = CeramicPalette.neonCyan.withAlphaComponent(CGFloat.random(in: 0.1...0.2))
            mote.layer.cornerRadius = diameter / 2
            mote.center = CGPoint(
                x: CGFloat.random(in: 0...view.bounds.width),
                y: CGFloat.random(in: 0...view.bounds.height)
            )
            view.addSubview(mote)
            floatingParticleViews.append(mote)
        }
    }

    private func activateParticleMotion() {
        floatingParticleViews.forEach { mote in
            let oscillationPeriod = Double.random(in: 5...10)
            let startDelay = Double.random(in: 0...3)
            let verticalDrift = CGFloat.random(in: (-80)...(-40))

            UIView.animate(
                withDuration: oscillationPeriod,
                delay: startDelay,
                options: [.repeat, .curveLinear],
                animations: {
                    mote.transform = CGAffineTransform(translationX: 0, y: verticalDrift)
                    mote.alpha = 0
                }
            )
        }
    }

    private func suspendParticleMotion() {
        floatingParticleViews.forEach { $0.layer.removeAllAnimations() }
    }

    // MARK: - Layout Orchestration

    private func arrangeInterfaceHierarchy() {
        view.addSubview(elements.headerGlassPane)
        view.addSubview(elements.headerRegion)
        elements.headerRegion.addSubview(elements.retreatTrigger)
        elements.headerRegion.addSubview(elements.screenCaption)
        elements.headerRegion.addSubview(elements.guideEmblem)

        view.addSubview(elements.scrollRegion)
        elements.scrollRegion.addSubview(elements.contentArrangement)

        applyLayoutConstraints()
    }

    private func applyLayoutConstraints() {
        NSLayoutConstraint.activate([
            elements.headerGlassPane.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            elements.headerGlassPane.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            elements.headerGlassPane.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            elements.headerGlassPane.heightAnchor.constraint(equalToConstant: 56),

            elements.headerRegion.topAnchor.constraint(equalTo: elements.headerGlassPane.topAnchor),
            elements.headerRegion.leadingAnchor.constraint(equalTo: elements.headerGlassPane.leadingAnchor),
            elements.headerRegion.trailingAnchor.constraint(equalTo: elements.headerGlassPane.trailingAnchor),
            elements.headerRegion.bottomAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor),

            elements.retreatTrigger.leadingAnchor.constraint(equalTo: elements.headerRegion.leadingAnchor, constant: 8),
            elements.retreatTrigger.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),
            elements.retreatTrigger.widthAnchor.constraint(equalToConstant: 40),
            elements.retreatTrigger.heightAnchor.constraint(equalToConstant: 40),

            elements.guideEmblem.trailingAnchor.constraint(equalTo: elements.screenCaption.leadingAnchor, constant: -8),
            elements.guideEmblem.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),
            elements.guideEmblem.widthAnchor.constraint(equalToConstant: 20),
            elements.guideEmblem.heightAnchor.constraint(equalToConstant: 20),

            elements.screenCaption.centerXAnchor.constraint(equalTo: elements.headerRegion.centerXAnchor, constant: 12),
            elements.screenCaption.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),

            elements.scrollRegion.topAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor, constant: 16),
            elements.scrollRegion.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            elements.scrollRegion.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            elements.scrollRegion.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            elements.contentArrangement.topAnchor.constraint(equalTo: elements.scrollRegion.topAnchor),
            elements.contentArrangement.leadingAnchor.constraint(equalTo: elements.scrollRegion.leadingAnchor, constant: 20),
            elements.contentArrangement.trailingAnchor.constraint(equalTo: elements.scrollRegion.trailingAnchor, constant: -20),
            elements.contentArrangement.bottomAnchor.constraint(equalTo: elements.scrollRegion.bottomAnchor, constant: -40),
            elements.contentArrangement.widthAnchor.constraint(equalTo: elements.scrollRegion.widthAnchor, constant: -40)
        ])
    }

    private func applyGlassmorphicStyling() {
        elements.headerGlassPane.layer.borderWidth = 1
        elements.headerGlassPane.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
    }

    private func wireInteractionHandlers() {
        elements.retreatTrigger.addTarget(self, action: #selector(retreatTriggerActivated), for: .touchUpInside)
    }

    // MARK: - Content Population

    private func populateInstructionContent() {
        let fundamentalsPanel = fabricateInstructionPanel(
            heading: "Basic Gameplay",
            narrative: """
            • Swipe in any direction to move all tiles
            • Tiles with the same value merge when they collide
            • New tiles (1 Wan) appear after each move
            • Combine tiles to create higher values
            """,
            symbolName: "hand.draw.fill",
            accentChroma: CeramicPalette.neonCyan
        )
        elements.contentArrangement.addArrangedSubview(fundamentalsPanel)

        let progressionShowcase = fabricateTileProgressionShowcase()
        elements.contentArrangement.addArrangedSubview(progressionShowcase)

        let targetModePanel = fabricateInstructionPanel(
            heading: "Target Mode",
            narrative: """
            • 4×4 grid with 14 levels
            • Each level has a target tile to reach
            • Complete levels to unlock the next
            • Game ends when no moves remain
            """,
            symbolName: "target",
            accentChroma: CeramicPalette.jadeEmerald
        )
        elements.contentArrangement.addArrangedSubview(targetModePanel)

        let endlessModePanel = fabricateInstructionPanel(
            heading: "Endless Mode",
            narrative: """
            • 5×5 grid for more space
            • Score points by merging tiles
            • Higher merges = more points
            • Eliminating two Dragons doubles your score!
            • Progress is saved automatically
            """,
            symbolName: "infinity",
            accentChroma: CeramicPalette.imperialGold
        )
        elements.contentArrangement.addArrangedSubview(endlessModePanel)

        let scoringPanel = fabricateInstructionPanel(
            heading: "Scoring",
            narrative: """
            • 1 Wan + 1 Wan = 5 points
            • 2 Wan + 2 Wan = 10 points
            • Each level adds 5 points
            • Two Green Dragons = Score ×2!
            """,
            symbolName: "star.fill",
            accentChroma: CeramicPalette.sunsetCoral
        )
        elements.contentArrangement.addArrangedSubview(scoringPanel)

        let strategiesPanel = fabricateInstructionPanel(
            heading: "Tips & Strategies",
            narrative: """
            • Keep your highest tile in a corner
            • Build a chain of descending values
            • Plan several moves ahead
            • Don't spread tiles randomly
            • Save merges for bigger combos
            """,
            symbolName: "lightbulb.fill",
            accentChroma: CeramicPalette.auroraPurple
        )
        elements.contentArrangement.addArrangedSubview(strategiesPanel)
    }

    private func fabricateInstructionPanel(heading: String, narrative: String, symbolName: String, accentChroma: UIColor) -> UIView {
        let panel = UIView()
        panel.layer.cornerRadius = 16
        panel.translatesAutoresizingMaskIntoConstraints = false

        let glassBackdrop = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        glassBackdrop.layer.cornerRadius = 16
        glassBackdrop.clipsToBounds = true
        glassBackdrop.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(glassBackdrop)

        panel.layer.borderWidth = 1
        panel.layer.borderColor = accentChroma.withAlphaComponent(0.3).cgColor

        let symbolRegion = UIView()
        symbolRegion.backgroundColor = accentChroma.withAlphaComponent(0.3)
        symbolRegion.layer.cornerRadius = 18
        symbolRegion.translatesAutoresizingMaskIntoConstraints = false

        let symbolDisplay = UIImageView()
        if #available(iOS 13.0, *) {
            symbolDisplay.image = UIImage(systemName: symbolName)
        }
        symbolDisplay.tintColor = accentChroma
        symbolDisplay.contentMode = .scaleAspectFit
        symbolDisplay.translatesAutoresizingMaskIntoConstraints = false

        let headingCaption = UILabel()
        headingCaption.text = heading
        headingCaption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        headingCaption.textColor = CeramicPalette.silkWhite
        headingCaption.translatesAutoresizingMaskIntoConstraints = false

        let narrativeCaption = UILabel()
        narrativeCaption.text = narrative
        narrativeCaption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .regular
        )
        narrativeCaption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        narrativeCaption.numberOfLines = 0
        narrativeCaption.translatesAutoresizingMaskIntoConstraints = false

        panel.addSubview(symbolRegion)
        symbolRegion.addSubview(symbolDisplay)
        panel.addSubview(headingCaption)
        panel.addSubview(narrativeCaption)

        NSLayoutConstraint.activate([
            glassBackdrop.topAnchor.constraint(equalTo: panel.topAnchor),
            glassBackdrop.leadingAnchor.constraint(equalTo: panel.leadingAnchor),
            glassBackdrop.trailingAnchor.constraint(equalTo: panel.trailingAnchor),
            glassBackdrop.bottomAnchor.constraint(equalTo: panel.bottomAnchor),

            symbolRegion.topAnchor.constraint(equalTo: panel.topAnchor, constant: 16),
            symbolRegion.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 16),
            symbolRegion.widthAnchor.constraint(equalToConstant: 36),
            symbolRegion.heightAnchor.constraint(equalToConstant: 36),

            symbolDisplay.centerXAnchor.constraint(equalTo: symbolRegion.centerXAnchor),
            symbolDisplay.centerYAnchor.constraint(equalTo: symbolRegion.centerYAnchor),
            symbolDisplay.widthAnchor.constraint(equalToConstant: 18),
            symbolDisplay.heightAnchor.constraint(equalToConstant: 18),

            headingCaption.centerYAnchor.constraint(equalTo: symbolRegion.centerYAnchor),
            headingCaption.leadingAnchor.constraint(equalTo: symbolRegion.trailingAnchor, constant: 12),
            headingCaption.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -16),

            narrativeCaption.topAnchor.constraint(equalTo: symbolRegion.bottomAnchor, constant: 12),
            narrativeCaption.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 16),
            narrativeCaption.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -16),
            narrativeCaption.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -16)
        ])

        return panel
    }

    private func fabricateTileProgressionShowcase() -> UIView {
        let showcase = UIView()
        showcase.layer.cornerRadius = 16
        showcase.translatesAutoresizingMaskIntoConstraints = false

        let glassBackdrop = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        glassBackdrop.layer.cornerRadius = 16
        glassBackdrop.clipsToBounds = true
        glassBackdrop.translatesAutoresizingMaskIntoConstraints = false
        showcase.addSubview(glassBackdrop)

        showcase.layer.borderWidth = 1
        showcase.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor

        let headingCaption = UILabel()
        headingCaption.text = "Tile Progression"
        headingCaption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        headingCaption.textColor = CeramicPalette.silkWhite
        headingCaption.translatesAutoresizingMaskIntoConstraints = false

        let descriptionCaption = UILabel()
        descriptionCaption.text = "Merge tiles to progress through:"
        descriptionCaption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .regular
        )
        descriptionCaption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        descriptionCaption.translatesAutoresizingMaskIntoConstraints = false

        let tileGallery = UIStackView()
        tileGallery.axis = .horizontal
        tileGallery.spacing = 8
        tileGallery.distribution = .equalSpacing
        tileGallery.translatesAutoresizingMaskIntoConstraints = false

        let showcaseTileValues = [1, 3, 5, 9, 14, 16]
        showcaseTileValues.forEach { tileValue in
            let tileArtwork = UIImageView()
            tileArtwork.image = UIImage(named: MosaicConstants.tileAssetName(forValue: tileValue))
            tileArtwork.contentMode = .scaleAspectFit
            tileArtwork.translatesAutoresizingMaskIntoConstraints = false

            tileArtwork.widthAnchor.constraint(equalToConstant: 36).isActive = true
            tileArtwork.heightAnchor.constraint(equalToConstant: 48).isActive = true

            tileGallery.addArrangedSubview(tileArtwork)
        }

        let annotationCaption = UILabel()
        annotationCaption.text = "1-9 Wan → East, South, West, North → Red, White, Green Dragon"
        annotationCaption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 12),
            weight: .medium
        )
        annotationCaption.textColor = CeramicPalette.neonCyan.withAlphaComponent(0.8)
        annotationCaption.textAlignment = .center
        annotationCaption.numberOfLines = 0
        annotationCaption.translatesAutoresizingMaskIntoConstraints = false

        showcase.addSubview(headingCaption)
        showcase.addSubview(descriptionCaption)
        showcase.addSubview(tileGallery)
        showcase.addSubview(annotationCaption)

        NSLayoutConstraint.activate([
            glassBackdrop.topAnchor.constraint(equalTo: showcase.topAnchor),
            glassBackdrop.leadingAnchor.constraint(equalTo: showcase.leadingAnchor),
            glassBackdrop.trailingAnchor.constraint(equalTo: showcase.trailingAnchor),
            glassBackdrop.bottomAnchor.constraint(equalTo: showcase.bottomAnchor),

            headingCaption.topAnchor.constraint(equalTo: showcase.topAnchor, constant: 16),
            headingCaption.leadingAnchor.constraint(equalTo: showcase.leadingAnchor, constant: 16),

            descriptionCaption.topAnchor.constraint(equalTo: headingCaption.bottomAnchor, constant: 8),
            descriptionCaption.leadingAnchor.constraint(equalTo: showcase.leadingAnchor, constant: 16),

            tileGallery.topAnchor.constraint(equalTo: descriptionCaption.bottomAnchor, constant: 16),
            tileGallery.centerXAnchor.constraint(equalTo: showcase.centerXAnchor),

            annotationCaption.topAnchor.constraint(equalTo: tileGallery.bottomAnchor, constant: 12),
            annotationCaption.leadingAnchor.constraint(equalTo: showcase.leadingAnchor, constant: 16),
            annotationCaption.trailingAnchor.constraint(equalTo: showcase.trailingAnchor, constant: -16),
            annotationCaption.bottomAnchor.constraint(equalTo: showcase.bottomAnchor, constant: -16)
        ])

        return showcase
    }

    // MARK: - Interaction Handlers

    @objc private func retreatTriggerActivated() {
        dismiss(animated: true)
    }
}
