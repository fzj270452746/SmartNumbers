//
//  TopazLeaderboardViewController.swift
//  SmartNumbers
//
//  Leaderboard screen showing both mode rankings
//

import UIKit

/// Leaderboard screen with tab-based navigation between modes
class TopazLeaderboardViewController: UIViewController {

    // MARK: - Properties

    private var ambientGradient: CAGradientLayer?
    private var selectedModeIndex: Int = 0 // 0 = Endless, 1 = Target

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
        label.text = "Leaderboard"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 24),
            weight: .bold
        )
        label.textColor = CeramicPalette.silkWhite
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Segmented control for mode selection
    private lazy var modeSelector: UISegmentedControl = {
        let control = UISegmentedControl(items: ["Endless Mode", "Target Mode"])
        control.selectedSegmentIndex = 0
        control.translatesAutoresizingMaskIntoConstraints = false

        // Style the segmented control
        control.backgroundColor = CeramicPalette.rosewoodBrown.withAlphaComponent(0.6)
        control.selectedSegmentTintColor = CeramicPalette.jadeEmerald

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: CeramicPalette.silkWhite.withAlphaComponent(0.7),
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: CeramicPalette.silkWhite,
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold)
        ]

        control.setTitleTextAttributes(normalAttributes, for: .normal)
        control.setTitleTextAttributes(selectedAttributes, for: .selected)

        return control
    }()

    /// Table view for scores
    private lazy var rankingsTableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(LeaderboardEntryCell.self, forCellReuseIdentifier: LeaderboardEntryCell.reuseIdentifier)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Empty state label
    private let vacantStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No scores yet.\nStart playing to see your rankings!"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .medium
        )
        label.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Data sources
    private var endlessScores: [QuartzScoreRecord] = []
    private var targetRecords: [AmberLevelRecord] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
        loadLeaderboardData()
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

        view.addSubview(modeSelector)
        view.addSubview(rankingsTableView)
        view.addSubview(vacantStateLabel)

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

            modeSelector.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            modeSelector.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            modeSelector.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            modeSelector.heightAnchor.constraint(equalToConstant: 40),

            rankingsTableView.topAnchor.constraint(equalTo: modeSelector.bottomAnchor, constant: 20),
            rankingsTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            rankingsTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            rankingsTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            vacantStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            vacantStateLabel.centerYAnchor.constraint(equalTo: rankingsTableView.centerYAnchor),
            vacantStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            vacantStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }

    private func attachEventHandlers() {
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)
        modeSelector.addTarget(self, action: #selector(modeSelectorChanged), for: .valueChanged)
    }

    // MARK: - Data Loading

    private func loadLeaderboardData() {
        endlessScores = GranitePersistenceManager.sharedVault.retrieveTopEndlessScores(count: 50)

        // Load target records
        targetRecords = []
        for level in 1...MosaicConstants.totalLevelCount {
            if let record = GranitePersistenceManager.sharedVault.retrieveLevelRecord(for: level) {
                targetRecords.append(record)
            }
        }

        updateEmptyState()
        rankingsTableView.reloadData()
    }

    private func updateEmptyState() {
        let isEmpty: Bool
        if selectedModeIndex == 0 {
            isEmpty = endlessScores.isEmpty
        } else {
            isEmpty = targetRecords.isEmpty
        }

        vacantStateLabel.isHidden = !isEmpty
        rankingsTableView.isHidden = isEmpty
    }

    // MARK: - Actions

    @objc private func retreatTapped() {
        dismiss(animated: true)
    }

    @objc private func modeSelectorChanged() {
        selectedModeIndex = modeSelector.selectedSegmentIndex
        updateEmptyState()
        rankingsTableView.reloadData()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension TopazLeaderboardViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if selectedModeIndex == 0 {
            return endlessScores.count
        } else {
            return targetRecords.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: LeaderboardEntryCell.reuseIdentifier,
            for: indexPath
        ) as! LeaderboardEntryCell

        let rank = indexPath.row + 1
        let isTopThree = rank <= 3

        if selectedModeIndex == 0 {
            let score = endlessScores[indexPath.row]
            cell.configureForEndless(rank: rank, record: score, isHighlighted: isTopThree)
        } else {
            let record = targetRecords[indexPath.row]
            cell.configureForTarget(rank: rank, record: record, isHighlighted: isTopThree)
        }

        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - Leaderboard Entry Cell

class LeaderboardEntryCell: UITableViewCell {

    static let reuseIdentifier = "LeaderboardEntryCell"

    // MARK: - Properties

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.parchmentBeige
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let rankBadgeView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let rankLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .bold
        )
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let primaryInfoLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        label.textColor = CeramicPalette.inkBlack
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let secondaryInfoLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 13),
            weight: .regular
        )
        label.textColor = CeramicPalette.sageGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let tilePreviewImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        assembleCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleCell()
    }

    // MARK: - Setup

    private func assembleCell() {
        backgroundColor = .clear
        selectionStyle = .none

        contentView.addSubview(containerView)
        containerView.addSubview(rankBadgeView)
        rankBadgeView.addSubview(rankLabel)
        containerView.addSubview(primaryInfoLabel)
        containerView.addSubview(secondaryInfoLabel)
        containerView.addSubview(tilePreviewImageView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            rankBadgeView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            rankBadgeView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            rankBadgeView.widthAnchor.constraint(equalToConstant: 40),
            rankBadgeView.heightAnchor.constraint(equalToConstant: 40),

            rankLabel.centerXAnchor.constraint(equalTo: rankBadgeView.centerXAnchor),
            rankLabel.centerYAnchor.constraint(equalTo: rankBadgeView.centerYAnchor),

            tilePreviewImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            tilePreviewImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            tilePreviewImageView.widthAnchor.constraint(equalToConstant: 40),
            tilePreviewImageView.heightAnchor.constraint(equalToConstant: 50),

            primaryInfoLabel.leadingAnchor.constraint(equalTo: rankBadgeView.trailingAnchor, constant: 16),
            primaryInfoLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            primaryInfoLabel.trailingAnchor.constraint(lessThanOrEqualTo: tilePreviewImageView.leadingAnchor, constant: -12),

            secondaryInfoLabel.leadingAnchor.constraint(equalTo: primaryInfoLabel.leadingAnchor),
            secondaryInfoLabel.topAnchor.constraint(equalTo: primaryInfoLabel.bottomAnchor, constant: 4),
            secondaryInfoLabel.trailingAnchor.constraint(lessThanOrEqualTo: tilePreviewImageView.leadingAnchor, constant: -12)
        ])
    }

    // MARK: - Configuration

    func configureForEndless(rank: Int, record: QuartzScoreRecord, isHighlighted: Bool) {
        configureRankBadge(rank: rank, isHighlighted: isHighlighted)

        primaryInfoLabel.text = record.formattedScore
        secondaryInfoLabel.text = record.formattedTimestamp

        tilePreviewImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: record.peakTileValue))

        if isHighlighted {
            containerView.backgroundColor = CeramicPalette.parchmentBeige
            VelvetShadow.cardShadow.applyTo(layer: containerView.layer)
        } else {
            containerView.backgroundColor = CeramicPalette.mistGray
            containerView.layer.shadowOpacity = 0
        }
    }

    func configureForTarget(rank: Int, record: AmberLevelRecord, isHighlighted: Bool) {
        configureRankBadge(rank: rank, isHighlighted: isHighlighted)

        primaryInfoLabel.text = "Level \(record.levelNumber)"
        secondaryInfoLabel.text = "\(record.movesExpended) moves • \(record.formattedDuration)"

        let targetTileValue = record.levelNumber + 2
        tilePreviewImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTileValue))

        if isHighlighted {
            containerView.backgroundColor = CeramicPalette.parchmentBeige
            VelvetShadow.cardShadow.applyTo(layer: containerView.layer)
        } else {
            containerView.backgroundColor = CeramicPalette.mistGray
            containerView.layer.shadowOpacity = 0
        }
    }

    private func configureRankBadge(rank: Int, isHighlighted: Bool) {
        rankLabel.text = "#\(rank)"

        switch rank {
        case 1:
            rankBadgeView.backgroundColor = CeramicPalette.imperialGold
            rankLabel.textColor = CeramicPalette.inkBlack
        case 2:
            rankBadgeView.backgroundColor = CeramicPalette.mistGray
            rankLabel.textColor = CeramicPalette.inkBlack
        case 3:
            rankBadgeView.backgroundColor = CeramicPalette.rosewoodBrown
            rankLabel.textColor = CeramicPalette.silkWhite
        default:
            rankBadgeView.backgroundColor = CeramicPalette.sageGray.withAlphaComponent(0.3)
            rankLabel.textColor = CeramicPalette.inkBlack
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        tilePreviewImageView.image = nil
        containerView.layer.shadowOpacity = 0
    }
}
