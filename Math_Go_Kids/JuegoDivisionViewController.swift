//
//  JuegoDivisionViewController.swift
//  Math_Go_Kids
//
//  Created by Edwin Oswaldo Corona Perez on 05/07/26.
//

import UIKit

class JuegoDivisionViewController: UIViewController {

    // MARK: - @IBOutlets del Juego
    @IBOutlet weak var operacionLabel: UILabel!
    @IBOutlet weak var opcionAButton: UIButton!
    @IBOutlet weak var opcionBButton: UIButton!
    @IBOutlet weak var opcionCButton: UIButton!
    @IBOutlet weak var opcionDButton: UIButton!
    
    // MARK: - Properties
    var dificultadSeleccionada: String = "Fácil"
    var numeroNivelActual: Int = 1
    
    private var juegoTimer: Timer?
    private var tiempoLimiteTotal: Int = 60
    private var tiempoRestantePartida: Int = 60
    private var respuestaCorrecta: Int = 0
    private let cronometroLabelProgramatico = UILabel()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configurarTiempoSegunDificultad()
        setupCronometroLabelProgramatico()
        generarOperacionMatematica()
        iniciarCronometroJuego()
        setupButtonsStyle()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // ✨ MÚSICA INTEGRADA NATIVA: Usamos exactamente tu archivo "Math_Go_Kids" para el juego
        GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Math_Go_Kids")
    }
    
    // MARK: - ⏳ Cronómetro Programático Unificado (Hasta Arriba ✨)
    private func setupCronometroLabelProgramatico() {
        cronometroLabelProgramatico.textAlignment = .center
        cronometroLabelProgramatico.textColor = .white
        cronometroLabelProgramatico.font = UIFont(name: "Chalkboard SE Bold", size: 26) ?? .systemFont(ofSize: 26, weight: .bold)
        
        cronometroLabelProgramatico.layer.shadowColor = UIColor.black.cgColor
        cronometroLabelProgramatico.layer.shadowRadius = 3.0
        cronometroLabelProgramatico.layer.shadowOpacity = 0.9
        cronometroLabelProgramatico.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        cronometroLabelProgramatico.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(cronometroLabelProgramatico)
        
        NSLayoutConstraint.activate([
            cronometroLabelProgramatico.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            cronometroLabelProgramatico.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 12),
            cronometroLabelProgramatico.widthAnchor.constraint(equalToConstant: 340),
            cronometroLabelProgramatico.heightAnchor.constraint(equalToConstant: 45)
        ])
        actualizarLabelTiempo()
    }
    
    // MARK: - 🔘 Estilo de Botones (Alto Contraste y Lectura Infantil ✨)
    private func setupButtonsStyle() {
        let botones = [opcionAButton, opcionBButton, opcionCButton, opcionDButton]
        let fuenteGrande = UIFont(name: "Chalkboard SE Bold", size: 42) ?? .systemFont(ofSize: 42, weight: .black)
        
        botones.forEach { boton in
            guard let b = boton else { return }
            b.layer.cornerRadius = 20
            b.clipsToBounds = true
            
            if #available(iOS 15.0, *) {
                var config = b.configuration ?? UIButton.Configuration.filled()
                config.baseForegroundColor = .white
                
                var container = AttributeContainer()
                container.font = fuenteGrande
                config.attributedTitle = AttributedString("\(b.titleLabel?.text ?? "")", attributes: container)
                b.configuration = config
            } else {
                b.setTitleColor(.white, for: .normal)
                b.titleLabel?.font = fuenteGrande
            }
            
            // Sombras 3D
            b.layer.shadowColor = UIColor.black.cgColor
            b.layer.shadowRadius = 4
            b.layer.shadowOpacity = 0.3
            b.layer.shadowOffset = CGSize(width: 0, height: 4)
            b.layer.masksToBounds = false
        }
    }

    private func configurarTiempoSegunDificultad() {
        switch dificultadSeleccionada {
        case "Fácil": tiempoLimiteTotal = 120
        case "Medio": tiempoLimiteTotal = 60
        case "Difícil": tiempoLimiteTotal = 30
        default: tiempoLimiteTotal = 60
        }
        tiempoRestantePartida = tiempoLimiteTotal
    }
    
    // MARK: - 🧮 Motor de Divisiones Exactas
    private func generarOperacionMatematica() {
        var divisor = 2
        
        switch numeroNivelActual {
        case 1:
            divisor = Int.random(in: 2...4)
            respuestaCorrecta = Int.random(in: 1...5)
        case 2:
            divisor = Int.random(in: 2...5)
            respuestaCorrecta = Int.random(in: 2...9)
        case 3:
            divisor = Int.random(in: 4...8)
            respuestaCorrecta = Int.random(in: 3...9)
        default:
            divisor = Int.random(in: 3...10)
            respuestaCorrecta = Int.random(in: 2...10)
        }
        
        let dividendo = respuestaCorrecta * divisor
        
        if let lbl = operacionLabel {
            lbl.text = "\(dividendo) ÷ \(divisor)"
            lbl.font = UIFont(name: "Chalkboard SE Bold", size: 26) ?? .systemFont(ofSize: 26, weight: .black)
            lbl.textColor = UIColor(red: 0.30, green: 0.15, blue: 0.45, alpha: 1.0)
        }
        
        var opciones = Set<Int>()
        opciones.insert(respuestaCorrecta)
        
        while opciones.count < 4 {
            let desvio = Int.random(in: -4...4)
            let respuestaFalsa = respuestaCorrecta + desvio
            if respuestaFalsa > 0 && respuestaFalsa != respuestaCorrecta {
                opciones.insert(respuestaFalsa)
            }
        }
        
        let opcionesMezcladas = Array(opciones).shuffled()
        
        let botones = [opcionAButton, opcionBButton, opcionCButton, opcionDButton]
        let fuenteGrande = UIFont(name: "Chalkboard SE Bold", size: 42) ?? .systemFont(ofSize: 42, weight: .black)
        
        for (index, boton) in botones.enumerated() {
            guard let b = boton else { continue }
            let valorOpcion = "\(opcionesMezcladas[index])"
            
            if #available(iOS 15.0, *) {
                var config = b.configuration ?? UIButton.Configuration.filled()
                config.baseForegroundColor = .white
                var container = AttributeContainer()
                container.font = fuenteGrande
                config.attributedTitle = AttributedString(valorOpcion, attributes: container)
                b.configuration = config
            } else {
                b.setTitle(valorOpcion, for: .normal)
            }
        }
    }
    
    @objc @IBAction func respuestaTapped(_ sender: UIButton) {
        GameManager.shared.reproducirEfectoSonido(nombreSFX: "click")
        
        var textoTitulo = ""
        if #available(iOS 15.0, *), let attributedTitle = sender.configuration?.attributedTitle {
            textoTitulo = String(attributedTitle.characters)
        } else {
            textoTitulo = sender.titleLabel?.text ?? ""
        }
        
        let textoLimpio = textoTitulo.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        guard let respuestaDelNino = Int(textoLimpio) else { return }
        
        juegoTimer?.invalidate()
        if respuestaDelNino == respuestaCorrecta {
            calcularEstrellasYGanar()
        } else {
            nivelPerdidoPorError()
        }
    }
    
    private func calcularEstrellasYGanar() {
        let tiempoEmpleado = tiempoLimiteTotal - tiempoRestantePartida
        let porcentajeTiempoUsado = Float(tiempoEmpleado) / Float(tiempoLimiteTotal)
        
        var estrellasConquistadas = 1
        if porcentajeTiempoUsado <= 0.30 { estrellasConquistadas = 3 }
        else if porcentajeTiempoUsado <= 0.65 { estrellasConquistadas = 2 }
        var premioMonedas = 10
            switch dificultadSeleccionada {
            case "Medio":   premioMonedas = 20
            case "Difícil": premioMonedas = 30
            default:        premioMonedas = 10
            }
        
        GameManager.shared.totalMonedas += premioMonedas
        GameManager.shared.totalEstrellas += estrellasConquistadas
        
        // ====================================================================
        // ✨ AJUSTA ESTAS DOS LÍNEAS EN CADA ARCHIVO SEGÚN CORRESPONDA ✨
        // ====================================================================
        let llaveMundo = "division"       // ➔ Usa "sumas", "restas", "multi" o "division"
        let musicaCamino = "Camino_castillo" // ➔ Usa "bgm_camino_sumas" (para sumas/restas) o "bgm_camino_multi" (para multi/div)
        // ====================================================================
        
        // Guardado de Estrellas Dinámico
        var records = UserDefaults.standard.dictionary(forKey: "record_estrellas_\(llaveMundo)") as? [String: Int] ?? [:]
        records["\(numeroNivelActual)"] = max(records["\(numeroNivelActual)"] ?? 0, estrellasConquistadas)
        UserDefaults.standard.set(records, forKey: "record_estrellas_\(llaveMundo)")
        
        // Guardado de Dificultad Dinámico
        var dificultades = UserDefaults.standard.dictionary(forKey: "record_dificultad_\(llaveMundo)") as? [String: String] ?? [:]
        dificultades["\(numeroNivelActual)"] = dificultadSeleccionada
        UserDefaults.standard.set(dificultades, forKey: "record_dificultad_\(llaveMundo)")
        UserDefaults.standard.synchronize()
        
        // ====================================================================
        // 💥 DISPARADOR DE EFECTOS VISUALES PREMIUM (Instalación Rápida)
        // ====================================================================
        VisualEffectsManager.shared.lanzarConfeti(en: self.view)
        VisualEffectsManager.shared.volarMonedas(
            desde: self.view.center,
            hacia: CGPoint(x: self.view.frame.width - 60, y: 60),
            en: self.view
        )
        // ====================================================================
        
        // Gestión del Audio de Alerta
        GameManager.shared.detenerMusicaDeFondo()
        GameManager.shared.reproducirEfectoSonido(nombreSFX: "victory")
        
        let estrellasEmoji = String(repeating: "⭐", count: estrellasConquistadas) + String(repeating: "☆", count: 3 - estrellasConquistadas)
        
        let alertaVictoria = UIAlertController(
            title: "🎉 ¡MISIÓN CUMPLIDA!",
            message: "\nTiempo empleado: \(tiempoEmpleado) segundos.\nCalificación: \(estrellasEmoji) \n\nPremios: 💰\(premioMonedas) Monedas",
            preferredStyle: .alert
        )
        
        if numeroNivelActual < 5 {
            alertaVictoria.addAction(UIAlertAction(title: "⏩ Siguiente Nivel", style: .default) { _ in
                GameManager.shared.detenerMusicaDeFondo() // Limpia bocinas
                self.numeroNivelActual += 1
                self.reiniciarFlujoNivel()
                
                // Regresa al loop nativo de tu tablero de juego actual
                GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Math_Go_Kids")
            })
        }
        
        alertaVictoria.addAction(UIAlertAction(title: "🛤️ Volver al Camino", style: .cancel) { _ in
            GameManager.shared.detenerMusicaDeFondo() // Apaga la victoria de golpe
            
            // Carga dinámicamente la melodía ambiental del mapa correcto
            GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: musicaCamino)
            
            self.dismiss(animated: true, completion: nil)
        })
        
        self.present(alertaVictoria, animated: true)
    }
    
    private func nivelPerdidoPorError() {
        procesarDescuentoDeVida()
        GameManager.shared.reproducirEfectoSonido(nombreSFX: "eroror")
        let alertaDerrota = UIAlertController(title: "🛸 ¡Impacto Galáctico!", message: "Sigue repasando las divisiones espaciales.", preferredStyle: .alert)
        alertaDerrota.addAction(UIAlertAction(title: "🔄 Repetir", style: .default) { _ in
            GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Math_Go_Kids")
            self.reiniciarFlujoNivel()
        })
        alertaDerrota.addAction(UIAlertAction(title: "🛤️ Volver", style: .cancel) { _ in
            GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Camino_castillo")
            self.dismiss(animated: true)
        })
        self.present(alertaDerrota, animated: true)
    }
    
    private func procesarDescuentoDeVida() {
        GameManager.shared.vidasActuales = max(GameManager.shared.vidasActuales - 1, 0)
        if GameManager.shared.vidasActuales == 4 {
            UserDefaults.standard.set(Date(), forKey: "timestamp_ultima_vida_perdida")
        }
        UserDefaults.standard.synchronize()
    }
    
    private func reiniciarFlujoNivel() {
            cronometroLabelProgramatico.textColor = .white
            configurarTiempoSegunDificultad()
            generarOperacionMatematica()
            iniciarCronometroJuego()
        }

    private func iniciarCronometroJuego() {
        juegoTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in self?.decrementarTiempoJuego() }
    }
    
    private func decrementarTiempoJuego() {
        if tiempoRestantePartida > 0 {
            tiempoRestantePartida -= 1
            actualizarLabelTiempo()
            
            if tiempoRestantePartida == 10 {
                cronometroLabelProgramatico.textColor = .systemRed
                GameManager.shared.reproducirEfectoSonido(nombreSFX: "tiempo")
            } else if tiempoRestantePartida < 10 {
                cronometroLabelProgramatico.textColor = .systemRed
            } else {
                cronometroLabelProgramatico.textColor = .white
            }
            
        } else {
            juegoTimer?.invalidate()
            reducirVidaPorTiempoAgotado()
        }
    }
    
    // ✨ CORREGIDO: Nombre de variable cronometroLabelProgramatico corregida
    private func actualizarLabelTiempo() {
        let minutos = tiempoRestantePartida / 60
        let segundos = tiempoRestantePartida % 60
        cronometroLabelProgramatico.text = String(format: "⭐ Nivel %d | ⏳ %02d:%02d", numeroNivelActual, minutos, segundos)
    }
    
    private func reducirVidaPorTiempoAgotado() {
        procesarDescuentoDeVida()
        GameManager.shared.reproducirEfectoSonido(nombreSFX: "error")
        let alertaFin = UIAlertController(title: "⏰ Combustible Agotado", message: "Se acabó el tiempo. ¿Reintentar?", preferredStyle: .alert)
        alertaFin.addAction(UIAlertAction(title: "🔄 Repetir", style: .default) { _ in
            GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Math_Go_Kids")
            self.reiniciarFlujoNivel()
        })
        alertaFin.addAction(UIAlertAction(title: "Volver", style: .cancel) { _ in
            GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Camino_castillo")
            self.dismiss(animated: true)
        })
        self.present(alertaFin, animated: true)
    }
    
    @IBAction func regresarAlMapaTapped(_ sender: UIButton) {
        juegoTimer?.invalidate()
        GameManager.shared.reproducirMusicaDeFondo(nombreArchivo: "Camino_castillo")
        self.dismiss(animated: true, completion: nil)
    }
    
    deinit { juegoTimer?.invalidate() }
}
