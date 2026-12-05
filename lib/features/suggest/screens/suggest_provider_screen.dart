import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/firebase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../data/suggestion_repository.dart';

const Map<String, String> _skillOptions = <String, String>{
  'electrician': 'Electrician',
  'plumber': 'Plumber',
  'tutor': 'Tutor',
  'barber': 'Barber',
  'ac_technician': 'AC Technician',
  'painter': 'Painter',
  'maid_cleaner': 'Maid/Cleaner',
  'pet_service': 'Pet Service',
};

class SuggestProviderScreen extends ConsumerStatefulWidget {
  const SuggestProviderScreen({super.key});

  @override
  ConsumerState<SuggestProviderScreen> createState() =>
      _SuggestProviderScreenState();
}

class _SuggestProviderScreenState extends ConsumerState<SuggestProviderScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _shop = TextEditingController();
  final TextEditingController _owner = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _otherService = TextEditingController();
  final Set<String> _skills = <String>{};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _shop.dispose();
    _owner.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    _otherService.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_skills.isEmpty && _otherService.text.trim().isEmpty) {
      setState(() => _error = 'Select a service or type a new one.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await SuggestionRepository(
        ref.read(firebaseFirestoreProvider),
        ref.read(firebaseAuthProvider),
      ).submit(
        shopName: _shop.text.trim(),
        ownerName: _owner.text.trim(),
        phone: _phone.text.trim(),
        skills: _skills.toList(),
        customService: _otherService.text.trim(),
        address: _address.text.trim(),
        notes: _notes.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks! Your suggestion was sent.')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not send your suggestion. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suggest a provider')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Know a great service provider? Tell us and we will review '
                  'and add them to ForiMadad.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _shop,
              decoration: const InputDecoration(
                labelText: 'Shop / business name',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _owner,
              decoration: const InputDecoration(
                labelText: 'Owner / person name (optional)',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+923001234567',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                final String s = (v ?? '').trim();
                if (s.isEmpty) return 'Required';
                if (s.replaceAll(RegExp(r'\D'), '').length < 10) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Services offered',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry<String, String> e in _skillOptions.entries)
                  FilterChip(
                    label: Text(e.value),
                    selected: _skills.contains(e.key),
                    onSelected: (on) => setState(() {
                      on ? _skills.add(e.key) : _skills.remove(e.key);
                    }),
                  ),
              ],
            ),

            const SizedBox(height: 12),
            TextFormField(
              controller: _otherService,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Other service (not in the list)',
                hintText: 'e.g. Mobile repair, Carpenter',
                prefixIcon: Icon(Icons.add_circle_outline),
              ),
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Why do you recommend them?',
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.red, fontSize: 13),
                ),
              ),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
                    : const Text('Send suggestion'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}