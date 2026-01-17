# ComicReader

A lightweight and efficient comic book reader for Desktop Linux, built with Flutter. Designed for a seamless reading experience with support for various archive formats and intuitive navigation.

## ✨ Features

- **Library Management**: Easily add and remove comics from your collection.
- **Smart Covers**: Automatically generates library covers from the first image of the archive.
- **Advanced Reader**:
  - Full-screen mode with aspect ratio preservation.
  - Smooth navigation via keyboard (arrows), mouse wheel, or screen taps.
  - Page indicator (N / M).
  - Remembers your reading progress for every comic.
- **Flexible Scaling**:
  - Fit to Width, Fit to Height, or Fit to Screen.
  - Zoom support (Pinch-to-zoom or Ctrl + Mouse wheel).
- **Temporary Storage**: Automatically extracts images to a system temp directory and cleans up on exit.

## 📦 Supported Formats

- **Archives**: CBZ, CBR, ZIP, RAR.
- **Images**: JPG, PNG, WEBP, GIF.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.x or higher)
- Linux build dependencies (GTK+, CMake, etc.)

### Installation & Build

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/comic_reader.git
   cd comic_reader
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Build for Linux:**
   ```bash
   flutter build linux --release
   ```

The executable can be found in: `build/linux/x64/release/bundle/comic_reader`

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **Database**: [Hive](https://pub.dev/packages/hive) for persistent storage (library and progress).
- **Image Handling**: `photo_view` for advanced zooming and scaling.
- **Archive Support**: `archive` and `unrar_file`.

## 📂 Project Structure

- `lib/models/`: Data structures (Comic objects).
- `lib/services/`: Logic for archive extraction and local storage.
- `lib/screens/`: Library and Reader UI.
- `lib/widgets/`: Reusable UI components.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
