import UIKit

class ProfileViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UITextFieldDelegate {
    
    private let avatares = ["Buho", "Conejo", "Mapache", "Zorro", "Tigre", "Marciano", "Leon", "Delfin", "Cangrejo"]
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    private let backgroundView = UIImageView()
    private let nombreTextField = UITextField() // Nuevo campo para el nombre

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
            backgroundView.image = UIImage(named: "fondo")
            backgroundView.contentMode = .scaleAspectFill
            backgroundView.frame = view.bounds
            view.addSubview(backgroundView)
            
            // --- 1. LABEL DE INSTRUCCIONES (Bajado a y: 70) ---
            let infoLabel = UILabel(frame: CGRect(x: 40, y: 70, width: view.frame.width - 80, height: 20))
            infoLabel.text = "¡Puedes cambiar tu nombre aquí!"
            infoLabel.textColor = .black
            infoLabel.font = UIFont.boldSystemFont(ofSize: 16)
            infoLabel.textAlignment = .center
            view.addSubview(infoLabel)
            
            // --- 2. TEXT FIELD (Bajado a y: 100) ---
            nombreTextField.frame = CGRect(x: 40, y: 100, width: view.frame.width - 80, height: 50)
            nombreTextField.backgroundColor = .black
            nombreTextField.placeholder = " Escribe tu nombre..."
            nombreTextField.layer.cornerRadius = 10
            nombreTextField.delegate = self
            nombreTextField.text = GameManager.shared.nombreJugador
            view.addSubview(nombreTextField)
            
            // --- 3. CONFIGURAR GRID (Bajado a y: 170) ---
            let layout = UICollectionViewFlowLayout()
            layout.itemSize = CGSize(width: 80, height: 80)
            collectionView.collectionViewLayout = layout
            collectionView.frame = CGRect(x: 20, y: 170, width: view.frame.width - 40, height: 350)
            collectionView.backgroundColor = .clear
            collectionView.dataSource = self
            collectionView.delegate = self
            collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
            view.addSubview(collectionView)
            
            // 4. Botón salir (Lo dejamos igual o ajústalo si choca)
            let btnSalir = UIButton(frame: CGRect(x: 50, y: 550, width: view.frame.width - 100, height: 60))
            btnSalir.setTitle("Guardar y Salir", for: .normal)
            btnSalir.backgroundColor = .systemBlue
            btnSalir.layer.cornerRadius = 20
            btnSalir.addTarget(self, action: #selector(regresarAlMapaAction), for: .touchUpInside)
            view.addSubview(btnSalir)
        }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            view.endEditing(true)
        }

    // MARK: - UICollectionViewDataSource
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { return avatares.count }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
        cell.subviews.forEach { $0.removeFromSuperview() }
        
        let avatarName = avatares[indexPath.row]
        let imgView = UIImageView(frame: cell.bounds.insetBy(dx: 5, dy: 5))
        
        let esPremium = indexPath.row >= 4
        let desbloqueado = UserDefaults.standard.bool(forKey: "desbloqueado_\(avatarName)") || indexPath.row < 4
        
        if !desbloqueado {
            imgView.image = UIImage(systemName: "lock.fill")
            imgView.tintColor = .black
            cell.backgroundColor = .lightGray.withAlphaComponent(0.7)
        } else {
            imgView.image = UIImage(named: avatarName)
            cell.backgroundColor = GameManager.shared.avatarImageName == avatarName ? .green.withAlphaComponent(0.7) : .white.withAlphaComponent(0.9)
        }
        
        imgView.contentMode = .scaleAspectFit
        cell.addSubview(imgView)
        cell.layer.cornerRadius = 15
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let avatarName = avatares[indexPath.row]
        let desbloqueado = UserDefaults.standard.bool(forKey: "desbloqueado_\(avatarName)") || indexPath.row < 4
        
        if desbloqueado {
            GameManager.shared.avatarImageName = avatarName
            collectionView.reloadData()
        } else if GameManager.shared.totalMonedas >= 100 {
            GameManager.shared.totalMonedas -= 100
            UserDefaults.standard.set(true, forKey: "desbloqueado_\(avatarName)")
            GameManager.shared.avatarImageName = avatarName
            collectionView.reloadData()
            VisualEffectsManager.shared.lanzarConfeti(en: self.view)
        } else {
            mostrarAlertaPremium(titulo: "💰 Monedas", msj: "¡Necesitas 100 para desbloquear este personaje!")
        }
    }

    // MARK: - Lógica de Guardado
    @objc private func regresarAlMapaAction() {
        GameManager.shared.nombreJugador = nombreTextField.text ?? "Aventurero"
        self.dismiss(animated: true)
    }

    private func mostrarAlertaPremium(titulo: String, msj: String) {
        let alerta = UIAlertController(title: titulo, message: msj, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alerta, animated: true)
    }
}
