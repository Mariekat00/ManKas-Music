import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app version sanity check', () {
    const version = '2.0.0';
    expect(version, isNotEmpty);
    expect(version.contains('.'), isTrue);
  });
}
