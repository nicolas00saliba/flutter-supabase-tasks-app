enum BoardBannerKind { offline, error }

class BoardBanner {
  const BoardBanner({required this.kind, required this.message});

  final BoardBannerKind kind;
  final String message;
}
