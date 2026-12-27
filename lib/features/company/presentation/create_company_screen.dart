import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_error_message.dart';
import '../../auth/presentation/auth_layout.dart';
import '../data/company_repository.dart';

const _countryCodes = ['BO', 'PE', 'CL', 'AR', 'CO', 'EC', 'PY', 'UY'];

String _countryLabel(AppLocalizations l10n, String code) {
  switch (code) {
    case 'BO':
      return l10n.companyCountryBO;
    case 'PE':
      return l10n.companyCountryPE;
    case 'CL':
      return l10n.companyCountryCL;
    case 'AR':
      return l10n.companyCountryAR;
    case 'CO':
      return l10n.companyCountryCO;
    case 'EC':
      return l10n.companyCountryEC;
    case 'PY':
      return l10n.companyCountryPY;
    case 'UY':
      return l10n.companyCountryUY;
    default:
      return code;
  }
}

class CreateCompanyScreen extends ConsumerStatefulWidget {
  const CreateCompanyScreen({super.key});

  @override
  ConsumerState<CreateCompanyScreen> createState() =>
      _CreateCompanyScreenState();
}

class _CreateCompanyScreenState extends ConsumerState<CreateCompanyScreen> {
  final _companyNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _companyId = newUuidV4();
  final _warehouseId = newUuidV4();
  final _storeId = newUuidV4();
  final _memberId = newUuidV4();
  String _country = 'BO';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _ownerNameController.text =
        ref.read(authRepositoryProvider).displayName ?? '';
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _ownerNameController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final companyName = _companyNameController.text.trim();
    final ownerName = _ownerNameController.text.trim();

    if (companyName.isEmpty) {
      _showMessage(l10n.companyNameRequired);
      return;
    }
    if (companyName.length > 120) {
      _showMessage(l10n.companyNameTooLong);
      return;
    }
    if (ownerName.isEmpty) {
      _showMessage(l10n.companyOwnerNameRequired);
      return;
    }
    if (ownerName.length > 120) {
      _showMessage(l10n.companyOwnerNameTooLong);
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(companyRepositoryProvider).createCompany(
            companyId: _companyId,
            warehouseId: _warehouseId,
            storeId: _storeId,
            memberId: _memberId,
            companyName: companyName,
            ownerName: ownerName,
            country: _country,
          );
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      if (error is PostgrestException &&
          error.details == 'cuenta_con_empresa') {
        ref.invalidate(membershipProvider);
        return;
      }
      _showMessage(authErrorMessage(l10n, error));
      return;
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    ref.invalidate(membershipProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.companyCreateTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 24),
          TextField(
            controller: _companyNameController,
            textInputAction: TextInputAction.next,
            maxLength: 120,
            decoration: InputDecoration(
              labelText: l10n.companyNameLabel,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ownerNameController,
            textInputAction: TextInputAction.done,
            maxLength: 120,
            onSubmitted: (_) {
              if (!_submitting) _submit();
            },
            decoration: InputDecoration(
              labelText: l10n.companyOwnerNameLabel,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _country,
            decoration: InputDecoration(
              labelText: l10n.companyCountryLabel,
            ),
            items: [
              for (final code in _countryCodes)
                DropdownMenuItem(
                  value: code,
                  child: Text(_countryLabel(l10n, code)),
                ),
            ],
            onChanged: _submitting
                ? null
                : (value) {
                    if (value != null) {
                      setState(() => _country = value);
                    }
                  },
          ),
          const SizedBox(height: 16),
          Text(
            l10n.companyAlreadyUsingApp,
            style: textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(l10n.companyCreateButton),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              ref.read(authRepositoryProvider).signOut();
            },
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(l10n.authSignOutTooltip),
          ),
        ],
      ),
    );
  }
}
