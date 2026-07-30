import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  final AsyncValue<int> val = AsyncValue.data(1);
  val.when(
    data: (v) => 1,
    error: (e, s) => 2,
    loading: () => 3,
  );
}
