//
//  GameManager.swift
//  Math_Go_Kids
//
//  Created by Edwin Oswaldo Corona Perez on 03/07/26.
//

import UIKit
import AVFoundation

class GameManager {
    static let shared = GameManager()
    
    // MARK: - Audio Engines Private Properties
    private var backgroundAudioPlayer: AVAudioPlayer?
    private var sfxAudioPlayer: AVAudioPlayer?
    private var pistaActual: String?
    
    // MARK: - Variables Persistentes del Perfil (UserDefaults)
    var nombreJugador: String {
        get { UserDefaults.standard.string(forKey: "nombreJugador") ?? "Aventurero" }
        set {
            UserDefaults.standard.set(newValue, forKey: "nombreJugador")
            UserDefaults.standard.synchronize()
        }
    }
    
    var avatarImageName: String {
        get { UserDefaults.standard.string(forKey: "avatarImageName") ?? "Buho" }
        set {
            UserDefaults.standard.set(newValue, forKey: "avatarImageName")
            UserDefaults.standard.synchronize()
        }
    }
    
    var totalMonedas: Int {
        get { UserDefaults.standard.integer(forKey: "totalMonedas") }
        set {
            UserDefaults.standard.set(newValue, forKey: "totalMonedas")
            UserDefaults.standard.synchronize()
        }
    }
    
    var totalEstrellas: Int {
        get { UserDefaults.standard.integer(forKey: "totalEstrellas") }
        set {
            UserDefaults.standard.set(newValue, forKey: "totalEstrellas")
            UserDefaults.standard.synchronize()
        }
    }
    
    var vidasActuales: Int {
        get {
            if UserDefaults.standard.object(forKey: "vidasActuales") == nil { return 5 }
            return UserDefaults.standard.integer(forKey: "vidasActuales")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "vidasActuales")
            UserDefaults.standard.synchronize()
        }
    }
    
    // ✨ INYECCIÓN PREMIUM GLOBAL: Maneja si el niño ya compró el avatar secreto
    var comproAvatarPremium: Bool {
        get { UserDefaults.standard.bool(forKey: "comproAvatarPremium") }
        set {
            UserDefaults.standard.set(newValue, forKey: "comproAvatarPremium")
            UserDefaults.standard.synchronize()
        }
    }
    
    // MARK: - 🎵 Motor Global de Música de Fondo (BGM)
    
    func reproducirMusicaDeFondo(nombreArchivo: String, extensionArchivo: String = "mp3") {
        guard !UserDefaults.standard.bool(forKey: "musicOff") else {
            detenerMusicaDeFondo()
            return
        }
        
        if pistaActual == nombreArchivo && backgroundAudioPlayer?.isPlaying == true { return }
        
        guard let url = Bundle.main.url(forResource: nombreArchivo, withExtension: extensionArchivo) else {
            print("⚠️ Archivo de música de fondo no encontrado: \(nombreArchivo).\(extensionArchivo)")
            return
        }
        
        do {
            backgroundAudioPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundAudioPlayer?.numberOfLoops = -1
            backgroundAudioPlayer?.volume = 0.35
            backgroundAudioPlayer?.prepareToPlay()
            backgroundAudioPlayer?.play()
            pistaActual = nombreArchivo
        } catch {
            print("⚠️ Error al inicializar la música de fondo: \(error.localizedDescription)")
        }
    }
    
    func detenerMusicaDeFondo() {
        backgroundAudioPlayer?.stop()
        pistaActual = nil
    }
    
    func detenerEfectosSonido() {
        sfxAudioPlayer?.stop()
    }
    
    // MARK: - 🔊 Motor de Efectos de Sonido Cortos (SFX)
    
    func reproducirEfectoSonido(nombreSFX: String, extensionArchivo: String = "mp3") {
        guard !UserDefaults.standard.bool(forKey: "musicOff") else { return }
        
        guard let url = Bundle.main.url(forResource: nombreSFX, withExtension: extensionArchivo) else {
            print("⚠️ Archivo de efecto no encontrado: \(nombreSFX).\(extensionArchivo)")
            return
        }
        
        do {
            sfxAudioPlayer = try AVAudioPlayer(contentsOf: url)
            sfxAudioPlayer?.volume = 0.65
            sfxAudioPlayer?.prepareToPlay()
            sfxAudioPlayer?.play()
        } catch {
            print("⚠️ Error al reproducir el efecto de sonido: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Alerta de Ajustes Global y Centralizada
    func abrirPanelConfiguracionUnificado(desde vc: UIViewController) {
        GameManager.mostrarAjustesGlobales(desde: vc)
    }
    
    static func mostrarAjustesGlobales(desde vc: UIViewController) {
        let alertaConfig = UIAlertController(
            title: "⚙️ AJUSTES DE AVENTURA",
            message: "Perfil Activo: \(GameManager.shared.nombreJugador)\n¿Qué deseas hacer?",
            preferredStyle: .alert
        )
        
        let musicaTxt = "🎵 Música: " + (UserDefaults.standard.bool(forKey: "musicOff") ? "OFF" : "ON")
        
        alertaConfig.addAction(UIAlertAction(title: musicaTxt, style: .default) { _ in
            let state = UserDefaults.standard.bool(forKey: "musicOff")
            UserDefaults.standard.set(!state, forKey: "musicOff")
            UserDefaults.standard.synchronize()
            
            if !state {
                GameManager.shared.detenerMusicaDeFondo()
            } else {
                GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Math_Go_Kids")
            }
        })
        
        alertaConfig.addAction(UIAlertAction(title: "👤 Cerrar Sesión (Borrar Perfil)", style: .destructive) { _ in
            UserDefaults.standard.removeObject(forKey: "nombreJugador")
            UserDefaults.standard.removeObject(forKey: "avatarImageName")
            UserDefaults.standard.removeObject(forKey: "totalMonedas")
            UserDefaults.standard.removeObject(forKey: "totalEstrellas")
            UserDefaults.standard.removeObject(forKey: "comproAvatarPremium")
            
            UserDefaults.standard.removeObject(forKey: "record_estrellas_sumas")
            UserDefaults.standard.removeObject(forKey: "record_estrellas_restas")
            UserDefaults.standard.removeObject(forKey: "record_estrellas_multi")
            UserDefaults.standard.removeObject(forKey: "record_estrellas_division")
            
            UserDefaults.standard.removeObject(forKey: "record_dificultad_sumas")
            UserDefaults.standard.removeObject(forKey: "record_dificultad_restas")
            UserDefaults.standard.removeObject(forKey: "record_dificultad_multi")
            UserDefaults.standard.removeObject(forKey: "record_dificultad_division")
            
            UserDefaults.standard.removeObject(forKey: "timestamp_ultima_vida_perdida")
            UserDefaults.standard.set(5, forKey: "vidasActuales")
            UserDefaults.standard.synchronize()
            
            GameManager.shared.detenerMusicaDeFondo()
            print("🧹 Sesión borrada localmente. Reiniciando juego...")
            
            if let rootVC = vc.storyboard?.instantiateInitialViewController() {
                rootVC.modalPresentationStyle = .fullScreen
                vc.present(rootVC, animated: true, completion: nil)
            }
        })
        
        alertaConfig.addAction(UIAlertAction(title: "Volver a la Aventura", style: .cancel))
        vc.present(alertaConfig, animated: true)
    }
    
    private init() {} // Singleton
}
