import UIKit
import Shared

class KeyboardViewController: UIInputViewController {
    private var statusLabel: UILabel!
    private var spinner: UIActivityIndicatorView!
    private var globeButton: UIButton!
    private var isTranslating = false
    private var didAutoTranslate = false

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let inputView = self.inputView else { return }
        inputView.allowsSelfSizing = true

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor.systemGray5
        inputView.addSubview(container)

        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: inputView.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: inputView.trailingAnchor),
            container.topAnchor.constraint(equalTo: inputView.topAnchor),
            container.bottomAnchor.constraint(equalTo: inputView.bottomAnchor),
        ])

        let hc = container.heightAnchor.constraint(equalToConstant: 54)
        hc.priority = .required
        hc.isActive = true

        // Globe button (left)
        globeButton = UIButton(type: .system)
        globeButton.translatesAutoresizingMaskIntoConstraints = false
        let globeImage = UIImage(systemName: "globe")?.withConfiguration(
            UIImage.SymbolConfiguration(pointSize: 20, weight: .regular)
        )
        globeButton.setImage(globeImage, for: .normal)
        globeButton.tintColor = .label
        globeButton.addTarget(self, action: #selector(handleNextKeyboard), for: .touchUpInside)
        container.addSubview(globeButton)

        // Spinner
        spinner = UIActivityIndicatorView(style: .medium)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.color = .systemOrange
        spinner.hidesWhenStopped = true
        container.addSubview(spinner)

        // Status label (center)
        statusLabel = UILabel()
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        statusLabel.textColor = .secondaryLabel
        statusLabel.text = "Translating..."
        statusLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        container.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            globeButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            globeButton.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            globeButton.widthAnchor.constraint(equalToConstant: 44),
            globeButton.heightAnchor.constraint(equalToConstant: 44),

            spinner.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            spinner.leadingAnchor.constraint(equalTo: globeButton.trailingAnchor, constant: 12),

            statusLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            statusLabel.leadingAnchor.constraint(equalTo: spinner.trailingAnchor, constant: 8),
            statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -12),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Auto-translate when keyboard appears
        if !didAutoTranslate {
            didAutoTranslate = true
            // Small delay to ensure textDocumentProxy is ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.performTranslation()
            }
        }
    }

    @objc private func handleNextKeyboard() {
        advanceToNextInputMode()
    }

    private func performTranslation() {
        guard !isTranslating else { return }

        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let after = textDocumentProxy.documentContextAfterInput ?? ""
        let fullText = before + after

        guard !fullText.isEmpty else {
            statusLabel.text = "No text"
            statusLabel.textColor = .secondaryLabel
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                self?.advanceToNextInputMode()
            }
            return
        }

        guard let apiKey = AppSettings.loadApiKeyFromAppGroup(), !apiKey.isEmpty else {
            statusLabel.text = "Set API key in app"
            statusLabel.textColor = .systemRed
            return
        }

        isTranslating = true
        spinner.startAnimating()
        statusLabel.text = "Translating..."
        statusLabel.textColor = .secondaryLabel

        Task {
            do {
                let service = TranslationService(apiKey: apiKey)
                let translated = try await service.translate(fullText)

                await MainActor.run {
                    // Move cursor to end
                    if !after.isEmpty {
                        textDocumentProxy.adjustTextPosition(byCharacterOffset: after.count)
                    }
                    // Delete all text
                    for _ in 0..<fullText.count {
                        textDocumentProxy.deleteBackward()
                    }
                    // Insert translated text
                    textDocumentProxy.insertText(translated)

                    spinner.stopAnimating()
                    statusLabel.text = "✓ Done"
                    statusLabel.textColor = .systemGreen
                    isTranslating = false

                    // Auto-switch back to previous keyboard
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                        self?.advanceToNextInputMode()
                    }
                }
            } catch {
                await MainActor.run {
                    spinner.stopAnimating()
                    statusLabel.text = "Failed - tap to retry"
                    statusLabel.textColor = .systemRed
                    isTranslating = false
                    addRetryTap()
                }
            }
        }
    }

    private func addRetryTap() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(retryTranslation))
        statusLabel.isUserInteractionEnabled = true
        statusLabel.addGestureRecognizer(tap)
    }

    @objc private func retryTranslation() {
        statusLabel.gestureRecognizers?.forEach { statusLabel.removeGestureRecognizer($0) }
        didAutoTranslate = false
        performTranslation()
    }
}
