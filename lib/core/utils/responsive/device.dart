/// Coarse device/form-factor class derived from screen width, used to drive
/// responsive layout decisions. See [Device.fromWidth] for the breakpoints.
enum Device {
  mobile,
  miniTablet,
  largeTablet,
  desktop,
  web;

  /// True for phone-sized screens.
  bool get isMobile => this == mobile;

  /// True for either tablet size ([miniTablet] or [largeTablet]).
  bool get isTablet => this == miniTablet || this == largeTablet;

  /// True for small tablets (≥600px).
  bool get isMiniTablet => this == miniTablet;

  /// True for large tablets (≥900px).
  bool get isLargeTablet => this == largeTablet;

  /// True for desktop-sized screens (≥1200px).
  bool get isDesktop => this == desktop;

  /// True for very wide/web screens (≥1440px).
  bool get isWeb => this == web;

  /// Factory to detect device based on screen width
  static Device fromWidth(double width) {
    if (width >= 1440) return web; // Web screens
    if (width >= 1200) return desktop; // Large desktop
    if (width >= 900) return largeTablet; // Large tablet
    if (width >= 600) return miniTablet; // Mini tablet
    return mobile; // Mobile
  }
}
