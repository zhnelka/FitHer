import UIKit

final class FeedViewController: UIViewController, UITableViewDataSource {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var chatButton: UIBarButtonItem!
    private var store: CommunityStore { CommunityStore(email: AppSession.email) }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "For you"
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 280
        tableView.accessibilityIdentifier = "feed.table"
        chatButton.image = UIImage(systemName: "bubble.left.and.bubble.right")
        chatButton.accessibilityLabel = "Chat with Helena"
        chatButton.accessibilityIdentifier = "feed.chat"
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    // MARK: - Table data source

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        FeedPost.samples.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Post", for: indexPath)
        guard let postCell = cell as? FeedPostCell else { return cell }
        let post = FeedPost.samples[indexPath.row]
        postCell.configure(post, liked: store.likes(post), comments: store.messages(in: .comments(post)).count)
        postCell.onLike = { [weak self] in
            guard let self else { return }
            store.toggleLike(post)
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
        postCell.onComments = { [weak self] in self?.open(.comments(post)) }
        return postCell
    }

    // MARK: - Navigation

    @IBAction private func openChat(_ sender: UIBarButtonItem) { open(.chat) }

    private func open(_ thread: CommunityThread) {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "Chat") as? ChatViewController else { return }
        controller.thread = thread
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
}

final class FeedPostCell: UITableViewCell {
    @IBOutlet private weak var avatar: UIImageView!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var timeLabel: UILabel!
    @IBOutlet private weak var photo: UIImageView!
    @IBOutlet private weak var bodyLabel: UILabel!
    @IBOutlet private weak var likeButton: UIButton!
    @IBOutlet private weak var commentButton: UIButton!
    var onLike: (() -> Void)?
    var onComments: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        avatar.layer.cornerRadius = 16
        photo.layer.cornerRadius = 4
    }

    func configure(_ post: FeedPost, liked: Bool, comments: Int) {
        let heading = NSMutableAttributedString(string: post.author, attributes: [.font: UIFont.systemFont(ofSize: 15, weight: .semibold)])
        heading.append(NSAttributedString(string: " in Group name", attributes: [.font: UIFont.systemFont(ofSize: 15)]))
        authorLabel.attributedText = heading
        timeLabel.text = post.id == "helena" ? "3 min ago" : "2 hrs ago"
        avatar.image = UIImage(named: post.id)
        photo.image = post.image.flatMap(UIImage.init(named:))
        photo.isHidden = post.image == nil
        photo.accessibilityLabel = "Aerial fitness studio"
        bodyLabel.text = post.text
        bodyLabel.isHidden = post.text == nil
        let likes = post.initialLikes + (liked ? 1 : 0)
        likeButton.setTitle("  \(likes) likes", for: .normal)
        likeButton.setImage(UIImage(systemName: liked ? "heart.fill" : "heart"), for: .normal)
        likeButton.accessibilityLabel = "\(liked ? "Unlike" : "Like") \(post.author)’s post, \(likes) likes"
        likeButton.accessibilityIdentifier = "feed.like.\(post.id)"
        commentButton.setTitle("  \(comments) \(comments == 1 ? "comment" : "comments")", for: .normal)
        commentButton.setImage(UIImage(systemName: "bubble.right"), for: .normal)
        commentButton.accessibilityLabel = "Comments on \(post.author)’s post, \(comments)"
        commentButton.accessibilityIdentifier = "feed.comments.\(post.id)"
    }

    @IBAction private func like(_ sender: UIButton) { onLike?() }
    @IBAction private func openComments(_ sender: UIButton) { onComments?() }
}
