import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:smart_table_app/core/extensions/extensions.dart';

class PhoneField extends StatefulWidget {
  final TextEditingController controller;
  final void Function(String countryCode, String phone)? onChanged;

  const PhoneField({
    super.key,
    required this.controller,
    this.onChanged,
  });

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  PhoneNumber number = PhoneNumber(isoCode: "SA");

  @override
  Widget build(BuildContext context) {
    return InternationalPhoneNumberInput(
      onInputChanged: (PhoneNumber value) async {
        String code = value.dialCode ?? "+966";

        String parsed = value.parseNumber();
        widget.onChanged?.call(code, parsed);
      },
      searchBoxDecoration: const InputDecoration(
        hintText: '',
        prefixIcon: Icon(Icons.search),
      ),
      selectorConfig: const SelectorConfig(
        selectorType: PhoneInputSelectorType.DIALOG,
        leadingPadding: 8,
        useEmoji: false,
        showFlags: true,
      ),
      initialValue: number,
      textFieldController: widget.controller,
      inputDecoration: InputDecoration(
        hintText: context.locale.phoneNumber,
      ),
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: false,
      ),
      formatInput: true,
      maxLength: 12,
    );
  }
}
