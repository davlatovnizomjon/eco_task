/// What a toast reports; it decides the glyph in front of the message.
enum ToastKind {
  /// A plain notice, without a glyph.
  neutral,

  /// Something was done: a green check.
  success,

  /// Something failed or cannot be done: a red cross.
  error,
}
