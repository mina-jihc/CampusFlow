import 'package:campusflow/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('main.dart imports cleanly', () {
    const app = CampusFlowApp();
    expect(app, isA<CampusFlowApp>());
  });
}
