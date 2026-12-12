import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';
import '../application/address_controller.dart';
import '../data/address.dart';
import 'widgets/address_label_view.dart';

/// Adds an address, or changes a saved one when there is an [addressId].
/// Closes with the id of the saved address.
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.addressId});

  final int? addressId;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _houseCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  /// The address that is being changed. Null for a new one.
  late final Address? _original;
  var _label = AddressLabel.home;
  bool _useAsDefault = false;
  bool _saving = false;

  /// The first mistakes are shown after tapping Save. From then on, each
  /// message disappears as soon as the field is right.
  var _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(addressesProvider).valueOrNull ?? const [];
    final address =
        saved.where((address) => address.id == widget.addressId).firstOrNull;
    _original = address;
    if (address != null) {
      _label = address.label;
      _houseCtrl.text = address.house;
      _areaCtrl.text = address.area;
      _landmarkCtrl.text = address.landmark;
      _cityCtrl.text = address.city;
      _pincodeCtrl.text = address.pincode;
      _nameCtrl.text = address.contactName;
      _phoneCtrl.text = _withoutCountryCode(address.contactPhone);
    } else {
      // Most people order for themselves.
      final user = ref.read(authControllerProvider).user;
      _nameCtrl.text = user?.name ?? '';
      _phoneCtrl.text = _withoutCountryCode(user?.phone ?? '');
    }
  }

  @override
  void dispose() {
    _houseCtrl.dispose();
    _areaCtrl.dispose();
    _landmarkCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  /// The phone field already shows +91 in front.
  String _withoutCountryCode(String phone) => phone.replaceFirst('+91', '');

  Future<void> _save() async {
    final mistakes = _formKey.currentState!.validateGranularly();
    if (mistakes.isNotEmpty) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      // The first mistake can be above the part that is visible.
      await Scrollable.ensureVisible(
        mistakes.first.context,
        alignment: 0.2,
        duration: AppSpacing.durationMedium,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final saved = await ref.read(addressesProvider.notifier).save(
            Address(
              id: _original?.id,
              label: _label,
              house: _houseCtrl.text.trim(),
              area: _areaCtrl.text.trim(),
              landmark: _landmarkCtrl.text.trim(),
              city: _cityCtrl.text.trim(),
              pincode: _pincodeCtrl.text,
              contactName: _nameCtrl.text.trim(),
              contactPhone: _phoneCtrl.text,
              isDefault: _useAsDefault || (_original?.isDefault ?? false),
            ),
          );
      if (mounted) {
        // A new default is also where the food goes from now on.
        if (_useAsDefault) {
          ref.read(chosenAddressIdProvider.notifier).state = saved.id;
        }
        context.showSuccessSnackBar(AppStrings.addressSaved);
        _close(saved.id);
      }
    } on ApiException catch (e) {
      if (mounted) {
        context.showSnackBar(e.message, isError: true);
        // Deleted on another phone: there is nothing left to change.
        if (e.statusCode == 404) _close();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Back to where the user came from, unless they already went back.
  void _close([int? savedId]) {
    if (ModalRoute.of(context)?.isCurrent ?? false) context.pop(savedId);
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(addressesProvider).valueOrNull ?? const [];
    final isDefault = _original?.isDefault ?? false;
    final isNew = widget.addressId == null;

    if (!isNew && _original == null) {
      // The list doesn't have this address (any more).
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.editAddress)),
        body: const EmptyState(title: AppStrings.addressGone),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? AppStrings.addAddress : AppStrings.editAddress),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          // Not a ListView: that one forgets fields that are out of sight, and
          // then they wouldn't be checked.
          child: SingleChildScrollView(
            padding: AppSpacing.paddingAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.lg,
              children: [
                _LabelPicker(
                  selected: _label,
                  onSelected: (label) => setState(() => _label = label),
                ),
                _textField(
                  _houseCtrl,
                  label: AppStrings.houseLabel,
                  hint: AppStrings.houseHint,
                  emptyMessage: AppStrings.houseRequired,
                ),
                _textField(
                  _areaCtrl,
                  label: AppStrings.areaLabel,
                  hint: AppStrings.areaHint,
                  emptyMessage: AppStrings.areaRequired,
                  maxLength: 150,
                ),
                _textField(
                  _landmarkCtrl,
                  label: AppStrings.landmarkLabel,
                  hint: AppStrings.landmarkHint,
                ),
                _textField(
                  _cityCtrl,
                  label: AppStrings.cityLabel,
                  hint: AppStrings.cityHint,
                  emptyMessage: AppStrings.cityRequired,
                ),
                AppTextField(
                  controller: _pincodeCtrl,
                  label: AppStrings.pincodeLabel,
                  hint: AppStrings.pincodeHint,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 6,
                  validator: (text) => isValidPincode(text ?? '')
                      ? null
                      : AppStrings.invalidPincode,
                ),
                Text(
                  AppStrings.contactTitle,
                  style: AppTextStyles.headlineSmall(),
                ),
                _textField(
                  _nameCtrl,
                  label: AppStrings.contactNameLabel,
                  hint: AppStrings.nameHint,
                  emptyMessage: AppStrings.contactNameRequired,
                ),
                AppTextField.phone(
                  controller: _phoneCtrl,
                  label: AppStrings.contactPhoneLabel,
                  validator: (text) =>
                      isValidPhone(text ?? '') ? null : AppStrings.invalidPhone,
                ),
                // Not needed for the first address (it becomes the default by
                // itself) or for the one that already is the default.
                if (saved.isNotEmpty && !isDefault)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(AppStrings.useAsDefault),
                    value: _useAsDefault,
                    onChanged: (value) => setState(() => _useAsDefault = value),
                  ),
                PrimaryButton(
                  text: AppStrings.saveAddress,
                  onPressed: _save,
                  isLoading: _saving,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A normal text field. With an [emptyMessage] it has to be filled in.
  Widget _textField(
    TextEditingController controller, {
    required String label,
    required String hint,
    String? emptyMessage,
    int maxLength = 100, // the same as in Django
  }) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      maxLength: maxLength,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      validator: (text) =>
          (text ?? '').trim().isEmpty ? emptyMessage : null,
    );
  }
}

/// Home, Work or Other.
class _LabelPicker extends StatelessWidget {
  const _LabelPicker({required this.selected, required this.onSelected});

  final AddressLabel selected;
  final ValueChanged<AddressLabel> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final label in AddressLabel.values)
          ChoiceChip(
            avatar: Icon(
              label.icon,
              color: label == selected
                  ? context.onAccentColor
                  : context.accentTextColor,
            ),
            label: Text(label.text),
            selected: label == selected,
            showCheckmark: false,
            onSelected: (_) => onSelected(label),
          ),
      ],
    );
  }
}
