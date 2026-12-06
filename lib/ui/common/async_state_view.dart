import 'package:flutter/material.dart';

import 'ui_state.dart';

/// Renders a [UiState]: a spinner, an error with a retry button, an empty
/// message, or the data via [dataBuilder]. Used by every screen so the four
/// states look the same everywhere.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.state,
    required this.dataBuilder,
    this.onRetry,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
  });

  final UiState<T> state;
  final Widget Function(BuildContext context, T data) dataBuilder;

  /// Shown as a "Retry" button in the error state when not null.
  final VoidCallback? onRetry;
  final IconData emptyIcon;
  final String emptyTitle;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      UiLoading() => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading'),
        ),
      UiError(:final message) => _Message(
          icon: Icons.cloud_off_outlined,
          title: 'Something went wrong',
          message: message,
          action: onRetry == null
              ? null
              : FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
        ),
      UiEmpty() => _Message(
          icon: emptyIcon,
          title: emptyTitle,
          message: emptyMessage,
        ),
      UiData(:final value) => dataBuilder(context, value),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
