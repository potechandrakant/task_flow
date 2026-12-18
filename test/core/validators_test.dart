import 'package:flutter_test/flutter_test.dart';
import 'package:gig_workers_app/core/utils/validators.dart';

void main() {
  test('email validates common format', () {
    expect(Validators.email('worker@example.com'), isNull);
    expect(Validators.email('invalid'), isNotNull);
  });

  test('password requires eight characters', () {
    expect(Validators.password('12345678'), isNull);
    expect(Validators.password('short'), isNotNull);
  });

  test('task title rejects whitespace', () {
    expect(Validators.taskTitle('   '), isNotNull);
    expect(Validators.taskTitle('Pick up package'), isNull);
  });
}
