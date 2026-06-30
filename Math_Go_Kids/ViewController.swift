//
//  ViewController.swift
//  Math_Go_Kids
//
//  Created by Edwin Oswaldo Corona Perez on 04/06/26.
//

import UIKit

class ViewController: UIViewController {
    
    // MARK: - @IBOutlets
    @IBOutlet weak var progressView: UIProgressView!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    
    // MARK: - Properties
    private var timer: Timer?
    private var currentProgress: Float = 0.1
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupProgressViewStyle()
        startLoadingSimulation()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
          GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Math_Go_Kids")
    }
    
    // MARK: - UI Setup
    private func setupProgressViewStyle() {
        progressView.progress = currentProgress
        progressView.trackTintColor = UIColor.systemGray5
        progressView.progressTintColor = UIColor.systemYellow
        
        progressView.transform = CGAffineTransform(scaleX: 1.0, y: 6.0)
        
        progressView.layer.cornerRadius = progressView.frame.height / 2
        progressView.clipsToBounds = true
        
        progressView.layer.shadowColor = UIColor.systemYellow.cgColor
        progressView.layer.shadowRadius = 15.0
        progressView.layer.shadowOpacity = 0.9
        progressView.layer.shadowOffset = CGSize(width: 0, height: 0)
        progressView.layer.masksToBounds = false
    }
    
    // MARK: - Loading Simulation
    private func startLoadingSimulation() {
        updateLoadingUI(progress: currentProgress)
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            
            self.currentProgress = min(self.currentProgress + 0.010, 1.0)
            self.progressView.setProgress(self.currentProgress, animated: true)
            self.updateLoadingUI(progress: self.currentProgress)
            
            if self.currentProgress >= 1.0 {
                timer.invalidate()
                self.navigateToNextScreen()
            }
        }
    }
    
    private func updateLoadingUI(progress: Float) {
        let percentage = Int(min(progress, 1.0) * 100)
        percentLabel?.text = "Cargando... \(percentage)%"
        
        if percentage >= 90 {
            statusLabel?.text = "¡Todo listo para la aventura!"
        } else if percentage >= 50 {
            statusLabel?.text = "¡Conectando a nuestro universo mágico!"
        } else if percentage >= 15 {
            statusLabel?.text = "¡Iniciando el viaje!"
        } else {
            statusLabel?.text = "¡Prendiendo motores!"
        }
    }
    
    // MARK: - Navigation
    private func navigateToNextScreen() {
        print("¡Carga completa! Validando sesión del jugador...")
        
        let nombreGuardado = UserDefaults.standard.string(forKey: "nombreJugador") ?? ""
        
        if !nombreGuardado.isEmpty {
            print("👤 Sesión detectada: ¡Hola de nuevo, \(nombreGuardado)! Directo al Mapa.")
            self.performSegue(withIdentifier: "goToWorldsDirect", sender: self)
        } else {
            print("🆕 No hay sesión activa. Enviando a selección de Avatar.")
            self.performSegue(withIdentifier: "goToProfile", sender: self)
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "goToWorldsDirect" {
            if let destinoVC = segue.destination as? MundosViewController {
                destinoVC.nombreJugador = GameManager.shared.nombreJugador
                destinoVC.avatarImageName = GameManager.shared.avatarImageName
            }
        }
    }
    
    deinit {
        timer?.invalidate()
    }
}
