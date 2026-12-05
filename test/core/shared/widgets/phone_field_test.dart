import 'package:bekia_pay/core/shared/widgets/phone_field.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('emits an E.164 number and rejects too few digits', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    String? phone;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: PhoneField(
              labelText: 'Phone number',
              onChanged: (value) => phone = value,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '01012345678');
    expect(phone, '+201012345678');
    expect(formKey.currentState!.validate(), isTrue);

    await tester.enterText(find.byType(TextFormField), '123');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text(LocaleKeys.phone_number_invalid.tr()), findsOneWidget);
  });
}
