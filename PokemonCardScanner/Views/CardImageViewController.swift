import UIKit

class CardImageViewController: UIViewController {
    private let cardImageView = UIImageView()
    private let nameLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let card: Card

    init(card: Card) {
        self.card = card
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImage()
    }

    private func setupUI() {
        title = card.name
        view.backgroundColor = .systemBackground

        // Scroll view
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 4.0
        scrollView.delegate = self
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false

        scrollView.addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12

        contentView.addSubview(cardImageView)
        cardImageView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(nameLabel)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false

        // Configure save button
        saveButton.setTitle("Save to Library", for: .normal)
        saveButton.addTarget(self, action: #selector(saveCard), for: .touchUpInside)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),

            cardImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            cardImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            cardImageView.widthAnchor.constraint(greaterThanOrEqualToConstant: 300),
            cardImageView.heightAnchor.constraint(greaterThanOrEqualToConstant: 400),
            cardImageView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 20),
            cardImageView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -20),

            nameLabel.topAnchor.constraint(equalTo: cardImageView.bottomAnchor, constant: 20),
            nameLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            nameLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 200),
            nameLabel.heightAnchor.constraint(equalToConstant: 24),

            saveButton.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 30),
            saveButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            saveButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 200),
            saveButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func loadImage() {
        if let imageData = card.image {
            cardImageView.image = UIImage(data: imageData)
        } else if let urlString = card.imageUrl, let url = URL(string: urlString) {
            // Fetch image from URL if not stored locally
            URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
                guard let self = self,
                      let data = data,
                      let image = UIImage(data: data) else { return }

                DispatchQueue.main.async {
                    self.cardImageView.image = image

                    // Save to local storage
                    if let context = self.view.window?.windowScene?.windows.first?.rootViewController as? CardListViewController,
                       let managedContext = context.context {
                        self.card.image = data
                        self.card.imageUrl = urlString
                        self.card.isSynced = false
                        try? managedContext.save()
                    }
                }
            }.resume()
        } else {
            showAlert(title: "No Image", message: "Could not load card image")
            navigationController?.popViewController(animated: true)
        }
    }

    @objc private func saveCard() {
        guard let image = cardImageView.image else { return }

        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)

        // Update sync status
        if let context = view.window?.windowScene?.windows.first?.rootViewController as? CardListViewController,
           let managedContext = context.context {
            card.isSynced = true
            try? managedContext.save()
        }

        showAlert(title: "Saved!", message: "Card has been saved to your Photos library")

        // Pop back to list
        navigationController?.popViewController(animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension CardImageViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return contentView
    }
}