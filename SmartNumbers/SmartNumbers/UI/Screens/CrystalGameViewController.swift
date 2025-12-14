//
//  CrystalGameViewController.swift
//  SmartNumbers
//
//  Main game screen for both Target and Endless modes
//

import UIKit

/// Main game view controller for both game modes
class CrystalGameViewController: UIViewController {

    // MARK: - Properties

    private let gameMode: PorcelainGameMode
    private let targetLevel: Int
    private var gameEngine: SerpentineGameEngine!
    private var moveCounter: Int = 0
    private var gameStartTime: Date?

    /// Flag to track if initial setup is done
    private var initialSetupCompleted: Bool = false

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

    /// Game mode label
    private let modeTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        label.textColor = CeramicPalette.silkWhite
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Restart button
    private let renewButton: OrbitalIconButton = {
        let button = OrbitalIconButton(iconName: "arrow.counterclockwise", backdropColor: CeramicPalette.jadeEmerald)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Score panel container
    private let scorePanelContainer: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.rosewoodBrown.withAlphaComponent(0.8)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Score label
    private let accumulatedScoreLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 32),
            weight: .heavy
        )
        label.textColor = CeramicPalette.imperialGold
        label.textAlignment = .center
        label.text = "0"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Score title label
    private let scoreDescriptorLabel: UILabel = {
        let label = UILabel()
        label.text = "SCORE"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 11),
            weight: .semibold
        )
        label.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Multiplier label (for endless mode)
    private let amplifierLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .bold
        )
        label.textColor = CeramicPalette.cinnabarRed
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Target panel (for target mode)
    private let objectivePanelContainer: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.rosewoodBrown.withAlphaComponent(0.8)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Target tile preview
    private let objectiveTileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    /// Target label
    private let objectiveDescriptorLabel: UILabel = {
        let label = UILabel()
        label.text = "TARGET"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 11),
            weight: .semibold
        )
        label.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Game board view
    private lazy var gameBoardView: MarbleBoardView = {
        let board = MarbleBoardView(gridSize: gameMode.gridDimension)
        board.translatesAutoresizingMaskIntoConstraints = false
        board.boardDelegate = self
        return board
    }()

    /// Hint label
    private let guidanceLabel: UILabel = {
        let label = UILabel()
        label.text = "Swipe to move tiles"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 13),
            weight: .medium
        )
        label.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Initialization

    init(mode: PorcelainGameMode, targetLevel: Int = 1) {
        self.gameMode = mode
        self.targetLevel = targetLevel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.gameMode = .endlessVoyage
        self.targetLevel = 1
        super.init(coder: coder)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
        initializeGame()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        ambientGradient?.frame = view.bounds

        // Only configure and sync on first layout
        if !initialSetupCompleted && gameBoardView.bounds.width > 0 {
            gameBoardView.configureForGridSize(gameMode.gridDimension)
            synchronizeBoardWithEngine()
            initialSetupCompleted = true
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        // Save endless game state
        if gameMode == .endlessVoyage && !gameEngine.isGameOver {
            GranitePersistenceManager.sharedVault.preserveEndlessGame(gameEngine.gameBoard)
        }
    }

    // MARK: - Interface Construction

    private func constructInterface() {
        applyBackgroundGradient()
        arrangeComponents()
        attachEventHandlers()
        configureForMode()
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
        headerContainer.addSubview(modeTitleLabel)
        headerContainer.addSubview(renewButton)

        view.addSubview(scorePanelContainer)
        scorePanelContainer.addSubview(scoreDescriptorLabel)
        scorePanelContainer.addSubview(accumulatedScoreLabel)
        scorePanelContainer.addSubview(amplifierLabel)

        view.addSubview(objectivePanelContainer)
        objectivePanelContainer.addSubview(objectiveDescriptorLabel)
        objectivePanelContainer.addSubview(objectiveTileImageView)

        view.addSubview(gameBoardView)
        view.addSubview(guidanceLabel)

        let margin: CGFloat = 20

        NSLayoutConstraint.activate([
            // Header
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            headerContainer.heightAnchor.constraint(equalToConstant: 44),

            retreatButton.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            retreatButton.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),
            retreatButton.widthAnchor.constraint(equalToConstant: 44),
            retreatButton.heightAnchor.constraint(equalToConstant: 44),

            modeTitleLabel.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            modeTitleLabel.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),

            renewButton.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),
            renewButton.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),
            renewButton.widthAnchor.constraint(equalToConstant: 44),
            renewButton.heightAnchor.constraint(equalToConstant: 44),

            // Score panel
            scorePanelContainer.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            scorePanelContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            scorePanelContainer.heightAnchor.constraint(equalToConstant: 80),

            scoreDescriptorLabel.topAnchor.constraint(equalTo: scorePanelContainer.topAnchor, constant: 10),
            scoreDescriptorLabel.centerXAnchor.constraint(equalTo: scorePanelContainer.centerXAnchor),

            accumulatedScoreLabel.topAnchor.constraint(equalTo: scoreDescriptorLabel.bottomAnchor, constant: 4),
            accumulatedScoreLabel.centerXAnchor.constraint(equalTo: scorePanelContainer.centerXAnchor),
            accumulatedScoreLabel.leadingAnchor.constraint(equalTo: scorePanelContainer.leadingAnchor, constant: 12),
            accumulatedScoreLabel.trailingAnchor.constraint(equalTo: scorePanelContainer.trailingAnchor, constant: -12),

            amplifierLabel.topAnchor.constraint(equalTo: accumulatedScoreLabel.bottomAnchor, constant: 2),
            amplifierLabel.centerXAnchor.constraint(equalTo: scorePanelContainer.centerXAnchor),

            // Objective panel
            objectivePanelContainer.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            objectivePanelContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            objectivePanelContainer.heightAnchor.constraint(equalToConstant: 80),
            objectivePanelContainer.leadingAnchor.constraint(equalTo: scorePanelContainer.trailingAnchor, constant: 16),
            objectivePanelContainer.widthAnchor.constraint(equalTo: scorePanelContainer.widthAnchor),

            objectiveDescriptorLabel.topAnchor.constraint(equalTo: objectivePanelContainer.topAnchor, constant: 10),
            objectiveDescriptorLabel.centerXAnchor.constraint(equalTo: objectivePanelContainer.centerXAnchor),

            objectiveTileImageView.topAnchor.constraint(equalTo: objectiveDescriptorLabel.bottomAnchor, constant: 4),
            objectiveTileImageView.centerXAnchor.constraint(equalTo: objectivePanelContainer.centerXAnchor),
            objectiveTileImageView.widthAnchor.constraint(equalToConstant: 40),
            objectiveTileImageView.heightAnchor.constraint(equalToConstant: 50),

            // Game board
            gameBoardView.topAnchor.constraint(equalTo: scorePanelContainer.bottomAnchor, constant: 30),
            gameBoardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            gameBoardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            gameBoardView.heightAnchor.constraint(equalTo: gameBoardView.widthAnchor),

            // Guidance label
            guidanceLabel.topAnchor.constraint(equalTo: gameBoardView.bottomAnchor, constant: 20),
            guidanceLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func attachEventHandlers() {
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)
        renewButton.addTarget(self, action: #selector(renewTapped), for: .touchUpInside)
    }

    private func configureForMode() {
        switch gameMode {
        case .targetChallenge:
            modeTitleLabel.text = "Level \(targetLevel)"
            objectiveDescriptorLabel.text = "TARGET"

            let targetTileValue = targetLevel + 2
            objectiveTileImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTileValue))

            amplifierLabel.isHidden = true

        case .endlessVoyage:
            modeTitleLabel.text = "Endless Mode"
            objectiveDescriptorLabel.text = "HIGHEST"
            objectiveTileImageView.image = UIImage(named: "char_1")
            amplifierLabel.isHidden = false
            amplifierLabel.text = "×1"
        }
    }

    // MARK: - Game Initialization

    private func initializeGame() {
        // Check for saved endless game
        if gameMode == .endlessVoyage,
           let savedBoard = GranitePersistenceManager.sharedVault.preservedEndlessGame {
            gameEngine = SerpentineGameEngine(gameBoard: savedBoard)
            gameEngine.engineDelegate = self
            updateScoreDisplay()
            updateHighestTileDisplay()
        } else {
            let targetValue = gameMode == .targetChallenge ? targetLevel + 2 : 3
            gameEngine = SerpentineGameEngine(mode: gameMode, targetLevel: targetValue)
            gameEngine.engineDelegate = self
            gameEngine.commenceNewGame()
        }

        gameStartTime = Date()
        moveCounter = 0
    }

    private func synchronizeBoardWithEngine() {
        gameBoardView.synchronizeWithTiles(gameEngine.allTiles)
    }

    // MARK: - Actions

    @objc private func retreatTapped() {
        if gameMode == .endlessVoyage && !gameEngine.isGameOver && gameEngine.currentScore > 0 {
            showExitConfirmation()
        } else {
            navigateBack()
        }
    }

    @objc private func renewTapped() {
        showRestartConfirmation()
    }

    private func showExitConfirmation() {
        let popup = PorcelainPopupView(type: .confirmation)
        popup.configureConfirmation(
            title: "Exit Game?",
            message: "Your progress will be saved.",
            confirmTitle: "Exit",
            cancelTitle: "Continue"
        )
        popup.popupDelegate = self
        popup.tag = 100 // Exit confirmation
        popup.presentPopup(in: view)
    }

    private func showRestartConfirmation() {
        let popup = PorcelainPopupView(type: .confirmation)
        popup.configureConfirmation(
            title: "Restart Game?",
            message: "Current progress will be lost.",
            confirmTitle: "Restart",
            cancelTitle: "Cancel"
        )
        popup.popupDelegate = self
        popup.tag = 101 // Restart confirmation
        popup.presentPopup(in: view)
    }

    private func restartGame() {
        gameBoardView.clearBoard()
        gameEngine.commenceNewGame()
        moveCounter = 0
        gameStartTime = Date()
        updateScoreDisplay()

        if gameMode == .endlessVoyage {
            amplifierLabel.text = "×1"
            objectiveTileImageView.image = UIImage(named: "char_1")
            GranitePersistenceManager.sharedVault.discardEndlessGame()
        }
    }

    private func navigateBack() {
        // Save score for endless mode before exiting
        if gameMode == .endlessVoyage && gameEngine.currentScore > 0 {
            saveEndlessScore()
        }
        dismiss(animated: true)
    }

    // MARK: - Score Management

    private func updateScoreDisplay() {
        accumulatedScoreLabel.text = "\(gameEngine.currentScore)"

        if gameMode == .endlessVoyage {
            let multiplier = gameEngine.scoreMultiplier
            if multiplier > 1 {
                amplifierLabel.text = "×\(Int(multiplier))"
                amplifierLabel.isHidden = false
            }
        }
    }

    private func updateHighestTileDisplay() {
        let highestValue = gameEngine.highestTileValue
        if highestValue > 0 {
            objectiveTileImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: highestValue))
        }
    }

    private func saveEndlessScore() {
        let record = QuartzScoreRecord(
            totalPoints: gameEngine.currentScore,
            playMode: .endlessVoyage,
            peakTileValue: gameEngine.highestTileValue
        )
        GranitePersistenceManager.sharedVault.archiveEndlessScore(record)
        GranitePersistenceManager.sharedVault.discardEndlessGame()
    }

    private func saveLevelCompletion() {
        let duration = gameStartTime != nil ? Date().timeIntervalSince(gameStartTime!) : 0
        let record = AmberLevelRecord(
            levelNumber: targetLevel,
            completionTimestamp: Date(),
            movesExpended: moveCounter,
            durationSeconds: duration
        )
        GranitePersistenceManager.sharedVault.chronicleLevelCompletion(record)
    }

    // MARK: - Game Over Handling

    private func showGameOverPopup(isVictory: Bool) {
        if gameMode == .endlessVoyage {
            let popup = PorcelainPopupView(type: .gameOver)
            popup.configureGameOver(
                score: gameEngine.currentScore,
                highestTile: gameEngine.highestTileValue,
                isVictory: false
            )
            popup.popupDelegate = self
            popup.tag = 102 // Game over
            popup.presentPopup(in: view)

            saveEndlessScore()

        } else {
            // Target mode
            if isVictory {
                saveLevelCompletion()

                let popup = PorcelainPopupView(type: .levelComplete)
                let nextLevel = targetLevel < MosaicConstants.totalLevelCount ? targetLevel + 1 : nil
                popup.configureLevelComplete(level: targetLevel, nextLevel: nextLevel)
                popup.popupDelegate = self
                popup.tag = 103 // Level complete
                popup.presentPopup(in: view)
            } else {
                let popup = PorcelainPopupView(type: .gameOver)
                popup.configureGameOver(
                    score: 0,
                    highestTile: gameEngine.highestTileValue,
                    isVictory: false
                )
                popup.popupDelegate = self
                popup.tag = 102 // Game over
                popup.presentPopup(in: view)
            }
        }
    }
}

// MARK: - MarbleBoardViewDelegate

extension CrystalGameViewController: MarbleBoardViewDelegate {

    func boardDidReceiveSwipe(direction: GlideDirection) {
        let didMove = gameEngine.executeGlide(direction: direction)

        if didMove {
            moveCounter += 1

            // Provide haptic feedback
            if GranitePersistenceManager.sharedVault.tactileFeedbackEnabled {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            }
        }
    }
}

// MARK: - SerpentineEngineDelegate

extension CrystalGameViewController: SerpentineEngineDelegate {

    func engineDidSpawnTile(_ tile: JasperTilePiece) {
        gameBoardView.insertTileView(for: tile, animated: true)
    }

    func engineDidMoveTiles(_ movements: [TileDisplacement]) {
        for movement in movements {
            gameBoardView.relocateTileView(
                token: movement.piece.uniqueToken,
                toRow: movement.destinationCoordinate.row,
                column: movement.destinationCoordinate.column,
                duration: MosaicConstants.AnimationDurations.tileMoveSpeed
            )
        }
    }

    func engineDidMergeTiles(_ merged: JasperTilePiece, from: [JasperTilePiece]) {
        // The moving tile has already been animated to the destination by engineDidMoveTiles
        // We need to:
        // 1. Wait for the move animation to complete
        // 2. Remove both source tile views
        // 3. Add the new merged tile view

        // After the move animation completes, remove both tiles and add the merged one
        DispatchQueue.main.asyncAfter(deadline: .now() + MosaicConstants.AnimationDurations.tileMoveSpeed + 0.01) {
            // Remove all source tile views
            for sourceTile in from {
                self.gameBoardView.extractTileView(token: sourceTile.uniqueToken, animated: false)
            }

            // Add the merged tile
            self.gameBoardView.insertTileView(for: merged, animated: false)
            self.gameBoardView.tileView(forToken: merged.uniqueToken)?.performMergeAnimation()
        }

        updateHighestTileDisplay()
    }

    func engineDidEliminateTiles(_ tiles: [JasperTilePiece]) {
        for tile in tiles {
            gameBoardView.extractTileView(token: tile.uniqueToken, animated: true)
        }

        // Special celebration for char_16 elimination
        if GranitePersistenceManager.sharedVault.tactileFeedbackEnabled {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }

    func engineDidUpdateScore(_ newScore: Int, multiplier: Double) {
        updateScoreDisplay()
    }

    func engineDidReachTarget(_ targetValue: Int) {
        // Target reached - show celebration
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.showGameOverPopup(isVictory: true)
        }
    }

    func engineDidTerminate(withVictory: Bool) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.showGameOverPopup(isVictory: withVictory)
        }
    }
}

// MARK: - PorcelainPopupDelegate

extension CrystalGameViewController: PorcelainPopupDelegate {

    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView) {
        switch popup.tag {
        case 100: // Exit confirmation - Exit
            popup.dismissPopup {
                self.navigateBack()
            }

        case 101: // Restart confirmation - Restart
            popup.dismissPopup {
                self.restartGame()
            }

        case 102: // Game over - Play Again
            popup.dismissPopup {
                self.restartGame()
            }

        case 103: // Level complete - Next Level
            popup.dismissPopup {
                if self.targetLevel < MosaicConstants.totalLevelCount {
                    // Navigate to next level
                    let nextGameVC = CrystalGameViewController(mode: .targetChallenge, targetLevel: self.targetLevel + 1)
                    nextGameVC.modalPresentationStyle = .fullScreen
                    nextGameVC.modalTransitionStyle = .crossDissolve

                    self.dismiss(animated: false) {
                        if let presentingVC = UIApplication.shared.windows.first?.rootViewController {
                            presentingVC.present(nextGameVC, animated: true)
                        }
                    }
                } else {
                    self.navigateBack()
                }
            }

        default:
            popup.dismissPopup()
        }
    }

    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView) {
        switch popup.tag {
        case 100: // Exit confirmation - Continue
            popup.dismissPopup()

        case 101: // Restart confirmation - Cancel
            popup.dismissPopup()

        case 102: // Game over - Home
            popup.dismissPopup {
                self.navigateBack()
            }

        default:
            popup.dismissPopup()
        }
    }

    func popupDidDismiss(_ popup: PorcelainPopupView) {}
}
