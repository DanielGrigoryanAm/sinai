import 'package:flutter/material.dart';
import 'package:sinai/common/app_dialog.dart';

enum _CustomButtonType { primary, outline }

class CustomButton extends StatelessWidget {
  const CustomButton._({
    super.key,
    required this.text,
    required _CustomButtonType type,
    this.onTap,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.color,
  }) : _type = type;

  factory CustomButton.primary({
    Key? key,
    required String text,
    VoidCallback? onTap,
    bool isLoading = false,
    IconData? leadingIcon,
    IconData? trailingIcon,
  }) {
    return CustomButton._(
      key: key,
      text: text,
      onTap: onTap,
      type: _CustomButtonType.primary,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
    );
  }

  /// [color] replaces the accent of the line, text and icons, e.g. red
  /// for signing out.
  factory CustomButton.outline({
    Key? key,
    required String text,
    VoidCallback? onTap,
    bool isLoading = false,
    IconData? leadingIcon,
    IconData? trailingIcon,
    Color? color,
  }) {
    return CustomButton._(
      key: key,
      text: text,
      onTap: onTap,
      type: _CustomButtonType.outline,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      color: color,
    );
  }

  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Color? color;
  final _CustomButtonType _type;

  static const _red = Color(0xFFDC2626);

  /// The same button as in dialogs and sheets ([DialogButton]), in its
  /// large size: filled for primary, light accent glass for outline.
  @override
  Widget build(BuildContext context) {
    final isPrimary = _type == _CustomButtonType.primary;
    final kind = isPrimary
        ? DialogButtonKind.primary
        : color == _red
            ? DialogButtonKind.destructiveSoft
            : DialogButtonKind.soft;
    return DialogButton(
      label: text,
      onPressed: onTap,
      kind: kind,
      icon: leadingIcon,
      trailingIcon: trailingIcon,
      loading: isLoading,
      color: isPrimary || color == _red ? null : color,
      large: true,
    );
  }
}
