//
//  RubyFeedbackViewController.swift
//  SmartNumbers
//
//  Feedback submission screen
//

import UIKit

/// Feedback submission screen
class RubyFeedbackViewController: UIViewController {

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
        let envelopeEmblem: UIImageView
        let feedbackPanel: UIView
        let feedbackPanelGlass: UIVisualEffectView
        let promptCaption: UILabel
        let narrativeRegion: UIView
        let narrativeInput: UITextView
        let placeholderCaption: UILabel
        let characterTallyCaption: UILabel
        let contactRegion: UIView
        let contactInput: UITextField
        let transmitTrigger: UIButton
    }

    // MARK: - Configuration Container

    private struct InputConfiguration {
        let characterCeiling: Int
    }

    // MARK: - Properties

    private var ambience: AmbientVisuals
    private var elements: InterfaceElements!
    private let configuration: InputConfiguration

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
        self.configuration = InputConfiguration(characterCeiling: 500)
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    required init?(coder: NSCoder) {
        self.ambience = AmbientVisuals(gradientBackdrop: nil, driftingMotes: [])
        self.configuration = InputConfiguration(characterCeiling: 500)
        super.init(coder: coder)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        fabricateInterfaceElements()
        configureKeyboardObservation()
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

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Interface Fabrication

    private func fabricateInterfaceElements() {
        elements = InterfaceElements(
            headerGlassPane: assembleHeaderGlassPane(),
            headerRegion: assembleHeaderRegion(),
            retreatTrigger: assembleRetreatTrigger(),
            screenCaption: assembleScreenCaption(),
            envelopeEmblem: assembleEnvelopeEmblem(),
            feedbackPanel: assembleFeedbackPanel(),
            feedbackPanelGlass: assembleFeedbackPanelGlass(),
            promptCaption: assemblePromptCaption(),
            narrativeRegion: assembleNarrativeRegion(),
            narrativeInput: assembleNarrativeInput(),
            placeholderCaption: assemblePlaceholderCaption(),
            characterTallyCaption: assembleCharacterTallyCaption(),
            contactRegion: assembleContactRegion(),
            contactInput: assembleContactInput(),
            transmitTrigger: assembleTransmitTrigger()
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
        caption.text = "FEEDBACK"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 20),
            weight: .bold
        )
        caption.textColor = CeramicPalette.silkWhite
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleEnvelopeEmblem() -> UIImageView {
        let emblem = UIImageView()
        if #available(iOS 13.0, *) {
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
            emblem.image = UIImage(systemName: "envelope.fill", withConfiguration: symbolConfig)
        }
        emblem.tintColor = CeramicPalette.sunsetCoral
        emblem.contentMode = .scaleAspectFit
        emblem.translatesAutoresizingMaskIntoConstraints = false
        return emblem
    }

    private func assembleFeedbackPanel() -> UIView {
        let panel = UIView()
        panel.layer.cornerRadius = 20
        panel.translatesAutoresizingMaskIntoConstraints = false
        return panel
    }

    private func assembleFeedbackPanelGlass() -> UIVisualEffectView {
        let blurStyle = UIBlurEffect(style: .dark)
        let glassPane = UIVisualEffectView(effect: blurStyle)
        glassPane.layer.cornerRadius = 20
        glassPane.clipsToBounds = true
        glassPane.translatesAutoresizingMaskIntoConstraints = false
        return glassPane
    }

    private func assemblePromptCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "We'd love to hear from you! Share your thoughts, suggestions, or report any issues."
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 15),
            weight: .regular
        )
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.7)
        caption.numberOfLines = 0
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleNarrativeRegion() -> UIView {
        let region = UIView()
        region.backgroundColor = CeramicPalette.glassWhite
        region.layer.cornerRadius = 12
        region.layer.borderWidth = 1
        region.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleNarrativeInput() -> UITextView {
        let input = UITextView()
        input.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        input.textColor = CeramicPalette.silkWhite
        input.backgroundColor = .clear
        input.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        input.translatesAutoresizingMaskIntoConstraints = false
        return input
    }

    private func assemblePlaceholderCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "Type your feedback here..."
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.4)
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleCharacterTallyCaption() -> UILabel {
        let caption = UILabel()
        caption.text = "0/500"
        caption.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 12),
            weight: .regular
        )
        caption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        caption.textAlignment = .right
        caption.translatesAutoresizingMaskIntoConstraints = false
        return caption
    }

    private func assembleContactRegion() -> UIView {
        let region = UIView()
        region.backgroundColor = CeramicPalette.glassWhite
        region.layer.cornerRadius = 12
        region.layer.borderWidth = 1
        region.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
        region.translatesAutoresizingMaskIntoConstraints = false
        return region
    }

    private func assembleContactInput() -> UITextField {
        let input = UITextField()
        input.attributedPlaceholder = NSAttributedString(
            string: "Email (optional)",
            attributes: [.foregroundColor: CeramicPalette.silkWhite.withAlphaComponent(0.4)]
        )
        input.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        input.textColor = CeramicPalette.silkWhite
        input.backgroundColor = .clear
        input.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        input.leftViewMode = .always
        input.keyboardType = .emailAddress
        input.autocapitalizationType = .none
        input.translatesAutoresizingMaskIntoConstraints = false
        return input
    }

    private func assembleTransmitTrigger() -> UIButton {
        let trigger = UIButton(type: .system)
        trigger.setTitle("Submit Feedback", for: .normal)
        trigger.titleLabel?.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .bold
        )
        trigger.setTitleColor(CeramicPalette.midnightStart, for: .normal)
        trigger.backgroundColor = CeramicPalette.neonCyan
        trigger.layer.cornerRadius = 14
        trigger.translatesAutoresizingMaskIntoConstraints = false
        return trigger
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
            mote.backgroundColor = CeramicPalette.sunsetCoral.withAlphaComponent(CGFloat.random(in: 0.1...0.2))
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
        elements.headerRegion.addSubview(elements.envelopeEmblem)

        view.addSubview(elements.feedbackPanel)
        elements.feedbackPanel.addSubview(elements.feedbackPanelGlass)
        elements.feedbackPanel.addSubview(elements.promptCaption)
        elements.feedbackPanel.addSubview(elements.narrativeRegion)
        elements.narrativeRegion.addSubview(elements.narrativeInput)
        elements.narrativeInput.addSubview(elements.placeholderCaption)
        elements.feedbackPanel.addSubview(elements.characterTallyCaption)
        elements.feedbackPanel.addSubview(elements.contactRegion)
        elements.contactRegion.addSubview(elements.contactInput)
        elements.feedbackPanel.addSubview(elements.transmitTrigger)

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

            elements.envelopeEmblem.trailingAnchor.constraint(equalTo: elements.screenCaption.leadingAnchor, constant: -8),
            elements.envelopeEmblem.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),
            elements.envelopeEmblem.widthAnchor.constraint(equalToConstant: 20),
            elements.envelopeEmblem.heightAnchor.constraint(equalToConstant: 20),

            elements.screenCaption.centerXAnchor.constraint(equalTo: elements.headerRegion.centerXAnchor, constant: 12),
            elements.screenCaption.centerYAnchor.constraint(equalTo: elements.headerRegion.centerYAnchor),

            elements.feedbackPanel.topAnchor.constraint(equalTo: elements.headerGlassPane.bottomAnchor, constant: 24),
            elements.feedbackPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            elements.feedbackPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            elements.feedbackPanelGlass.topAnchor.constraint(equalTo: elements.feedbackPanel.topAnchor),
            elements.feedbackPanelGlass.leadingAnchor.constraint(equalTo: elements.feedbackPanel.leadingAnchor),
            elements.feedbackPanelGlass.trailingAnchor.constraint(equalTo: elements.feedbackPanel.trailingAnchor),
            elements.feedbackPanelGlass.bottomAnchor.constraint(equalTo: elements.feedbackPanel.bottomAnchor),

            elements.promptCaption.topAnchor.constraint(equalTo: elements.feedbackPanel.topAnchor, constant: 20),
            elements.promptCaption.leadingAnchor.constraint(equalTo: elements.feedbackPanel.leadingAnchor, constant: 20),
            elements.promptCaption.trailingAnchor.constraint(equalTo: elements.feedbackPanel.trailingAnchor, constant: -20),

            elements.narrativeRegion.topAnchor.constraint(equalTo: elements.promptCaption.bottomAnchor, constant: 16),
            elements.narrativeRegion.leadingAnchor.constraint(equalTo: elements.feedbackPanel.leadingAnchor, constant: 20),
            elements.narrativeRegion.trailingAnchor.constraint(equalTo: elements.feedbackPanel.trailingAnchor, constant: -20),
            elements.narrativeRegion.heightAnchor.constraint(equalToConstant: 150),

            elements.narrativeInput.topAnchor.constraint(equalTo: elements.narrativeRegion.topAnchor),
            elements.narrativeInput.leadingAnchor.constraint(equalTo: elements.narrativeRegion.leadingAnchor),
            elements.narrativeInput.trailingAnchor.constraint(equalTo: elements.narrativeRegion.trailingAnchor),
            elements.narrativeInput.bottomAnchor.constraint(equalTo: elements.narrativeRegion.bottomAnchor),

            elements.placeholderCaption.topAnchor.constraint(equalTo: elements.narrativeInput.topAnchor, constant: 12),
            elements.placeholderCaption.leadingAnchor.constraint(equalTo: elements.narrativeInput.leadingAnchor, constant: 16),

            elements.characterTallyCaption.topAnchor.constraint(equalTo: elements.narrativeRegion.bottomAnchor, constant: 8),
            elements.characterTallyCaption.trailingAnchor.constraint(equalTo: elements.narrativeRegion.trailingAnchor),

            elements.contactRegion.topAnchor.constraint(equalTo: elements.characterTallyCaption.bottomAnchor, constant: 16),
            elements.contactRegion.leadingAnchor.constraint(equalTo: elements.feedbackPanel.leadingAnchor, constant: 20),
            elements.contactRegion.trailingAnchor.constraint(equalTo: elements.feedbackPanel.trailingAnchor, constant: -20),
            elements.contactRegion.heightAnchor.constraint(equalToConstant: 48),

            elements.contactInput.topAnchor.constraint(equalTo: elements.contactRegion.topAnchor),
            elements.contactInput.leadingAnchor.constraint(equalTo: elements.contactRegion.leadingAnchor),
            elements.contactInput.trailingAnchor.constraint(equalTo: elements.contactRegion.trailingAnchor),
            elements.contactInput.bottomAnchor.constraint(equalTo: elements.contactRegion.bottomAnchor),

            elements.transmitTrigger.topAnchor.constraint(equalTo: elements.contactRegion.bottomAnchor, constant: 24),
            elements.transmitTrigger.leadingAnchor.constraint(equalTo: elements.feedbackPanel.leadingAnchor, constant: 20),
            elements.transmitTrigger.trailingAnchor.constraint(equalTo: elements.feedbackPanel.trailingAnchor, constant: -20),
            elements.transmitTrigger.heightAnchor.constraint(equalToConstant: 50),
            elements.transmitTrigger.bottomAnchor.constraint(equalTo: elements.feedbackPanel.bottomAnchor, constant: -20)
        ])
    }

    private func applyGlassmorphicStyling() {
        elements.headerGlassPane.layer.borderWidth = 1
        elements.headerGlassPane.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor

        elements.feedbackPanel.layer.borderWidth = 1
        elements.feedbackPanel.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
    }

    private func wireInteractionHandlers() {
        elements.retreatTrigger.addTarget(self, action: #selector(retreatTriggerActivated), for: .touchUpInside)
        elements.transmitTrigger.addTarget(self, action: #selector(transmitTriggerActivated), for: .touchUpInside)

        elements.narrativeInput.delegate = self

        let dismissalGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboardInput))
        view.addGestureRecognizer(dismissalGesture)
    }

    private func configureKeyboardObservation() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillReveal(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillConceal(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // MARK: - Interaction Handlers

    @objc private func retreatTriggerActivated() {
        dismiss(animated: true)
    }

    @objc private func transmitTriggerActivated() {
        guard let narrativeContent = elements.narrativeInput.text, !narrativeContent.isEmpty else {
            presentValidationNotice()
            return
        }

        let contactDetails = elements.contactInput.text?.isEmpty == false ? elements.contactInput.text : nil

        let submissionEntry = OpalFeedbackEntry(feedbackContent: narrativeContent, contactInfo: contactDetails)
        GranitePersistenceManager.sharedVault.logFeedback(submissionEntry)

        presentAcknowledgmentNotice()
    }

    @objc private func dismissKeyboardInput() {
        view.endEditing(true)
    }

    @objc private func keyboardWillReveal(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

        let keyboardElevation = keyboardFrame.height
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = -keyboardElevation / 3
        }
    }

    @objc private func keyboardWillConceal(_ notification: Notification) {
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = 0
        }
    }

    // MARK: - Notification Presentation

    private func presentValidationNotice() {
        let noticePopup = PorcelainPopupView(type: .alert)
        noticePopup.configureAlert(
            title: "Missing Content",
            message: "Please enter your feedback before submitting.",
            buttonTitle: "OK"
        )
        noticePopup.popupDelegate = self
        noticePopup.presentPopup(in: view)
    }

    private func presentAcknowledgmentNotice() {
        let noticePopup = PorcelainPopupView(type: .alert)
        noticePopup.configureAlert(
            title: "Thank You!",
            message: "Your feedback has been submitted successfully.",
            buttonTitle: "Done"
        )
        noticePopup.popupDelegate = self
        noticePopup.tag = 200
        noticePopup.presentPopup(in: view)
    }

    private func refreshCharacterTally() {
        let currentCount = elements.narrativeInput.text.count
        elements.characterTallyCaption.text = "\(currentCount)/\(configuration.characterCeiling)"

        if currentCount > configuration.characterCeiling {
            elements.characterTallyCaption.textColor = CeramicPalette.sunsetCoral
        } else {
            elements.characterTallyCaption.textColor = CeramicPalette.silkWhite.withAlphaComponent(0.5)
        }
    }
}

// MARK: - UITextViewDelegate

extension RubyFeedbackViewController: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        elements.placeholderCaption.isHidden = !textView.text.isEmpty
        refreshCharacterTally()
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let existingContent = textView.text ?? ""
        let prospectiveLength = existingContent.count + text.count - range.length
        return prospectiveLength <= configuration.characterCeiling
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        elements.placeholderCaption.isHidden = true
        elements.narrativeRegion.layer.borderColor = CeramicPalette.neonCyan.withAlphaComponent(0.5).cgColor
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        elements.placeholderCaption.isHidden = !textView.text.isEmpty
        elements.narrativeRegion.layer.borderColor = CeramicPalette.silkWhite.withAlphaComponent(0.1).cgColor
    }
}

// MARK: - PorcelainPopupDelegate

extension RubyFeedbackViewController: PorcelainPopupDelegate {

    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView) {
        popup.dismissPopup {
            guard popup.tag == 200 else { return }
            self.elements.narrativeInput.text = ""
            self.elements.contactInput.text = ""
            self.elements.placeholderCaption.isHidden = false
            self.refreshCharacterTally()
            self.dismiss(animated: true)
        }
    }

    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView) {
        popup.dismissPopup()
    }

    func popupDidDismiss(_ popup: PorcelainPopupView) {}
}
