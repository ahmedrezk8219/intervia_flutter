import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'interview.dart';
import 'history_profile.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  static const icons = [Icons.grid_view_rounded, Icons.play_arrow_outlined, Icons.history_rounded, Icons.account_circle_outlined];

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onStart: () => setState(() => index = 1)),
      const StartInterviewScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: AppBackground(
        child: Stack(children: [
          SafeArea(bottom: false, child: IndexedStack(index: index, children: pages)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 34,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(50)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < icons.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => index = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: i == index ? AppColors.ink : AppColors.navIdle),
                        child: Icon(icons[i], size: 28, color: i == index ? Colors.white : AppColors.ink.withOpacity(.75)),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Header used by the tab screens: logo/title on the left, bell on the right.
class BellButton extends StatelessWidget {
  const BellButton({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 62,
        height: 62,
        decoration: const BoxDecoration(color: Color(0xFFDFE0DB), shape: BoxShape.circle),
        child: const Icon(Icons.notifications_none_rounded, size: 30),
      );
}

class TabHeader extends StatelessWidget {
  final Widget left;
  const TabHeader({super.key, required this.left});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: left), const BellButton()]);
}

class WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const WhiteCard({super.key, required this.child, this.padding = const EdgeInsets.all(22)});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFE6E6E3)),
        ),
        child: child,
      );
}
