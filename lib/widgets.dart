import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'theme.dart';

/// Soft mint → grey diagonal gradient used on all light screens.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.bgTint, AppColors.bg, AppColors.bg],
            stops: [0, .45, 1],
          ),
        ),
        child: child,
      );
}

class LogoWordmark extends StatelessWidget {
  final double size;
  final Color color;
  const LogoWordmark({super.key, this.size = 40, this.color = AppColors.ink});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset('assets/images/logo_icon.svg',
              width: size, height: size),
          const SizedBox(width: 14),
          RichText(
            text: TextSpan(children: [
              TextSpan(
                  text: 'inter',
                  style: AppText.heading(size * .72,
                      color: color, w: FontWeight.w400)),
              TextSpan(
                  text: 'Via',
                  style: AppText.heading(size * .86,
                      color: color, w: FontWeight.w700)),
            ]),
          ),
        ],
      );
}

/// White pill with dark outline. If [icon] is given, a round icon sits on the right
/// over a dark track (the style used by the primary buttons in the design).
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? iconWidget;
  final bool dark;
  const PillButton(
      {super.key,
      required this.label,
      this.onTap,
      this.icon,
      this.iconWidget,
      this.dark = false});

  @override
  Widget build(BuildContext context) {
    final hasIcon = icon != null || iconWidget != null;
    final text = Text(label,
        style: AppText.heading(18,
            color: dark ? Colors.white : AppColors.ink, w: FontWeight.w500));
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: hasIcon || dark ? AppColors.ink : Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.ink, width: 2),
        ),
        child: hasIcon
            ? Row(children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(40),
                          right: Radius.circular(40)),
                    ),
                    alignment: Alignment.center,
                    child: text,
                  ),
                ),
                Container(
                  width: 52,
                  height: 52,
                  margin: const EdgeInsets.only(left: 2),
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child:
                      iconWidget ?? Icon(icon, color: AppColors.ink, size: 26),
                ),
              ])
            : Center(child: text),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text, style: AppText.body(15, color: AppColors.green)),
      );
}

class PillField extends StatefulWidget {
  final IconData icon;
  final String? initial;
  final String? hint;
  final bool password;
  final TextInputType? keyboard;
  final TextEditingController? controller;
  final bool enabled;
  final FormFieldValidator<String>? validator;
  const PillField(
      {super.key,
      required this.icon,
      this.initial,
      this.hint,
      this.password = false,
      this.keyboard,
      this.controller,
      this.enabled = true,
      this.validator});
  @override
  State<PillField> createState() => _PillFieldState();
}

class _PillFieldState extends State<PillField> {
  late final TextEditingController _internalController =
      TextEditingController(text: widget.initial);
  TextEditingController get c => widget.controller ?? _internalController;
  bool hidden = true;
  @override
  void dispose() {
    _internalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormField<String>(
        initialValue: c.text,
        validator: widget.validator,
        builder: (field) => Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                  color: field.hasError ? Colors.red : AppColors.ink, width: 2),
            ),
            child: Row(children: [
              Icon(widget.icon, size: 24, color: AppColors.ink),
              const SizedBox(width: 14),
              Expanded(
                child: TextField(
                  controller: c,
                  onChanged: field.didChange,
                  obscureText: widget.password && hidden,
                  keyboardType: widget.keyboard,
                  enabled: widget.enabled,
                  style: AppText.body(17),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: widget.hint,
                    hintStyle: AppText.body(17, color: AppColors.grey),
                  ),
                ),
              ),
              if (widget.password)
                GestureDetector(
                  onTap: () => setState(() => hidden = !hidden),
                  child: Icon(
                      hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.ink),
                ),
            ]),
          ),
          if (field.hasError)
            Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, top: 5),
                  child: Text(field.errorText!,
                      style: const TextStyle(color: Colors.red, fontSize: 12)),
                )),
        ]),
      );
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(child: Divider(color: Color(0xFFCCCDCA))),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('or', style: AppText.sub(17))),
        const Expanded(child: Divider(color: Color(0xFFCCCDCA))),
      ]);
}

class SocialButtons extends StatelessWidget {
  const SocialButtons({super.key});
  @override
  Widget build(BuildContext context) {
    void comingSoon() => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          const SnackBar(content: Text('Social sign in is coming soon.')));
    return Column(children: [
      PillButton(
          label: 'Continue with Google',
          iconWidget: const Text(
            'G',
            style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2B2B2B)),
            textAlign: TextAlign.center,
          ),
          onTap: comingSoon),
      const SizedBox(height: 12),
      PillButton(
          label: 'Continue with Apple', icon: Icons.apple, onTap: comingSoon),
    ]);
  }
}

class Mascot extends StatelessWidget {
  final String name;
  final double? height;
  final double? width;
  const Mascot(this.name, {super.key, this.height, this.width});
  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/mascot_$name.png',
          height: height, width: width, fit: BoxFit.contain);
}

class BackArrow extends StatelessWidget {
  final Color color;
  const BackArrow({super.key, this.color = AppColors.ink});
  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: () => Navigator.maybePop(context),
        icon: Icon(Icons.chevron_left_rounded, size: 34, color: color),
      );
}
