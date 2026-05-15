class ParsedField<T> {
  final T? value;
  final double confidence;

  ParsedField({this.value, required this.confidence});

  bool get isValid => value != null && confidence > 0.0;
}
