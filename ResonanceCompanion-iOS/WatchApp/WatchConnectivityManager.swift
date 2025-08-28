import Foundation
import WatchConnectivity

class WatchConnectivityManager: NSObject, ObservableObject {
    @Published var isPhoneReachable = false
    @Published var lastMessage: String = ""
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
        }
    }
    
    func activate() {
        if WCSession.isSupported() {
            WCSession.default.activate()
        }
    }
    
    func sendMessage(_ message: [String: Any]) {
        guard WCSession.default.isReachable else {
            print("Phone is not reachable")
            // Store message to send later when phone becomes reachable
            sendViaTransfer(message)
            return
        }
        
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("Failed to send message: \(error)")
            // Fallback to transfer
            self.sendViaTransfer(message)
        }
    }
    
    private func sendViaTransfer(_ message: [String: Any]) {
        // Use transferUserInfo as fallback - it will queue messages
        WCSession.default.transferUserInfo(message)
    }
}

// MARK: - WCSessionDelegate
extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isPhoneReachable = session.isReachable
        }
        
        if let error = error {
            print("WCSession activation failed: \(error)")
        } else {
            print("WCSession activated with state: \(activationState.rawValue)")
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isPhoneReachable = session.isReachable
        }
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            if let text = message["text"] as? String {
                self.lastMessage = text
            }
        }
    }
}