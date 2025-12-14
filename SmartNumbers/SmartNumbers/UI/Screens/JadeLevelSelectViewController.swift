//
//  JadeLevelSelectViewController.swift
//  SmartNumbers
//
//  Level selection screen for Target Mode
//

import UIKit

/// Level selection screen for Target Mode
class JadeLevelSelectViewController: UIViewController {

    // MARK: - Visual Ambience Container

    private struct AmbientVisuals {
        var gradientBackdrop: CAGradientLayer?
        var driftingMotes: [UIView]
    }

    // MARK: - Interface Elements Container

    private struct InterfaceElements {
        let headerRegion: UIView
        let headerGlassPane: UIVisualEffectView
        let retreatTrigger: ModernCloseButton
        let screenCaption: UILabel
        let progressIndicator: UILabel
        let selectionGrid: UICollectionView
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
        refreshProgressDisplay()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        elements.selectionGrid.reloadData()
        refreshProgressDisplay()
        activateParticleMotion()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        suspendParticleMotion()
    }

    // MARK: - Interface Fabrication

    private func fabricateInterfaceElements() {
        elements = InterfaceElements(
            headerRegion: assembleHeaderRegion(),
            headerGlassPane: assembleHeaderGlassPane(),
            retreatTrigger: assembleRetreatTrigger(),
            screenCaption: assembleScreenCaption(),
            progressIndicator: assembleProgressIndicator(),
            selectionGrid: assembleSelectionGrid()
        )

        establishBackgroundAmbience()
        disperseFloatingMotes()
        arrangeInterfaceHierarchy()
        wireInteractionHandlers()
    }

    private func assembleHeaderRegion() -> UIView {
        let region = UIView()
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleHeaderGlassPane() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let glassPane = UIVisualEffectView(effect: blurStyle)
        glassPane.layer.cornerRadius = 20
        glassPane.clipsToBounds = true
        glassPane.translatesAutoresizingMaskIntoConstraints = false
        return glassPane
    }

    private func assembleRetreatTrigger() -> ModernCloseButton {
        let trigger = ModernCloseButton()
        trigger.translatesAutoresizingMaskIntoConstraints = false
        return trigger
    }

    private func assembleScreenCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "SELECT LEVEL"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 20),
            weight: .bold
        )
        caption.textColor = CeramicPalette.silkWhite
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleProgressIndicator() -> UILabel {
        let indicator = UILabel()
        indicator.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 13),
            weight: .medium
        )
        indicator.textColor = CeramicPalette.neonCyan.withAlphaComponent(0.8)
        indicator.textAlignment = .center
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }

    private func assembleSelectionGrid() -> UICollectionView {
        let gridLayout = UICollectionViewFlowLayout()
        gridLayout.minimumInteritemSpacing = 12
        gridLayout.minimumLineSpacing = 16
        gridLayout.sectionInset = UIEdgeInsets(top: 20, left: 24, bottom: 100, right: 24)

        let grid = UICollectionView(frame: .zero, collectionViewLayout: gridLayout)
        grid.backgroundColor = .clear
        grid.translatesAutoresizingMaskIntoConstraints = false
        grid.register(ModernLevelCell.self, forCellWithReuseIdentifier: ModernLevelCell.reuseIdentifier)
        grid.delegate = self
        grid.dataSource = self
        grid.showsVerticalScrollIndicator = false
        return grid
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
        let moteQuantity = 10

        (0..<moteQuantity).forEach { _ in
            let mote = UIView()
            let diameter = CGFloat.random(in: 2...6)
            mote.frame = CGRect(origin: .zero, size: CGSize(width: diameter, height: diameter))
            mote.backgroundColor = CeramicPalette.neonCyan.withAlphaComponent(CGFloat.random(in: 0.1...0.25))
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
        elements.headerRegion.addSubview(elements.progressIndicator)
        view.addSubview(elements.selectionGrid)

        applyLayoutConstraints()
        applyGlassmorphicStyling()
    }

    private func applyLayoutConstraints() {
        NSLayoutConstraint.activate([
            elements.headerGlassPane.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            elements.headerGlassPane.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            elements.headerGlassPane.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            elements.headerGlassPane.heightAnchor.constraint(equalToConstant: 70),

            elements.headerRegion.topAnchor.constraint(equalTo: elements.headerGlassPane.topAnchor),
            elements.headerRegion.leadingAnchor.constraint(equalTo: elements.headerGlassPane.leadingAnchor),
            elements.headerRegion.trailingAnchor.constraint(equalTo: elements.headerGlassPane.trailingAnchor),
            elements.headerRegion.bottomAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor),

            elements.retreatTrigger.leadingAnchor.constraint(equalTo: elements.headerRegion.leadingAnchor, constant: 12),
            elements.retreatTrigger.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),
            elements.retreatTrigger.widthAnchor.constraint(equalToConstant: 40),
            elements.retreatTrigger.heightAnchor.constraint(equalToConstant: 40),

            elements.screenCaption.centerXAnchor.constraint(equalTo: elements.headerRegion.centerXAnchor),
            elements.screenCaption.topAnchor.constraint(equalTo: elements.headerRegion.topAnchor, constant: 14),

            elements.progressIndicator.centerXAnchor.constraint(equalTo: elements.headerRegion.centerXAnchor),
            elements.progressIndicator.topAnchor.constraint(equalTo: elements.screenCaption.bottomAnchor, constant: 4),

            elements.selectionGrid.topAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor, constant: 16),
            elements.selectionGrid.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            elements.selectionGrid.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            elements.selectionGrid.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func applyGlassmorphicStyling() {
        elements.headerGlassPane.layer.borderWidth = 1
        elements.headerGlassPane.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
    }

    private func wireInteractionHandlers() {
        elements.retreatTrigger.addTarget(self, action: #selector(retreatTriggerActivated), for: .touchUpInside)
    }

    private func refreshProgressDisplay() {
        let accessibleStage = GranitePersistenceManager.sharedVault.unlockedLevelIndex
        elements.progressIndicator.text = "Progress: \(accessibleStage)/\(MosaicConstants.totalLevelCount)"
    }

    // MARK: - Interaction Handlers

    @objc private func retreatTriggerActivated() {
        dismiss(animated: true)
    }

    private func commenceLevelSession(_ stageNumber: Int) {
        let gameController = CrystalGameViewController(mode: .targetChallenge, targetLevel: stageNumber)
        gameController.modalPresentationStyle = .fullScreen
        gameController.modalTransitionStyle = .crossDissolve
        present(gameController, animated: true)
    }
}

// MARK: - UICollectionViewDelegate & DataSource

extension JadeLevelSelectViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        MosaicConstants.totalLevelCount
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let levelCell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ModernLevelCell.reuseIdentifier,
            for: indexPath
        ) as! ModernLevelCell

        let stageNumber = indexPath.item + 1
        let isAccessible = GranitePersistenceManager.sharedVault.isLevelAccessible(stageNumber)
        let isConquered = GranitePersistenceManager.sharedVault.retrieveLevelRecord(for: stageNumber) != nil

        levelCell.configureForLevel(
            number: stageNumber,
            isUnlocked: isAccessible,
            isCompleted: isConquered
        )

        return levelCell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let stageNumber = indexPath.item + 1

        guard GranitePersistenceManager.sharedVault.isLevelAccessible(stageNumber) else {
            presentLockedStageAlert()
            return
        }
        commenceLevelSession(stageNumber)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let horizontalPadding: CGFloat = 24 * 2
        let interItemSpacing: CGFloat = 12 * 3
        let availableWidth = collectionView.bounds.width - horizontalPadding - interItemSpacing
        let cellDimension = availableWidth / 4
        return CGSize(width: cellDimension, height: cellDimension + 35)
    }

    private func presentLockedStageAlert() {
        let alertPopup = PorcelainPopupView(type: .alert)
        alertPopup.configureAlert(
            title: "Level Locked",
            message: "Complete the previous levels to unlock this one.",
            buttonTitle: "OK"
        )
        alertPopup.popupDelegate = self
        alertPopup.presentPopup(in: view)
    }
}

// MARK: - PorcelainPopupDelegate

extension JadeLevelSelectViewController: PorcelainPopupDelegate {

    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView) {
        popup.dismissPopup()
    }

    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView) {
        popup.dismissPopup()
    }

    func popupDidDismiss(_ popup: PorcelainPopupView) {}
}

// MARK: - Modern Level Selection Cell

class ModernLevelCell: UICollectionViewCell {

    static let reuseIdentifier = "ModernLevelCell"

    // MARK: - Cell Components Container

    private struct CellComponents {
        let glassContainer: UIView
        let glassBackdrop: UIVisualEffectView
        let stageNumberCaption: UILabel
        let tileArtwork: UIImageView
        let lockIndicator: UIImageView
        let completionMarker: UIView
        let verificationMark: UIImageView
    }

    // MARK: - Properties

    private var components: CellComponents!

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        fabricateCellComponents()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        fabricateCellComponents()
    }

    // MARK: - Component Fabrication

    private func fabricateCellComponents() {
        components = CellComponents(
            glassContainer: assembleGlassContainer(),
            glassBackdrop: assembleGlassBackdrop(),
            stageNumberCaption: assembleStageNumberCaption(),
            tileArtwork: assembleTileArtwork(),
            lockIndicator: assembleLockIndicator(),
            completionMarker: assembleCompletionMarker(),
            verificationMark: assembleVerificationMark()
        )

        arrangeCellHierarchy()
    }

    private func assembleGlassContainer() -> UIView {
        let container = UIView()
        container.layer.cornerRadius = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }

    private func assembleGlassBackdrop() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let backdrop = UIVisualEffectView(effect: blurStyle)
        backdrop.layer.cornerRadius = 16
        backdrop.clipsToBounds = true
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        return backdrop
    }

    private func assembleStageNumberCaption() -> UILabel {
        let caption = UILabel()
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .bold
        )
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleTileArtwork() -> UIImageView {
        let artwork = UIImageView()
        artwork.contentMode = .scaleAspectFit
        artwork.translatesAutoresizingMaskIntoConstraints = false
        return artwork
    }

    private func assembleLockIndicator() -> UIImageView {
        let indicator = UIImageView()
        if #available(iOS 13.0, *) {
            indicator.image = UIImage(systemName: "lock.fill")
        }
        indicator.tintColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        indicator.contentMode = .scaleAspectFit
        indicator.isHidden = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }

    private func assembleCompletionMarker() -> UIView {
        let marker = UIView()
        marker.backgroundColor = CeramicPalette.neonCyan
        marker.layer.cornerRadius = 10
        marker.isHidden = true
        marker.translatesAutoresizingMaskIntoConstraints = false
        return marker
    }

    private func assembleVerificationMark() -> UIImageView {
        let mark = UIImageView()
        if #available(iOS 13.0, *) {
            mark.image = UIImage(systemName: "checkmark")
        }
        mark.tintColor = CeramicPalette.midnightStart
        mark.contentMode = .scaleAspectFit
        mark.translatesAutoresizingMaskIntoConstraints = false
        return mark
    }

    private func arrangeCellHierarchy() {
        contentView.addSubview(components.glassContainer)
        components.glassContainer.addSubview(components.glassBackdrop)
        components.glassContainer.addSubview(components.tileArtwork)
        components.glassContainer.addSubview(components.lockIndicator)
        components.glassContainer.addSubview(components.completionMarker)
        components.completionMarker.addSubview(components.verificationMark)
        contentView.addSubview(components.stageNumberCaption)

        components.glassContainer.layer.borderWidth = 1
        components.glassContainer.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor

        NSLayoutConstraint.activate([
            components.glassContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            components.glassContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            components.glassContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            components.glassContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),

            components.glassBackdrop.topAnchor.constraint(equalTo: components.glassContainer.topAnchor),
            components.glassBackdrop.leadingAnchor.constraint(equalTo: components.glassContainer.leadingAnchor),
            components.glassBackdrop.trailingAnchor.constraint(equalTo: components.glassContainer.trailingAnchor),
            components.glassBackdrop.bottomAnchor.constraint(equalTo: components.glassContainer.bottomAnchor),

            components.tileArtwork.centerXAnchor.constraint(equalTo: components.glassContainer.centerXAnchor),
            components.tileArtwork.centerYAnchor.constraint(equalTo: components.glassContainer.centerYAnchor),
            components.tileArtwork.widthAnchor.constraint(equalTo: components.glassContainer.widthAnchor, multiplier: 0.55),
            components.tileArtwork.heightAnchor.constraint(equalTo: components.tileArtwork.widthAnchor, multiplier: 1.3),

            components.lockIndicator.centerXAnchor.constraint(equalTo: components.glassContainer.centerXAnchor),
            components.lockIndicator.centerYAnchor.constraint(equalTo: components.glassContainer.centerYAnchor),
            components.lockIndicator.widthAnchor.constraint(equalToConstant: 24),
            components.lockIndicator.heightAnchor.constraint(equalToConstant: 24),

            components.completionMarker.topAnchor.constraint(equalTo: components.glassContainer.topAnchor, constant: -5),
            components.completionMarker.trailingAnchor.constraint(equalTo: components.glassContainer.trailingAnchor, constant: 5),
            components.completionMarker.widthAnchor.constraint(equalToConstant: 20),
            components.completionMarker.heightAnchor.constraint(equalToConstant: 20),

            components.verificationMark.centerXAnchor.constraint(equalTo: components.completionMarker.centerXAnchor),
            components.verificationMark.centerYAnchor.constraint(equalTo: components.completionMarker.centerYAnchor),
            components.verificationMark.widthAnchor.constraint(equalToConstant: 12),
            components.verificationMark.heightAnchor.constraint(equalToConstant: 12),

            components.stageNumberCaption.topAnchor.constraint(equalTo: components.glassContainer.bottomAnchor, constant: 8),
            components.stageNumberCaption.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }

    // MARK: - Configuration

    func configureForLevel(number: Int, isUnlocked: Bool, isCompleted: Bool) {
        let targetTileValue = number + 2
        components.stageNumberCaption.text = "Lv.\(number)"

        if isUnlocked {
            components.glassContainer.alpha = 1.0
            components.stageNumberCaption.textColor = CeramicPalette.silkWhite
            components.glassContainer.layer.borderColor = CeramicPalette.jadeEmerald.withAlphaComponent(0.4).cgColor

            components.tileArtwork.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTileValue))
            components.tileArtwork.isHidden = false
            components.lockIndicator.isHidden = true

            components.completionMarker.isHidden = !isCompleted

            if isCompleted {
                components.glassContainer.layer.borderColor = CeramicPalette.neonCyan.withAlphaComponent(0.5).cgColor
            }
        } else {
            components.glassContainer.alpha = 0.5
            components.stageNumberCaption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
            components.glassContainer.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.05).cgColor

            components.tileArtwork.isHidden = true
            components.lockIndicator.isHidden = false
            components.completionMarker.isHidden = true
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        components.tileArtwork.image = nil
        components.completionMarker.isHidden = true
        components.lockIndicator.isHidden = true
    }
}

// MARK: - Modern Close Button

class ModernCloseButton: UIButton {

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureButtonAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureButtonAppearance()
    }

    // MARK: - Configuration

    private func configureButtonAppearance() {
        backgroundColor = CeramicPalette.glassWhite
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
        tintColor = CeramicPalette.silkWhite

        applyIconConfiguration()

        addTarget(self, action: #selector(interactionBegan), for: .touchDown)
        addTarget(self, action: #selector(interactionEnded), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    private func applyIconConfiguration() {
        guard #available(iOS 13.0, *) else { return }
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        let symbolImage = UIImage(systemName: "xmark", withConfiguration: symbolConfig)
        setImage(symbolImage, for: .normal)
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
