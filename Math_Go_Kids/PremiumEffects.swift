//
//  PremiumEffects.swift
//  Math_Go_Kids
//
//  Created by Edwin Oswaldo Corona Perez on 07/07/26.
//

import Foundation
import UIKit

class VisualEffectsManager {
    
    static let shared = VisualEffectsManager()

    func lanzarConfeti(en vista: UIView) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: vista.frame.size.width / 2, y: -10)
        emitter.emitterShape = .line
        emitter.emitterSize = CGSize(width: vista.frame.size.width, height: 2)
        
        let colores: [UIColor] = [.systemRed, .systemBlue, .systemYellow, .systemGreen, .systemPink, .systemCyan]
        
        let cells: [CAEmitterCell] = colores.map { color in
            let cell = CAEmitterCell()
            cell.birthRate = 10
            cell.lifetime = 5.0
            cell.velocity = CGFloat.random(in: 100...200)
            cell.velocityRange = 50
            cell.emissionLongitude = .pi
            cell.emissionRange = .pi / 4
            cell.spin = 2
            cell.spinRange = 3
            cell.scale = 0.1
            cell.scaleRange = 0.05
            cell.contents = crearImagenConfeti(color: color).cgImage
            return cell
        }
        
        emitter.emitterCells = cells
        vista.layer.addSublayer(emitter)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            emitter.birthRate = 0
        }
    }

    func volarMonedas(desde origen: CGPoint, hacia destino: CGPoint, en vista: UIView) {
        for i in 0..<10 {
            let moneda = UIImageView(image: UIImage(systemName: "dollarsign.circle.fill"))
            moneda.tintColor = .systemYellow
            moneda.frame = CGRect(x: origen.x, y: origen.y, width: 30, height: 30)
            moneda.alpha = 0
            vista.addSubview(moneda)
            
            UIView.animateKeyframes(withDuration: 1.2, delay: Double(i) * 0.05, options: [], animations: {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.2) {
                    moneda.alpha = 1
                    moneda.center = CGPoint(x: origen.x + CGFloat.random(in: -50...50),
                                            y: origen.y + CGFloat.random(in: -50...50))
                }
                UIView.addKeyframe(withRelativeStartTime: 0.2, relativeDuration: 0.8) {
                    moneda.center = destino
                    moneda.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
                }
                UIView.addKeyframe(withRelativeStartTime: 0.9, relativeDuration: 0.1) {
                    moneda.alpha = 0
                }
            }) { _ in
                moneda.removeFromSuperview()
            }
        }
    }

    private func crearImagenConfeti(color: UIColor) -> UIImage {
        let size = CGSize(width: 12, height: 12)
        UIGraphicsBeginImageContext(size)
        let context = UIGraphicsGetCurrentContext()!
        context.setFillColor(color.cgColor)
        context.fill(CGRect(origin: .zero, size: size))
        let image = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return image
    }
}
