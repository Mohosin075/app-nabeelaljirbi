import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nabeelaljirbi_app/core/const/shared_pref_helper.dart';
import 'package:nabeelaljirbi_app/core/localization/language_service.dart';
import 'package:nabeelaljirbi_app/feature/patient/home/view/patient_home_screen.dart';
import 'package:nabeelaljirbi_app/feature/patient/notification/controller/patient_notification_controller.dart';
import 'package:nabeelaljirbi_app/feature/patient/notification/model/patient_notification_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('fresh patient home shows a badge when notifications arrive', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'access_token': 'test-patient'});
    await SharedPrefHelper.init();
    Get.put(LanguageService());
    addTearDown(Get.reset);

    expect(Get.isRegistered<PatientNotificationController>(), isFalse);
    await tester.pumpWidget(const GetMaterialApp(home: PatientHomeScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final badge = find.byWidgetPredicate((widget) {
      if (widget is! Container) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.color == const Color(0xFFEF4444);
    });
    expect(badge, findsNothing);

    final controller = Get.find<PatientNotificationController>();
    controller.notifications.add(
      PatientNotificationItem(id: 'test-notification'),
    );
    await tester.pump();
    expect(badge, findsOneWidget);

    controller.notifications.clear();
    await tester.pump();
    expect(badge, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
