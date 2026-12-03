import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _purple = Color(0xFF4B0082);
const _purpleDark = Color(0xFF380062);
const _gold = Color(0xFFDAA520);
const _ink = Color(0xFF1A1A1A);
const _slate = Color(0xFF708090);
const _border = Color(0xFFE8EAED);
const _surface = Color(0xFFF8F9FA);
const _lavender = Color(0xFFCDBFE0);
const _green = Color(0xFF177A62);

/// CSS `clamp(min, pct vw, max)`.
double _clamp(BuildContext c, double min, double vw, double max) =>
    (MediaQuery.sizeOf(c).width * vw / 100).clamp(min, max);

TextStyle _poppins(double size, FontWeight w, Color color, {double? height}) =>
    GoogleFonts.poppins(
        fontSize: size, fontWeight: w, color: color, height: height);

TextStyle _inter(double size, Color color,
        {FontWeight w = FontWeight.w400, double? height}) =>
    GoogleFonts.inter(
        fontSize: size, fontWeight: w, color: color, height: height);

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _keys = {
    for (final id in ['solucoes', 'funcionalidades', 'como-funciona', 'cta'])
      id: GlobalKey()
  };

  void _goTo(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _Nav(onGo: _goTo),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _Hero(onGo: _goTo),
                  const _Challenge(),
                  KeyedSubtree(key: _keys['solucoes'], child: const _Solutions()),
                  KeyedSubtree(
                      key: _keys['funcionalidades'], child: const _Features()),
                  KeyedSubtree(
                      key: _keys['como-funciona'], child: const _HowItWorks()),
                  KeyedSubtree(key: _keys['cta'], child: const _Cta()),
                  const _Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ building blocks

/// Seção com padding responsivo e largura máxima centralizada.
class _Section extends StatelessWidget {
  const _Section(
      {required this.maxWidth,
      required this.child,
      this.color,
      this.vPad,
      this.vPadBottom});

  final double maxWidth;
  final Widget child;
  final Color? color;
  final List<double>? vPad; // [min, vw, max]
  final List<double>? vPadBottom;

  @override
  Widget build(BuildContext context) {
    final v = vPad ?? const [64, 10, 104];
    final vb = vPadBottom ?? v;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(color: color),
      padding: EdgeInsets.fromLTRB(
        _clamp(context, 20, 6, 40),
        _clamp(context, v[0], v[1], v[2]),
        _clamp(context, 20, 6, 40),
        _clamp(context, vb[0], vb[1], vb[2]),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

const _darkGradient = LinearGradient(
  begin: Alignment(-0.34, -1),
  end: Alignment(0.34, 1),
  colors: [Color(0xFF17091F), _purpleDark, Color(0xFF2A0A4D)],
  stops: [0, 0.6, 1],
);

class _Glow extends StatelessWidget {
  const _Glow(this.size, this.color);
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
                colors: [color, color.withValues(alpha: 0)],
                stops: const [0, 0.7]),
          ),
        ),
      );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.eyebrow, this.title,
      {this.maxWidth = 680, this.bottom = 48});
  final String eyebrow, title;
  final double maxWidth, bottom;

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: EdgeInsets.only(bottom: bottom),
          child: Column(
            children: [
              Text(eyebrow.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.geistMono(
                      fontSize: 12, letterSpacing: 1.2, color: _slate)),
              const SizedBox(height: 10),
              Text(title,
                  textAlign: TextAlign.center,
                  style: _poppins(
                      _clamp(context, 24, 3.4, 34), FontWeight.w600, _ink)),
            ],
          ),
        ),
      );
}

class _Button extends StatelessWidget {
  const _Button(this.label, this.onTap, {this.filled = true});
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
        decoration: BoxDecoration(
          color: filled ? _gold : null,
          borderRadius: radius,
          border: filled
              ? null
              : Border.all(color: Colors.white.withValues(alpha: .35), width: 1.5),
        ),
        child: Text(label,
            style: _inter(14, filled ? _ink : Colors.white,
                w: FontWeight.w600)),
      ),
    );
  }
}

/// Equivalente a `grid-template-columns: repeat(auto-fit, minmax(min, 1fr))`.
class _AutoGrid extends StatelessWidget {
  const _AutoGrid(
      {required this.minWidth,
      required this.gap,
      required this.children});
  final double minWidth, gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        final cols = ((c.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, children.length);
        final w = (c.maxWidth - (cols - 1) * gap) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      });
}

/// Captura de tela do app (`image-slot` do design), em `assets/screens/`.
class _ImageSlot extends StatelessWidget {
  const _ImageSlot(this.label, this.aspectRatio, this.asset);
  final String label, asset;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: aspectRatio,
        child: Image.asset(
          'assets/screens/$asset',
          semanticLabel: label,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
        ),
      );
}

class _BrowserFrame extends StatelessWidget {
  const _BrowserFrame(this.slot,
      {this.barHeight = 26, this.dot = 7, this.radius = 12, this.shadow});
  final Widget slot;
  final double barHeight, dot, radius;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    Widget d(Color c) => Container(
        width: dot,
        height: dot,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle));
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _border),
        boxShadow: shadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: barHeight,
            color: const Color(0xFFECEEF0),
            padding: EdgeInsets.symmetric(horizontal: barHeight > 26 ? 12 : 10),
            child: Row(children: [
              d(const Color(0xFFE0A3A3)),
              d(const Color(0xFFE8D08A)),
              d(const Color(0xFFA9D3B3)),
            ]),
          ),
          slot,
        ],
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame(this.slot,
      {required this.width,
      this.radius = 22,
      this.innerRadius = 16,
      this.bottomPad = 12,
      this.notch = 10,
      this.shadow});
  final Widget slot;
  final double width, radius, innerRadius, bottomPad, notch;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        padding: EdgeInsets.fromLTRB(8, 8, 8, bottomPad),
        decoration: BoxDecoration(
          color: const Color(0xFF111318),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
          boxShadow: shadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: notch,
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: width * .28,
                  height: 4,
                  decoration: BoxDecoration(
                      color: const Color(0xFF2A2D33),
                      borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            ClipRRect(
                borderRadius: BorderRadius.circular(innerRadius), child: slot),
          ],
        ),
      );
}

BoxShadow _shadow(double alpha, double y, double blur, double spread) =>
    BoxShadow(
        color: Colors.black.withValues(alpha: alpha),
        offset: Offset(0, y),
        blurRadius: blur,
        spreadRadius: spread);

// ------------------------------------------------------------------ sections

class _Nav extends StatelessWidget {
  const _Nav({required this.onGo});
  final void Function(String) onGo;

  @override
  Widget build(BuildContext context) {
    Widget link(String label, String id) => InkWell(
          onTap: () => onGo(id),
          child: Text(label,
              style: _inter(13.5, _ink, w: FontWeight.w500)),
        );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: _clamp(context, 20, 6, 40), vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 10,
        children: [
          Image.asset('assets/logo-lockup.png', height: 52),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: _clamp(context, 10, 3, 28),
            runSpacing: 8,
            children: [
              link('Plataforma', 'solucoes'),
              link('Funcionalidades', 'funcionalidades'),
              link('Como funciona', 'como-funciona'),
              InkWell(
                onTap: () => onGo('cta'),
                borderRadius: BorderRadius.circular(7),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                      color: _gold, borderRadius: BorderRadius.circular(7)),
                  child: Text('Tenho interesse',
                      style: _inter(13, _ink, w: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onGo});
  final void Function(String) onGo;

  @override
  Widget build(BuildContext context) {
    final vw = MediaQuery.sizeOf(context).width;
    final stageW = (vw - 2 * _clamp(context, 20, 6, 40)).clamp(0.0, 760.0);
    final browserW = _clamp(context, 280, 62, 620).clamp(0.0, stageW);
    final phoneW = _clamp(context, 92, 15, 150);
    final phoneOffset = _clamp(context, 220, 34, 320);
    final h1 = _clamp(context, 32, 5.8, 58);

    Widget agent(Widget icon, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 9),
            Flexible(child: Text(text, style: _inter(13, _lavender))),
          ],
        );

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(gradient: _darkGradient),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                  top: -120,
                  right: -80,
                  child: _Glow(420, _gold.withValues(alpha: .18))),
              Positioned(
                  bottom: -160,
                  left: -120,
                  child: _Glow(460, const Color(0xFF7840A1).withValues(alpha: .25))),
            ]),
          ),
        ),
        _Section(
          maxWidth: 1240,
          vPad: const [56, 10, 104],
          vPadBottom: const [80, 12, 120],
          child: Column(
            children: [
              Text('COMPASS SYSTEM',
                  style: GoogleFonts.geistMono(
                      fontSize: 12,
                      letterSpacing: 1.68,
                      color: const Color(0xFFE3BC58))),
              const SizedBox(height: 28),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: h1 * 10),
                child: Text('Uma nova direção para o planejamento de viagens.',
                    textAlign: TextAlign.center,
                    style: _poppins(h1, FontWeight.w700, Colors.white,
                        height: 1.1)),
              ),
              const SizedBox(height: 28),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(
                    'Uma plataforma que conecta agências e viajantes em uma experiência integrada. Planeje, organize e acompanhe cada jornada com o Compass System.',
                    textAlign: TextAlign.center,
                    style: _inter(_clamp(context, 15, 2, 18), _lavender,
                        height: 1.65)),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  _Button('Conheça a plataforma', () => onGo('solucoes')),
                  _Button('Tenho interesse', () => onGo('cta'), filled: false),
                ],
              ),
              SizedBox(height: _clamp(context, 28, 5, 52)),
              SizedBox(
                width: stageW,
                child: Padding(
                  padding: EdgeInsets.only(bottom: _clamp(context, 40, 8, 70)),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      SizedBox(
                        width: browserW,
                        child: _BrowserFrame(
                          const _ImageSlot(
                              'Travel Matrix — captura da plataforma web',
                              16 / 10,
                              'tm-dashboard.png'),
                          barHeight: 30,
                          dot: 8,
                          shadow: [_shadow(.55, 30, 70, -20)],
                        ),
                      ),
                      Positioned(
                        // a base do celular sobressai abaixo do navegador
                        bottom: -_clamp(context, 40, 8, 70),
                        right: stageW / 2 - phoneOffset,
                        child: _PhoneFrame(
                          const _ImageSlot('RouteCraft — captura do app', 9 / 18,
                              'rc-viagens.png'),
                          width: phoneW,
                          shadow: [_shadow(.6, 24, 50, -16)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 28,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  agent(
                      ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.asset('assets/icon-travelmatrix.png',
                              width: 26, height: 26)),
                      'Travel Matrix — para agências'),
                  agent(Image.asset('assets/logo-symbol.png', width: 26, height: 26),
                      'RouteCraft — para viajantes'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Challenge extends StatelessWidget {
  const _Challenge();

  @override
  Widget build(BuildContext context) {
    Widget card(Color accent, Color iconColor, IconData icon, String title,
            String body) =>
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(height: 12),
              Text(title, style: _inter(15, _ink, w: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(body, style: _inter(13.5, _slate, height: 1.6)),
            ],
          ),
        );

    return _Section(
      maxWidth: 1180,
      color: Colors.white,
      child: Column(
        children: [
          const _SectionHeader('O desafio',
              'Organizar uma viagem envolve dezenas de decisões pequenas.',
              bottom: 44),
          _AutoGrid(minWidth: 230, gap: 18, children: [
            card(_purple.withValues(alpha: .09), _purple, Icons.article_outlined,
                'Clientes e viagens',
                'Cada cliente, suas viagens e detalhes espalhados em conversas e planilhas.'),
            card(const Color(0xFF3A6EA5).withValues(alpha: .09),
                const Color(0xFF3A6EA5), Icons.timeline,
                'Itinerários com várias etapas',
                'Voos, hospedagens, deslocamentos e atividades, conectados em uma linha do tempo.'),
            card(const Color(0xFF17A075).withValues(alpha: .09), _green,
                Icons.directions_car_outlined, 'Hospedagens e deslocamentos',
                'Reunir informações operacionais de cada etapa, sem perder nada pelo caminho.'),
            card(_gold.withValues(alpha: .13), const Color(0xFFA47C18),
                Icons.refresh, 'Comunicação com o cliente',
                'Repassar o itinerário com clareza, sem depender de PDFs e mensagens soltas.'),
          ]),
          const SizedBox(height: 40),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
                'O Compass System reúne essas etapas em um só lugar — para a agência e para o viajante.',
                textAlign: TextAlign.center,
                style: _inter(14.5, _ink)),
          ),
        ],
      ),
    );
  }
}

class _Solutions extends StatelessWidget {
  const _Solutions();

  @override
  Widget build(BuildContext context) {
    Widget card(Widget icon, String name, String body, Widget visual) =>
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                icon,
                const SizedBox(width: 10),
                Text(name, style: _poppins(17, FontWeight.w600, _ink)),
              ]),
              const SizedBox(height: 16),
              Text(body, style: _inter(14, _slate, height: 1.65)),
              const SizedBox(height: 16),
              visual,
            ],
          ),
        );

    return _Section(
      maxWidth: 1180,
      color: _surface,
      child: Column(
        children: [
          const _SectionHeader('Uma plataforma, duas experiências',
              'A mesma viagem, vista pelos dois lados.'),
          _AutoGrid(minWidth: 320, gap: 28, children: [
            card(
              ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/icon-travelmatrix.png',
                      width: 32, height: 32)),
              'Travel Matrix',
              'Gerenciamento profissional de viagens, clientes e itinerários — a central de operação da agência.',
              const _BrowserFrame(
                  _ImageSlot('Travel Matrix — visão geral da viagem', 16 / 10,
                      'tm-viagem.png'),
                  radius: 10),
            ),
            card(
              Image.asset('assets/logo-symbol.png', width: 32, height: 32),
              'RouteCraft',
              'A experiência do viajante para planejar, visualizar e acompanhar cada etapa da jornada.',
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: _PhoneFrame(
                    const _ImageSlot('RouteCraft — tela do viajante', 9 / 18,
                        'rc-roteiro.png'),
                    width: 140,
                    radius: 20,
                    innerRadius: 14,
                    bottomPad: 10,
                    notch: 8,
                    shadow: [_shadow(.35, 18, 40, -16)],
                  ),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 28),
          Text(
              'Mesma viagem, duas visões — do agente que organiza e do viajante que acompanha.',
              textAlign: TextAlign.center,
              style: _inter(13, _slate)),
        ],
      ),
    );
  }
}

class _Features extends StatelessWidget {
  const _Features();

  @override
  Widget build(BuildContext context) {
    Widget browser(String label, String asset) =>
        _BrowserFrame(_ImageSlot(label, 16 / 10, asset));
    Widget phone(String label, String asset) => Center(
          child: _PhoneFrame(_ImageSlot(label, 9 / 18, asset),
              width: 170, shadow: [_shadow(.3, 18, 40, -16)]),
        );

    final gap = _clamp(context, 48, 8, 80);
    return _Section(
      maxWidth: 1180,
      color: Colors.white,
      child: Column(
        children: [
          const _SectionHeader('Funcionalidades em destaque',
              'Pensado para o dia a dia de quem organiza e de quem viaja.',
              bottom: 56),
          _Feature(
            tag: 'Travel Matrix',
            title: 'Monte o roteiro completo, etapa por etapa.',
            body:
                'Organize paradas, hospedagens e deslocamentos em uma linha do tempo clara, da primeira à última etapa da viagem.',
            visual: browser('Criação de itinerário — Travel Matrix', 'tm-itinerario.png'),
            visualFirst: true,
          ),
          SizedBox(height: gap),
          _Feature(
            tag: 'Travel Matrix',
            title: 'Toda a operação da agência, em um só lugar.',
            body:
                'Acompanhe clientes, viagens ativas e o status de cada uma sem alternar entre planilhas e conversas.',
            visual: browser('Gerenciamento de clientes — Travel Matrix', 'tm-clientes.png'),
            visualFirst: false,
          ),
          SizedBox(height: gap),
          _Feature(
            tag: 'RouteCraft',
            title: 'O viajante monta a própria rota.',
            body:
                'Destinos e pontos de interesse organizados diretamente pelo aplicativo, prontos para compartilhar com a agência.',
            visual: phone('Planejamento de rota — RouteCraft', 'rc-planejar.png'),
            visualFirst: true,
            phone: true,
          ),
          SizedBox(height: gap),
          _Feature(
            tag: 'RouteCraft',
            title: 'A viagem inteira, na palma da mão.',
            body:
                'Etapas, horários e atividades sempre à mão, do planejamento ao último dia da viagem.',
            visual: phone('Acompanhamento de itinerário — RouteCraft', 'rc-acompanhar.png'),
            visualFirst: false,
            phone: true,
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(
      {required this.tag,
      required this.title,
      required this.body,
      required this.visual,
      required this.visualFirst,
      this.phone = false});
  final String tag, title, body;
  final Widget visual;
  final bool visualFirst, phone;

  @override
  Widget build(BuildContext context) {
    final isTm = tag == 'Travel Matrix';
    final tagColor = isTm ? _purple : _green;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: (isTm ? _purple : const Color(0xFF17A075))
                .withValues(alpha: isTm ? .08 : .09),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(tag, style: _inter(11, tagColor, w: FontWeight.w600)),
        ),
        const SizedBox(height: 10),
        Text(title,
            style: _poppins(_clamp(context, 19, 2.4, 24), FontWeight.w600, _ink)),
        const SizedBox(height: 10),
        Text(body, style: _inter(14.5, _slate, height: 1.7)),
      ],
    );

    return LayoutBuilder(builder: (_, c) {
      // abaixo disso o design quebra a linha: texto em cima, visual embaixo
      if (c.maxWidth < 680) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [text, const SizedBox(height: 24), visual],
        );
      }
      final gap = _clamp(context, 24, 5, 56);
      final v = phone
          ? SizedBox(width: 240, child: visual)
          : Expanded(child: visual);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (visualFirst) ...[v, SizedBox(width: gap)],
          Expanded(child: text),
          if (!visualFirst) ...[SizedBox(width: gap), v],
        ],
      );
    });
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    Widget step(int n, String title, String body) => Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration:
                    const BoxDecoration(color: _purple, shape: BoxShape.circle),
                child: Text('$n',
                    style: _poppins(14, FontWeight.w600, Colors.white)),
              ),
              const SizedBox(height: 12),
              Text(title, style: _inter(16, _ink, w: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(body, style: _inter(13.5, _slate, height: 1.65)),
            ],
          ),
        );

    return _Section(
      maxWidth: 980,
      color: _surface,
      child: Column(
        children: [
          const _SectionHeader(
              'Como funciona', 'Da proposta à jornada, em três etapas.',
              maxWidth: 620),
          _AutoGrid(minWidth: 220, gap: 20, children: [
            step(1, 'Planeje',
                'O viajante organiza sua proposta de viagem utilizando o RouteCraft.'),
            step(2, 'Organize',
                'O agente utiliza o Travel Matrix para gerenciar a viagem e estruturar seu itinerário.'),
            step(3, 'Acompanhe',
                'O viajante consulta as informações e acompanha sua jornada pelo aplicativo mobile.'),
          ]),
        ],
      ),
    );
  }
}

class _Cta extends StatefulWidget {
  const _Cta();

  @override
  State<_Cta> createState() => _CtaState();
}

class _CtaState extends State<_Cta> with SingleTickerProviderStateMixin {
  // a "agulha" da bússola oscila devagar até achar a direção
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    Widget product(String icon, String label) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Image.asset(icon, width: 24, height: 24),
            const SizedBox(width: 10),
            Flexible(
                child: Text(label,
                    style: _inter(14, _ink, w: FontWeight.w600))),
          ]),
        );

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(gradient: _darkGradient),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                  top: -100,
                  left: -100,
                  child: _Glow(380, _gold.withValues(alpha: .16))),
            ]),
          ),
        ),
        _Section(
          maxWidth: 680,
          vPad: const [64, 10, 100],
          child: Column(
            children: [
              AnimatedBuilder(
                animation: t,
                builder: (_, child) => Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: _gold.withValues(alpha: .15 + .25 * t.value),
                          blurRadius: 24 + 28 * t.value,
                          spreadRadius: 2 + 6 * t.value)
                    ],
                  ),
                  child: Transform.rotate(
                      angle: (t.value - .5) * .9, child: child),
                ),
                child: Image.asset('assets/logo-symbol.png',
                    width: 56, height: 56),
              ),
              const SizedBox(height: 28),
              Text('Leve sua agência para uma nova direção.',
                  textAlign: TextAlign.center,
                  style: _poppins(
                      _clamp(context, 26, 4, 38), FontWeight.w700, Colors.white)),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Text(
                    'Conheça uma nova maneira de organizar viagens e oferecer uma experiência digital aos seus clientes.',
                    textAlign: TextAlign.center,
                    style: _inter(15, _lavender, height: 1.65)),
              ),
              const SizedBox(height: 32),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 12,
                children: [
                  product('assets/icon-travelmatrix.png',
                      'Travel Matrix — para agências'),
                  product('assets/logo-symbol.png',
                      'RouteCraft — para viajantes'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: const Color(0xFF17091F),
        padding: EdgeInsets.symmetric(
            horizontal: _clamp(context, 20, 6, 40), vertical: 28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo-symbol.png', width: 20, height: 20),
            const SizedBox(width: 10),
            Text('Compass System', style: _inter(13, _lavender)),
          ],
        ),
      );
}
