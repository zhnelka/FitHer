import Foundation

struct FeedPost {
    let id: String
    let author: String
    let image: String?
    let text: String?
    let initialLikes: Int

    static let samples = [
        FeedPost(id: "helena", author: "Helena", image: "studioFeed", text: "Post description", initialLikes: 21),
        FeedPost(id: "dani", author: "Dani", image: nil, text: "Good Training!!", initialLikes: 6)
    ]
}

struct ThreadMessage: Codable {
    let author: String
    let text: String
    let isMine: Bool
}

enum CommunityThread {
    case chat
    case comments(FeedPost)

    var key: String {
        switch self {
        case .chat: return "chat.helena"
        case .comments(let post): return "comments.\(post.id)"
        }
    }

    var initialMessages: [ThreadMessage] {
        switch self {
        case .chat:
            return [
                ThreadMessage(author: "Helena", text: "Hey! How was the studio class?", isMine: false),
                ThreadMessage(author: "You", text: "I loved it! Especially the last stretch.", isMine: true),
                ThreadMessage(author: "Helena", text: "Same here. I saved the studio for next time!", isMine: false)
            ]
        case .comments(let post):
            if post.id == "helena" {
                return [
                    ThreadMessage(author: "Dani", text: "Love this studio!", isMine: false),
                    ThreadMessage(author: "Marina", text: "The hammocks look amazing.", isMine: false),
                    ThreadMessage(author: "Aya", text: "Was this the evening class?", isMine: false),
                    ThreadMessage(author: "Helena", text: "Yes, the light was beautiful.", isMine: false)
                ]
            }
            return [ThreadMessage(author: "Helena", text: "Glad you enjoyed it!", isMine: false)]
        }
    }
}

// Each account has its own likes and locally written messages.
struct CommunityStore {
    private let defaults = UserDefaults.standard
    private let prefix: String

    init(email: String?) {
        prefix = "fitHer.community.\(email?.lowercased() ?? "guest")."
    }

    // MARK: - Likes

    func likes(_ post: FeedPost) -> Bool {
        defaults.bool(forKey: prefix + "like." + post.id)
    }

    func toggleLike(_ post: FeedPost) {
        defaults.set(!likes(post), forKey: prefix + "like." + post.id)
    }

    // MARK: - Threads

    func messages(in thread: CommunityThread) -> [ThreadMessage] {
        guard let data = defaults.data(forKey: prefix + thread.key),
              let messages = try? JSONDecoder().decode([ThreadMessage].self, from: data) else {
            return thread.initialMessages
        }
        return messages
    }

    func append(_ text: String, to thread: CommunityThread) {
        var conversation = messages(in: thread)
        conversation.append(ThreadMessage(author: "You", text: text, isMine: true))
        if let data = try? JSONEncoder().encode(conversation) {
            defaults.set(data, forKey: prefix + thread.key)
        }
    }
}
