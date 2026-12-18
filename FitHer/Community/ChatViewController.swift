import UIKit

final class ChatViewController: UIViewController, UITableViewDataSource, UITextFieldDelegate {
    @IBOutlet private weak var avatar: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var messageField: UITextField!
    @IBOutlet private weak var sendButton: UIButton!
    @IBOutlet private weak var composerBottom: NSLayoutConstraint!

    var thread: CommunityThread = .chat
    private var store: CommunityStore { CommunityStore(email: AppSession.email) }
    private var messages: [ThreadMessage] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        switch thread {
        case .chat:
            navigationItem.title = "Chat"
            nameLabel.text = "Helena Hills"
            avatar.image = UIImage(named: "helena")
            messageField.placeholder = "Message"
        case .comments(let post):
            navigationItem.title = "Comments"
            nameLabel.text = "\(post.author)’s post"
            avatar.image = UIImage(named: post.id)
            messageField.placeholder = "Add a comment"
        }
        avatar.layer.cornerRadius = 20
        messages = store.messages(in: thread)
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        tableView.keyboardDismissMode = .interactive
        tableView.accessibilityIdentifier = "thread.table"
        messageField.delegate = self
        messageField.accessibilityIdentifier = "thread.input"
        sendButton.setImage(UIImage(systemName: "arrow.up.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 28)), for: .normal)
        sendButton.accessibilityLabel = "Add message"
        sendButton.accessibilityIdentifier = "thread.send"
        updateSendState(messageField)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardChanged), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scrollToLast(animated: false)
    }

    // MARK: - Messages

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { messages.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = messages[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: message.isMine ? "Outgoing" : "Incoming", for: indexPath)
        if let bubble = cell as? ThreadBubbleCell {
            var showAuthor = false
            if case .comments = thread { showAuthor = true }
            bubble.configure(message, showAuthor: showAuthor)
        }
        return cell
    }

    @IBAction private func updateSendState(_ sender: UITextField) {
        sendButton.isEnabled = !(sender.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    @IBAction private func send(_ sender: UIButton) {
        guard let text = messageField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return }
        store.append(text, to: thread)
        messages = store.messages(in: thread)
        messageField.text = nil
        updateSendState(messageField)
        tableView.reloadData()
        scrollToLast(animated: true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        send(sendButton)
        return false
    }

    // MARK: - Keyboard

    @objc private func keyboardChanged(_ notification: Notification) {
        guard let window = view.window,
              let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboard = view.convert(frame, from: window.screen.coordinateSpace)
        composerBottom.constant = -max(0, view.safeAreaLayoutGuide.layoutFrame.maxY - keyboard.minY)
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        UIView.animate(withDuration: duration) { self.view.layoutIfNeeded() }
        scrollToLast(animated: false)
    }

    private func scrollToLast(animated: Bool) {
        guard !messages.isEmpty else { return }
        tableView.scrollToRow(at: IndexPath(row: messages.count - 1, section: 0), at: .bottom, animated: animated)
    }
}

final class ThreadBubbleCell: UITableViewCell {
    @IBOutlet private weak var bubble: UIView!
    @IBOutlet private weak var label: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        bubble.layer.cornerRadius = 16
    }

    func configure(_ message: ThreadMessage, showAuthor: Bool) {
        label.text = showAuthor ? "\(message.author)\n\(message.text)" : message.text
        accessibilityLabel = "\(message.author). \(message.text)"
    }
}
