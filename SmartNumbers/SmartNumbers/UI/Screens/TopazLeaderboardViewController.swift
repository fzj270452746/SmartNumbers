//
//  TopazLeaderboardViewController.swift
//  SmartNumbers
//
//  Leaderboard screen showing both mode rankings
//

import UIKit

/// Leaderboard screen with tab-based navigation between modes
class TopazLeaderboardViewController: UIViewController {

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
        let trophyEmblem: UIImageView
        let segmentRegion: UIView
        let segmentGlassPane: UIVisualEffectView
        let categorySelector: UISegmentedControl
        let rankingsDisplay: UITableView
        let vacantStateCaption: UILabel
    }

    // MARK: - Data Repository Container

    private struct RankingsRepository {
        var endlessRecords: [QuartzScoreRecord]
        var targetRecords: [AmberLevelRecord]
        var activeCategoryIndex: Int
    }

    // MARK: - Properties

    private var ambience: AmbientVisuals
    private var elements: InterfaceElements!
    private var repository: RankingsRepository

    // MARK: - Computed Accessors

    private var backgroundGradient: CAGradientLayer? {
        get { ambience.gradientBackdrop }
        set { ambience.gradientBackdrop = newValue }
    }

    private var floatingParticleViews: [UIView] {
        get { ambience.driftingMotes }
        set { ambience.driftingMotes = newValue }
    }

    private var endlessScoreEntries: [QuartzScoreRecord] {
        get { repository.endlessRecords }
        set { repository.endlessRecords = newValue }
    }

    private var targetCompletionEntries: [AmberLevelRecord] {
        get { repository.targetRecords }
        set { repository.targetRecords = newValue }
    }

    private var selectedCategoryIndex: Int {
        get { repository.activeCategoryIndex }
        set { repository.activeCategoryIndex = newValue }
    }

    // MARK: - Initialization

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        self.ambience = AmbientVisuals(gradientBackdrop: nil, driftingMotes: [])
        self.repository = RankingsRepository(endlessRecords: [], targetRecords: [], activeCategoryIndex: 0)
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    required init?(coder: NSCoder) {
        self.ambience = AmbientVisuals(gradientBackdrop: nil, driftingMotes: [])
        self.repository = RankingsRepository(endlessRecords: [], targetRecords: [], activeCategoryIndex: 0)
        super.init(coder: coder)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        fabricateInterfaceElements()
        populateRankingsData()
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
            trophyEmblem: assembleTrophyEmblem(),
            segmentRegion: assembleSegmentRegion(),
            segmentGlassPane: assembleSegmentGlassPane(),
            categorySelector: assembleCategorySelector(),
            rankingsDisplay: assembleRankingsDisplay(),
            vacantStateCaption: assembleVacantStateCaption()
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
        caption.text = "LEADERBOARD"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 20),
            weight: .bold
        )
        caption.textColor = CeramicPalette.silkWhite
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleTrophyEmblem() -> UIImageView {
        let emblem = UIImageView()
        if #available(iOS 13.0, *) {
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
            emblem.image = UIImage(systemName: "trophy.fill", withConfiguration: symbolConfig)
        }
        emblem.tintColor = CeramicPalette.imperialGold
        emblem.contentMode = .scaleAspectFit
        emblem.translatesAutoresizingMaskIntoConstraints = false
        return emblem
    }

    private func assembleSegmentRegion() -> UIView {
        let region = UIView()
        region.layer.cornerRadius = 16
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleSegmentGlassPane() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let glassPane = UIVisualEffectView(effect: blurStyle)
        glassPane.layer.cornerRadius = 16
        glassPane.clipsToBounds = true
        glassPane.translatesAutoresizingMaskIntoConstraints = false
        return glassPane
    }

    private func assembleCategorySelector() -> UISegmentedControl {
        let selector = UISegmentedControl(items: ["Endless Mode", "Target Mode"])
        selector.selectedSegmentIndex = 0
        selector.translatesAutoresizingMaskIntoConstraints = false

        selector.backgroundColor = .clear
        selector.selectedSegmentTintColor = CeramicPalette.neonCyan.withAlphaComponent(0.4)

        let standardAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: CeramicPalette.silkWhite.withAlphaComponent(0.6),
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ]
        let highlightedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: CeramicPalette.silkWhite,
            .font: UIFont.systemFont(ofSize: 14, weight: .bold)
        ]

        selector.setTitleTextAttributes(standardAttributes, for: .normal)
        selector.setTitleTextAttributes(highlightedAttributes, for: .selected)

        return selector
    }

    private func assembleRankingsDisplay() -> UITableView {
        let display = UITableView(frame: .zero, style: .plain)
        display.backgroundColor = .clear
        display.separatorStyle = .none
        display.translatesAutoresizingMaskIntoConstraints = false
        display.register(ModernLeaderboardCell.self, forCellReuseIdentifier: ModernLeaderboardCell.reuseIdentifier)
        display.delegate = self
        display.dataSource = self
        display.showsVerticalScrollIndicator = false
        return display
    }

    private func assembleVacantStateCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "No scores yet.\nStart playing to see your rankings!"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .medium
        )
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.4)
        caption.textAlignment = .center
        caption.numberOfLines = 0
        caption.isHidden = true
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

    private func disperseFloatingMotes() {
        let moteQuantity = 8

        (0..<moteQuantity).forEach { _ in
            let mote = UIView()
            let diameter = CGFloat.random(in: 2...5)
            mote.frame = CGRect(origin: .zero, size: CGSize(width: diameter, height: diameter))
            mote.backgroundColor = CeramicPalette.imperialGold.withAlphaComponent(CGFloat.random(in: 0.1...0.2))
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
        elements.headerRegion.addSubview(elements.trophyEmblem)

        view.addSubview(elements.segmentRegion)
        elements.segmentRegion.addSubview(elements.segmentGlassPane)
        elements.segmentRegion.addSubview(elements.categorySelector)

        view.addSubview(elements.rankingsDisplay)
        view.addSubview(elements.vacantStateCaption)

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

            elements.trophyEmblem.trailingAnchor.constraint(equalTo: elements.screenCaption.leadingAnchor, constant: -8),
            elements.trophyEmblem.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),
            elements.trophyEmblem.widthAnchor.constraint(equalToConstant: 20),
            elements.trophyEmblem.heightAnchor.constraint(equalToConstant: 20),

            elements.screenCaption.centerXAnchor.constraint(equalTo: elements.headerRegion.centerXAnchor, constant: 12),
            elements.screenCaption.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),

            elements.segmentRegion.topAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor, constant: 16),
            elements.segmentRegion.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            elements.segmentRegion.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            elements.segmentRegion.heightAnchor.constraint(equalToConstant: 48),

            elements.segmentGlassPane.topAnchor.constraint(equalTo: elements.segmentRegion.topAnchor),
            elements.segmentGlassPane.leadingAnchor.constraint(equalTo: elements.segmentRegion.leadingAnchor),
            elements.segmentGlassPane.trailingAnchor.constraint(equalTo: elements.segmentRegion.trailingAnchor),
            elements.segmentGlassPane.bottomAnchor.constraint(equalTo: elements.segmentRegion.bottomAnchor),

            elements.categorySelector.topAnchor.constraint(equalTo: elements.segmentRegion.topAnchor, constant: 4),
            elements.categorySelector.leadingAnchor.constraint(equalTo: elements.segmentRegion.leadingAnchor, constant: 4),
            elements.categorySelector.trailingAnchor.constraint(equalTo: elements.segmentRegion.trailingAnchor, constant: -4),
            elements.categorySelector.bottomAnchor.constraint(equalTo: elements.segmentRegion.bottomAnchor, constant: -4),

            elements.rankingsDisplay.topAnchor.constraint(equalTo: elements.segmentRegion.bottomAnchor, constant: 16),
            elements.rankingsDisplay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            elements.rankingsDisplay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            elements.rankingsDisplay.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            elements.vacantStateCaption.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            elements.vacantStateCaption.centerYAnchor.constraint(equalTo: elements.rankingsDisplay.centerYAnchor),
            elements.vacantStateCaption.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            elements.vacantStateCaption.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }

    private func applyGlassmorphicStyling() {
        elements.headerGlassPane.layer.borderWidth = 1
        elements.headerGlassPane.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor

        elements.segmentRegion.layer.borderWidth = 1
        elements.segmentRegion.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
    }

    private func wireInteractionHandlers() {
        elements.retreatTrigger.addTarget(self, action: #selector(retreatTriggerActivated), for: .touchUpInside)
        elements.categorySelector.addTarget(self, action: #selector(categorySelectorChanged), for: .valueChanged)
    }

    // MARK: - Data Management

    private func populateRankingsData() {
        endlessScoreEntries = GranitePersistenceManager.sharedVault.retrieveTopEndlessScores(count: 50)

        var collectedTargetRecords: [AmberLevelRecord] = []
        (1...MosaicConstants.totalLevelCount).forEach { stageNumber in
            if let completionRecord = GranitePersistenceManager.sharedVault.retrieveLevelRecord(for: stageNumber) {
                collectedTargetRecords.append(completionRecord)
            }
        }
        targetCompletionEntries = collectedTargetRecords

        refreshVacantStateVisibility()
        elements.rankingsDisplay.reloadData()
    }

    private func refreshVacantStateVisibility() {
        let hasNoEntries: Bool
        if selectedCategoryIndex == 0 {
            hasNoEntries = endlessScoreEntries.isEmpty
        } else {
            hasNoEntries = targetCompletionEntries.isEmpty
        }

        elements.vacantStateCaption.isHidden = !hasNoEntries
        elements.rankingsDisplay.isHidden = hasNoEntries
    }

    // MARK: - Interaction Handlers

    @objc private func retreatTriggerActivated() {
        dismiss(animated: true)
    }

    @objc private func categorySelectorChanged() {
        selectedCategoryIndex = elements.categorySelector.selectedSegmentIndex
        refreshVacantStateVisibility()
        elements.rankingsDisplay.reloadData()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension TopazLeaderboardViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        selectedCategoryIndex == 0 ? endlessScoreEntries.count : targetCompletionEntries.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rankingCell = tableView.dequeueReusableCell(
            withIdentifier: ModernLeaderboardCell.reuseIdentifier,
            for: indexPath
        ) as! ModernLeaderboardCell

        let position = indexPath.row + 1
        let isPodiumPosition = position <= 3

        if selectedCategoryIndex == 0 {
            let scoreEntry = endlessScoreEntries[indexPath.row]
            rankingCell.configureForEndless(rank: position, record: scoreEntry, isHighlighted: isPodiumPosition)
        } else {
            let completionEntry = targetCompletionEntries[indexPath.row]
            rankingCell.configureForTarget(rank: position, record: completionEntry, isHighlighted: isPodiumPosition)
        }

        return rankingCell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        88
    }
}

// MARK: - Modern Leaderboard Cell

class ModernLeaderboardCell: UITableViewCell {

    static let reuseIdentifier = "ModernLeaderboardCell"

    // MARK: - Cell Components Container

    private struct CellComponents {
        let glassContainer: UIView
        let glassBackdrop: UIVisualEffectView
        let positionMarker: UIView
        let positionCaption: UILabel
        let primaryCaption: UILabel
        let secondaryCaption: UILabel
        let tileArtwork: UIImageView
    }

    // MARK: - Properties

    private var components: CellComponents!

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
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
            positionMarker: assemblePositionMarker(),
            positionCaption: assemblePositionCaption(),
            primaryCaption: assemblePrimaryCaption(),
            secondaryCaption: assembleSecondaryCaption(),
            tileArtwork: assembleTileArtwork()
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

    private func assemblePositionMarker() -> UIView {
        let marker = UIView()
        marker.layer.cornerRadius = 18
        marker.translatesAutoresizingMaskIntoConstraints = false
        return marker
    }

    private func assemblePositionCaption() -> UILabel {
        let caption = UILabel()
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 14),
            weight: .bold
        )
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assemblePrimaryCaption() -> UILabel {
        let caption = UILabel()
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        caption.textColor = CeramicPalette.silkWhite
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleSecondaryCaption() -> UILabel {
        let caption = UILabel()
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 13),
            weight: .regular
        )
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleTileArtwork() -> UIImageView {
        let artwork = UIImageView()
        artwork.contentMode = .scaleAspectFit
        artwork.translatesAutoresizingMaskIntoConstraints = false
        return artwork
    }

    private func arrangeCellHierarchy() {
        backgroundColor = .clear
        selectionStyle = .none

        contentView.addSubview(components.glassContainer)
        components.glassContainer.addSubview(components.glassBackdrop)
        components.glassContainer.addSubview(components.positionMarker)
        components.positionMarker.addSubview(components.positionCaption)
        components.glassContainer.addSubview(components.primaryCaption)
        components.glassContainer.addSubview(components.secondaryCaption)
        components.glassContainer.addSubview(components.tileArtwork)

        components.glassContainer.layer.borderWidth = 1
        components.glassContainer.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.08).cgColor

        NSLayoutConstraint.activate([
            components.glassContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            components.glassContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            components.glassContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            components.glassContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            components.glassBackdrop.topAnchor.constraint(equalTo: components.glassContainer.topAnchor),
            components.glassBackdrop.leadingAnchor.constraint(equalTo: components.glassContainer.leadingAnchor),
            components.glassBackdrop.trailingAnchor.constraint(equalTo: components.glassContainer.trailingAnchor),
            components.glassBackdrop.bottomAnchor.constraint(equalTo: components.glassContainer.bottomAnchor),

            components.positionMarker.leadingAnchor.constraint(equalTo: components.glassContainer.leadingAnchor, constant: 16),
            components.positionMarker.centerYAnchor.constraint(equalTo: components.glassContainer.centerYAnchor),
            components.positionMarker.widthAnchor.constraint(equalToConstant: 36),
            components.positionMarker.heightAnchor.constraint(equalToConstant: 36),

            components.positionCaption.centerXAnchor.constraint(equalTo: components.positionMarker.centerXAnchor),
            components.positionCaption.centerYAnchor.constraint(equalTo: components.positionMarker.centerYAnchor),

            components.tileArtwork.trailingAnchor.constraint(equalTo: components.glassContainer.trailingAnchor, constant: -16),
            components.tileArtwork.centerYAnchor.constraint(equalTo: components.glassContainer.centerYAnchor),
            components.tileArtwork.widthAnchor.constraint(equalToConstant: 36),
            components.tileArtwork.heightAnchor.constraint(equalToConstant: 48),

            components.primaryCaption.leadingAnchor.constraint(equalTo: components.positionMarker.trailingAnchor, constant: 16),
            components.primaryCaption.topAnchor.constraint(equalTo: components.glassContainer.topAnchor, constant: 18),
            components.primaryCaption.trailingAnchor.constraint(lessThanOrEqualTo: components.tileArtwork.leadingAnchor, constant: -12),

            components.secondaryCaption.leadingAnchor.constraint(equalTo: components.primaryCaption.leadingAnchor),
            components.secondaryCaption.topAnchor.constraint(equalTo: components.primaryCaption.bottomAnchor, constant: 4),
            components.secondaryCaption.trailingAnchor.constraint(lessThanOrEqualTo: components.tileArtwork.leadingAnchor, constant: -12)
        ])
    }

    // MARK: - Configuration

    func configureForEndless(rank: Int, record: QuartzScoreRecord, isHighlighted: Bool) {
        applyPositionStyling(position: rank, isHighlighted: isHighlighted)

        components.primaryCaption.text = record.formattedScore
        components.secondaryCaption.text = record.formattedTimestamp

        components.tileArtwork.image = UIImage(named: MosaicConstants.tileAssetName(forValue: record.peakTileValue))

        if isHighlighted {
            components.glassContainer.layer.borderColor = CeramicPalette.neonCyan.withAlphaComponent(0.3).cgColor
        } else {
            components.glassContainer.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.08).cgColor
        }
    }

    func configureForTarget(rank: Int, record: AmberLevelRecord, isHighlighted: Bool) {
        applyPositionStyling(position: rank, isHighlighted: isHighlighted)

        components.primaryCaption.text = "Level \(record.levelNumber)"
        components.secondaryCaption.text = "\(record.movesExpended) moves • \(record.formattedDuration)"

        let targetTileValue = record.levelNumber + 2
        components.tileArtwork.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTileValue))

        if isHighlighted {
            components.glassContainer.layer.borderColor = CeramicPalette.jadeEmerald.withAlphaComponent(0.3).cgColor
        } else {
            components.glassContainer.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.08).cgColor
        }
    }

    private func applyPositionStyling(position: Int, isHighlighted: Bool) {
        components.positionCaption.text = "#\(position)"

        switch position {
        case 1:
            components.positionMarker.backgroundColor = CeramicPalette.imperialGold
            components.positionCaption.textColor = CeramicPalette.midnightStart
        case 2:
            components.positionMarker.backgroundColor = CeramicPalette.silkWhite.withAlphaComponent(0.6)
            components.positionCaption.textColor = CeramicPalette.midnightStart
        case 3:
            components.positionMarker.backgroundColor = CeramicPalette.sunsetCoral
            components.positionCaption.textColor = CeramicPalette.silkWhite
        default:
            components.positionMarker.backgroundColor = CeramicPalette.glassWhite
            components.positionCaption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.8)
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        components.tileArtwork.image = nil
        components.glassContainer.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.08).cgColor
    }
}
