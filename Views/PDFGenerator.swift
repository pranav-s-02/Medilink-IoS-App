import Foundation
import UIKit

class PDFGenerator {
    
    static func generatePrescriptionPDF(
        patientName: String,
        age: String,
        gender: String,
        diagnosis: String,
        medicines: [Medicine]
    ) -> URL? {
        
        let fileName = "Prescription-\(UUID().uuidString.prefix(5)).pdf"
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(fileName)
        
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        
        do {
            try renderer.writePDF(to: url) { context in
                
                context.beginPage()
                
                let margin: CGFloat = 40
                let usableWidth = pageRect.width - (margin * 2)
                
                var y: CGFloat = 50
                
                // MARK: - Fonts
                
                let titleFont = UIFont.boldSystemFont(ofSize: 24)
                let sectionFont = UIFont.boldSystemFont(ofSize: 18)
                let bodyFont = UIFont.systemFont(ofSize: 15)
                
                // MARK: - Helpers
                
                func drawText(_ text: String, font: UIFont, yPos: CGFloat) -> CGFloat {
                    
                    let attributes: [NSAttributedString.Key: Any] = [
                        .font: font
                    ]
                    
                    let attributedText = NSAttributedString(string: text, attributes: attributes)
                    
                    let textRect = CGRect(
                        x: margin,
                        y: yPos,
                        width: usableWidth,
                        height: .greatestFiniteMagnitude
                    )
                    
                    let size = attributedText.boundingRect(
                        with: CGSize(width: usableWidth, height: .greatestFiniteMagnitude),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        context: nil
                    )
                    
                    attributedText.draw(in: CGRect(
                        x: margin,
                        y: yPos,
                        width: usableWidth,
                        height: ceil(size.height)
                    ))
                    
                    return ceil(size.height)
                }
                
                // MARK: - Title
                
                let title = "PRESCRIPTION"
                let titleSize = title.size(withAttributes: [.font: titleFont])
                
                title.draw(
                    at: CGPoint(
                        x: (pageRect.width - titleSize.width) / 2,
                        y: y
                    ),
                    withAttributes: [.font: titleFont]
                )
                
                y += 50
                
                // MARK: - Patient Info
                
                y += drawText("Patient: \(patientName)", font: bodyFont, yPos: y) + 8
                y += drawText("Age / Gender: \(age) / \(gender)", font: bodyFont, yPos: y) + 20
                
                // MARK: - Diagnosis
                
                y += drawText("Diagnosis", font: sectionFont, yPos: y) + 4
                y += drawText(diagnosis, font: bodyFont, yPos: y) + 20
                
                // MARK: - Medicines
                
                y += drawText("Medicines", font: sectionFont, yPos: y) + 10
                
                for med in medicines {
                    
                    y += drawText("• \(med.name)", font: sectionFont, yPos: y) + 4
                    y += drawText("Dosage: \(med.dosage)", font: bodyFont, yPos: y)
                    y += drawText("Time: \(med.time)", font: bodyFont, yPos: y)
                    y += drawText("Duration: \(med.duration)", font: bodyFont, yPos: y) + 14
                    
                    // ✅ Prevent overflow → New page
                    if y > pageRect.height - 80 {
                        context.beginPage()
                        y = 50
                    }
                }
                
                // MARK: - Advice
                
                y += 10
                y += drawText("Advice", font: sectionFont, yPos: y) + 4
                y += drawText("• Follow medicine timings properly", font: bodyFont, yPos: y)
                y += drawText("• Stay hydrated", font: bodyFont, yPos: y)
                y += drawText("• Take adequate rest", font: bodyFont, yPos: y)
            }
            
            print("✅ PDF Created at:", url)
            return url
            
        } catch {
            print("❌ PDF generation failed:", error.localizedDescription)
            return nil
        }
    }
}
