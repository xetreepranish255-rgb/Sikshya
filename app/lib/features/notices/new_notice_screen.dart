import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/strings.dart';
import '../../data/backend.dart';
import '../../data/models.dart';
import '../../shared/widgets.dart';

class NewNoticeScreen extends StatefulWidget {
  const NewNoticeScreen({super.key});

  @override
  State<NewNoticeScreen> createState() => _NewNoticeScreenState();
}

class _NewNoticeScreenState extends State<NewNoticeScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _text = TextEditingController();
  NoticeAudience _audience = NoticeAudience.everyone;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(_refresh);
    _text.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final app = AppScope.read(context);
    try {
      await app.backend
          .postNotice(audience: _audience, title: _title.text, text: _text.text);
      if (mounted) Navigator.of(context).pop();
      app.dataChanged();
    } on BackendException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    String? check(String v, int longest) => v.isEmpty
        ? s.needed
        : v.length > longest
            ? s.tooLong(longest)
            : null;
    return PopScope(
      canPop: (_title.text.isEmpty && _text.text.isEmpty) || _busy,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        final navigator = Navigator.of(context);
        if (await askFirst(context, question: s.discardQuestion, yes: s.discard)) {
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: appBar(s.writeNotice),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(s.whoReads),
                  ChoiceWrap<NoticeAudience>(
                    options: NoticeAudience.values,
                    selected: _audience,
                    label: s.audience,
                    id: (a) => 'audience-${a.name}',
                    onPick: (a) => setState(() => _audience = a),
                  ),
                  const SizedBox(height: 20),
                  AppField(
                      key: const Key('notice-title'),
                      label: s.noticeTitle,
                      controller: _title,
                      validator: (v) => check(v, SchoolNotice.longestTitle)),
                  AppField(
                      key: const Key('notice-text'),
                      label: s.noticeText,
                      controller: _text,
                      multiline: true,
                      lines: 6,
                      validator: (v) => check(v, SchoolNotice.longestText)),
                  if (_failed) ...[ErrorText(s.noConnection), const SizedBox(height: 12)],
                  FilledButton(
                    key: const Key('post-notice'),
                    onPressed: _busy ? null : _send,
                    child: Text(s.postNotice),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
