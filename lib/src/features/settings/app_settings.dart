/// Size of the text on reading screens.
enum ReaderTextSize {
  small(17),
  medium(19),
  large(21);

  const ReaderTextSize(this.fontSize);

  /// Font size in logical pixels.
  final double fontSize;
}

/// User preferences stored on the device.
class AppSettings {
  const AppSettings({
    this.readerTextSize = ReaderTextSize.large,
    this.reduceMotion = false,
    this.name = '',
  });

  final ReaderTextSize readerTextSize;
  final bool reduceMotion;
  final String name;

  /// Returns a copy with the given fields replaced.
  AppSettings copyWith({
    ReaderTextSize? readerTextSize,
    bool? reduceMotion,
    String? name,
  }) {
    return AppSettings(
      readerTextSize: readerTextSize ?? this.readerTextSize,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      name: name ?? this.name,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.readerTextSize == readerTextSize &&
      other.reduceMotion == reduceMotion &&
      other.name == name;

  @override
  int get hashCode => Object.hash(readerTextSize, reduceMotion, name);

  @override
  String toString() =>
      'AppSettings(readerTextSize: $readerTextSize, reduceMotion: $reduceMotion)';
}
