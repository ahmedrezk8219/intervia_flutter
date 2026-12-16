import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

class StartInterviewScreen extends StatefulWidget {
  const StartInterviewScreen({super.key});
  @override
  State<StartInterviewScreen> createState() => _StartInterviewScreenState();
}

class _StartInterviewScreenState extends State<StartInterviewScreen> {
  int minutes = 15;
  static const options = [5, 10, 15, 20, 30];

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthController>().user?.fullName ?? 'there';
    return ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          TabHeader(
              left: Text('Start Interview',
                  style: AppText.heading(30, w: FontWeight.w500))),
          const SizedBox(height: 8),
          Text('interVia SESSION SETUP',
              style: AppText.heading(16, w: FontWeight.w400)),
          const SizedBox(height: 10),
          Text('Start a General HR interview.',
              style: AppText.heading(30, w: FontWeight.w500)),
          const SizedBox(height: 10),
          Text(
              'Select your preferred session duration and begin speaking when you are ready.',
              style: AppText.body(21, color: AppColors.grey)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: AppColors.purpleSoft,
                borderRadius: BorderRadius.circular(32)),
            child: Row(children: [
              const Mascot('thinking', height: 150),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hi $name, welcome to interVia.',
                          style: AppText.heading(21, w: FontWeight.w400)),
                      const SizedBox(height: 8),
                      Text(
                          'I\'m Vivi, your AI HR interviewer. We\'ll focus on clear, everyday HR questions.',
                          style: AppText.body(16, color: AppColors.grey)),
                    ]),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          WhiteCard(
            padding: const EdgeInsets.all(22),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _step('1', 'Interview format',
                  'This demo version focuses on General HR voice interviews.'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: const Color(0xFFE3E3E0)),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                              color: AppColors.greenSoft,
                              borderRadius: BorderRadius.circular(20)),
                          child: const Icon(Icons.mic_none_rounded, size: 30),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                          decoration: BoxDecoration(
                              color: AppColors.greenSoft,
                              borderRadius: BorderRadius.circular(30)),
                          child: Text('Selected format',
                              style: AppText.heading(16,
                                  color: const Color(0xFF2F6B4C),
                                  w: FontWeight.w500)),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      Text('General HR Interview',
                          style: AppText.heading(25, w: FontWeight.w400)),
                      const SizedBox(height: 4),
                      Text(
                          'Spoken behavioral, motivation, and workplace communication questions',
                          style: AppText.body(17, color: AppColors.grey)),
                    ]),
              ),
              const Divider(height: 36),
              _step('2', 'Interview duration',
                  'Choose how long you want to practice.'),
              const SizedBox(height: 16),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final m in options)
                  GestureDetector(
                    onTap: () => setState(() => minutes = m),
                    child: Container(
                      width: 72,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: m == minutes ? AppColors.ink : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: m == minutes
                                ? AppColors.ink
                                : const Color(0xFFD9D9D6)),
                      ),
                      child: Column(children: [
                        Text('$m',
                            style: AppText.heading(24,
                                color:
                                    m == minutes ? Colors.white : AppColors.ink,
                                w: FontWeight.w500)),
                        Text('min',
                            style: AppText.body(14,
                                color: m == minutes
                                    ? Colors.white70
                                    : AppColors.grey)),
                      ]),
                    ),
                  ),
              ]),
              const SizedBox(height: 22),
              PillButton(
                label: 'Start interview',
                icon: Icons.arrow_forward,
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            InterviewScreen(totalMinutes: minutes))),
              ),
            ]),
          ),
        ],
      );
  }

  Widget _step(String n, String title, String sub) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
              color: AppColors.ink, borderRadius: BorderRadius.circular(11)),
          alignment: Alignment.center,
          child: Text(n,
              style:
                  AppText.heading(17, color: Colors.white, w: FontWeight.w500)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.heading(23, w: FontWeight.w400)),
            const SizedBox(height: 4),
            Text(sub, style: AppText.body(17, color: AppColors.grey)),
          ]),
        ),
      ]);
}

class InterviewScreen extends StatefulWidget {
  final int totalMinutes;
  const InterviewScreen({super.key, this.totalMinutes = 15});
  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen>
    with SingleTickerProviderStateMixin {
  static const questions = [
    'Tell me a little about yourself and your background.',
    'Why are you interested in this role?',
    'Tell me about a time you collaborated with teammates to meet an important goal.',
    'How do you handle feedback or disagreement at work?',
    'Describe a time you managed multiple priorities under pressure.',
    'Where do you see yourself in the next few years?',
  ];
  int q = 0;
  int seconds = 0;
  late final Timer timer;
  late final AnimationController wave =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();
  static const _ink = Color(0xFF101216);

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => seconds++);
      if (seconds >= widget.totalMinutes * 60) _finish();
    });
  }

  @override
  void dispose() {
    timer.cancel();
    wave.dispose();
    super.dispose();
  }

  void _finish() {
    timer.cancel();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  void _confirmEnd() => showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (ctx) => Dialog(
          backgroundColor: AppColors.bg,
          insetPadding: const EdgeInsets.symmetric(horizontal: 40),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: const Icon(Icons.close, size: 24))),
              Container(
                width: 74,
                height: 74,
                decoration: const BoxDecoration(
                    color: AppColors.purpleSoft, shape: BoxShape.circle),
                child: const Icon(Icons.logout_rounded, size: 34),
              ),
              const SizedBox(height: 14),
              Text('End this interview?',
                  style: AppText.heading(28, w: FontWeight.w500)),
              const SizedBox(height: 8),
              Text(
                  'Your General HR session will wrap up and generate your overall score and evaluation report.',
                  textAlign: TextAlign.center,
                  style: AppText.sub(15)),
              const SizedBox(height: 18),
              PillButton(
                  label: 'Keep practicing', onTap: () => Navigator.pop(ctx)),
              const SizedBox(height: 12),
              PillButton(
                  label: 'End & see results',
                  dark: true,
                  onTap: () {
                    Navigator.pop(ctx);
                    _finish();
                  }),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final total = widget.totalMinutes * 60;

    return Scaffold(
      backgroundColor: _ink,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final circleSize = math.min(
              360.0,
              math.min(screenWidth - 32, constraints.maxHeight * 0.34),
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0.0, constraints.maxHeight - 20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      children: [
                        const Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: LogoWordmark(
                              size: 36,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _confirmEnd,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: Text(
                              'End interview',
                              style: AppText.heading(16, w: FontWeight.w500),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'QUESTION ${q + 1} OF ${questions.length}',
                              style: AppText.heading(
                                13,
                                color: Colors.white38,
                                w: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...List.generate(questions.length, (i) {
                          return Expanded(
                            child: Container(
                              height: 5,
                              margin: const EdgeInsets.only(left: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: i <= q
                                    ? AppColors.greenSoft
                                    : Colors.white12,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: circleSize,
                      height: circleSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          for (final factor in [1.0, 0.89])
                            Container(
                              width: circleSize * factor,
                              height: circleSize * factor,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white10),
                              ),
                            ),
                          Container(
                            width: circleSize * 0.69,
                            height: circleSize * 0.69,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF1B2A22),
                            ),
                          ),
                          Mascot(
                            'listening',
                            height: circleSize * 0.58,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF23252A),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Vivi is listening',
                            style: AppText.heading(
                              15,
                              color: Colors.white,
                              w: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '“${questions[q]}”',
                      textAlign: TextAlign.center,
                      style: AppText.heading(
                        screenWidth < 360 ? 24 : 28,
                        color: Colors.white,
                        w: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "I'm listening. Take your time and answer naturally.",
                      textAlign: TextAlign.center,
                      style: AppText.body(14, color: Colors.white38),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: AnimatedBuilder(
                              animation: wave,
                              builder: (_, __) => CustomPaint(
                                painter: _WavePainter(wave.value),
                                size: Size.infinite,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => setState(
                                () => q = (q + 1) % questions.length,
                              ),
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: AppColors.greenSoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white10,
                                    width: 4,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.mic_none_rounded,
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${_fmt(seconds)} / ${_fmt(total)}',
                              style: AppText.heading(
                                14,
                                color: Colors.white,
                                w: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      );
  }
}

class _WavePainter extends CustomPainter {
  final double t;
  _WavePainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.green
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    const gap = 9.0;
    final n = (size.width / gap).floor();
    for (var i = 0; i < n; i++) {
      final x = i * gap + 3;
      final h = 4 +
          26 *
              (0.5 + 0.5 * math.sin(t * 2 * math.pi + i * .7)).abs() *
              (i % 3 == 0 ? 1 : .45);
      canvas.drawLine(Offset(x, size.height / 2 - h / 2),
          Offset(x, size.height / 2 + h / 2), p);
    }
  }

  @override
  bool shouldRepaint(_WavePainter o) => o.t != t;
}
