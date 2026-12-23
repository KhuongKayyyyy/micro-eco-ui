import 'package:ecommerce_app/screens/tab/account/customer_service/customer_service_screen.dart';
import 'package:ecommerce_app/screens/tab/account/customer_service/customer_service_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Renders only the chat body; the app bar needs EasyLocalization.
class _BodyOnly extends CustomerServiceScreen {
  const _BodyOnly();

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) => null;
}

void main() {
  tearDown(Get.reset);

  testWidgets('customer service chat renders its seeded messages', (
    tester,
  ) async {
    Get.put(CustomerServiceScreenController());
    await tester.pumpWidget(const GetMaterialApp(home: _BodyOnly()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Of course...'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}
