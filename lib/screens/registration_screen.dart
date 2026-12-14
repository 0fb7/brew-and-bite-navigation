import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/catalog_item.dart';
import '../models/registration.dart';
import '../widgets/app_drawer.dart';
import '../widgets/theme_toggle_button.dart';

/// Screen 3 — registration form for the Brew & Bite rewards club.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.favourites,
    required this.onToggleFavourite,
  });

  /// Lifted state handed down from the app root, used by the drawer.
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  static final RegExp _emailPattern = RegExp(
    r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );
  static const List<String> _countries = [
    'Saudi Arabia',
    'Bahrain',
    'Egypt',
    'Jordan',
    'Kuwait',
    'Oman',
    'Qatar',
    'United Arab Emirates',
    'Yemen',
  ];
  static const double _initialExperience = 3;

  // Errors stay hidden until the first failed submit (see _submit).
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _obscurePassword = true;
  double _experience = _initialExperience;

  // Filled in by each field's onSaved when the form is saved.
  String _fullName = '';
  String _email = '';
  String _phone = '';
  String? _country;

  final List<Registration> _members = [];
  int _nextMemberId = 1;

  void _submit() {
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

    if (!_formKey.currentState!.validate()) {
      // From now on every field re-checks itself while the user edits it.
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      messenger.showSnackBar(
        const SnackBar(content: Text('Please fix the highlighted fields.')),
      );
      return;
    }

    _formKey.currentState!.save();
    final registration = Registration(
      id: _nextMemberId++,
      fullName: _fullName,
      email: _email,
      phone: _phone,
      country: _country!,
      experienceLevel: _experience.round(),
    );
    setState(() => _members.insert(0, registration));

    messenger.showSnackBar(
      SnackBar(
        content: Text('Welcome to Brew & Bite, ${registration.firstName}!'),
      ),
    );
    _showSummary(registration);
  }

  void _reset() {
    // reset() clears every FormField (text, dropdown, terms) and its error.
    _formKey.currentState!.reset();
    setState(() {
      _autovalidateMode = AutovalidateMode.disabled;
      _obscurePassword = true;
      _experience = _initialExperience;
    });
  }

  void _removeMember(Registration member) {
    final index = _members.indexOf(member);
    setState(() => _members.removeAt(index));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${member.fullName} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() => _members.insert(index, member)),
          ),
        ),
      );
  }

  Future<void> _showSummary(Registration registration) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.verified_outlined),
        title: const Text('Registration complete'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SummaryRow(label: 'Full name', value: registration.fullName),
              _SummaryRow(label: 'Email', value: registration.email),
              // The password is never shown in plain text.
              const _SummaryRow(label: 'Password', value: '•••••••• (hidden)'),
              _SummaryRow(label: 'Mobile', value: registration.phone),
              _SummaryRow(label: 'Country', value: registration.country),
              _SummaryRow(
                label: 'Experience',
                value: registration.experienceLabel,
              ),
              const _SummaryRow(label: 'Terms', value: 'Accepted'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _reset();
            },
            child: const Text('New registration'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String? _validateFullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Please enter your full name.';
    if (name.length < 3) return 'Name must be at least 3 characters.';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter your email.';
    if (!_emailPattern.hasMatch(email)) {
      return 'Enter a valid email, e.g. name@example.com.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Please create a password.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value ?? '';
    if (phone.isEmpty) return 'Please enter your mobile number.';
    if (phone.length != 10 || !phone.startsWith('05')) {
      return 'Use a 10-digit number that starts with 05.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final experienceLabel =
        '${_experience.round()} · ${experienceLevels[_experience.round() - 1]}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join the Club'),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      drawer: AppDrawer(
        current: DrawerDestination.joinClub,
        favourites: widget.favourites,
        onToggleFavourite: widget.onToggleFavourite,
      ),
      body: SafeArea(
        // A Column (not a lazy ListView) keeps every field built, so
        // validate() always checks all of them.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _RewardsHeader(),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _FormSection(
                          title: 'About you',
                          icon: Icons.person_outline,
                          children: [
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Full name',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: _validateFullName,
                              onSaved: (value) => _fullName = value!.trim(),
                            ),
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'name@example.com',
                                prefixIcon: Icon(Icons.alternate_email),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              validator: _validateEmail,
                              onSaved: (value) => _email = value!.trim(),
                            ),
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Password',
                                helperText: 'At least 8 characters',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              obscureText: _obscurePassword,
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.next,
                              validator: _validatePassword,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _FormSection(
                          title: 'Contact & location',
                          icon: Icons.place_outlined,
                          children: [
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Mobile number',
                                hintText: '05XXXXXXXX',
                                prefixIcon: Icon(Icons.phone_iphone),
                              ),
                              keyboardType: TextInputType.phone,
                              // Only digits can be typed, and at most 10.
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              validator: _validatePhone,
                              onSaved: (value) => _phone = value!,
                            ),
                            DropdownButtonFormField<String>(
                              initialValue: null,
                              // Lets long names such as "United Arab Emirates"
                              // ellipsize instead of overflowing on phones.
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Country',
                                prefixIcon: Icon(Icons.public),
                              ),
                              items: [
                                for (final country in _countries)
                                  DropdownMenuItem(
                                    value: country,
                                    child: Text(
                                      country,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (_) {},
                              validator: (value) => value == null
                                  ? 'Please choose a country.'
                                  : null,
                              onSaved: (value) => _country = value,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _FormSection(
                          title: 'Your coffee taste',
                          icon: Icons.coffee_outlined,
                          children: [
                            _ExperienceSlider(
                              value: _experience,
                              label: experienceLabel,
                              onChanged: (value) =>
                                  setState(() => _experience = value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const _TermsField(),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _reset,
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Reset'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: FilledButton.icon(
                                onPressed: _submit,
                                icon: const Icon(Icons.how_to_reg),
                                label: const Text('Submit'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_members.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _MembersList(members: _members, onRemove: _removeMember),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Short introduction at the top of the form.
class _RewardsHeader extends StatelessWidget {
  const _RewardsHeader();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.loyalty_outlined, color: colorScheme.onPrimary),
          ),
          const SizedBox(width: 16),
          // Expanded wraps the text beside the fixed-size badge instead of
          // overflowing on narrow phones.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Brew & Bite Rewards',
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Create your member account and collect a stamp with every order.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled card that groups related form fields.
class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final field in children)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: field),
          ],
        ),
      ),
    );
  }
}

/// Slider for the coffee experience level (1 to 5).
class _ExperienceSlider extends StatelessWidget {
  const _ExperienceSlider({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final double value;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Experience level', style: textTheme.bodyLarge),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: 1,
          max: 5,
          divisions: 4,
          label: label,
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final text in [experienceLevels.first, experienceLevels.last])
              Text(
                text,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Terms checkbox wrapped in a `FormField<bool>`, so it takes part in
/// validate(), save() and reset() like the other fields.
class _TermsField extends StatelessWidget {
  const _TermsField();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return FormField<bool>(
      initialValue: false,
      validator: (accepted) =>
          accepted == true ? null : 'You need to accept the terms to join.',
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: field.value,
              onChanged: field.didChange,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text('I agree to the terms and conditions'),
              subtitle: const Text('Including the rewards club rules'),
              isError: field.hasError,
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  field.errorText!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colorScheme.error),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Submitted registrations. Each card can be swiped away (Dismissible).
class _MembersList extends StatelessWidget {
  const _MembersList({required this.members, required this.onRemove});

  final List<Registration> members;
  final ValueChanged<Registration> onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'New members (${members.length})',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(
          'Swipe a card left or right to remove it.',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        for (final member in members)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey(member.id),
              onDismissed: (_) => onRemove(member),
              background: const _DismissBackground(
                alignment: Alignment.centerLeft,
              ),
              secondaryBackground: const _DismissBackground(
                alignment: Alignment.centerRight,
              ),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.secondaryContainer,
                    foregroundColor: colorScheme.onSecondaryContainer,
                    child: Text(member.fullName[0].toUpperCase()),
                  ),
                  title: Text(
                    member.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${member.country} · ${member.experienceLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    Icons.swipe_outlined,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
    );
  }
}

/// One label/value line in the summary dialog.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
