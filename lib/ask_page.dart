// ذِكرى: تبويب "اسأل" (أسئلة وأجوبة مخزنة داخل التطبيق)
import 'package:flutter/material.dart';
import 'qa_data.dart';

class _Msg {
  final bool user;
  final String text;
  final String src;
  const _Msg(this.user, this.text, this.src);
}

const List<IconData> _kCatIcons = <IconData>[
  Icons.access_time_outlined,
  Icons.record_voice_over_outlined,
  Icons.water_drop_outlined,
  Icons.nightlight_outlined,
  Icons.volunteer_activism_outlined,
  Icons.travel_explore_outlined,
  Icons.star_outline,
  Icons.auto_awesome_outlined,
  Icons.menu_book_outlined,
  Icons.favorite_border,
];

class AskTab extends StatefulWidget {
  const AskTab({super.key});

  @override
  State<AskTab> createState() => _AskTabState();
}

class _AskTabState extends State<AskTab> {
  final List<_Msg> _msgs = <_Msg>[
    const _Msg(false, 'أهلاً بك في ذِكرى.\nاختر قسماً ثم اختر سؤالك وسأجيبك.', ''),
  ];
  final ScrollController _sc = ScrollController();
  int _cat = -1;

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _pick(QaItem it) {
    setState(() {
      _msgs.add(_Msg(true, it.q, ''));
      _msgs.add(_Msg(false, it.a, it.src));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_sc.hasClients) {
        _sc.animateTo(
          _sc.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _bubble(BuildContext context, _Msg m) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color srcColor = dark ? const Color(0xFFE8CB7C) : const Color(0xFF8A6A1F);
    final Color botBg = dark ? const Color(0xFF17294A) : Colors.white;
    final Color userBg = const Color(0xFFD9B55A);
    return Align(
      alignment: m.user ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.88),
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: m.user ? userBg : botBg,
          borderRadius: BorderRadius.circular(16),
          border: m.user ? null : Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SelectableText(
              m.text,
              style: TextStyle(
                fontSize: 16,
                height: 1.8,
                fontWeight: m.user ? FontWeight.bold : FontWeight.normal,
                color: m.user ? const Color(0xFF0E1A2B) : cs.onSurface,
              ),
            ),
            if (m.src.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'المصدر: ${m.src}',
                style: TextStyle(fontSize: 12.5, height: 1.6, color: srcColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final List<Widget> chips = <Widget>[];
    if (_cat < 0) {
      for (int i = 0; i < kQaCats.length; i++) {
        chips.add(ActionChip(
          avatar: Icon(_kCatIcons[i % _kCatIcons.length], size: 18),
          label: Text(kQaCats[i]),
          onPressed: () => setState(() => _cat = i),
        ));
      }
    } else {
      chips.add(ActionChip(
        avatar: const Icon(Icons.arrow_forward, size: 18),
        label: Text('رجوع: ${kQaCats[_cat]}'),
        onPressed: () => setState(() => _cat = -1),
      ));
      for (final QaItem it in kQaItems) {
        if (it.cat != _cat) continue;
        chips.add(ActionChip(
          label: Text(it.q),
          onPressed: () => _pick(it),
        ));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.34),
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: Wrap(spacing: 8, runSpacing: 4, children: chips),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اسأل ذِكرى')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              controller: _sc,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _msgs.length,
              itemBuilder: (BuildContext c, int i) => _bubble(c, _msgs[i]),
            ),
          ),
          _panel(context),
        ],
      ),
    );
  }
}