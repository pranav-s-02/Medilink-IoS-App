import Foundation

class CallManager {
    
    static let shared = CallManager()
    private init() {}
    
    func triggerCall() {
        
        guard let url = URL(string: "https://esp32-4256.twil.io/path_2makeCall") else {
            print("❌ Invalid Twilio URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { _, response, error in
            
            if let error = error {
                print("❌ Call failed:", error.localizedDescription)
                return
            }
            
            print("📞 Twilio call triggered successfully!")
            
        }.resume()
    }
}
