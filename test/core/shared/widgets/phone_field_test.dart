import 'package:bekia_pay/core/shared/widgets/phone_field.dart';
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

    await tester.enterText(find.byType(TextFormField), '1026679024');
    expect(phone, '+201026679024');
    expect(formKey.currentState!.validate(), isTrue);

    await tester.enterText(find.byType(TextFormField), '123456');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter 7 to 12 digits'), findsOneWidget);
  });
}
