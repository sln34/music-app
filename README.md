# Music4Mood
 
**Author:** Samuel Nunn
 
## App Concept
 
Music4Mood is a mobile and web app that helps you discover new music based on how you're feeling. Select your mood for the day and browse curated song recommendations pulled from the Last.fm API, or search for tracks from your favorite artists. You can also favorite songs you find while searching so you can easily come back to them later.
 
## Platform Used
 
- **Framework:** Flutter
- **Language:** Dart
- **Data source:** [Last.fm API](https://www.last.fm/api)
## Main Features
 
- **Mood-based discovery**  pick a mood and get a curated list of matching songs
- **Artist search**  look up songs from your favorite artists
- **Favorites**  save songs from search results to revisit later
- **Cross-platform support**  runs on Android, Web, and Windows
## Setup Instructions
 
1. Clone this repository:
```
   git clone <repo-url>
```
2. Navigate into the project directory:
```
   cd music4mood
```
3. Install dependencies:
```
   flutter pub get
```
4. Add your Last.fm API key (see [Last.fm API documentation](https://www.last.fm/api)) to the appropriate config file.
## Running the App
 
Run the app on your platform of choice:
 
```
flutter run -d chrome    # Web
flutter run -d windows   # Windows
flutter run              # Android (with emulator or device connected)
```
