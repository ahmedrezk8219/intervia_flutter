import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  static const rows = [
    ('Dec 12, 2026', '92/100'),
    ('Dec 5, 2026', '81/100'),
    ('Dec 1, 2026', '74/100'),
    ('Nov 20, 2026', '70/100'),
    ('Nov 12, 2026', '68/100'),
    ('Nov 5, 2026', '71/100'),
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          TabHeader(
              left: const Align(
                  alignment: Alignment.centerLeft,
                  child: LogoWordmark(size: 36))),
          const SizedBox(height: 22),
          Text('INTERVIEW HISTORY',
              style: AppText.heading(16, w: FontWeight.w400)),
          const SizedBox(height: 10),
          Text('Interview History',
              style: AppText.heading(34, w: FontWeight.w500)),
          const SizedBox(height: 10),
          Text('A simple log of your completed General HR practice interviews.',
              style: AppText.body(21, color: AppColors.grey)),
          const SizedBox(height: 18),
          WhiteCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Completed sessions',
                  style: AppText.heading(25, w: FontWeight.w400)),
              const SizedBox(height: 4),
              Text('${rows.length} General HR interviews',
                  style: AppText.body(16, color: AppColors.grey)),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(children: [
                  _row(const Text('Date'), const Text('Interview type'),
                      const Text('Score'),
                      header: true),
                  for (final r in rows)
                    _row(
                        Text(r.$1,
                            style: AppText.heading(19, w: FontWeight.w400)),
                        _chip(),
                        Text(r.$2,
                            style: AppText.heading(19, w: FontWeight.w500))),
                ]),
              ),
            ]),
          ),
        ],
      );

  Widget _chip() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: const Color(0xFFF1F1EF),
            borderRadius: BorderRadius.circular(18)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.mic_none_rounded, size: 22),
          const SizedBox(width: 10),
          Text('General HR', style: AppText.heading(17, w: FontWeight.w400)),
        ]),
      );

  Widget _row(Widget a, Widget b, Widget c, {bool header = false}) {
    final style = DefaultTextStyle(
      style: AppText.body(16, color: AppColors.grey),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: header ? 12 : 16),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFEDEDEB)))),
        child: Row(children: [
          SizedBox(
              width: 170,
              child:
                  Padding(padding: const EdgeInsets.only(left: 10), child: a)),
          SizedBox(
              width: 190,
              child: Align(alignment: Alignment.centerLeft, child: b)),
          SizedBox(width: 100, child: c),
        ]),
      ),
    );
    return style;
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool reminders = true;
  int theme = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final fullName = user?.fullName ?? 'Your account';
    final email = user?.email ?? '';
    final initials = fullName.trim().isEmpty
        ? '?'
        : fullName
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part[0])
            .join()
            .toUpperCase();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
      children: [
        TabHeader(
            left: const Align(
                alignment: Alignment.centerLeft,
                child: LogoWordmark(size: 36))),
        const SizedBox(height: 22),
        Text('YOUR ACCOUNT', style: AppText.heading(16, w: FontWeight.w400)),
        const SizedBox(height: 10),
        Text('Profile & Settings',
            style: AppText.heading(34, w: FontWeight.w500)),
        const SizedBox(height: 10),
        Text('Manage your basic details and display preferences for this demo.',
            style: AppText.body(21, color: AppColors.grey)),
        const SizedBox(height: 18),
        WhiteCard(
          padding: const EdgeInsets.all(22),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 82,
                height: 82,
                decoration: const BoxDecoration(
                    color: AppColors.purpleSoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(initials,
                    style: AppText.heading(30, w: FontWeight.w500)),
              ),
              const SizedBox(width: 18),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fullName, style: AppText.heading(24, w: FontWeight.w400)),
                Text(email, style: AppText.body(16, color: AppColors.grey)),
              ]),
            ]),
            const SizedBox(height: 22),
            Text('Full name', style: AppText.heading(20, w: FontWeight.w500)),
            const SizedBox(height: 10),
            _plain(fullName),
            const SizedBox(height: 18),
            Text('Email address',
                style: AppText.heading(20, w: FontWeight.w500)),
            const SizedBox(height: 10),
            _plain(email),
            const SizedBox(height: 18),
            PillButton(label: 'Save changes', onTap: () {}),
          ]),
        ),
        const SizedBox(height: 16),
        WhiteCard(
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Practice reminders',
                        style: AppText.heading(25, w: FontWeight.w400)),
                    const SizedBox(height: 4),
                    Text(
                        'Receive occasional reminders to practice General HR sessions.',
                        style: AppText.body(16, color: AppColors.grey)),
                  ]),
            ),
            Switch(
              value: reminders,
              onChanged: (v) => setState(() => reminders = v),
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF6E9680),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        WhiteCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Appearance', style: AppText.heading(25, w: FontWeight.w400)),
            const SizedBox(height: 4),
            Text('Choose how interVia looks across website and mobile screens.',
                style: AppText.body(16, color: AppColors.grey)),
            const SizedBox(height: 14),
            Row(children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => theme = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: theme == i ? AppColors.ink : AppColors.fieldFill,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE3E3E0)),
                      ),
                      alignment: Alignment.center,
                      child: Text(['Light', 'Dark', 'System'][i],
                          style: AppText.heading(16,
                              color: theme == i ? Colors.white : AppColors.ink,
                              w: FontWeight.w400)),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        PillButton(
            label: 'Log out',
            onTap: () async {
              try {
                await context.read<AuthController>().logout();
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('You have been logged out.')));
                }
              }
            }),
      ],
    );
  }

  Widget _plain(String v) => Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFDADAD7)),
        ),
        child: Text(v,
            style:
                AppText.heading(17, color: AppColors.grey, w: FontWeight.w400)),
      );
}
