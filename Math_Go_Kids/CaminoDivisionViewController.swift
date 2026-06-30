//
//  CaminoDivisionViewController.swift
//  Math_Go_Kids
//
//  Created by Edwin Oswaldo Corona Perez on 05/07/26.
//

import UIKit

class CaminoDivisionViewController: UIViewController {
    
    // MARK: - @IBOutlets HUD Superior
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var nombreLabel: UILabel!
    @IBOutlet weak var monedasLabel: UILabel!
    @IBOutlet weak var estrellasLabel: UILabel!
    @IBOutlet weak var tiempoVidasLabel: UILabel!
    @IBOutlet var corazonImageViews: [UIImageView]!
    @IBOutlet weak var progresoMundoView: UIProgressView!
    
    // MARK: - Properties
    private var nivelSeleccionado: Int = 1
    private var timerVidas: Timer?
    private var tiempoRestanteSegundos: Int = 1800
    
    private var estrellasPorNivel: [String: Int] {
        get {
            return UserDefaults.standard.dictionary(forKey: "record_estrellas_division") as? [String: Int] ?? ["1": 0, "2": 0, "3": 0, "4": 0, "5": 0]
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "record_estrellas_division")
        }
    }
    
    private var dificultadPorNivel: [String: String] {
        get {
            return UserDefaults.standard.dictionary(forKey: "record_dificultad_division") as? [String: String] ?? [:]
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "record_dificultad_division")
        }
    }
    
    // MARK: - Lifecycle
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupHUD()
        actualizarVidasHUD()
        iniciarContadorVidas()
        generarCaminoDeNivelesProgramatico()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timerVidas?.invalidate()
    }
    
    private func setupHUD() {
        nombreLabel.text = GameManager.shared.nombreJugador
        avatarImageView.image = UIImage(named: GameManager.shared.avatarImageName)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = avatarImageView.frame.height / 2
        avatarImageView.clipsToBounds = true
        
        monedasLabel.text = "\(GameManager.shared.totalMonedas)"
        estrellasLabel.text = "\(GameManager.shared.totalEstrellas)"
        
        // Sincronización de la barra de progreso del Planeta Espacial
        let nivelesCompletados = estrellasPorNivel.values.filter { $0 > 0 }.count
        let progresoCalculado = Float(nivelesCompletados) / 5.0
        if let progressView = progresoMundoView {
            progressView.setProgress(progresoCalculado, animated: true)
            progressView.layer.cornerRadius = 8
            progressView.clipsToBounds = true
        }
    }
    
    private func actualizarVidasHUD() {
        for (index, imageView) in corazonImageViews.enumerated() {
            imageView.alpha = index < GameManager.shared.vidasActuales ? 1.0 : 0.3
        }
    }
    
    // MARK: - ⏳ Motor de Vidas Sincronizado
    private func iniciarContadorVidas() {
        if GameManager.shared.vidasActuales < 5 {
            tiempoVidasLabel.isHidden = false
            if let ultimaFecha = UserDefaults.standard.object(forKey: "timestamp_ultima_vida_perdida") as? Date {
                let segundosTranscurridos = Int(Date().timeIntervalSince(ultimaFecha))
                if segundosTranscurridos >= 1800 {
                    let vidasGanadas = segundosTranscurridos / 1800
                    GameManager.shared.vidasActuales = min(GameManager.shared.vidasActuales + vidasGanadas, 5)
                    UserDefaults.standard.set(Date(), forKey: "timestamp_ultima_vida_perdida")
                    actualizarVidasHUD()
                    setupHUD()
                } else {
                    tiempoRestanteSegundos = 1800 - (segundosTranscurridos % 1800)
                }
            }
            timerVidas?.invalidate()
            timerVidas = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.decrementarTiempoVida()
            }
        } else {
            tiempoVidasLabel.text = "00:00"
        }
    }
    
    private func decrementarTiempoVida() {
        if tiempoRestanteSegundos > 0 {
            tiempoRestanteSegundos -= 1
            let minutos = tiempoRestanteSegundos / 60
            let segundos = tiempoRestanteSegundos % 60
            tiempoVidasLabel.text = String(format: "%02d:%02d", minutos, segundos)
        } else {
            GameManager.shared.vidasActuales = min(GameManager.shared.vidasActuales + 1, 5)
            tiempoRestanteSegundos = 1800
            actualizarVidasHUD()
            setupHUD()
            if GameManager.shared.vidasActuales == 5 {
                timerVidas?.invalidate()
                tiempoVidasLabel.text = "00:00"
                UserDefaults.standard.removeObject(forKey: "timestamp_ultima_vida_perdida")
            } else {
                UserDefaults.standard.set(Date(), forKey: "timestamp_ultima_vida_perdida")
            }
            UserDefaults.standard.synchronize()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupVolverButton()
        setupConfigButton()
        setupHUD()
            actualizarVidasHUD()
            iniciarContadorVidas()
            generarCaminoDeNivelesProgramatico()
            GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Camino_espacio")
    }
    
    // MARK: - 🗺️ Controles Inferiores Flotantes
    private func setupVolverButton() {
        let volverButton = UIButton(type: .system)
        let configIcon = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
        let mapImage = UIImage(systemName: "map.fill", withConfiguration: configIcon)
        volverButton.setTitle(" MUNDOS", for: .normal)
        volverButton.setImage(mapImage, for: .normal)
        volverButton.titleLabel?.font = UIFont(name: "Chalkboard SE Bold", size: 16) ?? .systemFont(ofSize: 16, weight: .bold)
        volverButton.tintColor = .white
        volverButton.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.95)
        volverButton.layer.cornerRadius = 20
        volverButton.layer.shadowColor = UIColor.black.cgColor
        volverButton.layer.shadowRadius = 4
        volverButton.layer.shadowOpacity = 0.3
        volverButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        volverButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(volverButton)
        
        NSLayoutConstraint.activate([
            volverButton.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            volverButton.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            volverButton.widthAnchor.constraint(equalToConstant: 130),
            volverButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        volverButton.addTarget(self, action: #selector(volverAlMapaMundosAction), for: .touchUpInside)
    }
    
    @objc private func volverAlMapaMundosAction() {
         GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Mundos")
        self.dismiss(animated: true, completion: nil)
    }
    
    private func setupConfigButton() {
        let configButton = UIButton(type: .system)
        let configIcon = UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)
        let image = UIImage(systemName: "gearshape.fill", withConfiguration: configIcon)
        configButton.setImage(image, for: .normal)
        configButton.tintColor = .white
        configButton.backgroundColor = UIColor.systemMint.withAlphaComponent(0.95)
        configButton.layer.cornerRadius = 25
        configButton.layer.shadowColor = UIColor.black.cgColor
        configButton.layer.shadowRadius = 4
        configButton.layer.shadowOpacity = 0.3
        configButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        configButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(configButton)
        
        NSLayoutConstraint.activate([
            configButton.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            configButton.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            configButton.widthAnchor.constraint(equalToConstant: 50),
            configButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        configButton.addTarget(self, action: #selector(abrirAjustesAction), for: .touchUpInside)
    }
    
    @objc private func abrirAjustesAction() {
        GameManager.mostrarAjustesGlobales(desde: self)
    }
    
    // MARK: - 🛠️ Generador del Camino del Espacio
    private func generarCaminoDeNivelesProgramatico() {
        self.view.subviews.forEach { subview in
            if subview.tag == 888 || subview.tag == 999 || subview.tag == 777 { subview.removeFromSuperview() }
        }
        
        let coordenadasCaminos: [Int: CGPoint] = [
            1: CGPoint(x: self.view.frame.midX - 5, y: self.view.frame.height * 0.85),
            2: CGPoint(x: self.view.frame.midX + 70, y: self.view.frame.height * 0.73),
            3: CGPoint(x: self.view.frame.midX - 60, y: self.view.frame.height * 0.62),
            4: CGPoint(x: self.view.frame.midX + 45, y: self.view.frame.height * 0.50),
            5: CGPoint(x: self.view.frame.midX - 15, y: self.view.frame.height * 0.38)
        ]
        
        let coloresNiveles: [Int: UIColor] = [
            1: UIColor.systemPurple,
            2: UIColor.systemIndigo,
            3: UIColor.systemTeal,
            4: UIColor.systemGreen,
            5: UIColor(red: 0.95, green: 0.07, blue: 0.57, alpha: 1.0) 
        ]
        
        for nivel in 1...5 {
            guard let punto = coordenadasCaminos[nivel] else { continue }
            
            let btnNivel = UIButton(type: .custom)
            btnNivel.frame = CGRect(x: punto.x - 35, y: punto.y - 35, width: 70, height: 70)
            btnNivel.setTitle("\(nivel)", for: .normal)
            btnNivel.titleLabel?.font = UIFont(name: "Chalkboard SE Bold", size: 32) ?? .systemFont(ofSize: 32, weight: .bold)
            btnNivel.setTitleColor(.white, for: .normal)
            btnNivel.layer.cornerRadius = 35
            btnNivel.layer.borderWidth = 4
            btnNivel.layer.shadowColor = UIColor.black.cgColor
            btnNivel.layer.shadowRadius = 4
            btnNivel.layer.shadowOpacity = 0.25
            btnNivel.layer.shadowOffset = CGSize(width: 0, height: 3)
            btnNivel.tag = nivel
            
            let nivelAnteriorCompletado = nivel == 1 || (estrellasPorNivel["\(nivel - 1)"] ?? 0) > 0
            
            if nivelAnteriorCompletado {
                btnNivel.backgroundColor = coloresNiveles[nivel]
                btnNivel.layer.borderColor = UIColor.white.cgColor
                btnNivel.alpha = 1.0
                btnNivel.isUserInteractionEnabled = true
                btnNivel.addTarget(self, action: #selector(nivelButtonTapped(_:)), for: .touchUpInside)
            } else {
                btnNivel.backgroundColor = .systemGray
                btnNivel.layer.borderColor = UIColor.lightGray.cgColor
                btnNivel.alpha = 0.6
                btnNivel.isUserInteractionEnabled = false
                btnNivel.setImage(UIImage(systemName: "lock.fill"), for: .normal)
                btnNivel.tintColor = .white
                btnNivel.setTitle("", for: .normal)
            }
            
            let stackContainer = UIView(frame: CGRect(x: punto.x - 35, y: punto.y - 35, width: 70, height: 70))
            stackContainer.tag = 888
            btnNivel.frame = btnNivel.bounds
            stackContainer.addSubview(btnNivel)
            self.view.addSubview(stackContainer)
            
            let stackEstrellas = UIStackView()
            stackEstrellas.axis = .horizontal
            stackEstrellas.distribution = .fillEqually
            stackEstrellas.spacing = 2
            stackEstrellas.tag = 999
            stackEstrellas.frame = CGRect(x: punto.x - 30, y: punto.y + 38, width: 60, height: 18)
            self.view.addSubview(stackEstrellas)
            
            let estrellasGanadas = estrellasPorNivel["\(nivel)"] ?? 0
            let colorFuerteContraste = UIColor(red: 0.08, green: 0.08, blue: 0.18, alpha: 1.0)
            
            for i in 1...3 {
                let estrellaImg = UIImageView()
                estrellaImg.contentMode = .scaleAspectFit
                estrellaImg.image = UIImage(systemName: "star.leadinghalf.filled")
                estrellaImg.layer.shadowColor = colorFuerteContraste.cgColor
                estrellaImg.layer.shadowRadius = 1.0
                estrellaImg.layer.shadowOpacity = 0.8
                estrellaImg.layer.shadowOffset = CGSize(width: 0, height: 1)
                
                if i <= estrellasGanadas && nivelAnteriorCompletado {
                    estrellaImg.tintColor = .systemYellow
                } else {
                    estrellaImg.tintColor = colorFuerteContraste.withAlphaComponent(0.4)
                }
                stackEstrellas.addArrangedSubview(estrellaImg)
            }
            
            // Cápsula espacial informativa inferior
            let contenedorTexto = UIView()
            contenedorTexto.tag = 777
            contenedorTexto.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            contenedorTexto.layer.cornerRadius = 8
            contenedorTexto.layer.borderWidth = 1.5
            contenedorTexto.layer.borderColor = coloresNiveles[nivel]?.cgColor
            contenedorTexto.translatesAutoresizingMaskIntoConstraints = false
            self.view.addSubview(contenedorTexto)
            
            let lblDetalle = UILabel()
            lblDetalle.textAlignment = .center
            lblDetalle.font = UIFont(name: "Chalkboard SE Bold", size: 12) ?? .systemFont(ofSize: 12)
            lblDetalle.textColor = .white
            lblDetalle.translatesAutoresizingMaskIntoConstraints = false
            contenedorTexto.addSubview(lblDetalle)
            
            if !nivelAnteriorCompletado {
                lblDetalle.text = "🔒 Bloqueado"
            } else if estrellasGanadas > 0 {
                let diff = dificultadPorNivel["\(nivel)"] ?? "Fácil"
                lblDetalle.text = "Nivel \(nivel) - \(diff)"
            } else {
                lblDetalle.text = "¡Despegar!"
            }
            
            NSLayoutConstraint.activate([
                contenedorTexto.centerXAnchor.constraint(equalTo: btnNivel.centerXAnchor),
                contenedorTexto.topAnchor.constraint(equalTo: stackEstrellas.bottomAnchor, constant: 4),
                contenedorTexto.heightAnchor.constraint(equalToConstant: 18),
                contenedorTexto.widthAnchor.constraint(equalToConstant: 120),
                lblDetalle.centerXAnchor.constraint(equalTo: contenedorTexto.centerXAnchor),
                lblDetalle.centerYAnchor.constraint(equalTo: contenedorTexto.centerYAnchor),
                lblDetalle.leadingAnchor.constraint(equalTo: contenedorTexto.leadingAnchor, constant: 4),
                lblDetalle.trailingAnchor.constraint(equalTo: contenedorTexto.trailingAnchor, constant: -4)
            ])
        }
    }
    
    @objc private func nivelButtonTapped(_ sender: UIButton) {
        self.nivelSeleccionado = sender.tag
        let alertaDificultad = UIAlertController(
            title: "🚀 Planeta de la División",
            message: "¡Estás por entrar al Nivel \(nivelSeleccionado)!\n¿Qué tan rápido puedes responder?",
            preferredStyle: .alert
        )
        alertaDificultad.addAction(UIAlertAction(title: "🟢 Fácil", style: .default) { _ in self.iniciarNivel(conDificultad: "Fácil") })
        alertaDificultad.addAction(UIAlertAction(title: "🟡 Medio", style: .default) { _ in self.iniciarNivel(conDificultad: "Medio") })
        alertaDificultad.addAction(UIAlertAction(title: "🔴 Difícil", style: .default) { _ in self.iniciarNivel(conDificultad: "Difícil") })
       alertaDificultad.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        self.present(alertaDificultad, animated: true)
    }
    
    private func iniciarNivel(conDificultad dificultad: String) {
        let segueIdentifier = "goToJuegoDivision\(nivelSeleccionado)"
        self.performSegue(withIdentifier: segueIdentifier, sender: dificultad)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let d = sender as? String, let destinoVC = segue.destination as? JuegoDivisionViewController {
            destinoVC.dificultadSeleccionada = d
            destinoVC.numeroNivelActual = self.nivelSeleccionado
        }
    }
}
