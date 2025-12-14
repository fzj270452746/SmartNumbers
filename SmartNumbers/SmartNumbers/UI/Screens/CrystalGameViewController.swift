//
//  CrystalGameViewController.swift
//  SmartNumbers
//
//  Main game screen for both Target and Endless modes
//

import UIKit

/// Main game view controller for both game modes
class CrystalGameViewController: UIViewController {

    // MARK: - Session Tracking Container

    private struct SessionMetrics {
        var moveTally: Int
        var sessionOrigin: Date?
        var layoutFinalized: Bool
    }

    // MARK: - Visual Ambience Container

    private struct AmbientVisuals {
        var gradientBackdrop: CAGradientLayer?
        var radianceCorners: [CAGradientLayer]
        var driftingMotes: [UIView]
    }

    // MARK: - Interface Elements Container

    private struct InterfaceElements {
        let headerGlassPane: UIVisualEffectView
        let headerRegion: UIView
        let retreatTrigger: ModernCloseButton
        let modeCaption: UILabel
        let renewTrigger: ModernIconButton
        let tallyPanelRegion: UIView
        let tallyPanelGlass: UIVisualEffectView
        let accumulatedTallyDisplay: UILabel
        let tallyDescriptor: UILabel
        let amplificationIndicator: UILabel
        let objectivePanelRegion: UIView
        let objectivePanelGlass: UIVisualEffectView
        let objectiveArtwork: UIImageView
        let objectiveDescriptor: UILabel
        let gameCanvas: MarbleBoardView
        let guidanceCaption: UILabel
    }

    // MARK: - Properties

    private let operatingMode: PorcelainGameMode
    private let challengeStage: Int
    private var orchestrator: SerpentineGameEngine!
    private var metrics: SessionMetrics
    private var ambience: AmbientVisuals
    private var elements: InterfaceElements!

    // MARK: - Computed Accessors

    private var currentMoveCount: Int {
        get { metrics.moveTally }
        set { metrics.moveTally = newValue }
    }

    private var sessionStartTimestamp: Date? {
        get { metrics.sessionOrigin }
        set { metrics.sessionOrigin = newValue }
    }

    private var hasCompletedInitialLayout: Bool {
        get { metrics.layoutFinalized }
        set { metrics.layoutFinalized = newValue }
    }

    private var backgroundGradient: CAGradientLayer? {
        get { ambience.gradientBackdrop }
        set { ambience.gradientBackdrop = newValue }
    }

    private var cornerRadianceLayers: [CAGradientLayer] {
        get { ambience.radianceCorners }
        set { ambience.radianceCorners = newValue }
    }

    private var floatingParticleViews: [UIView] {
        get { ambience.driftingMotes }
        set { ambience.driftingMotes = newValue }
    }

    // MARK: - Initialization

    init(mode: PorcelainGameMode, targetLevel: Int = 1) {
        self.operatingMode = mode
        self.challengeStage = targetLevel
        self.metrics = SessionMetrics(moveTally: 0, sessionOrigin: nil, layoutFinalized: false)
        self.ambience = AmbientVisuals(gradientBackdrop: nil, radianceCorners: [], driftingMotes: [])
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.operatingMode = .endlessVoyage
        self.challengeStage = 1
        self.metrics = SessionMetrics(moveTally: 0, sessionOrigin: nil, layoutFinalized: false)
        self.ambience = AmbientVisuals(gradientBackdrop: nil, radianceCorners: [], driftingMotes: [])
        super.init(coder: coder)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        fabricateInterfaceElements()
        orchestrateGameSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
        recalibrateCornerRadiance()
        executeInitialLayoutIfNeeded()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        activateParticleMotion()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        preserveSessionIfApplicable()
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
            modeCaption: assembleModeCaption(),
            renewTrigger: assembleRenewTrigger(),
            tallyPanelRegion: assembleTallyPanelRegion(),
            tallyPanelGlass: assembleTallyPanelGlass(),
            accumulatedTallyDisplay: assembleAccumulatedTallyDisplay(),
            tallyDescriptor: assembleTallyDescriptor(),
            amplificationIndicator: assembleAmplificationIndicator(),
            objectivePanelRegion: assembleObjectivePanelRegion(),
            objectivePanelGlass: assembleObjectivePanelGlass(),
            objectiveArtwork: assembleObjectiveArtwork(),
            objectiveDescriptor: assembleObjectiveDescriptor(),
            gameCanvas: assembleGameCanvas(),
            guidanceCaption: assembleGuidanceCaption()
        )

        establishBackgroundAmbience()
        generateCornerRadiance()
        disperseFloatingMotes()
        arrangeInterfaceHierarchy()
        wireInteractionHandlers()
        configureForOperatingMode()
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

    private func assembleModeCaption() -> UILabel {
        let caption = UILabel()
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        caption.textColor = CeramicPalette.silkWhite
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleRenewTrigger() -> ModernIconButton {
        let trigger = ModernIconButton(iconName: "arrow.counterclockwise", accentColor: CeramicPalette.neonCyan)
        trigger.translatesAutoresizingMaskIntoConstraints = false
        return trigger
    }

    private func assembleTallyPanelRegion() -> UIView {
        let region = UIView()
        region.layer.cornerRadius = 16
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleTallyPanelGlass() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let glassPane = UIVisualEffectView(effect: blurStyle)
        glassPane.layer.cornerRadius = 16
        glassPane.clipsToBounds = true
        glassPane.translatesAutoresizingMaskIntoConstraints = false
        return glassPane
    }

    private func assembleAccumulatedTallyDisplay() -> UILabel {
        let display = UILabel()
        display.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 32),
            weight: .heavy
        )
        display.textColor = CeramicPalette.neonCyan
        display.textAlignment = .center
        display.text = "0"
        display.translatesAutoresizingMaskIntoConstraints = false
        return display
    }

    private func assembleTallyDescriptor() -> UILabel {
        let descriptor = UILabel()
        descriptor.text = "SCORE"
        descriptor.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 11),
            weight: .semibold
        )
        descriptor.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.6)
        descriptor.textAlignment = .center
        descriptor.translatesAutoresizingMaskIntoConstraints = false
        return descriptor
    }

    private func assembleAmplificationIndicator() -> UILabel {
        let indicator = UILabel()
        indicator.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .bold
        )
        indicator.textColor = CeramicPalette.sunsetCoral
        indicator.textAlignment = .center
        indicator.isHidden = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }

    private func assembleObjectivePanelRegion() -> UIView {
        let region = UIView()
        region.layer.cornerRadius = 16
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleObjectivePanelGlass() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let glassPane = UIVisualEffectView(effect: blurStyle)
        glassPane.layer.cornerRadius = 16
        glassPane.clipsToBounds = true
        glassPane.translatesAutoresizingMaskIntoConstraints = false
        return glassPane
    }

    private func assembleObjectiveArtwork() -> UIImageView {
        let artwork = UIImageView()
        artwork.contentMode = .scaleAspectFit
        artwork.translatesAutoresizingMaskIntoConstraints = false
        return artwork
    }

    private func assembleObjectiveDescriptor() -> UILabel {
        let descriptor = UILabel()
        descriptor.text = "TARGET"
        descriptor.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 11),
            weight: .semibold
        )
        descriptor.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.6)
        descriptor.textAlignment = .center
        descriptor.translatesAutoresizingMaskIntoConstraints = false
        return descriptor
    }

    private func assembleGameCanvas() -> MarbleBoardView {
        let canvas = MarbleBoardView(gridSize: operatingMode.gridDimension)
        canvas.translatesAutoresizingMaskIntoConstraints = false
        canvas.boardDelegate = self
        return canvas
    }

    private func assembleGuidanceCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "Swipe to move tiles"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 13),
            weight: .medium
        )
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.4)
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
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

    private func generateCornerRadiance() {
        let upperLeftRadiance = fabricateRadialGlow(
            primaryHue: CeramicPalette.neonCyan,
            originPoint: CGPoint(x: 0, y: 0),
            terminusPoint: CGPoint(x: 1, y: 1)
        )
        upperLeftRadiance.frame = CGRect(x: -50, y: 50, width: 200, height: 200)
        view.layer.insertSublayer(upperLeftRadiance, at: 1)
        cornerRadianceLayers.append(upperLeftRadiance)

        let lowerRightRadiance = fabricateRadialGlow(
            primaryHue: CeramicPalette.imperialGold,
            originPoint: CGPoint(x: 1, y: 1),
            terminusPoint: CGPoint(x: 0, y: 0)
        )
        cornerRadianceLayers.append(lowerRightRadiance)
    }

    private func fabricateRadialGlow(primaryHue: UIColor, originPoint: CGPoint, terminusPoint: CGPoint) -> CAGradientLayer {
        let radianceLayer = CAGradientLayer()
        radianceLayer.type = .radial
        radianceLayer.colors = [
            primaryHue.withAlphaComponent(0.15).cgColor,
            primaryHue.withAlphaComponent(0.05).cgColor,
            UIColor.clear.cgColor
        ]
        radianceLayer.locations = [0, 0.5, 1]
        radianceLayer.startPoint = originPoint
        radianceLayer.endPoint = terminusPoint
        return radianceLayer
    }

    private func recalibrateCornerRadiance() {
        guard cornerRadianceLayers.count >= 2 else { return }
        cornerRadianceLayers[1].frame = CGRect(
            x: view.bounds.width - 150,
            y: view.bounds.height - 250,
            width: 200,
            height: 200
        )
    }

    private func disperseFloatingMotes() {
        let moteQuantity = 6
        let chromaOptions: [UIColor] = [CeramicPalette.neonCyan, CeramicPalette.imperialGold, CeramicPalette.auroraPurple]

        (0..<moteQuantity).forEach { _ in
            let mote = UIView()
            let diameter = CGFloat.random(in: 2...4)
            mote.frame = CGRect(origin: .zero, size: CGSize(width: diameter, height: diameter))
            mote.backgroundColor = chromaOptions.randomElement()?.withAlphaComponent(CGFloat.random(in: 0.15...0.25))
            mote.layer.cornerRadius = diameter / 2
            mote.center = CGPoint(
                x: CGFloat.random(in: 20...(view.bounds.width - 20)),
                y: CGFloat.random(in: 100...(view.bounds.height - 100))
            )
            view.addSubview(mote)
            floatingParticleViews.append(mote)
        }
    }

    private func activateParticleMotion() {
        floatingParticleViews.forEach { mote in
            let oscillationPeriod = Double.random(in: 6...12)
            let startDelay = Double.random(in: 0...3)
            let verticalDrift = CGFloat.random(in: (-60)...(-30))
            let horizontalSway = CGFloat.random(in: (-20)...(20))

            UIView.animate(
                withDuration: oscillationPeriod,
                delay: startDelay,
                options: [.repeat, .curveLinear],
                animations: {
                    mote.transform = CGAffineTransform(translationX: horizontalSway, y: verticalDrift)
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
        elements.headerRegion.addSubview(elements.modeCaption)
        elements.headerRegion.addSubview(elements.renewTrigger)

        view.addSubview(elements.tallyPanelRegion)
        elements.tallyPanelRegion.addSubview(elements.tallyPanelGlass)
        elements.tallyPanelRegion.addSubview(elements.tallyDescriptor)
        elements.tallyPanelRegion.addSubview(elements.accumulatedTallyDisplay)
        elements.tallyPanelRegion.addSubview(elements.amplificationIndicator)

        view.addSubview(elements.objectivePanelRegion)
        elements.objectivePanelRegion.addSubview(elements.objectivePanelGlass)
        elements.objectivePanelRegion.addSubview(elements.objectiveDescriptor)
        elements.objectivePanelRegion.addSubview(elements.objectiveArtwork)

        view.addSubview(elements.gameCanvas)
        view.addSubview(elements.guidanceCaption)

        applyLayoutConstraints()
    }

    private func applyLayoutConstraints() {
        let peripheralMargin: CGFloat = 20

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

            elements.modeCaption.centerXAnchor.constraint(equalTo: elements.headerRegion.centerXAnchor),
            elements.modeCaption.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),

            elements.renewTrigger.trailingAnchor.constraint(equalTo: elements.headerRegion.trailingAnchor, constant: -8),
            elements.renewTrigger.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),
            elements.renewTrigger.widthAnchor.constraint(equalToConstant: 40),
            elements.renewTrigger.heightAnchor.constraint(equalToConstant: 40),

            elements.tallyPanelRegion.topAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor, constant: 16),
            elements.tallyPanelRegion.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: peripheralMargin),
            elements.tallyPanelRegion.heightAnchor.constraint(equalToConstant: 85),

            elements.tallyPanelGlass.topAnchor.constraint(equalTo: elements.tallyPanelRegion.topAnchor),
            elements.tallyPanelGlass.leadingAnchor.constraint(equalTo: elements.tallyPanelRegion.leadingAnchor),
            elements.tallyPanelGlass.trailingAnchor.constraint(equalTo: elements.tallyPanelRegion.trailingAnchor),
            elements.tallyPanelGlass.bottomAnchor.constraint(equalTo: elements.tallyPanelRegion.bottomAnchor),

            elements.tallyDescriptor.topAnchor.constraint(equalTo: elements.tallyPanelRegion.topAnchor, constant: 12),
            elements.tallyDescriptor.centerXAnchor.constraint(equalTo: elements.tallyPanelRegion.centerXAnchor),

            elements.accumulatedTallyDisplay.topAnchor.constraint(equalTo: elements.tallyDescriptor.bottomAnchor, constant: 4),
            elements.accumulatedTallyDisplay.centerXAnchor.constraint(equalTo: elements.tallyPanelRegion.centerXAnchor),
            elements.accumulatedTallyDisplay.leadingAnchor.constraint(equalTo: elements.tallyPanelRegion.leadingAnchor, constant: 12),
            elements.accumulatedTallyDisplay.trailingAnchor.constraint(equalTo: elements.tallyPanelRegion.trailingAnchor, constant: -12),

            elements.amplificationIndicator.topAnchor.constraint(equalTo: elements.accumulatedTallyDisplay.bottomAnchor, constant: 2),
            elements.amplificationIndicator.centerXAnchor.constraint(equalTo: elements.tallyPanelRegion.centerXAnchor),

            elements.objectivePanelRegion.topAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor, constant: 16),
            elements.objectivePanelRegion.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -peripheralMargin),
            elements.objectivePanelRegion.heightAnchor.constraint(equalToConstant: 85),
            elements.objectivePanelRegion.leadingAnchor.constraint(equalTo: elements.tallyPanelRegion.trailingAnchor, constant: 16),
            elements.objectivePanelRegion.widthAnchor.constraint(equalTo: elements.tallyPanelRegion.widthAnchor),

            elements.objectivePanelGlass.topAnchor.constraint(equalTo: elements.objectivePanelRegion.topAnchor),
            elements.objectivePanelGlass.leadingAnchor.constraint(equalTo: elements.objectivePanelRegion.leadingAnchor),
            elements.objectivePanelGlass.trailingAnchor.constraint(equalTo: elements.objectivePanelRegion.trailingAnchor),
            elements.objectivePanelGlass.bottomAnchor.constraint(equalTo: elements.objectivePanelRegion.bottomAnchor),

            elements.objectiveDescriptor.topAnchor.constraint(equalTo: elements.objectivePanelRegion.topAnchor, constant: 12),
            elements.objectiveDescriptor.centerXAnchor.constraint(equalTo: elements.objectivePanelRegion.centerXAnchor),

            elements.objectiveArtwork.topAnchor.constraint(equalTo: elements.objectiveDescriptor.bottomAnchor, constant: 4),
            elements.objectiveArtwork.centerXAnchor.constraint(equalTo: elements.objectivePanelRegion.centerXAnchor),
            elements.objectiveArtwork.widthAnchor.constraint(equalToConstant: 40),
            elements.objectiveArtwork.heightAnchor.constraint(equalToConstant: 50),

            elements.gameCanvas.topAnchor.constraint(equalTo: elements.tallyPanelRegion.bottomAnchor, constant: 24),
            elements.gameCanvas.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: peripheralMargin),
            elements.gameCanvas.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -peripheralMargin),
            elements.gameCanvas.heightAnchor.constraint(equalTo: elements.gameCanvas.widthAnchor),

            elements.guidanceCaption.topAnchor.constraint(equalTo: elements.gameCanvas.bottomAnchor, constant: 20),
            elements.guidanceCaption.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func applyGlassmorphicStyling() {
        elements.headerGlassPane.layer.borderWidth = 1
        elements.headerGlassPane.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor

        elements.tallyPanelRegion.layer.borderWidth = 1
        elements.tallyPanelRegion.layer.borderColor = CeramicPalette.neonCyan.withAlphaComponent(0.3).cgColor

        elements.objectivePanelRegion.layer.borderWidth = 1
        elements.objectivePanelRegion.layer.borderColor = CeramicPalette.imperialGold.withAlphaComponent(0.3).cgColor
    }

    private func wireInteractionHandlers() {
        elements.retreatTrigger.addTarget(self, action: #selector(retreatTriggerActivated), for: .touchUpInside)
        elements.renewTrigger.addTarget(self, action: #selector(renewTriggerActivated), for: .touchUpInside)
    }

    private func configureForOperatingMode() {
        switch operatingMode {
        case .targetChallenge:
            elements.modeCaption.text = "Level \(challengeStage)"
            elements.objectiveDescriptor.text = "TARGET"
            let targetTileValue = challengeStage + 2
            elements.objectiveArtwork.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTileValue))
            elements.amplificationIndicator.isHidden = true

        case .endlessVoyage:
            elements.modeCaption.text = "Endless Mode"
            elements.objectiveDescriptor.text = "HIGHEST"
            elements.objectiveArtwork.image = UIImage(named: "char_1")
            elements.amplificationIndicator.isHidden = false
            elements.amplificationIndicator.text = "×1"
        }
    }

    // MARK: - Game Session Management

    private func orchestrateGameSession() {
        if operatingMode == .endlessVoyage,
           let preservedBoard = GranitePersistenceManager.sharedVault.preservedEndlessGame {
            orchestrator = SerpentineGameEngine(gameBoard: preservedBoard)
            orchestrator.engineDelegate = self
            refreshTallyDisplay()
            refreshPeakTileDisplay()
        } else {
            let targetValue = operatingMode == .targetChallenge ? challengeStage + 2 : 3
            orchestrator = SerpentineGameEngine(mode: operatingMode, targetLevel: targetValue)
            orchestrator.engineDelegate = self
            orchestrator.commenceNewGame()
        }

        sessionStartTimestamp = Date()
        currentMoveCount = 0
    }

    private func executeInitialLayoutIfNeeded() {
        guard !hasCompletedInitialLayout && elements.gameCanvas.bounds.width > 0 else { return }
        elements.gameCanvas.configureForGridSize(operatingMode.gridDimension)
        synchronizeCanvasWithOrchestrator()
        hasCompletedInitialLayout = true
    }

    private func synchronizeCanvasWithOrchestrator() {
        elements.gameCanvas.synchronizeWithTiles(orchestrator.allTiles)
    }

    private func preserveSessionIfApplicable() {
        guard operatingMode == .endlessVoyage && !orchestrator.isGameOver else { return }
        GranitePersistenceManager.sharedVault.preserveEndlessGame(orchestrator.gameBoard)
    }

    // MARK: - Interaction Handlers

    @objc private func retreatTriggerActivated() {
        if operatingMode == .endlessVoyage && !orchestrator.isGameOver && orchestrator.currentScore > 0 {
            presentExitConfirmation()
        } else {
            executeNavigation()
        }
    }

    @objc private func renewTriggerActivated() {
        presentRestartConfirmation()
    }

    private func presentExitConfirmation() {
        let confirmationPopup = PorcelainPopupView(type: .confirmation)
        confirmationPopup.configureConfirmation(
            title: "Exit Game?",
            message: "Your progress will be saved.",
            confirmTitle: "Exit",
            cancelTitle: "Continue"
        )
        confirmationPopup.popupDelegate = self
        confirmationPopup.tag = 100
        confirmationPopup.presentPopup(in: view)
    }

    private func presentRestartConfirmation() {
        let confirmationPopup = PorcelainPopupView(type: .confirmation)
        confirmationPopup.configureConfirmation(
            title: "Restart Game?",
            message: "Current progress will be lost.",
            confirmTitle: "Restart",
            cancelTitle: "Cancel"
        )
        confirmationPopup.popupDelegate = self
        confirmationPopup.tag = 101
        confirmationPopup.presentPopup(in: view)
    }

    private func executeSessionRestart() {
        elements.gameCanvas.clearBoard()
        orchestrator.commenceNewGame()
        currentMoveCount = 0
        sessionStartTimestamp = Date()
        refreshTallyDisplay()

        guard operatingMode == .endlessVoyage else { return }
        elements.amplificationIndicator.text = "×1"
        elements.objectiveArtwork.image = UIImage(named: "char_1")
        GranitePersistenceManager.sharedVault.discardEndlessGame()
    }

    private func executeNavigation() {
        if operatingMode == .endlessVoyage && orchestrator.currentScore > 0 {
            archiveEndlessSessionScore()
        }
        dismiss(animated: true)
    }

    // MARK: - Score Management

    private func refreshTallyDisplay() {
        elements.accumulatedTallyDisplay.text = "\(orchestrator.currentScore)"

        guard operatingMode == .endlessVoyage else { return }
        let multiplierValue = orchestrator.scoreMultiplier
        guard multiplierValue > 1 else { return }
        elements.amplificationIndicator.text = "×\(Int(multiplierValue))"
        elements.amplificationIndicator.isHidden = false
    }

    private func refreshPeakTileDisplay() {
        let peakValue = orchestrator.highestTileValue
        guard peakValue > 0 else { return }
        elements.objectiveArtwork.image = UIImage(named: MosaicConstants.tileAssetName(forValue: peakValue))
    }

    private func archiveEndlessSessionScore() {
        let scoreRecord = QuartzScoreRecord(
            totalPoints: orchestrator.currentScore,
            playMode: .endlessVoyage,
            peakTileValue: orchestrator.highestTileValue
        )
        GranitePersistenceManager.sharedVault.archiveEndlessScore(scoreRecord)
        GranitePersistenceManager.sharedVault.discardEndlessGame()
    }

    private func archiveLevelCompletionRecord() {
        let elapsedDuration = sessionStartTimestamp != nil ? Date().timeIntervalSince(sessionStartTimestamp!) : 0
        let completionRecord = AmberLevelRecord(
            levelNumber: challengeStage,
            completionTimestamp: Date(),
            movesExpended: currentMoveCount,
            durationSeconds: elapsedDuration
        )
        GranitePersistenceManager.sharedVault.chronicleLevelCompletion(completionRecord)
    }

    // MARK: - Game Conclusion Handling

    private func presentConclusionPopup(triumphant: Bool) {
        if operatingMode == .endlessVoyage {
            let conclusionPopup = PorcelainPopupView(type: .gameOver)
            conclusionPopup.configureGameOver(
                score: orchestrator.currentScore,
                highestTile: orchestrator.highestTileValue,
                isVictory: false
            )
            conclusionPopup.popupDelegate = self
            conclusionPopup.tag = 102
            conclusionPopup.presentPopup(in: view)
            archiveEndlessSessionScore()
        } else {
            if triumphant {
                archiveLevelCompletionRecord()
                let triumphPopup = PorcelainPopupView(type: .levelComplete)
                let subsequentLevel = challengeStage < MosaicConstants.totalLevelCount ? challengeStage + 1 : nil
                triumphPopup.configureLevelComplete(level: challengeStage, nextLevel: subsequentLevel)
                triumphPopup.popupDelegate = self
                triumphPopup.tag = 103
                triumphPopup.presentPopup(in: view)
            } else {
                let defeatPopup = PorcelainPopupView(type: .gameOver)
                defeatPopup.configureGameOver(
                    score: 0,
                    highestTile: orchestrator.highestTileValue,
                    isVictory: false
                )
                defeatPopup.popupDelegate = self
                defeatPopup.tag = 102
                defeatPopup.presentPopup(in: view)
            }
        }
    }
}

// MARK: - MarbleBoardViewDelegate

extension CrystalGameViewController: MarbleBoardViewDelegate {

    func boardDidReceiveSwipe(direction: GlideDirection) {
        let movementOccurred = orchestrator.executeGlide(direction: direction)

        guard movementOccurred else { return }
        currentMoveCount += 1

        guard GranitePersistenceManager.sharedVault.tactileFeedbackEnabled else { return }
        let hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
        hapticGenerator.impactOccurred()
    }
}

// MARK: - SerpentineEngineDelegate

extension CrystalGameViewController: SerpentineEngineDelegate {

    func engineDidSpawnTile(_ tile: JasperTilePiece) {
        elements.gameCanvas.insertTileView(for: tile, animated: true)
    }

    func engineDidMoveTiles(_ movements: [TileDisplacement]) {
        movements.forEach { displacement in
            elements.gameCanvas.relocateTileView(
                token: displacement.piece.uniqueToken,
                toRow: displacement.destinationCoordinate.row,
                column: displacement.destinationCoordinate.column,
                duration: MosaicConstants.AnimationDurations.tileMoveSpeed
            )
        }
    }

    func engineDidMergeTiles(_ merged: JasperTilePiece, from: [JasperTilePiece]) {
        let animationDelay = MosaicConstants.AnimationDurations.tileMoveSpeed + 0.01
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDelay) {
            from.forEach { sourceTile in
                self.elements.gameCanvas.extractTileView(token: sourceTile.uniqueToken, animated: false)
            }
            self.elements.gameCanvas.insertTileView(for: merged, animated: false)
            self.elements.gameCanvas.tileView(forToken: merged.uniqueToken)?.performMergeAnimation()
        }
        refreshPeakTileDisplay()
    }

    func engineDidEliminateTiles(_ tiles: [JasperTilePiece]) {
        tiles.forEach { tile in
            elements.gameCanvas.extractTileView(token: tile.uniqueToken, animated: true)
        }

        guard GranitePersistenceManager.sharedVault.tactileFeedbackEnabled else { return }
        let celebrationGenerator = UINotificationFeedbackGenerator()
        celebrationGenerator.notificationOccurred(.success)
    }

    func engineDidUpdateScore(_ newScore: Int, multiplier: Double) {
        refreshTallyDisplay()
    }

    func engineDidReachTarget(_ targetValue: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.presentConclusionPopup(triumphant: true)
        }
    }

    func engineDidTerminate(withVictory: Bool) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.presentConclusionPopup(triumphant: withVictory)
        }
    }
}

// MARK: - PorcelainPopupDelegate

extension CrystalGameViewController: PorcelainPopupDelegate {

    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView) {
        switch popup.tag {
        case 100:
            popup.dismissPopup { self.executeNavigation() }

        case 101:
            popup.dismissPopup { self.executeSessionRestart() }

        case 102:
            popup.dismissPopup { self.executeSessionRestart() }

        case 103:
            popup.dismissPopup {
                guard self.challengeStage < MosaicConstants.totalLevelCount else {
                    self.executeNavigation()
                    return
                }
                let subsequentGameController = CrystalGameViewController(mode: .targetChallenge, targetLevel: self.challengeStage + 1)
                subsequentGameController.modalPresentationStyle = .fullScreen
                subsequentGameController.modalTransitionStyle = .crossDissolve

                self.dismiss(animated: false) {
                    guard let rootController = UIApplication.shared.windows.first?.rootViewController else { return }
                    rootController.present(subsequentGameController, animated: true)
                }
            }

        default:
            popup.dismissPopup()
        }
    }

    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView) {
        switch popup.tag {
        case 100, 101:
            popup.dismissPopup()

        case 102:
            popup.dismissPopup { self.executeNavigation() }

        default:
            popup.dismissPopup()
        }
    }

    func popupDidDismiss(_ popup: PorcelainPopupView) {}
}

// MARK: - Modern Icon Button

class ModernIconButton: UIButton {

    // MARK: - Appearance Container

    private struct ButtonAppearance {
        var accentChroma: UIColor
    }

    // MARK: - Properties

    private var appearance: ButtonAppearance

    // MARK: - Initialization

    override init(frame: CGRect) {
        self.appearance = ButtonAppearance(accentChroma: CeramicPalette.neonCyan)
        super.init(frame: frame)
        configureButtonAppearance()
    }

    required init?(coder: NSCoder) {
        self.appearance = ButtonAppearance(accentChroma: CeramicPalette.neonCyan)
        super.init(coder: coder)
        configureButtonAppearance()
    }

    convenience init(iconName: String, accentColor: UIColor) {
        self.init(frame: .zero)
        appearance.accentChroma = accentColor
        configureButtonAppearance()
        applyIconConfiguration(iconName: iconName)
    }

    // MARK: - Configuration

    private func configureButtonAppearance() {
        backgroundColor = CeramicPalette.glassWhite
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = appearance.accentChroma.withAlphaComponent(0.3).cgColor

        addTarget(self, action: #selector(interactionBegan), for: .touchDown)
        addTarget(self, action: #selector(interactionEnded), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    private func applyIconConfiguration(iconName: String) {
        guard #available(iOS 13.0, *) else { return }
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        let symbolImage = UIImage(systemName: iconName, withConfiguration: symbolConfig)
        setImage(symbolImage, for: .normal)
        tintColor = appearance.accentChroma
    }

    // MARK: - Interaction Handling

    @objc private func interactionBegan() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            self.alpha = 0.7
        }
    }

    @objc private func interactionEnded() {
        UIView.animate(withDuration: 0.1) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
}
