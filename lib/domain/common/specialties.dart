/// What a staff member can do, in the order of the specialty sheet; the backend accepts exactly these values.
abstract final class Specialties {
  /// Private constructor — the class is a namespace of statics.
  const Specialties._();

  /// Every specialty.
  static const all = ['Bog‘bon', 'Haydovchi', 'Ishchi', 'Elektrik', 'Santexnik', 'Payvandchi'];
}
