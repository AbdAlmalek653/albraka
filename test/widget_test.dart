import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:albrak/main.dart';
import 'package:albrak/models/app_user.dart';

Future<void> _signInAs(
  WidgetTester tester, {
  required UserRole role,
  required String email,
}) async {
  await tester.pumpWidget(const AlBuraqApp());
  await tester.pumpAndSettle();

  await _completeSignIn(tester, role: role, email: email);
}

Future<void> _completeSignIn(
  WidgetTester tester, {
  required UserRole role,
  required String email,
}) async {
  if (role != UserRole.passenger) {
    await tester.tap(find.byType(DropdownButtonFormField<UserRole>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(role.arabicLabel).last);
    await tester.pumpAndSettle();
  }

  await tester.enterText(find.byType(TextFormField).first, email);
  await tester.enterText(find.byType(TextFormField).last, '123456');
  await tester.tap(find.widgetWithText(FilledButton, 'تسجيل الدخول'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Passenger login opens the trip search screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);

    await _signInAs(
      tester,
      role: UserRole.passenger,
      email: 'passenger@albrak.test',
    );

    expect(find.text('إلى أين رحلتك؟'), findsOneWidget);
    expect(find.text('بحث عن الرحلات'), findsOneWidget);
    expect(find.byTooltip('تسجيل الخروج'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Authentication screen scrolls on a compact phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AlBuraqApp());
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Passenger can search, select seats, and receive a QR ticket', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.passenger,
      email: 'passenger@albrak.test',
    );

    await tester.tap(find.text('بحث عن الرحلات'));
    await tester.pumpAndSettle();
    expect(find.text('الرحلات المتاحة'), findsOneWidget);

    await tester.tap(find.text('اختيار المقاعد').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('المقاعد: 1'), findsOneWidget);
    await tester.tap(find.text('تأكيد الحجز'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('تذكرة البراق'), findsOneWidget);
    expect(find.textContaining('رقم الحجز:'), findsOneWidget);
  });

  testWidgets('Tickets tab shows bookings for the signed-in passenger', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.passenger,
      email: 'passenger@albrak.test',
    );

    await tester.tap(find.text('تذاكري'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد تذاكر بعد'), findsOneWidget);
    expect(find.byTooltip('تسجيل الخروج'), findsOneWidget);
  });

  testWidgets('Account tab shows the current passenger profile', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.passenger,
      email: 'passenger@albrak.test',
    );

    await tester.tap(find.text('الحساب'));
    await tester.pumpAndSettle();

    expect(find.text('أحمد المسافر'), findsOneWidget);
    expect(find.text('زبون'), findsOneWidget);
  });

  testWidgets('Driver login routes to assigned trips', (
    WidgetTester tester,
  ) async {
    await _signInAs(tester, role: UserRole.driver, email: 'driver@albrak.test');

    expect(find.text('رحلاتي كسائق'), findsOneWidget);
    expect(find.textContaining('دمشق'), findsWidgets);
    expect(find.byTooltip('تسجيل الخروج'), findsOneWidget);
  });

  testWidgets('Company signup routes to company trip management', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AlBuraqApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('حساب جديد'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<UserRole>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('شركة').last);
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'شركة تجريبية');
    await tester.enterText(fields.at(1), '0999999911');
    await tester.enterText(fields.at(2), 'new-company@example.test');
    await tester.enterText(fields.at(3), 'secure1');
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'إنشاء الحساب'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(find.text('إدارة الشركة'), findsOneWidget);
    expect(find.text('إضافة رحلة'), findsOneWidget);
  });

  testWidgets('Company can register an office booking and open its ticket', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.company,
      email: 'company@albrak.test',
    );

    await tester.tap(find.text('حجز مكتبي').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1');
    await tester.tap(find.text('تأكيد الحجز النقدي'));
    await tester.pumpAndSettle();

    expect(find.text('تذكرة البراق'), findsOneWidget);
    expect(find.textContaining('قناة الحجز: المكتب'), findsOneWidget);
  });

  testWidgets('Company can add a trip and assign its driver', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.company,
      email: 'company@albrak.test',
    );

    await tester.tap(find.text('إضافة رحلة'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '125');
    await tester.enterText(fields.at(1), '24');
    await tester.ensureVisible(find.text('حفظ الرحلة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ الرحلة'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('تعيين سائق').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعيين سائق').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('خالد السائق').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('السائق: خالد السائق'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Driver can open a trip and change its status', (
    WidgetTester tester,
  ) async {
    await _signInAs(tester, role: UserRole.driver, email: 'driver@albrak.test');

    await tester.tap(find.text('دمشق ← حلب').first);
    await tester.pumpAndSettle();
    expect(find.text('بدء صعود الركاب'), findsOneWidget);

    await tester.tap(find.text('بدء صعود الركاب'));
    await tester.pumpAndSettle();
    expect(find.text('حالة الرحلة: الصعود'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Driver can check in a passenger booking after logout/login', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.passenger,
      email: 'passenger@albrak.test',
    );
    await tester.tap(find.text('بحث عن الرحلات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختيار المقاعد').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد الحجز'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('تسجيل الخروج'));
    await tester.pumpAndSettle();
    await _completeSignIn(
      tester,
      role: UserRole.driver,
      email: 'driver@albrak.test',
    );

    await tester.tap(find.text('دمشق ← حلب').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد صعود الراكب'));
    await tester.pumpAndSettle();

    expect(find.text('تم تأكيد الصعود'), findsOneWidget);
  });

  testWidgets('Logout returns to account selection', (
    WidgetTester tester,
  ) async {
    await _signInAs(
      tester,
      role: UserRole.passenger,
      email: 'passenger@albrak.test',
    );

    await tester.tap(find.byTooltip('تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(find.text('حساب جديد'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsWidgets);
  });
}
