import UIKit

final class OverlayController {

    private var blankWindow: UIWindow?
    private var updateWindow: UIWindow?

    func showBlank() {
        guard blankWindow == nil else { return }
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .alert + 1
        w.backgroundColor = .black
        w.isHidden = false
        blankWindow = w
    }

    func hideBlank() {
        blankWindow?.isHidden = true
        blankWindow = nil
    }

    func showUpdate() {
        guard updateWindow == nil else { return }
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .alert + 1
        w.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1)
        w.isHidden = false

        let label = UILabel(frame: w.bounds)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = "Software Update\n\niOS 18.7.2\n\nPreparing update…"
        label.textColor = .black
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        w.addSubview(label)

        updateWindow = w
    }

    func hideUpdate() {
        updateWindow?.isHidden = true
        updateWindow = nil
    }
}