import 'package:flutter_test/flutter_test.dart';

import 'package:remate/presentation/app/theme.dart';

void main() {
  testWidgets('theme uses the Remate palette', (WidgetTester tester) async {
    final theme = buildRemateTheme();
    expect(theme.colorScheme.primary, RemateColors.brown);
    expect(theme.colorScheme.secondary, RemateColors.tan);
    expect(theme.scaffoldBackgroundColor, RemateColors.white);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'PlusJakartaSans');
    expect(RemateColors.powerOn, isNot(RemateColors.powerOff));
  });
}
