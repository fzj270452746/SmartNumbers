//
//  RubyFeedbackViewController.swift
//  SmartNumbers
//
//  Feedback submission screen
//

import UIKit

/// Feedback submission screen
class RubyFeedbackViewController: UIViewController {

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
        label.text = "Feedback"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 24),
            weight: .bold
        )
        label.textColor = CeramicPalette.silkWhite
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Content card
    private let feedbackCard: UIView = {
        let view = UIView()
        view.backgroundColor = CeramicPalette.parchmentBeige
        view.layer.cornerRadius = MosaicConstants.LayoutMetrics.cardCornerRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    /// Description label
    private let promptLabel: UILabel = {
        let label = UILabel()
        label.text = "We'd love to hear from you! Share your thoughts, suggestions, or report any issues."
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 15),
            weight: .regular
        )
        label.textColor = CeramicPalette.sageGray
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Feedback text view
    private let narrativeTextView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        textView.textColor = CeramicPalette.inkBlack
        textView.backgroundColor = CeramicPalette.mistGray
        textView.layer.cornerRadius = 12
        textView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()

    /// Placeholder label for text view
    private let placeholderLabel: UILabel = {
        let label = UILabel()
        label.text = "Type your feedback here..."
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        label.textColor = CeramicPalette.sageGray.withAlphaComponent(0.6)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Contact info text field (optional)
    private let contactTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Email (optional)"
        textField.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 16),
            weight: .regular
        )
        textField.textColor = CeramicPalette.inkBlack
        textField.backgroundColor = CeramicPalette.mistGray
        textField.layer.cornerRadius = 12
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        textField.leftViewMode = .always
        textField.keyboardType = .emailAddress
        textField.autocapitalizationType = .none
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    /// Submit button
    private let transmitButton: LacquerButton = {
        let button = LacquerButton(style: .primary, title: "Submit Feedback")
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    /// Character count label
    private let characterTallyLabel: UILabel = {
        let label = UILabel()
        label.text = "0/500"
        label.font = UIFont.systemFont(
            ofSize: MosaicConstants.adaptiveFontSize(base: 12),
            weight: .regular
        )
        label.textColor = CeramicPalette.sageGray
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let maximumCharacters = 500

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
        configureKeyboardHandling()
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

        view.addSubview(feedbackCard)
        feedbackCard.addSubview(promptLabel)
        feedbackCard.addSubview(narrativeTextView)
        narrativeTextView.addSubview(placeholderLabel)
        feedbackCard.addSubview(characterTallyLabel)
        feedbackCard.addSubview(contactTextField)
        feedbackCard.addSubview(transmitButton)

        VelvetShadow.cardShadow.applyTo(layer: feedbackCard.layer)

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

            feedbackCard.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 24),
            feedbackCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            feedbackCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            promptLabel.topAnchor.constraint(equalTo: feedbackCard.topAnchor, constant: 20),
            promptLabel.leadingAnchor.constraint(equalTo: feedbackCard.leadingAnchor, constant: 20),
            promptLabel.trailingAnchor.constraint(equalTo: feedbackCard.trailingAnchor, constant: -20),

            narrativeTextView.topAnchor.constraint(equalTo: promptLabel.bottomAnchor, constant: 16),
            narrativeTextView.leadingAnchor.constraint(equalTo: feedbackCard.leadingAnchor, constant: 20),
            narrativeTextView.trailingAnchor.constraint(equalTo: feedbackCard.trailingAnchor, constant: -20),
            narrativeTextView.heightAnchor.constraint(equalToConstant: 150),

            placeholderLabel.topAnchor.constraint(equalTo: narrativeTextView.topAnchor, constant: 12),
            placeholderLabel.leadingAnchor.constraint(equalTo: narrativeTextView.leadingAnchor, constant: 16),

            characterTallyLabel.topAnchor.constraint(equalTo: narrativeTextView.bottomAnchor, constant: 8),
            characterTallyLabel.trailingAnchor.constraint(equalTo: narrativeTextView.trailingAnchor),

            contactTextField.topAnchor.constraint(equalTo: characterTallyLabel.bottomAnchor, constant: 16),
            contactTextField.leadingAnchor.constraint(equalTo: feedbackCard.leadingAnchor, constant: 20),
            contactTextField.trailingAnchor.constraint(equalTo: feedbackCard.trailingAnchor, constant: -20),
            contactTextField.heightAnchor.constraint(equalToConstant: 48),

            transmitButton.topAnchor.constraint(equalTo: contactTextField.bottomAnchor, constant: 24),
            transmitButton.leadingAnchor.constraint(equalTo: feedbackCard.leadingAnchor, constant: 20),
            transmitButton.trailingAnchor.constraint(equalTo: feedbackCard.trailingAnchor, constant: -20),
            transmitButton.heightAnchor.constraint(equalToConstant: 50),
            transmitButton.bottomAnchor.constraint(equalTo: feedbackCard.bottomAnchor, constant: -20)
        ])
    }

    private func attachEventHandlers() {
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)
        transmitButton.addTarget(self, action: #selector(transmitTapped), for: .touchUpInside)

        narrativeTextView.delegate = self

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }

    private func configureKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // MARK: - Actions

    @objc private func retreatTapped() {
        dismiss(animated: true)
    }

    @objc private func transmitTapped() {
        guard let feedbackText = narrativeTextView.text, !feedbackText.isEmpty else {
            showValidationError()
            return
        }

        let contactInfo = contactTextField.text?.isEmpty == false ? contactTextField.text : nil

        let entry = OpalFeedbackEntry(feedbackContent: feedbackText, contactInfo: contactInfo)
        GranitePersistenceManager.sharedVault.logFeedback(entry)

        showSuccessMessage()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

        let keyboardHeight = keyboardFrame.height
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = -keyboardHeight / 3
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = 0
        }
    }

    // MARK: - Feedback

    private func showValidationError() {
        let popup = PorcelainPopupView(type: .alert)
        popup.configureAlert(
            title: "Missing Content",
            message: "Please enter your feedback before submitting.",
            buttonTitle: "OK"
        )
        popup.popupDelegate = self
        popup.presentPopup(in: view)
    }

    private func showSuccessMessage() {
        let popup = PorcelainPopupView(type: .alert)
        popup.configureAlert(
            title: "Thank You!",
            message: "Your feedback has been submitted successfully.",
            buttonTitle: "Done"
        )
        popup.popupDelegate = self
        popup.tag = 200 // Success
        popup.presentPopup(in: view)
    }

    private func updateCharacterCount() {
        let count = narrativeTextView.text.count
        characterTallyLabel.text = "\(count)/\(maximumCharacters)"

        if count > maximumCharacters {
            characterTallyLabel.textColor = CeramicPalette.cinnabarRed
        } else {
            characterTallyLabel.textColor = CeramicPalette.sageGray
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - UITextViewDelegate

extension RubyFeedbackViewController: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        placeholderLabel.isHidden = !textView.text.isEmpty
        updateCharacterCount()
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let newLength = currentText.count + text.count - range.length
        return newLength <= maximumCharacters
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        placeholderLabel.isHidden = true
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        placeholderLabel.isHidden = !textView.text.isEmpty
    }
}

// MARK: - PorcelainPopupDelegate

extension RubyFeedbackViewController: PorcelainPopupDelegate {

    func popupDidSelectPrimaryAction(_ popup: PorcelainPopupView) {
        popup.dismissPopup {
            if popup.tag == 200 {
                // Success - clear form and dismiss
                self.narrativeTextView.text = ""
                self.contactTextField.text = ""
                self.placeholderLabel.isHidden = false
                self.updateCharacterCount()
                self.dismiss(animated: true)
            }
        }
    }

    func popupDidSelectSecondaryAction(_ popup: PorcelainPopupView) {
        popup.dismissPopup()
    }

    func popupDidDismiss(_ popup: PorcelainPopupView) {}
}
