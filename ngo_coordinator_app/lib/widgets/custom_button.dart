// CustomButton: Reusable primary action button widget

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ButtonVariant { primary, secondary, outline, danger, ghost }

class CustomButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final double? height;
  final double fontSize;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height,
    this.fontSize = 15,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttonContent = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _getForegroundColor(),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18, color: _getForegroundColor()),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w600,
                  color: _getForegroundColor(),
                ),
              ),
            ],
          );

    final button = GestureDetector(
      onTapDown: (_) => _animController.forward(),
      onTapUp: (_) => _animController.reverse(),
      onTapCancel: () => _animController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: widget.height ?? 50,
          width: widget.isFullWidth ? double.infinity : null,
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: BorderRadius.circular(12),
            border: _getBorder(),
            boxShadow: widget.variant == ButtonVariant.primary && widget.onPressed != null
                ? [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.isLoading ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(12),
              child: Center(child: buttonContent),
            ),
          ),
        ),
      ),
    );

    return button;
  }

  Color _getBackgroundColor() {
    if (widget.onPressed == null && !widget.isLoading) {
      return AppTheme.greyLight;
    }
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppTheme.primaryGreen;
      case ButtonVariant.secondary:
        return AppTheme.surfaceGreen;
      case ButtonVariant.outline:
        return Colors.transparent;
      case ButtonVariant.danger:
        return AppTheme.urgencyCritical;
      case ButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color _getForegroundColor() {
    if (widget.onPressed == null && !widget.isLoading) {
      return AppTheme.greyMid;
    }
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppTheme.white;
      case ButtonVariant.secondary:
        return AppTheme.primaryGreen;
      case ButtonVariant.outline:
        return AppTheme.primaryGreen;
      case ButtonVariant.danger:
        return AppTheme.white;
      case ButtonVariant.ghost:
        return AppTheme.primaryGreen;
    }
  }

  Border? _getBorder() {
    switch (widget.variant) {
      case ButtonVariant.outline:
        return Border.all(color: AppTheme.primaryGreen, width: 1.5);
      default:
        return null;
    }
  }
}
