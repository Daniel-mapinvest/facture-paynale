import 'dart:async';

import 'package:flutter/material.dart';

/// A reusable search text field with a clear button and debounced
/// [onChanged] callback.
///
/// The debounce duration defaults to 400 ms and can be customised via
/// [debounceDuration].
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    this.hintText = 'Rechercher...',
    this.onChanged,
    this.debounceDuration = const Duration(milliseconds: 400),
    this.controller,
    this.autofocus = false,
  });

  /// Placeholder text.
  final String hintText;

  /// Called after the debounce period with the current query.
  final ValueChanged<String>? onChanged;

  /// Time to wait after the last keystroke before firing [onChanged].
  final Duration debounceDuration;

  /// Optional external controller. When provided the widget will **not**
  /// create its own controller.
  final TextEditingController? controller;

  /// Whether to immediately focus the field when it appears.
  final bool autofocus;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    // Only dispose the controller if we created it.
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      widget.onChanged?.call(value.trim());
    });
    // Trigger rebuild to show / hide clear button.
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    _debounce?.cancel();
    widget.onChanged?.call('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      onChanged: _onTextChanged,
      textInputAction: TextInputAction.search,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        prefixIcon: Icon(
          Icons.search,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Effacer',
                onPressed: _clear,
              )
            : null,
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
