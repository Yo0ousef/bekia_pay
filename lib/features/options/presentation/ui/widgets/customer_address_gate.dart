import 'package:bekia_pay/app/dependency_injection/dependency_injection.dart';
import 'package:bekia_pay/features/options/domain/use_cases/get_customer_address_use_case.dart';
import 'package:bekia_pay/features/options/presentation/logic/customer_address_cubit/customer_address_cubit.dart';
import 'package:bekia_pay/features/options/presentation/ui/widgets/customer_address_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the sheet, whether or not an address exists yet. Pops with true when
/// one was saved.
Future<bool> showCustomerAddressSheet(BuildContext context) async {
  final theme = Theme.of(context);
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => BlocProvider<CustomerAddressCubit>(
      create: (_) => DependencyInjection.getIt<CustomerAddressCubit>(),
      child: const CustomerAddressSheet(),
    ),
  );
  return saved ?? false;
}

/// True when the customer has a complete address, either already or after
/// filling the sheet.
Future<bool> ensureCustomerAddress(BuildContext context) async {
  bool hasAddress;
  try {
    final address = await DependencyInjection.getIt<GetCustomerAddressUseCase>()();
    hasAddress = address != null && address.isComplete;
  } catch (_) {
    // If it cannot be read, the database refuses the write anyway, and the
    // sheet is the way out.
    hasAddress = false;
  }
  if (hasAddress) return true;
  if (!context.mounted) return false;
  return showCustomerAddressSheet(context);
}
