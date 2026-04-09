import 'dart:js_interop';

@JS('portfolioHideSplash')
external void _portfolioHideSplash();

@JS('portfolioTrackPageView')
external void _portfolioTrackPageView(JSString path);

void initializeWebExperience() {
  hideSplashScreen();
  trackPageView('/');
}

void hideSplashScreen() {
  _portfolioHideSplash();
}

void trackPageView(String path) {
  _portfolioTrackPageView(path.toJS);
}
