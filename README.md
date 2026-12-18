# FitHer

FitHer is an iPhone app for a women’s fitness studio in Almaty. Members can find a class, book a place and keep a personal exercise library.

**Project owner** · Zhanel  
**Course** · iOS Development  
**Stack** · Swift, UIKit, Storyboards, Auto Layout and Swift Package Manager

## Run in Xcode

1. Open `FitHer.xcodeproj` in Xcode 16 or newer. Allow Xcode to resolve the pinned Kingfisher package on the first build.
2. Choose the shared **FitHer** scheme and an iPhone simulator running iOS 17 or newer. Press **⌘R**.
3. Enter an email to create a device-local member profile, or choose **Continue as guest**. The app works without developer credentials on the simulator.
4. Use **⌘U** to run the unit and UI tests. To run on a physical iPhone, select your development team under **Signing & Capabilities**.

## Walkthrough for the defense

- On **Discover**, choose **Search**. The library downloads exercises. Search for a muscle or exercise, choose a level under **Filter**, then open a row. Save the exercise, return to Discover and open **Favorites**.
- Choose **Schedule** or a class card. Select a studio and date, review the price in **Checkout** and place a demo order. Open **History** to see or cancel it. The booking survives an app restart.
- Open **Feed** to like a post and add a comment. The chat button opens a local conversation. Use **Profile** to revisit saved exercises, bookings and the conversation.
- To demonstrate a network failure, disconnect the Mac before opening **Search**. The library offers a retry and an offline collection. It uses the last successful response or the 15 bundled exercises on a fresh install. The first Xcode package download needs a connection.

## Data and implementation

| Feature | Where to find it |
| --- | --- |
| Public JSON feed | `FitHer/Services/ExerciseService.swift`. An actor uses URLSession, checks the HTTP response, decodes with Codable and saves a valid response atomically. [Free Exercise DB documentation](https://github.com/yuhonas/free-exercise-db#how-do-i-use-them) |
| Custom reusable cell | `FitHer/Library/ExerciseCell.swift`. Kingfisher manages remote exercise images and their cache. Reuse cancels the previous download and clears the thumbnail. [Kingfisher](https://github.com/onevcat/Kingfisher) |
| Forward navigation | `LibraryViewController` pushes the selected `Exercise` into `LibraryDetailViewController` on a UINavigationController. |
| Return data from a modal | `LibraryFilterViewController` sends the selected level to its weak `LibraryFilterDelegate`. The library applies it to the current query. |
| Persistence | `BookingStore`, `ExerciseFavorites` and `CommunityStore` keep separate local records for each profile. Booking totals use integer cents. |
| Layout | `Main.storyboard`, `Library.storyboard`, `Booking.storyboard` and `Community.storyboard` contain the screens, constraints, stack views and reusable cells. |

The studio schedule, social posts and chat are local demonstration data. Class orders simulate a purchase. A local profile has no password verification, and messages stay on the device. The app requests no camera, microphone, location or notification permission.

The interface uses the supplied [FitHer design](https://www.figma.com/design/tHUVn9nmcJKnCpi7ySuzyI/fitHer?node-id=0-1). Sources and licenses for the exercise data and bundled exercise photos are in [Exercise credits](FitHer/Resources/ExerciseCredits.md).

## Screenshots

The screenshots below come from the iPhone simulator.


### Member screens

<a href="Docs/Screenshots/welcome.png"><img src="Docs/Screenshots/welcome.png" alt="FitHer welcome screen" width="220"></a> <a href="Docs/Screenshots/discover.png"><img src="Docs/Screenshots/discover.png" alt="FitHer discover screen" width="220"></a> <a href="Docs/Screenshots/instructors.png"><img src="Docs/Screenshots/instructors.png" alt="FitHer instructors screen" width="220"></a> <a href="Docs/Screenshots/nutrition.png"><img src="Docs/Screenshots/nutrition.png" alt="FitHer nutrition screen" width="220"></a> <a href="Docs/Screenshots/profile.png"><img src="Docs/Screenshots/profile.png" alt="FitHer profile screen" width="220"></a> 

### Exercise library

<a href="Docs/Screenshots/loading.png"><img src="Docs/Screenshots/loading.png" alt="FitHer loading screen" width="220"></a> <a href="Docs/Screenshots/error.png"><img src="Docs/Screenshots/error.png" alt="FitHer error screen" width="220"></a> <a href="Docs/Screenshots/library.png"><img src="Docs/Screenshots/library.png" alt="FitHer library screen" width="220"></a> <a href="Docs/Screenshots/filter.png"><img src="Docs/Screenshots/filter.png" alt="FitHer filter screen" width="220"></a> <a href="Docs/Screenshots/exercise.png"><img src="Docs/Screenshots/exercise.png" alt="FitHer exercise screen" width="220"></a> <a href="Docs/Screenshots/favorites.png"><img src="Docs/Screenshots/favorites.png" alt="FitHer favorites screen" width="220"></a> 

### Studio and community

<a href="Docs/Screenshots/booking.png"><img src="Docs/Screenshots/booking.png" alt="FitHer booking screen" width="220"></a> <a href="Docs/Screenshots/checkout.png"><img src="Docs/Screenshots/checkout.png" alt="FitHer checkout screen" width="220"></a> <a href="Docs/Screenshots/history.png"><img src="Docs/Screenshots/history.png" alt="FitHer history screen" width="220"></a> <a href="Docs/Screenshots/feed.png"><img src="Docs/Screenshots/feed.png" alt="FitHer feed screen" width="220"></a> <a href="Docs/Screenshots/comments.png"><img src="Docs/Screenshots/comments.png" alt="FitHer comments screen" width="220"></a> <a href="Docs/Screenshots/chat.png"><img src="Docs/Screenshots/chat.png" alt="FitHer chat screen" width="220"></a> 
