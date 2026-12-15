import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: compact ? 35 : 40,
        height: compact ? 35 : 40,
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.acid.withValues(alpha: .45)),
        ),
        child: Center(
          child: Text(
            'F',
            style: TextStyle(
              color: AppTheme.acid,
              fontSize: compact ? 19 : 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      const SizedBox(width: 11),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FixBook',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: compact ? 15 : 17,
              fontWeight: FontWeight.w600,
              letterSpacing: .3,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            'HOME SERVICE DESK',
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: compact ? 7 : 8,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    ],
  );
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 26,
  });

  final String name;
  final String? imageUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.acid.withValues(alpha: .1),
      foregroundColor: AppTheme.acid,
      backgroundImage: url == null || url.isEmpty ? null : NetworkImage(url),
      onBackgroundImageError: url == null || url.isEmpty ? null : (_, _) {},
      child: url == null || url.isEmpty
          ? Text(
              name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              style: TextStyle(
                fontSize: radius * .85,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      color: AppTheme.acid,
      fontSize: 11,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w800,
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 24),
    child: Column(
      children: [
        Icon(icon, size: 40, color: AppTheme.aqua.withValues(alpha: .65)),
        const SizedBox(height: 12),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 5),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

void showAppMessage(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFF9B3934) : AppTheme.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

String readableError(Object error) =>
    error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
