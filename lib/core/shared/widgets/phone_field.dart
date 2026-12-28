import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class _PhoneCountry {
  final String name;
  final String dialCode;

  const _PhoneCountry(this.name, this.dialCode);
}

class PhoneField extends StatefulWidget {
  final String? initialPhone;
  final String labelText;
  final TextStyle? labelStyle;
  final ValueChanged<String>? onChanged;

  const PhoneField({
    super.key,
    this.initialPhone,
    required this.labelText,
    this.labelStyle,
    this.onChanged,
  });

  static const List<_PhoneCountry> _countries = [
    _PhoneCountry('Egypt', '+20'),
    _PhoneCountry('Libya', '+218'),
    _PhoneCountry('Saudi Arabia', '+966'),
    _PhoneCountry('United Arab Emirates', '+971'),
    _PhoneCountry('United States', '+1'),
  ];

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  late final TextEditingController _controller;
  late _PhoneCountry _country;

  @override
  void initState() {
    super.initState();
    _country = PhoneField._countries.first;
    var digits = widget.initialPhone ?? '';
    if (digits.startsWith('+')) {
      final matchingCountry = PhoneField._countries
          .where((country) => digits.startsWith(country.dialCode))
          .fold<_PhoneCountry?>(
            null,
            (best, country) => best == null ||
                    country.dialCode.length > best.dialCode.length
                ? country
                : best,
          );
      if (matchingCountry != null) {
        _country = matchingCountry;
        digits = digits.substring(matchingCountry.dialCode.length);
      }
    }
    _controller = TextEditingController(text: digits);
  }

  void _notifyChanged(String digits) {
    final nationalNumber = digits.startsWith('0')
        ? digits.substring(1)
        : digits;
    widget.onChanged?.call('${_country.dialCode}$nationalNumber');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<_PhoneCountry>(
          value: _country,
          isDense: true,
          dropdownColor: theme.scaffoldBackgroundColor,
          style: ThemingTypography.styleRegular20(context).copyWith(
            color: theme.colorScheme.onSurface,
          ),
          underline: const SizedBox.shrink(),
          onChanged: (country) {
            if (country == null) return;
            setState(() => _country = country);
            _notifyChanged(_controller.text);
          },
          selectedItemBuilder: (context) => PhoneField._countries
              .map(
                (country) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    country.dialCode,
                    style: ThemingTypography.styleRegular20(context).copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              )
              .toList(),
          items: PhoneField._countries
              .map(
                (country) => DropdownMenuItem(
                  value: country,
                  child: Text(
                    '${country.name} ${country.dialCode}',
                    style: ThemingTypography.styleRegular20(context).copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _controller,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: widget.labelText,
              labelStyle: widget.labelStyle,
            ),
            validator: (value) {
              final digits = value ?? '';
              if (!RegExp(r'^\d{7,12}$').hasMatch(digits)) {
                return LocaleKeys.phone_number_invalid.tr();
              }
              return null;
            },
            onChanged: _notifyChanged,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
