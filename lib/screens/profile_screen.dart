import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../widgets/app_drawer.dart';
import '../widgets/theme_toggle_button.dart';

/// A single icon + label + value row shown in the "Academic details" card.
class _InfoEntry {
  final IconData icon;
  final String label;
  final String value;

  const _InfoEntry(this.icon, this.label, this.value);
}

const List<_InfoEntry> _infoEntries = [
  _InfoEntry(Icons.school_outlined, 'Course', 'Mobile Application Development'),
  _InfoEntry(Icons.groups_2_outlined, 'Section', '250'),
  _InfoEntry(
    Icons.badge_outlined,
    'Role',
    'Mobile Application Development Student',
  ),
  _InfoEntry(
    Icons.menu_book_outlined,
    'Topics',
    'Themes, Fonts, Buttons, Gestures, Input Widgets, Forms and Validation',
  ),
  _InfoEntry(Icons.flag_outlined, 'Learning outcomes', 'CLO2, CLO3 and CLO4'),
];

/// Contact rows shown under the name and role (Icon + Text in a Row).
const List<(IconData, String)> _contactEntries = [
  (Icons.email_outlined, 'froo0oos2004@gmail.com'),
  (Icons.phone_outlined, '0557405199'),
  (Icons.location_on_outlined, 'Dammam, Saudi Arabia'),
];

/// Screen 1 — student profile card.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.favourites,
    required this.onToggleFavourite,
  });

  /// Lifted state handed down from the app root, used by the drawer.
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  /// Width at which the two cards move side by side.
  static const double _wideBreakpoint = 720;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      drawer: AppDrawer(
        current: DrawerDestination.profile,
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _wideBreakpoint;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: isWide ? _buildWideLayout() : _buildNarrowLayout(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNarrowLayout() {
    return const Column(children: [_IdentityCard(), _DetailsCard()]);
  }

  Widget _buildWideLayout() {
    return const IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Expanded splits the available width between the two cards
          // (5 : 6) so neither card overflows or leaves an empty gap.
          Expanded(flex: 5, child: _IdentityCard()),
          Expanded(flex: 6, child: _DetailsCard()),
        ],
      ),
    );
  }
}

/// Card container shared by both profile cards: padding, margin, border,
/// rounded corners and a soft shadow through BoxDecoration.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.padding, required this.child});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: padding,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorScheme.outlineVariant, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The main "digital ID" card: cover band, avatar, name, role and contacts.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return _ProfileCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(
        children: [
          const _CoverWithAvatar(),
          const SizedBox(height: 16),
          Text(
            'Fares Salem Basaleh',
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Mobile Application Development Student',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (final (icon, text) in _contactEntries)
            _ContactRow(icon: icon, text: text),
          const SizedBox(height: 14),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _SkillChip(label: 'Dart', icon: Icons.code),
              _SkillChip(label: 'Flutter', icon: Icons.flutter_dash),
              _SkillChip(label: 'Forms', icon: Icons.edit_note_outlined),
            ],
          ),
        ],
      ),
    );
  }
}

/// Layered header built with Stack + Positioned: a cover band with the
/// circular avatar overlapping its bottom edge.
class _CoverWithAvatar extends StatelessWidget {
  const _CoverWithAvatar();

  static const double _coverHeight = 96;
  static const double _avatarSize = 112;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: _coverHeight + _avatarSize / 2,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _coverHeight,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [colorScheme.primary, colorScheme.tertiary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          // Section label pinned to the top-right corner of the cover.
          const Positioned(
            top: 12,
            right: 12,
            child: _CoverLabel(text: 'Section 250'),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(child: _AvatarWithBadge(size: _avatarSize)),
          ),
        ],
      ),
    );
  }
}

class _CoverLabel extends StatelessWidget {
  const _CoverLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.onPrimary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.onPrimary.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Circular profile image with a small "active student" badge
/// positioned over its bottom-right edge.
class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colorScheme.surfaceContainerLowest,
                width: 4,
              ),
            ),
            child: CircleAvatar(
              // Leave room for the 4px ring drawn by the border.
              radius: size / 2 - 4,
              backgroundColor: colorScheme.primaryContainer,
              backgroundImage: const AssetImage('assets/images/avatar.png'),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Tooltip(
              message: 'Active student',
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colorScheme.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.surfaceContainerLowest,
                    width: 3,
                  ),
                ),
                child: Icon(
                  Icons.check,
                  size: 14,
                  color: colorScheme.onSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One contact line: an Icon and a Text side by side in a Row.
class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          // Flexible lets a long email or address take only the width left
          // after the icon and ellipsize, instead of overflowing the Row on
          // narrow phones.
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card listing the academic information rows (Icon + Text in a Row).
class _DetailsCard extends StatelessWidget {
  const _DetailsCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _ProfileCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Academic details',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'Course information for this assignment',
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final entry in _infoEntries) _InfoRow(entry: entry),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.entry});

  final _InfoEntry entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              entry.icon,
              size: 20,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          // Expanded gives the text only the width left after the icon,
          // so long values (e.g. the topics list) wrap onto new lines
          // instead of pushing the Row past the screen edge.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(entry.value, style: textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
