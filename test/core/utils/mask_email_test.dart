import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/core/utils/mask_email.dart';

void main() {
  test('hides the end of the name', () {
    expect(maskEmail('arjun.menon@gmail.com'), 'arjun.m***@gmail.com');
    expect(maskEmail('ab@gmail.com'), 'a***@gmail.com');
    expect(maskEmail('a@gmail.com'), 'a***@gmail.com');
    expect(maskEmail('not an email'), 'not an email');
  });
}
