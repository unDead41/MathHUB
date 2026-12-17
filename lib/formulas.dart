part of 'main.dart';

const equations = [
  [r'P_{\mathrm{exp}}(A)=\frac{f(A)}{N}', r'\frac{14}{25}=0.56'],
  [
    r'P(A)=\frac{n(A)}{n(S)}',
    r'A=\{2,4,6\},\quad P(A)=\frac{3}{6}=\frac{1}{2}',
  ],
  [r"P(A')=1-P(A)", r"P(A')=1-\frac{2}{5}=\frac{3}{5}"],
  [r'n(A)=P(A)\times n(S)', r'\frac{1}{4}\times100=25'],
];

class Tex extends StatelessWidget {
  const Tex(
    this.source,
    this.fallback, {
    super.key,
    this.size = 21,
    this.color,
  });
  final String source, fallback;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext c) => Semantics(
    label: fallback,
    excludeSemantics: true,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
        child: Math.tex(
          source,
          textStyle: TextStyle(
            inherit: false,
            fontSize: size,
            color: color ?? c.p.primary,
          ),
          onErrorFallback: (_) => Text(
            fallback,
            style: style(16, weight: 600),
            key: const Key('latex-fallback'),
          ),
        ),
      ),
    ),
  );
}

class Formula extends StatelessWidget {
  const Formula(this.i, {super.key});
  final int i;
  @override
  Widget build(BuildContext c) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color.alphaBlend(
            _unitAccent(c, i).withValues(alpha: .105),
            c.p.surface,
          ),
          Color.alphaBlend(
            _unitAccent(c, i).withValues(alpha: .045),
            c.p.surface,
          ),
        ],
      ),
      border: Border.all(color: _unitAccent(c, i).withValues(alpha: .16)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tex(
          equations[i].first,
          c.tr(units[i].formula),
          size: 23,
          color: _unitAccent(c, i),
        ),
        gap8,
        MathCopy(
          [
            c.t(
              'f(A) ialah kekerapan peristiwa A dan N ialah bilangan cubaan.',
              'f(A) is the frequency of event A and N is the number of trials.',
            ),
            c.t(
              'n(A) ialah bilangan unsur A dan n(S) ialah bilangan unsur ruang sampel.',
              'n(A) counts outcomes in A and n(S) counts outcomes in the sample space.',
            ),
            c.t(
              'P(A) + P(A′) = 1 dan 0 ≤ P(A) ≤ 1.',
              'P(A) + P(A′) = 1 and 0 ≤ P(A) ≤ 1.',
            ),
            c.tr(units[i].formula),
          ][i],
          style: style(14, weight: 460, height: 1.55),
        ),
      ],
    ),
  );
}

class MathCopy extends StatelessWidget {
  const MathCopy(this.value, {super.key, required this.style});
  final String value;
  final TextStyle style;
  static final tokens = RegExp(
    r'(\b(?:kebarangkalian eksperimen|kebarangkalian teori|ruang sampel|peristiwa pelengkap|bilangan cubaan|kekerapan|pelengkap|peristiwa|kesudahan|eksperimen|kebarangkalian|experimental probability|theoretical probability|sample space|complementary event|probability|frequency|outcomes?|complement|event|trials?|number of trials|subset)\b|[Pnf]\([^)]{1,24}\)|[A-Z]′)|'
    r'(\d+(?:\.\d+)?(?:/\d+)?)|([×÷+−=≤≥])',
    caseSensitive: false,
  );
  @override
  Widget build(BuildContext c) {
    final spans = <InlineSpan>[];
    int end = 0;
    final number = c.night ? const Color(0xffd4b5ff) : const Color(0xff7136b3);
    final op = c.night ? const Color(0xffffc184) : const Color(0xffa54303);
    final result = c.night ? const Color(0xff7ce6bf) : const Color(0xff00785c);
    for (final match in tokens.allMatches(value)) {
      if (end < match.start) {
        spans.add(TextSpan(text: value.substring(end, match.start)));
      }
      final s = match[0]!;
      final afterEquals = value
          .substring(0, match.start)
          .trimRight()
          .endsWith('=');
      final finalValue =
          afterEquals &&
          !RegExp(r'^\s*[×÷+−=]').hasMatch(value.substring(match.end));
      final color = match[1] != null
          ? c.p.primary
          : match[3] != null
          ? op
          : finalValue
          ? result
          : number;
      final accent = TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 635)],
      );
      if (match[2] != null && s.contains('/')) {
        final f = s.split('/');
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Tex(
              '\\frac{${f[0]}}{${f[1]}}',
              s,
              color: color,
              size: (style.fontSize ?? 16) * 1.08,
            ),
          ),
        );
      } else {
        spans.add(TextSpan(text: s, style: accent));
      }
      end = match.end;
    }
    if (end < value.length) spans.add(TextSpan(text: value.substring(end)));
    return Text.rich(TextSpan(children: spans), style: style);
  }
}
