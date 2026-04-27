import Foundation

class TwilioManager {
    
    static let shared = TwilioManager()
    
    private init() {}
    
    func sendWhatsApp(to number: String, message: String) {
        
        guard let url = URL(string: "https://esp32-4256.twil.io/path_3makemsg") else {
            print("❌ Invalid Twilio URL")
            return
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "to", value: "whatsapp:" + number),
            URLQueryItem(name: "message", value: message)
        ]
        
        guard let finalURL = components?.url else {
            print("❌ Failed to build URL")
            return
        }
        
        URLSession.shared.dataTask(with: finalURL) { data, response, error in
            
            if let error = error {
                print("❌ WhatsApp Error:", error.localizedDescription)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📡 Status Code:", httpResponse.statusCode)
            }
            
            if let data = data,
               let result = String(data: data, encoding: .utf8) {
                print("✅ Twilio Response:", result)
            }
            
        }.resume()
    }
}
