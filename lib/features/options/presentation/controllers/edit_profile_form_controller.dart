import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileFormController {
  final UserEntity originalUser;
  final formKey = GlobalKey<FormState>();
  late final nameController = TextEditingController(text: originalUser.fullName);

  EditProfileFormController(this.originalUser);

  UserEntity toUpdatedEntity() => UserEntity(
    id: originalUser.id,
    fullName: nameController.text.trim(),
    email: originalUser.email,
    role: originalUser.role,
    pointsBalance: originalUser.pointsBalance,
  );

  void dispose() {
    nameController.dispose();
  }
}
