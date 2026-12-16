import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onStart;
  const HomeScreen({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthController>().user?.fullName ?? 'there';
    return ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          TabHeader(left: Text('Good morning, $name.', style: AppText.heading(30, w: FontWeight.w500))),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
            decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(36)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('GENERAL HR PRACTICE', style: AppText.heading(15, w: FontWeight.w400)),
              const SizedBox(height: 8),
              Text('Practice common General HR questions out loud and review your latest evaluation summary.',
                  style: AppText.body(20, color: AppColors.grey)),
              const SizedBox(height: 14),
              SizedBox(width: 270, child: PillButton(label: 'Start new interview', icon: Icons.arrow_forward, onTap: onStart)),
              const SizedBox(height: 10),
              const Center(child: Mascot('idea', height: 380)),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _Stat(icon: Icons.history_rounded, tint: AppColors.greenSoft, label: 'Total interviews', value: '5', note: 'General HR sessions')),
            const SizedBox(width: 16),
            Expanded(child: _Stat(icon: Icons.adjust_rounded, tint: AppColors.purpleSoft, label: 'Average score', value: '76/100', note: 'Good')),
          ]),
          const SizedBox(height: 16),
          WhiteCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Last interview score', style: AppText.heading(16, color: AppColors.grey, w: FontWeight.w400)),
                  const SizedBox(height: 4),
                  Text('92/100', style: AppText.heading(32, w: FontWeight.w500)),
                  Text('Excellent • Dec 12, 2026', style: AppText.body(15, color: AppColors.green)),
                ]),
              ),
            ]),
          ),
        ],
      );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String label, value, note;
  const _Stat({required this.icon, required this.tint, required this.label, required this.value, required this.note});
  @override
  Widget build(BuildContext context) => WhiteCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(20)),
            child: Icon(icon, size: 30),
          ),
          const SizedBox(height: 18),
          Text(label, style: AppText.heading(16, color: AppColors.grey, w: FontWeight.w400)),
          const SizedBox(height: 2),
          Text(value, style: AppText.heading(32, w: FontWeight.w500)),
          Text(note, style: AppText.body(15, color: AppColors.green)),
        ]),
      );
}
