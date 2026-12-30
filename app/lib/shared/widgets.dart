import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/strings.dart';
import '../core/theme.dart';

/// Sky-blue band at the top of every home screen, led by today's date.
class PageHero extends StatelessWidget {
  const PageHero({super.key, required this.greeting, this.title, this.subtitle, this.child});

  final String greeting;

  /// Today's date when left out.
  final String? title;
  final String? subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final now = AppScope.of(context).now;
    return ColoredBox(
      color: AppColors.sky,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(greeting, style: const TextStyle(fontSize: 16)),
              Semantics(
                header: true,
                child: Text(
                  title ?? s.mainDate(now),
                  style: const TextStyle(
                      fontSize: 28, height: 1.3, fontWeight: FontWeight.w800),
                ),
              ),
              Text(subtitle ?? s.englishDate(now),
                  style: const TextStyle(fontSize: 15)),
              if (child != null) child!,
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.title, this.detail, this.trailing, this.onTap});

  final String title;
  final String? detail;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: _content(),
    );
  }

  Widget _content() {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 17, height: 1.35, fontWeight: FontWeight.w600)),
                if (detail != null)
                  Text(detail!,
                      style: const TextStyle(
                          fontSize: 15, height: 1.4, color: AppColors.muted)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = AppColors.sky});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }
}

/// A calm box for something the person should know. Not an error.
class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.color = AppColors.paleSky});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: const TextStyle(fontSize: 15, height: 1.45)),
    );
  }
}

class ErrorText extends StatelessWidget {
  const ErrorText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, height: 1.4, color: AppColors.error)),
    );
  }
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.obscure = false,
    this.action = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    this.multiline = false,
    this.lines = 2,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final bool obscure;
  final TextInputAction action;
  final Iterable<String>? autofillHints;
  final VoidCallback? onSubmitted;
  final bool multiline;

  /// Height of a multiline field before it grows.
  final int lines;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: multiline ? TextInputType.multiline : keyboardType,
        minLines: multiline ? lines : null,
        maxLines: multiline ? null : 1,
        obscureText: obscure,
        autocorrect: !obscure,
        enableSuggestions: !obscure,
        textInputAction: multiline ? TextInputAction.newline : action,
        autofillHints: autofillHints,
        onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
        validator: validator == null ? null : (v) => validator!((v ?? '').trim()),
        style: const TextStyle(fontSize: 17),
        decoration: InputDecoration(
          labelText: label,
          errorMaxLines: 3,
          alignLabelWithHint: multiline,
          enabledBorder: border(AppColors.outline, 1.5),
          focusedBorder: border(AppColors.navy, 2),
          errorBorder: border(AppColors.error, 1.5),
          focusedErrorBorder: border(AppColors.error, 2),
        ),
      ),
    );
  }
}

/// Loads data and shows waiting, failure with a retry, or the result.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErrorText(s.noConnection),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: _retry, child: Text(s.tryAgain)),
              ],
            ),
          );
        }
        return widget.builder(context, snapshot.data as T);
      },
    );
  }
}

class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Wrap(
      spacing: 8,
      children: [
        for (final (label, nepali) in const [('नेपाली', true), ('English', false)])
          ChoiceChip(
            key: ValueKey('language-$label'),
            label: Text(label),
            selected: app.isNepali == nepali,
            showCheckmark: false,
            selectedColor: AppColors.navy,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: app.isNepali == nepali ? Colors.white : AppColors.navy,
            ),
            onSelected: (_) => app.setNepali(nepali),
          ),
      ],
    );
  }
}

/// Sky-blue bar for every screen opened on top of the tabs.
AppBar appBar(String title, {List<Widget>? actions}) => AppBar(
      backgroundColor: AppColors.sky,
      surfaceTintColor: Colors.transparent,
      title: Text(title,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
      actions: actions,
    );

/// A group of options where one is chosen.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.options,
    required this.selected,
    required this.label,
    required this.id,
    required this.onPick,
  });

  final List<T> options;
  final T? selected;
  final String Function(T) label;
  final String Function(T) id;
  final void Function(T) onPick;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              key: Key(id(option)),
              label: Text(label(option)),
              selected: option == selected,
              selectedColor: AppColors.sky,
              backgroundColor: Colors.white,
              onSelected: (_) => onPick(option),
            ),
        ],
      );
}

/// Asks before something that cannot be undone. False unless [yes] is tapped.
Future<bool> askFirst(
  BuildContext context, {
  required String question,
  required String yes,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
            key: const Key('dialog-no'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.of(context).cancel)),
        TextButton(
            key: const Key('dialog-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yes)),
      ],
    ),
  );
  return answer ?? false;
}

/// Asks for a short written reason. Returns null when cancelled.
class ReasonDialog extends StatefulWidget {
  const ReasonDialog({super.key, required this.title, required this.yes});

  final String title;
  final String yes;

  @override
  State<ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<ReasonDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: TextFormField(
          key: const Key('reason'),
          controller: _reason,
          maxLines: 3,
          autofocus: true,
          validator: (v) => (v ?? '').trim().length < 3 ? s.needed : null,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(), child: Text(s.cancel)),
        TextButton(
          key: const Key('dialog-yes'),
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.of(context).pop(_reason.text.trim());
            }
          },
          child: Text(widget.yes),
        ),
      ],
    );
  }
}
