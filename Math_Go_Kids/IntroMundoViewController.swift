import UIKit
import AVFoundation

class IntroMundoViewController: UIViewController {

    // MARK: - Properties
    var tituloMundo: String = ""
    var descripcionMundo: String = ""
    var videoMundoName: String = ""
    var completion: (() -> Void)?
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private let videoContainer = UIView()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        GameManager.shared.detenerMusicaDeFondo()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        playMundoVideo()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        playerLayer?.frame = videoContainer.bounds
    }

    // MARK: - UI Layout
    private func setupUI() {
        view.backgroundColor = UIColor.black.withAlphaComponent(0.75) 
        
        // Pizarra Blanca Principal
        let container = UIView()
        container.backgroundColor = .white
        container.layer.cornerRadius = 30
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowRadius = 15
        container.layer.shadowOpacity = 0.4
        container.layer.shadowOffset = CGSize(width: 0, height: 8)
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)
        
        // Contenedor del Video Animado
        videoContainer.backgroundColor = .black
        videoContainer.layer.cornerRadius = 20
        videoContainer.clipsToBounds = true
        videoContainer.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(videoContainer)
        
        // Etiqueta del Título del Mundo
        let lblTitulo = UILabel()
        lblTitulo.text = tituloMundo
        lblTitulo.font = UIFont(name: "Chalkboard SE Bold", size: 26) ?? .systemFont(ofSize: 26, weight: .bold)
        lblTitulo.textColor = .darkGray
        lblTitulo.textAlignment = .center
        lblTitulo.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(lblTitulo)
        
        // Párrafo de Instrucción para el Niño
        let lblDesc = UILabel()
        lblDesc.text = descripcionMundo
        lblDesc.numberOfLines = 0
        lblDesc.textAlignment = .center
        lblDesc.textColor = .gray
        lblDesc.font = UIFont(name: "Chalkboard SE", size: 17) ?? .systemFont(ofSize: 17)
        lblDesc.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(lblDesc)
        
        // Botón ¡VAMOS!
        let btnEntrar = UIButton(type: .system)
        btnEntrar.setTitle("¡VAMOS!", for: .normal)
        btnEntrar.titleLabel?.font = UIFont(name: "Chalkboard SE Bold", size: 22) ?? .systemFont(ofSize: 22, weight: .black)
        btnEntrar.backgroundColor = UIColor.systemMint
        btnEntrar.setTitleColor(.white, for: .normal)
        btnEntrar.layer.cornerRadius = 22
        btnEntrar.layer.shadowColor = UIColor.systemMint.cgColor
        btnEntrar.layer.shadowRadius = 4
        btnEntrar.layer.shadowOpacity = 0.3
        btnEntrar.layer.shadowOffset = CGSize(width: 0, height: 3)
        btnEntrar.translatesAutoresizingMaskIntoConstraints = false
        btnEntrar.addTarget(self, action: #selector(entrarAlMundo), for: .touchUpInside)
        container.addSubview(btnEntrar)

        // 📐 Auto Layout Dinámico
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            container.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            container.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.86),
            
            videoContainer.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            videoContainer.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            videoContainer.widthAnchor.constraint(equalTo: container.widthAnchor, multiplier: 0.9),
            videoContainer.heightAnchor.constraint(equalToConstant: 180), // Tamaño perfecto tipo consola
            
            lblTitulo.topAnchor.constraint(equalTo: videoContainer.bottomAnchor, constant: 16),
            lblTitulo.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            lblTitulo.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            
            lblDesc.topAnchor.constraint(equalTo: lblTitulo.bottomAnchor, constant: 8),
            lblDesc.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            lblDesc.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            
            btnEntrar.topAnchor.constraint(equalTo: lblDesc.bottomAnchor, constant: 20),
            btnEntrar.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            btnEntrar.widthAnchor.constraint(equalToConstant: 220),
            btnEntrar.heightAnchor.constraint(equalToConstant: 54),
            btnEntrar.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -24)
        ])
    }

    // MARK: - Video Logic
    private func playMundoVideo() {
        guard let path = Bundle.main.path(forResource: videoMundoName, ofType: "mp4") else {
            print("⚠️ Intro Video Not Found: \(videoMundoName).mp4")
            return
        }
        
        let url = URL(fileURLWithPath: path)
        let playerInstance = AVPlayer(url: url)
        self.player = playerInstance
        
        let layer = AVPlayerLayer(player: playerInstance)
        layer.videoGravity = .resizeAspectFill
        layer.frame = videoContainer.bounds
        self.playerLayer = layer
        
        videoContainer.layer.addSublayer(layer)
        playerInstance.play()
        
        // Loop infinito del video explicativo mientras el niño lee
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: playerInstance.currentItem, queue: .main) { [weak self] _ in
            self?.player?.seek(to: .zero)
            self?.player?.play()
        }
    }

    @objc private func entrarAlMundo() {
        player?.pause() 
        dismiss(animated: true) {
            self.completion?()
        }
    }
    
    deinit {
        player?.pause()
        NotificationCenter.default.removeObserver(self)
    }
}
