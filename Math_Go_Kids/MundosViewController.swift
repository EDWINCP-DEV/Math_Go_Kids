//
//  MundosViewController.swift
//  Math_Go_Kids
//
//  Created by Leticia Sanchez Hernandez on 24/06/26.
//

import UIKit

class MundosViewController: UIViewController {

    // MARK: - @IBOutlets UI Superior (HUD)
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var nombreLabel: UILabel!
    @IBOutlet weak var progresoMundoView: UIProgressView!
    @IBOutlet weak var monedasLabel: UILabel!
    @IBOutlet weak var estrellasLabel: UILabel!
    @IBOutlet weak var tiempoVidasLabel: UILabel!
    
    @IBOutlet var corazonImageViews: [UIImageView]!
    
    // MARK: - @IBOutlets de los Mundos (Scrollview)
    @IBOutlet weak var bosqueSumasButton: UIButton!
    @IBOutlet weak var islasRestasButton: UIButton!
    @IBOutlet weak var castilloMultiplicacionButton: UIButton!
    @IBOutlet weak var planetaDivisionButton: UIButton!
    
    // MARK: - Data Properties (Sincronizadas con GameManager)
    var nombreJugador: String {
        get { GameManager.shared.nombreJugador }
        set { GameManager.shared.nombreJugador = newValue }
    }
    var avatarImageName: String {
        get { GameManager.shared.avatarImageName }
        set { GameManager.shared.avatarImageName = newValue }
    }
    
    // MARK: - Gameplay Variables
    private var timerVidas: Timer?
    private var tiempoRestanteSegundos: Int = 1800

    // MARK: - Lifecycle
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupHUD()
        cargarDatosJugador()
        actualizarInterfazVidas()
        iniciarContadorVidas()
        
        GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Mundos")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timerVidas?.invalidate()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupMundosButtonsStyle()
        setupConfigButton()
    }
    
    // MARK: - UI Configuration
    private func setupHUD() {
        guard let avatar = avatarImageView else { return }
            
            avatar.contentMode = .scaleAspectFill
            avatar.layer.cornerRadius = avatar.frame.height / 2
            avatar.clipsToBounds = true
            
            avatar.isUserInteractionEnabled = true
            avatar.gestureRecognizers?.forEach { avatar.removeGestureRecognizer($0) }
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(avatarTappedAction))
            avatar.addGestureRecognizer(tapGesture)
        
        let recordsSumas = UserDefaults.standard.dictionary(forKey: "record_estrellas_sumas") as? [String: Int] ?? [:]
        let recordsRestas = UserDefaults.standard.dictionary(forKey: "record_estrellas_restas") as? [String: Int] ?? [:]
        let recordsMulti = UserDefaults.standard.dictionary(forKey: "record_estrellas_multi") as? [String: Int] ?? [:]
        let recordsDiv = UserDefaults.standard.dictionary(forKey: "record_estrellas_division") as? [String: Int] ?? [:]
        
        let totalCompletados = recordsSumas.values.filter { $0 > 0 }.count +
                               recordsRestas.values.filter { $0 > 0 }.count +
                               recordsMulti.values.filter { $0 > 0 }.count +
                               recordsDiv.values.filter { $0 > 0 }.count
        
        let progresoCalculado = Float(totalCompletados) / 20.0
        progresoMundoView.setProgress(progresoCalculado, animated: true)
        progresoMundoView.layer.cornerRadius = 8
        progresoMundoView.clipsToBounds = true
        
        monedasLabel.text = "\(GameManager.shared.totalMonedas)"
        estrellasLabel.text = "\(GameManager.shared.totalEstrellas)"
    }

    @objc private func avatarTappedAction() {
        GameManager.shared.reproducirEfectoSonido(nombreSFX: "click")
        
        if let profileVC = storyboard?.instantiateViewController(withIdentifier: "ProfileViewController") {
            profileVC.modalPresentationStyle = .fullScreen
            self.present(profileVC, animated: true, completion: nil)
        } else {
            print("⚠️ Error: No se encontró 'ProfileViewController' en Storyboard.")
        }
    }
    
    private func cargarDatosJugador() {
        nombreLabel.text = nombreJugador.isEmpty ? "Aventurero" : nombreJugador
        
        avatarImageView.image = UIImage(named: GameManager.shared.avatarImageName)
    }
    
    private func setupMundosButtonsStyle() {
        let mundosButtons = [bosqueSumasButton, islasRestasButton, castilloMultiplicacionButton, planetaDivisionButton]
        mundosButtons.forEach { button in
            button?.layer.cornerRadius = 25
            button?.clipsToBounds = true
        }
    }
    
    private func setupConfigButton() {
        let configButton = UIButton(type: .system)
        let configImage = UIImage(systemName: "gearshape.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 28, weight: .bold))
        configButton.setImage(configImage, for: .normal)
        configButton.tintColor = .white
        
        configButton.backgroundColor = UIColor.systemMint.withAlphaComponent(0.85)
        configButton.layer.cornerRadius = 30
        configButton.layer.shadowRadius = 6
        configButton.layer.shadowOpacity = 0.3
        configButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        
        configButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(configButton)
        
        NSLayoutConstraint.activate([
            configButton.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            configButton.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            configButton.widthAnchor.constraint(equalToConstant: 60),
            configButton.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        configButton.addTarget(self, action: #selector(abrirPanelConfiguracion(_:)), for: .touchUpInside)
    }
    
    @objc private func abrirPanelConfiguracion(_ sender: UIButton) {
        GameManager.mostrarAjustesGlobales(desde: self)
    }
    
    private func iniciarContadorVidas() {
        if GameManager.shared.vidasActuales < 5 {
            tiempoVidasLabel.isHidden = false
            
            if let ultimaFecha = UserDefaults.standard.object(forKey: "timestamp_ultima_vida_perdida") as? Date {
                let segundosTranscurridos = Int(Date().timeIntervalSince(ultimaFecha))
                
                if segundosTranscurridos >= 1800 {
                    let vidasGanadas = segundosTranscurridos / 1800
                    GameManager.shared.vidasActuales = min(GameManager.shared.vidasActuales + vidasGanadas, 5)
                    UserDefaults.standard.set(Date(), forKey: "timestamp_ultima_vida_perdida")
                    actualizarInterfazVidas()
                    setupHUD()
                } else {
                    tiempoRestanteSegundos = 1800 - (segundosTranscurridos % 1800)
                }
            }
            
            timerVidas?.invalidate()
            timerVidas = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.decrementarTiempo()
            }
        } else {
            tiempoVidasLabel.text = "00:00"
        }
    }
    
    private func decrementarTiempo() {
        if tiempoRestanteSegundos > 0 {
            tiempoRestanteSegundos -= 1
            let minutes = tiempoRestanteSegundos / 60
            let seconds = tiempoRestanteSegundos % 60
            tiempoVidasLabel.text = String(format: "%02d:%02d", minutes, seconds)
        } else {
            GameManager.shared.vidasActuales = min(GameManager.shared.vidasActuales + 1, 5)
            tiempoRestanteSegundos = 1800
            actualizarInterfazVidas()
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
    
    private func actualizarInterfazVidas() {
        for (index, imageView) in corazonImageViews.enumerated() {
            imageView.alpha = index < GameManager.shared.vidasActuales ? 1.0 : 0.3
        }
    }
    
    @IBAction func mundoButtonTapped(_ sender: UIButton) {
        let introVC = IntroMundoViewController()
        introVC.modalPresentationStyle = .overFullScreen
        
        var identifierSegue = ""
        
        switch sender.tag {
        case 10:
            introVC.tituloMundo = "Bosque de las Sumas"
            introVC.descripcionMundo = "¡Ayuda a los animalitos a recolectar frutas sumando números mágicos!"
            introVC.videoMundoName = "Bosque"
            identifierSegue = "goToLevels_Sumas"
            
        case 20:
            introVC.tituloMundo = "Islas de las Restas"
            introVC.descripcionMundo = "¡Navega por las islas y quita los obstáculos restando correctamente!"
            introVC.videoMundoName = "Playa"
            identifierSegue = "goToLevels_Restas"
            
        case 30:
            introVC.tituloMundo = "Castillo de la Multiplicación"
            introVC.descripcionMundo = "¡Sube las torres del castillo multiplicando y superando los retos!"
            introVC.videoMundoName = "Castillo"
            identifierSegue = "goToLevels_Multi"
            
        case 40:
            introVC.tituloMundo = "Planeta de la División"
            introVC.descripcionMundo = "¡Viaja por el espacio y reparte los cristales dividiendo con exactitud!"
            introVC.videoMundoName = "Planeta"
            identifierSegue = "goToLevels_Division"
            
        default:
            return
        }
        
        introVC.completion = { [weak self] in
            if !identifierSegue.isEmpty {
                self?.performSegue(withIdentifier: identifierSegue, sender: self)
            }
        }
        
        self.present(introVC, animated: true)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        print("Transición en progreso a través del Segue: \(segue.identifier ?? "Desconocido")")
    }

    deinit {
        timerVidas?.invalidate()
    }
}
