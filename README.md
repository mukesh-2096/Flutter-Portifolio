# Vds Mukesh | Professional Flutter Portfolio

A high-performance, premium web portfolio built with **Flutter 3.x**, featuring motion-driven UX, system-aware dynamic theming, and a refined developer aesthetic.

<p align="center">
  <img src="web/icons/Icon-192.png" width="120" alt="Vds Mukesh Logo" />
</p>

---

## ✨ Key Features

- **🌓 Dual-Engine Dynamic Theming**: Seamlessly switch between a sleek Pitch Black dark mode and a refined Slate light mode. Integrated with the browser's system preference for an immediate native feel.
- **🚀 High-Fidelity "VM" Splash**: A custom-engineered CSS/JS initialization sequence with progress tracking and branded motion design—ready before the Flutter engine even starts.
- **📱 Responsive Grid Architecture**: Pixel-perfect layout that adapts from Ultra-Wide monitors to mobile devices using a custom breakpoint system.
- **🎭 Motion Performance**: Layered reveal animations and micro-interactions powered by `flutter_animate` and custom `RepaintBoundary` optimizations.
- **💎 Branded Social Identity**: integrated LeetCode, GitHub, and LinkedIn profiles with high-resolution custom SVG iconography and interactive tooltips.
- **🛠️ Production Ready**: Built for scalability with **Riverpod** for state management and **GoRouter** for deep-linking and browser navigation.

---

## 🛠️ Tech Stack

- **Core**: [Flutter](https://flutter.dev) (Web, Windows, Mobile)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
- **Animations**: [Flutter Animate](https://pub.dev/packages/flutter_animate) & Custom Painters
- **Asset Handling**: [Flutter SVG](https://pub.dev/packages/flutter_svg) & [Cached Network Image](https://pub.dev/packages/cached_network_image)
- **Theming**: System-aware `ThemeMode` with Material 3 integration

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (Stable channel)
- Chrome or any modern web browser

### Run Locally

1. **Clone and Navigate**:
   ```bash
   git clone <repository-url>
   cd portifolio
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Launch**:
   ```bash
   flutter run -d chrome
   ```

### Production Build

For the best visual fidelity and text rendering quality, building with the **CanvasKit** renderer is recommended:

```bash
flutter build web --release --web-renderer canvaskit
```

---

## 🌎 Web Optimization & SEO

This portfolio is engineered for high Lighthouse scores:

- **Metadata**: Fully configured meta tags for SEO, Open Graph, and Twitter Cards.
- **Loading**: Zero-flash initialization using CSS variables in `index.html`.
- **Favicons**: Custom SVG favicons and multi-resolution manifest icons.
- **Performance**: Optimized Asset loading and lazy-loading for off-screen project cards.

---

## 👨‍💻 Author

**Vds Mukesh**  
Flutter Developer | Crafting pixel-perfect cross-platform experiences.

- GitHub: [@mukesh-2096](https://github.com/mukesh-2096)
- LinkedIn: [in/mukesh-vantakula](https://www.linkedin.com/in/mukesh-vantakula/)
- LeetCode: [u/vds-mukesh](https://leetcode.com/u/vds-mukesh/)

---

<p align="center">
  Built with ❤️ using Flutter
</p>
