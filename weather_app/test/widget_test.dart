import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/main.dart';

void main() {
  testWidgets('SkyWeather app launch smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SkyWeatherApp());
    expect(find.text('SkyWeather'), findsWidgets);
  });
}
