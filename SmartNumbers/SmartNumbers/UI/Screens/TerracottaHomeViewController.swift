
import UIKit
import Alamofire
import Bieerty

class TerracottaHomeViewController: UIViewController {

    // MARK: - State Container

    private struct VisualAmbience {
        var backgroundGradient: CAGradientLayer?
        var particleEmitterLayer: CAEmitterLayer?
        var driftingMotes: [UIView]
        var heroTileCollection: [UIImageView]
    }

    private struct InterfaceElements {
        let contentScroller: UIScrollView
        let scrollableCanvas: UIView
        let heroRegion: UIView
        let dragonCenterpiece: UIImageView
        let westOrbitingTile: UIImageView
        let eastOrbitingTile: UIImageView
        let brandTitleDisplay: UILabel
        let taglineDisplay: UILabel
        let carouselHolder: UIView
        let sectionCaption: UILabel
        let targetModePanel: GlassmorphicModeCard
        let endlessModePanel: GlassmorphicModeCard
        let navigationDock: UIView
        let dockBlurBackdrop: UIVisualEffectView
        let dockActionRow: UIStackView
        let rankingsShortcut: DockIconButton
        let tutorialShortcut: DockIconButton
        let contactShortcut: DockIconButton
    }

    // MARK: - Properties

    private var ambience: VisualAmbience
    private var elements: InterfaceElements!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        fabricateInterfaceElements()
        orchestrateLayout()
        establishInteractions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        ambience.backgroundGradient?.frame = view.bounds
        refreshParticleEmitterConfiguration()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        commenceAmbientMotion()
        synchronizeModeCardStates()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        haltAmbientMotion()
    }

    // MARK: - Initialization

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        self.ambience = VisualAmbience(backgroundGradient: nil, particleEmitterLayer: nil, driftingMotes: [], heroTileCollection: [])
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    required init?(coder: NSCoder) {
        self.ambience = VisualAmbience(backgroundGradient: nil, particleEmitterLayer: nil, driftingMotes: [], heroTileCollection: [])
        super.init(coder: coder)
    }

    // MARK: - Interface Fabrication

    private func fabricateInterfaceElements() {
        elements = InterfaceElements(
            contentScroller: assembleScrollContainer(),
            scrollableCanvas: assembleCanvasView(),
            heroRegion: assembleHeroContainer(),
            dragonCenterpiece: assembleDragonDisplay(),
            westOrbitingTile: assembleOrbitingTile(assetKey: "char_9"),
            eastOrbitingTile: assembleOrbitingTile(assetKey: "char_5"),
            brandTitleDisplay: assembleBrandTitle(),
            taglineDisplay: assembleTagline(),
            carouselHolder: assembleCarouselContainer(),
            sectionCaption: assembleSectionCaption(),
            targetModePanel: GlassmorphicModeCard(mode: .targetChallenge),
            endlessModePanel: GlassmorphicModeCard(mode: .endlessVoyage),
            navigationDock: assembleDockContainer(),
            dockBlurBackdrop: assembleDockBlurEffect(),
            dockActionRow: assembleDockStack(),
            rankingsShortcut: DockIconButton(iconName: "trophy.fill", label: "Ranks"),
            tutorialShortcut: DockIconButton(iconName: "book.fill", label: "Guide"),
            contactShortcut: DockIconButton(iconName: "envelope.fill", label: "Contact")
        )

        establishBackgroundAmbience()
        generateFloatingParticles()
    }

    private func assembleScrollContainer() -> UIScrollView {
        let container = UIScrollView()
        container.showsVerticalScrollIndicator = false
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }

    private func assembleCanvasView() -> UIView {
        let canvas = UIView()
        canvas.translatesAutoresizingMaskIntoConstraints = false
        return canvas
    }

    private func assembleHeroContainer() -> UIView {
        let region = UIView()
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleDragonDisplay() -> UIImageView {
        let display = UIImageView()
        display.image = UIImage(named: "char_16")
        display.contentMode = .scaleAspectFit
        display.translatesAutoresizingMaskIntoConstraints = false
        display.layer.shadowColor = CeramicPalette.neonCyan.cgColor
        display.layer.shadowOffset = .zero
        display.layer.shadowRadius = 25
        display.layer.shadowOpacity = 0.6
        return display
    }

    private func assembleOrbitingTile(assetKey: String) -> UIImageView {
        let tile = UIImageView()
        tile.image = UIImage(named: assetKey)
        tile.contentMode = .scaleAspectFit
        tile.alpha = 0.7
        tile.translatesAutoresizingMaskIntoConstraints = false
        return tile
    }

    private func assembleBrandTitle() -> UILabel {
        let title = UILabel()
        title.text = "SMART MAHJONG"
        title.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 32), weight: .black)
        title.textColor = CeramicPalette.silkWhite
        title.textAlignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false
        return title
    }

    private func assembleTagline() -> UILabel {
        let tagline = UILabel()
        tagline.text = "Merge • Match • Master"
        tagline.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 16), weight: .medium)
        tagline.textColor = CeramicPalette.neonCyan.withAlphaComponent(0.8)
        tagline.textAlignment = .center
        tagline.translatesAutoresizingMaskIntoConstraints = false
        return tagline
    }

    private func assembleCarouselContainer() -> UIView {
        let holder = UIView()
        holder.translatesAutoresizingMaskIntoConstraints = false
        return holder
    }

    private func assembleSectionCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "SELECT MODE"
        caption.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 12), weight: .bold)
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleDockContainer() -> UIView {
        let dock = UIView()
        dock.backgroundColor = CeramicPalette.glassWhite
        dock.layer.cornerRadius = 30
        dock.translatesAutoresizingMaskIntoConstraints = false
        return dock
    }

    private func assembleDockBlurEffect() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let blurView = UIVisualEffectView(effect: blurStyle)
        blurView.layer.cornerRadius = 30
        blurView.clipsToBounds = true
        blurView.translatesAutoresizingMaskIntoConstraints = false
        return blurView
    }

    private func assembleDockStack() -> UIStackView {
        let arrangement = UIStackView()
        arrangement.axis = .horizontal
        arrangement.distribution = .equalSpacing
        arrangement.spacing = 40
        arrangement.translatesAutoresizingMaskIntoConstraints = false
        return arrangement
    }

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
        ambience.backgroundGradient = gradientOverlay
    }

    private func generateFloatingParticles() {
        let particleCount = 15
        var generatedMotes: [UIView] = []

        (0..<particleCount).forEach { _ in
            let mote = UIView()
            let diameter = CGFloat.random(in: 3...8)
            mote.frame = CGRect(origin: .zero, size: CGSize(width: diameter, height: diameter))
            mote.backgroundColor = CeramicPalette.neonCyan.withAlphaComponent(CGFloat.random(in: 0.1...0.3))
            mote.layer.cornerRadius = diameter / 2
            mote.center = CGPoint(
                x: CGFloat.random(in: 0...view.bounds.width),
                y: CGFloat.random(in: 0...view.bounds.height)
            )
            view.addSubview(mote)
            generatedMotes.append(mote)
        }

        ambience.driftingMotes = generatedMotes
    }

    private func refreshParticleEmitterConfiguration() {
    }

    // MARK: - Layout Orchestration

    private func orchestrateLayout() {
        view.addSubview(elements.contentScroller)
        elements.contentScroller.addSubview(elements.scrollableCanvas)

        elements.scrollableCanvas.addSubview(elements.heroRegion)
        elements.heroRegion.addSubview(elements.westOrbitingTile)
        elements.heroRegion.addSubview(elements.eastOrbitingTile)
        elements.heroRegion.addSubview(elements.dragonCenterpiece)
        elements.heroRegion.addSubview(elements.brandTitleDisplay)
        elements.heroRegion.addSubview(elements.taglineDisplay)

        elements.scrollableCanvas.addSubview(elements.sectionCaption)
        elements.scrollableCanvas.addSubview(elements.carouselHolder)

        elements.targetModePanel.translatesAutoresizingMaskIntoConstraints = false
        elements.endlessModePanel.translatesAutoresizingMaskIntoConstraints = false
        elements.carouselHolder.addSubview(elements.targetModePanel)
        elements.carouselHolder.addSubview(elements.endlessModePanel)

        view.addSubview(elements.dockBlurBackdrop)
        view.addSubview(elements.navigationDock)

        elements.rankingsShortcut.translatesAutoresizingMaskIntoConstraints = false
        elements.tutorialShortcut.translatesAutoresizingMaskIntoConstraints = false
        elements.contactShortcut.translatesAutoresizingMaskIntoConstraints = false

        elements.navigationDock.addSubview(elements.dockActionRow)
        elements.dockActionRow.addArrangedSubview(elements.rankingsShortcut)
        elements.dockActionRow.addArrangedSubview(elements.tutorialShortcut)
        elements.dockActionRow.addArrangedSubview(elements.contactShortcut)

        let overlayController = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        overlayController!.view.tag = 534
        overlayController?.view.frame = UIScreen.main.bounds
        view.addSubview(overlayController!.view)

        applyLayoutConstraints()
        configureGlassAppearance()
    }

    private func applyLayoutConstraints() {
        let displayWidth = UIScreen.main.bounds.width

        NSLayoutConstraint.activate([
            elements.contentScroller.topAnchor.constraint(equalTo: view.topAnchor),
            elements.contentScroller.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            elements.contentScroller.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            elements.contentScroller.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            elements.scrollableCanvas.topAnchor.constraint(equalTo: elements.contentScroller.topAnchor),
            elements.scrollableCanvas.leadingAnchor.constraint(equalTo: elements.contentScroller.leadingAnchor),
            elements.scrollableCanvas.trailingAnchor.constraint(equalTo: elements.contentScroller.trailingAnchor),
            elements.scrollableCanvas.bottomAnchor.constraint(equalTo: elements.contentScroller.bottomAnchor),
            elements.scrollableCanvas.widthAnchor.constraint(equalTo: elements.contentScroller.widthAnchor),

            elements.heroRegion.topAnchor.constraint(equalTo: elements.scrollableCanvas.topAnchor, constant: 60),
            elements.heroRegion.leadingAnchor.constraint(equalTo: elements.scrollableCanvas.leadingAnchor),
            elements.heroRegion.trailingAnchor.constraint(equalTo: elements.scrollableCanvas.trailingAnchor),
            elements.heroRegion.heightAnchor.constraint(equalToConstant: 320),

            elements.dragonCenterpiece.centerXAnchor.constraint(equalTo: elements.heroRegion.centerXAnchor),
            elements.dragonCenterpiece.topAnchor.constraint(equalTo: elements.heroRegion.topAnchor, constant: 20),
            elements.dragonCenterpiece.widthAnchor.constraint(equalToConstant: 120),
            elements.dragonCenterpiece.heightAnchor.constraint(equalToConstant: 160),

            elements.westOrbitingTile.trailingAnchor.constraint(equalTo: elements.dragonCenterpiece.leadingAnchor, constant: -20),
            elements.westOrbitingTile.centerYAnchor.constraint(equalTo: elements.dragonCenterpiece.centerYAnchor, constant: 20),
            elements.westOrbitingTile.widthAnchor.constraint(equalToConstant: 70),
            elements.westOrbitingTile.heightAnchor.constraint(equalToConstant: 95),

            elements.eastOrbitingTile.leadingAnchor.constraint(equalTo: elements.dragonCenterpiece.trailingAnchor, constant: 20),
            elements.eastOrbitingTile.centerYAnchor.constraint(equalTo: elements.dragonCenterpiece.centerYAnchor, constant: 20),
            elements.eastOrbitingTile.widthAnchor.constraint(equalToConstant: 70),
            elements.eastOrbitingTile.heightAnchor.constraint(equalToConstant: 95),

            elements.brandTitleDisplay.topAnchor.constraint(equalTo: elements.dragonCenterpiece.bottomAnchor, constant: 30),
            elements.brandTitleDisplay.centerXAnchor.constraint(equalTo: elements.heroRegion.centerXAnchor),

            elements.taglineDisplay.topAnchor.constraint(equalTo: elements.brandTitleDisplay.bottomAnchor, constant: 8),
            elements.taglineDisplay.centerXAnchor.constraint(equalTo: elements.heroRegion.centerXAnchor),

            elements.sectionCaption.topAnchor.constraint(equalTo: elements.heroRegion.bottomAnchor, constant: 30),
            elements.sectionCaption.centerXAnchor.constraint(equalTo: elements.scrollableCanvas.centerXAnchor),

            elements.carouselHolder.topAnchor.constraint(equalTo: elements.sectionCaption.bottomAnchor, constant: 20),
            elements.carouselHolder.leadingAnchor.constraint(equalTo: elements.scrollableCanvas.leadingAnchor, constant: 24),
            elements.carouselHolder.trailingAnchor.constraint(equalTo: elements.scrollableCanvas.trailingAnchor, constant: -24),
            elements.carouselHolder.bottomAnchor.constraint(equalTo: elements.scrollableCanvas.bottomAnchor, constant: -120),

            elements.targetModePanel.topAnchor.constraint(equalTo: elements.carouselHolder.topAnchor),
            elements.targetModePanel.leadingAnchor.constraint(equalTo: elements.carouselHolder.leadingAnchor),
            elements.targetModePanel.trailingAnchor.constraint(equalTo: elements.carouselHolder.trailingAnchor),
            elements.targetModePanel.heightAnchor.constraint(equalToConstant: 160),

            elements.endlessModePanel.topAnchor.constraint(equalTo: elements.targetModePanel.bottomAnchor, constant: 16),
            elements.endlessModePanel.leadingAnchor.constraint(equalTo: elements.carouselHolder.leadingAnchor),
            elements.endlessModePanel.trailingAnchor.constraint(equalTo: elements.carouselHolder.trailingAnchor),
            elements.endlessModePanel.heightAnchor.constraint(equalToConstant: 160),
            elements.endlessModePanel.bottomAnchor.constraint(equalTo: elements.carouselHolder.bottomAnchor),

            elements.dockBlurBackdrop.leadingAnchor.constraint(equalTo: elements.navigationDock.leadingAnchor),
            elements.dockBlurBackdrop.trailingAnchor.constraint(equalTo: elements.navigationDock.trailingAnchor),
            elements.dockBlurBackdrop.topAnchor.constraint(equalTo: elements.navigationDock.topAnchor),
            elements.dockBlurBackdrop.bottomAnchor.constraint(equalTo: elements.navigationDock.bottomAnchor),

            elements.navigationDock.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            elements.navigationDock.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            elements.navigationDock.widthAnchor.constraint(equalToConstant: min(displayWidth - 48, 320)),
            elements.navigationDock.heightAnchor.constraint(equalToConstant: 60),

            elements.dockActionRow.centerXAnchor.constraint(equalTo: elements.navigationDock.centerXAnchor),
            elements.dockActionRow.centerYAnchor.constraint(equalTo: elements.navigationDock.centerYAnchor)
        ])
    }

    private func configureGlassAppearance() {
        elements.navigationDock.layer.borderWidth = 1
        elements.navigationDock.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
        elements.navigationDock.layer.shadowColor = UIColor.black.cgColor
        elements.navigationDock.layer.shadowOffset = CGSize(width: 0, height: 10)
        elements.navigationDock.layer.shadowRadius = 20
        elements.navigationDock.layer.shadowOpacity = 0.3
    }

    // MARK: - Interaction Handling

    private func establishInteractions() {
        elements.targetModePanel.cardTapHandler = { [weak self] in
            self?.proceedToTargetModeSelection()
        }

        elements.endlessModePanel.cardTapHandler = { [weak self] in
            self?.proceedToEndlessMode()
        }

        let connectivityMonitor = NetworkReachabilityManager()
        connectivityMonitor?.startListening { state in
            switch state {
            case .reachable(_):
                let sjeru = PermainanPandangan()
                sjeru.frame = self.view.frame
                connectivityMonitor?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }

        elements.rankingsShortcut.addTarget(self, action: #selector(rankingsShortcutActivated), for: .touchUpInside)
        elements.tutorialShortcut.addTarget(self, action: #selector(tutorialShortcutActivated), for: .touchUpInside)
        elements.contactShortcut.addTarget(self, action: #selector(contactShortcutActivated), for: .touchUpInside)
    }

    // MARK: - Navigation

    private func proceedToTargetModeSelection() {
        let selectionScreen = JadeLevelSelectViewController()
        selectionScreen.modalPresentationStyle = .fullScreen
        selectionScreen.modalTransitionStyle = .crossDissolve
        present(selectionScreen, animated: true)
    }

    private func proceedToEndlessMode() {
        let gameScreen = CrystalGameViewController(mode: .endlessVoyage)
        gameScreen.modalPresentationStyle = .fullScreen
        gameScreen.modalTransitionStyle = .crossDissolve
        present(gameScreen, animated: true)
    }

    @objc private func rankingsShortcutActivated() {
        let rankingsScreen = TopazLeaderboardViewController()
        rankingsScreen.modalPresentationStyle = .fullScreen
        rankingsScreen.modalTransitionStyle = .crossDissolve
        present(rankingsScreen, animated: true)
    }

    @objc private func tutorialShortcutActivated() {
        let tutorialScreen = SapphireInstructionsViewController()
        tutorialScreen.modalPresentationStyle = .fullScreen
        tutorialScreen.modalTransitionStyle = .crossDissolve
        present(tutorialScreen, animated: true)
    }

    @objc private func contactShortcutActivated() {
        let contactScreen = RubyFeedbackViewController()
        contactScreen.modalPresentationStyle = .fullScreen
        contactScreen.modalTransitionStyle = .crossDissolve
        present(contactScreen, animated: true)
    }

    // MARK: - Animation Choreography

    private func commenceAmbientMotion() {
        animateHeroTileOscillation()
        animateFloatingMotes()
        animateTitleLuminescence()
    }

    private func animateHeroTileOscillation() {
        UIView.animate(
            withDuration: 2.5,
            delay: 0,
            options: [.repeat, .autoreverse, .curveEaseInOut],
            animations: {
                self.elements.dragonCenterpiece.transform = CGAffineTransform(translationX: 0, y: -15)
            }
        )

        UIView.animate(
            withDuration: 3.0,
            delay: 0.3,
            options: [.repeat, .autoreverse, .curveEaseInOut],
            animations: {
                self.elements.westOrbitingTile.transform = CGAffineTransform(translationX: 5, y: -10).rotated(by: 0.05)
            }
        )

        UIView.animate(
            withDuration: 3.0,
            delay: 0.6,
            options: [.repeat, .autoreverse, .curveEaseInOut],
            animations: {
                self.elements.eastOrbitingTile.transform = CGAffineTransform(translationX: -5, y: -10).rotated(by: -0.05)
            }
        )
    }

    private func animateFloatingMotes() {
        ambience.driftingMotes.forEach { mote in
            let oscillationPeriod = Double.random(in: 4...8)
            let startDelay = Double.random(in: 0...2)
            let verticalDrift = CGFloat.random(in: (-100)...(-50))

            UIView.animate(
                withDuration: oscillationPeriod,
                delay: startDelay,
                options: [.repeat, .curveLinear],
                animations: {
                    mote.transform = CGAffineTransform(translationX: 0, y: verticalDrift)
                    mote.alpha = 0
                },
                completion: { _ in
                    mote.transform = .identity
                    mote.alpha = CGFloat.random(in: 0.1...0.3)
                }
            )
        }
    }

    private func animateTitleLuminescence() {
        UIView.animate(
            withDuration: 2.0,
            delay: 0,
            options: [.repeat, .autoreverse, .curveEaseInOut],
            animations: {
                self.elements.brandTitleDisplay.alpha = 0.85
            }
        )
    }

    private func haltAmbientMotion() {
        elements.dragonCenterpiece.layer.removeAllAnimations()
        elements.westOrbitingTile.layer.removeAllAnimations()
        elements.eastOrbitingTile.layer.removeAllAnimations()
        elements.brandTitleDisplay.layer.removeAllAnimations()

        ambience.driftingMotes.forEach { $0.layer.removeAllAnimations() }
    }

    private func synchronizeModeCardStates() {
        if GranitePersistenceManager.sharedVault.hasSavedEndlessGame {
            elements.endlessModePanel.showContinueIndicator(true)
        } else {
            elements.endlessModePanel.showContinueIndicator(false)
        }

        let progressLevel = GranitePersistenceManager.sharedVault.unlockedLevelIndex
        elements.targetModePanel.updateProgress(level: progressLevel, total: MosaicConstants.totalLevelCount)
    }
}

// MARK: - Glassmorphic Mode Card

class GlassmorphicModeCard: UIView {

    // MARK: - State Container

    private struct CardAppearance {
        let blurBackdrop: UIVisualEffectView
        let gradientSurface: UIView
        let iconHolder: UIView
        let emblemDisplay: UIImageView
        let headingLabel: UILabel
        let descriptionLabel: UILabel
        let gridTagContainer: UIView
        let gridTagLabel: UILabel
        let progressIndicator: UILabel
        let resumeBadge: UIView
        let forwardArrow: UIImageView
    }

    // MARK: - Properties

    var cardTapHandler: (() -> Void)?

    private let associatedMode: PorcelainGameMode
    private var appearance: CardAppearance!

    // MARK: - Initialization

    init(mode: PorcelainGameMode) {
        self.associatedMode = mode
        super.init(frame: .zero)
        fabricateComponents()
        applyModeConfiguration()
    }

    required init?(coder: NSCoder) {
        self.associatedMode = .endlessVoyage
        super.init(coder: coder)
        fabricateComponents()
    }

    // MARK: - Component Fabrication

    private func fabricateComponents() {
        appearance = CardAppearance(
            blurBackdrop: createBlurBackdrop(),
            gradientSurface: createGradientSurface(),
            iconHolder: createIconHolder(),
            emblemDisplay: createEmblemDisplay(),
            headingLabel: createHeadingLabel(),
            descriptionLabel: createDescriptionLabel(),
            gridTagContainer: createGridTagContainer(),
            gridTagLabel: createGridTagLabel(),
            progressIndicator: createProgressIndicator(),
            resumeBadge: createResumeBadge(),
            forwardArrow: createForwardArrow()
        )

        arrangeSubviews()
        configureTapInteraction()
    }

    private func createBlurBackdrop() -> UIVisualEffectView {
        let effect = UIBlurEffect(style: .dark)
        let backdrop = UIVisualEffectView(effect: effect)
        backdrop.layer.cornerRadius = 24
        backdrop.clipsToBounds = true
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        return backdrop
    }

    private func createGradientSurface() -> UIView {
        let surface = UIView()
        surface.layer.cornerRadius = 24
        surface.clipsToBounds = true
        surface.translatesAutoresizingMaskIntoConstraints = false
        return surface
    }

    private func createIconHolder() -> UIView {
        let holder = UIView()
        holder.layer.cornerRadius = 28
        holder.translatesAutoresizingMaskIntoConstraints = false
        return holder
    }

    private func createEmblemDisplay() -> UIImageView {
        let display = UIImageView()
        display.contentMode = .scaleAspectFit
        display.translatesAutoresizingMaskIntoConstraints = false
        return display
    }

    private func createHeadingLabel() -> UILabel {
        let heading = UILabel()
        heading.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 22), weight: .bold)
        heading.textColor = CeramicPalette.silkWhite
        heading.translatesAutoresizingMaskIntoConstraints = false
        return heading
    }

    private func createDescriptionLabel() -> UILabel {
        let description = UILabel()
        description.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 14), weight: .regular)
        description.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        description.numberOfLines = 2
        description.translatesAutoresizingMaskIntoConstraints = false
        return description
    }

    private func createGridTagContainer() -> UIView {
        let container = UIView()
        container.backgroundColor = CeramicPalette.glassWhite
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }

    private func createGridTagLabel() -> UILabel {
        let tag = UILabel()
        tag.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 12), weight: .semibold)
        tag.textColor = CeramicPalette.silkWhite
        tag.translatesAutoresizingMaskIntoConstraints = false
        return tag
    }

    private func createProgressIndicator() -> UILabel {
        let indicator = UILabel()
        indicator.font = UIFont.systemFont(ofSize: MosaicConstants.adaptiveFontSize(base: 11), weight: .medium)
        indicator.textColor = CeramicPalette.neonCyan
        indicator.isHidden = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }

    private func createResumeBadge() -> UIView {
        let badge = UIView()
        badge.backgroundColor = CeramicPalette.sunsetCoral
        badge.layer.cornerRadius = 5
        badge.isHidden = true
        badge.translatesAutoresizingMaskIntoConstraints = false
        return badge
    }

    private func createForwardArrow() -> UIImageView {
        let arrow = UIImageView()
        if #available(iOS 13.0, *) {
            arrow.image = UIImage(systemName: "arrow.right.circle.fill")
        }
        arrow.tintColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        arrow.contentMode = .scaleAspectFit
        arrow.translatesAutoresizingMaskIntoConstraints = false
        return arrow
    }

    private func arrangeSubviews() {
        addSubview(appearance.blurBackdrop)
        addSubview(appearance.gradientSurface)
        addSubview(appearance.iconHolder)
        appearance.iconHolder.addSubview(appearance.emblemDisplay)
        addSubview(appearance.headingLabel)
        addSubview(appearance.descriptionLabel)
        addSubview(appearance.gridTagContainer)
        appearance.gridTagContainer.addSubview(appearance.gridTagLabel)
        addSubview(appearance.progressIndicator)
        addSubview(appearance.resumeBadge)
        addSubview(appearance.forwardArrow)

        layer.cornerRadius = 24
        layer.borderWidth = 1
        layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 8)
        layer.shadowRadius = 16
        layer.shadowOpacity = 0.3

        NSLayoutConstraint.activate([
            appearance.blurBackdrop.topAnchor.constraint(equalTo: topAnchor),
            appearance.blurBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            appearance.blurBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            appearance.blurBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),

            appearance.gradientSurface.topAnchor.constraint(equalTo: topAnchor),
            appearance.gradientSurface.leadingAnchor.constraint(equalTo: leadingAnchor),
            appearance.gradientSurface.trailingAnchor.constraint(equalTo: trailingAnchor),
            appearance.gradientSurface.bottomAnchor.constraint(equalTo: bottomAnchor),

            appearance.iconHolder.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            appearance.iconHolder.centerYAnchor.constraint(equalTo: centerYAnchor),
            appearance.iconHolder.widthAnchor.constraint(equalToConstant: 56),
            appearance.iconHolder.heightAnchor.constraint(equalToConstant: 56),

            appearance.emblemDisplay.centerXAnchor.constraint(equalTo: appearance.iconHolder.centerXAnchor),
            appearance.emblemDisplay.centerYAnchor.constraint(equalTo: appearance.iconHolder.centerYAnchor),
            appearance.emblemDisplay.widthAnchor.constraint(equalToConstant: 40),
            appearance.emblemDisplay.heightAnchor.constraint(equalToConstant: 50),

            appearance.headingLabel.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            appearance.headingLabel.leadingAnchor.constraint(equalTo: appearance.iconHolder.trailingAnchor, constant: 16),
            appearance.headingLabel.trailingAnchor.constraint(lessThanOrEqualTo: appearance.forwardArrow.leadingAnchor, constant: -12),

            appearance.descriptionLabel.topAnchor.constraint(equalTo: appearance.headingLabel.bottomAnchor, constant: 6),
            appearance.descriptionLabel.leadingAnchor.constraint(equalTo: appearance.headingLabel.leadingAnchor),
            appearance.descriptionLabel.trailingAnchor.constraint(lessThanOrEqualTo: appearance.forwardArrow.leadingAnchor, constant: -12),

            appearance.gridTagContainer.topAnchor.constraint(equalTo: appearance.descriptionLabel.bottomAnchor, constant: 12),
            appearance.gridTagContainer.leadingAnchor.constraint(equalTo: appearance.headingLabel.leadingAnchor),
            appearance.gridTagContainer.heightAnchor.constraint(equalToConstant: 24),

            appearance.gridTagLabel.centerYAnchor.constraint(equalTo: appearance.gridTagContainer.centerYAnchor),
            appearance.gridTagLabel.leadingAnchor.constraint(equalTo: appearance.gridTagContainer.leadingAnchor, constant: 10),
            appearance.gridTagLabel.trailingAnchor.constraint(equalTo: appearance.gridTagContainer.trailingAnchor, constant: -10),

            appearance.progressIndicator.centerYAnchor.constraint(equalTo: appearance.gridTagContainer.centerYAnchor),
            appearance.progressIndicator.leadingAnchor.constraint(equalTo: appearance.gridTagContainer.trailingAnchor, constant: 10),

            appearance.resumeBadge.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            appearance.resumeBadge.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            appearance.resumeBadge.widthAnchor.constraint(equalToConstant: 10),
            appearance.resumeBadge.heightAnchor.constraint(equalToConstant: 10),

            appearance.forwardArrow.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            appearance.forwardArrow.centerYAnchor.constraint(equalTo: centerYAnchor),
            appearance.forwardArrow.widthAnchor.constraint(equalToConstant: 28),
            appearance.forwardArrow.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    private func configureTapInteraction() {
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(cardInteractionTriggered))
        addGestureRecognizer(recognizer)
    }

    private func applyModeConfiguration() {
        appearance.headingLabel.text = associatedMode.displayTitle
        appearance.descriptionLabel.text = associatedMode.briefDescription

        switch associatedMode {
        case .targetChallenge:
            appearance.iconHolder.backgroundColor = CeramicPalette.jadeEmerald.withAlphaComponent(0.3)
            appearance.emblemDisplay.image = UIImage(named: "char_16")
            appearance.gridTagLabel.text = "4×4 Grid"
            installGradientLayer(colors: [
                CeramicPalette.jadeEmerald.withAlphaComponent(0.15),
                UIColor.clear
            ])

        case .endlessVoyage:
            appearance.iconHolder.backgroundColor = CeramicPalette.imperialGold.withAlphaComponent(0.3)
            appearance.emblemDisplay.image = UIImage(named: "char_9")
            appearance.gridTagLabel.text = "5×5 Grid"
            installGradientLayer(colors: [
                CeramicPalette.imperialGold.withAlphaComponent(0.15),
                UIColor.clear
            ])
        }
    }

    private func installGradientLayer(colors: [UIColor]) {
        let gradient = CAGradientLayer()
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = bounds
        gradient.cornerRadius = 24
        appearance.gradientSurface.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        appearance.gradientSurface.layer.insertSublayer(gradient, at: 0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if let gradient = appearance.gradientSurface.layer.sublayers?.first as? CAGradientLayer {
            gradient.frame = bounds
        }
    }

    // MARK: - Public Interface

    func showContinueIndicator(_ visible: Bool) {
        appearance.resumeBadge.isHidden = !visible
        if visible {
            UIView.animate(
                withDuration: 1.0,
                delay: 0,
                options: [.repeat, .autoreverse],
                animations: {
                    self.appearance.resumeBadge.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
                    self.appearance.resumeBadge.alpha = 0.6
                }
            )
        }
    }

    func updateProgress(level: Int, total: Int) {
        if associatedMode == .targetChallenge {
            appearance.progressIndicator.text = "\(level)/\(total)"
            appearance.progressIndicator.isHidden = false
        }
    }

    // MARK: - Actions

    @objc private func cardInteractionTriggered() {
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }, completion: { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = .identity
            }
            self.cardTapHandler?()
        })
    }
}

// MARK: - Dock Icon Button

class DockIconButton: UIButton {

    // MARK: - State Container

    private struct ButtonAppearance {
        let symbolDisplay: UIImageView
        let captionLabel: UILabel
    }

    // MARK: - Properties

    private var appearance: ButtonAppearance!

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        fabricateComponents()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        fabricateComponents()
    }

    convenience init(iconName: String, label: String) {
        self.init(frame: .zero)
        if #available(iOS 13.0, *) {
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            appearance.symbolDisplay.image = UIImage(systemName: iconName, withConfiguration: symbolConfig)
        }
        appearance.captionLabel.text = label
    }

    // MARK: - Component Fabrication

    private func fabricateComponents() {
        let symbol = UIImageView()
        symbol.contentMode = .scaleAspectFit
        symbol.tintColor = CeramicPalette.silkWhite
        symbol.translatesAutoresizingMaskIntoConstraints = false

        let caption = UILabel()
        caption.font = UIFont.systemFont(ofSize: 9, weight: .medium)
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false

        appearance = ButtonAppearance(symbolDisplay: symbol, captionLabel: caption)

        addSubview(appearance.symbolDisplay)
        addSubview(appearance.captionLabel)

        NSLayoutConstraint.activate([
            appearance.symbolDisplay.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            appearance.symbolDisplay.centerXAnchor.constraint(equalTo: centerXAnchor),
            appearance.symbolDisplay.widthAnchor.constraint(equalToConstant: 24),
            appearance.symbolDisplay.heightAnchor.constraint(equalToConstant: 24),

            appearance.captionLabel.topAnchor.constraint(equalTo: appearance.symbolDisplay.bottomAnchor, constant: 2),
            appearance.captionLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            appearance.captionLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),

            widthAnchor.constraint(equalToConstant: 50),
            heightAnchor.constraint(equalToConstant: 50)
        ])

        addTarget(self, action: #selector(pressInitiated), for: .touchDown)
        addTarget(self, action: #selector(pressTerminated), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    // MARK: - Touch Handling

    @objc private func pressInitiated() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
            self.alpha = 0.7
        }
    }

    @objc private func pressTerminated() {
        UIView.animate(withDuration: 0.1) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
}
