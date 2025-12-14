//
//  JadeLevelSelectViewController.swift
//  SmartNumbers
//
//  Level selection screen for Target Mode
//

import UIKit

/// Level selection screen for Target Mode
class JadeLevelSelectViewController: UIViewController {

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
        label.text = "Select Level"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 24),
            weight: .bold
        )
        label.textColor = CeramicPalette.silkWhite
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Collection view for level cells
    private lazy var levelGridView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 16
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(LevelSelectionCell.self, forCellWithReuseIdentifier: LevelSelectionCell.reuseIdentifier)
        collectionView.delegate = self
        collectionView.dataSource = self
        return collectionView
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        ambientGradient?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        levelGridView.reloadData()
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
        view.addSubview(levelGridView)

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

            levelGridView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            levelGridView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            levelGridView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            levelGridView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func attachEventHandlers() {
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)
    }

    // MARK: - Actions

    @objc private func retreatTapped() {
        dismiss(animated: true)
    }

    private func launchLevel(_ level: Int) {
        let gameVC = CrystalGameViewController(mode: .targetChallenge, targetLevel: level)
        gameVC.modalPresentationStyle = .fullScreen
        gameVC.modalTransitionStyle = .crossDissolve
        present(gameVC, animated: true)
    }
}

// MARK: - UICollectionViewDelegate & DataSource

extension JadeLevelSelectViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return MosaicConstants.totalLevelCount
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: LevelSelectionCell.reuseIdentifier,
            for: indexPath
        ) as! LevelSelectionCell

        let levelNumber = indexPath.item + 1
        let isUnlocked = GranitePersistenceManager.sharedVault.isLevelAccessible(levelNumber)
        let isCompleted = GranitePersistenceManager.sharedVault.retrieveLevelRecord(for: levelNumber) != nil

        cell.configureForLevel(
            number: levelNumber,
            isUnlocked: isUnlocked,
            isCompleted: isCompleted
        )

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let levelNumber = indexPath.item + 1

        if GranitePersistenceManager.sharedVault.isLevelAccessible(levelNumber) {
            launchLevel(levelNumber)
        } else {
            // Show locked popup
            let popup = PorcelainPopupView(type: .alert)
            popup.configureAlert(
                title: "Level Locked",
                message: "Complete the previous levels to unlock this one.",
                buttonTitle: "OK"
            )
            popup.popupDelegate = self
            popup.presentPopup(in: view)
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 20 * 2
        let spacing: CGFloat = 16 * 3
        let availableWidth = collectionView.bounds.width - padding - spacing
        let itemWidth = availableWidth / 4
        return CGSize(width: itemWidth, height: itemWidth + 30)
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

// MARK: - Level Selection Cell

class LevelSelectionCell: UICollectionViewCell {

    static let reuseIdentifier = "LevelSelectionCell"

    // MARK: - Properties

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.parchmentBeige
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let levelNumberLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 18),
            weight: .bold
        )
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let tilePreviewImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let lockIconView: UIImageView = {
        let imageView = UIImageView()
        if #available(iOS 13.0, *) {
            imageView.image = UIImage(systemName: "lock.fill")
        }
        imageView.tintColor = CeramicPalette.sageGray
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let completionBadge: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.jadeEmerald
        view.layer.cornerRadius = 10
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let checkmarkImageView: UIImageView = {
        let imageView = UIImageView()
        if #available(iOS 13.0, *) {
            imageView.image = UIImage(systemName: "checkmark")
        }
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleCell()
    }

    // MARK: - Setup

    private func assembleCell() {
        contentView.addSubview(containerView)
        containerView.addSubview(tilePreviewImageView)
        containerView.addSubview(levelNumberLabel)
        containerView.addSubview(lockIconView)
        containerView.addSubview(completionBadge)
        completionBadge.addSubview(checkmarkImageView)

        VelvetShadow.buttonShadow.applyTo(layer: containerView.layer)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -26),

            tilePreviewImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            tilePreviewImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            tilePreviewImageView.widthAnchor.constraint(equalTo: containerView.widthAnchor, multiplier: 0.6),
            tilePreviewImageView.heightAnchor.constraint(equalTo: tilePreviewImageView.widthAnchor, multiplier: 1.3),

            lockIconView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            lockIconView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            lockIconView.widthAnchor.constraint(equalToConstant: 30),
            lockIconView.heightAnchor.constraint(equalToConstant: 30),

            completionBadge.topAnchor.constraint(equalTo: containerView.topAnchor, constant: -5),
            completionBadge.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: 5),
            completionBadge.widthAnchor.constraint(equalToConstant: 20),
            completionBadge.heightAnchor.constraint(equalToConstant: 20),

            checkmarkImageView.centerXAnchor.constraint(equalTo: completionBadge.centerXAnchor),
            checkmarkImageView.centerYAnchor.constraint(equalTo: completionBadge.centerYAnchor),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 12),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 12),

            levelNumberLabel.topAnchor.constraint(equalTo: containerView.bottomAnchor, constant: 6),
            levelNumberLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }

    // MARK: - Configuration

    func configureForLevel(number: Int, isUnlocked: Bool, isCompleted: Bool) {
        let targetTileValue = number + 2
        levelNumberLabel.text = "Lv.\(number)"

        if isUnlocked {
            containerView.backgroundColor = CeramicPalette.parchmentBeige
            containerView.alpha = 1.0
            levelNumberLabel.textColor = CeramicPalette.inkBlack

            tilePreviewImageView.image = UIImage(named: MosaicConstants.tileAssetName(forValue: targetTileValue))
            tilePreviewImageView.isHidden = false
            lockIconView.isHidden = true

            completionBadge.isHidden = !isCompleted
        } else {
            containerView.backgroundColor = CeramicPalette.mistGray
            containerView.alpha = 0.7
            levelNumberLabel.textColor = CeramicPalette.sageGray

            tilePreviewImageView.isHidden = true
            lockIconView.isHidden = false
            completionBadge.isHidden = true
        }
    }
}
