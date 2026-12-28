import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';
import 'package:bekia_pay/features/options/presentation/logic/user_profile_cubit/user_profile_cubit.dart';
import 'package:bekia_pay/features/options/presentation/ui/widgets/options_list_view_body.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class OptionsViewBody extends StatelessWidget {
  const OptionsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: .symmetric(horizontal: 16.0),
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: BlocBuilder<UserProfileCubit, UserProfileState>(
                    builder: (context, state) {
                    return state.maybeWhen(
                      success: (user) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              user.fullName,
                              overflow: TextOverflow.ellipsis,
                              style: ThemingTypography.styleBold24(context)
                                  .copyWith(color: AppColors.blackColor),
                            ),
                          ),
                          IconButton(
                            tooltip: LocaleKeys.name.tr(),
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _editName(context, user),
                          ),
                        ],
                      ),
                      failure: (_) => IconButton(
                        tooltip: LocaleKeys.something_went_wrong.tr(),
                        onPressed: () => context
                            .read<UserProfileCubit>()
                            .fetchUserProfile(),
                        icon: const Icon(Icons.refresh),
                      ),
                      orElse: () => SpinKitWave(
                        color: AppColors.disableDarkColor,
                        size: 30,
                      ),
                    );
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.qr_code_scanner,
                    size: 30,
                    color: AppColors.disableDarkColor,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
            Divider(color: AppColors.disableLightColor, thickness: 1),
            Expanded(child: OptionsListViewBody()),
          ],
        ),
      ),
    );
  }

  Future<void> _editName(BuildContext context, UserEntity user) async {
    final updatedName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: user.fullName),
    );
    if (updatedName == null ||
        updatedName == user.fullName ||
        !context.mounted) {
      return;
    }
    final success = await context.read<UserProfileCubit>().updateUserProfile(
      UserEntity(
        id: user.id,
        fullName: updatedName,
        email: user.email,
        role: user.role,
        pointsBalance: user.pointsBalance,
      ),
    );
    if (!success && context.mounted) {
      final state = context.read<UserProfileCubit>().state;
      state.maybeWhen(
        failure: (message) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        ),
        orElse: () {},
      );
    }
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(LocaleKeys.name.tr()),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          keyboardType: TextInputType.name,
          cursorColor: theme.primaryColor,
          validator: (value) => value == null || value.trim().isEmpty
              ? LocaleKeys.name.tr()
              : null,
          decoration: InputDecoration(
            labelText: LocaleKeys.name.tr(),
            labelStyle: ThemingTypography.styleRegular20(context),
            fillColor: theme.scaffoldBackgroundColor,
            filled: true,
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: AppColors.redColor.withAlpha(200),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.pop(context),
          child: Text(
            LocaleKeys.cancel.tr(),
            style: const TextStyle(color: AppColors.whiteColor),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: AppColors.primaryLightColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, _controller.text.trim());
            }
          },
          child: Text(
            LocaleKeys.ok.tr(),
            style: const TextStyle(color: AppColors.whiteColor),
          ),
        ),
      ],
    );
  }
}
