import 'package:flutter/material.dart';

import '../data/models.dart';
import 'format.dart';
import 'theme.dart';

/// Centers content and caps its width on large screens.
class PageBody extends StatelessWidget {
  const PageBody({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

class GradientHeader extends StatelessWidget {
  const GradientHeader({
    required this.title,
    required this.subtitle,
    this.child,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [brand.headerStart, brand.headerEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.text.headlineSmall?.copyWith(
                  color: brand.onHeader, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: context.text.bodyMedium?.copyWith(color: brand.onHeader),
          ),
          if (child != null) ...[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: context.colors.primary),
              const SizedBox(height: 12),
              Text(title, style: context.text.titleMedium),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.onSurfaceVariant),
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}

/// Shimmering placeholder box. Static when the OS asks to reduce motion.
class Skeleton extends StatefulWidget {
  const Skeleton({this.height = 16, this.width, this.radius = 12, super.key});

  final double height;
  final double? width;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.surfaceContainerHighest;
    final shine = context.colors.surfaceContainerLow;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final x = _controller.value * 4 - 2;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(x - 1, 0),
              end: Alignment(x + 1, 0),
              colors: [base, shine, base],
            ),
          ),
        );
      },
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({this.count = 4, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: count,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const Skeleton(height: 84),
        ),
      );
}

/// Network food photo with a placeholder while loading or offline.
class FoodImage extends StatelessWidget {
  const FoodImage({
    required this.url,
    required this.label,
    this.width,
    this.height,
    super.key,
  });

  final String url;
  final String label;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      semanticLabel: 'Photo of $label',
      cacheWidth:
          width != null && width!.isFinite ? (width! * ratio).round() : null,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Skeleton(width: width, height: height ?? 160, radius: 0),
      errorBuilder: (context, _, __) => Container(
        width: width,
        height: height,
        color: context.colors.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.restaurant,
          color: context.colors.primary,
          semanticLabel: 'Photo of $label unavailable',
        ),
      ),
    );
  }
}

/// Veg / non-veg marker with a text label, so it does not rely on color.
class VegBadge extends StatelessWidget {
  const VegBadge({required this.veg, super.key});

  final bool veg;

  @override
  Widget build(BuildContext context) {
    final color = veg ? context.brand.success : context.brand.danger;
    return _Tag(
      label: veg ? 'Veg' : 'Non-veg',
      color: color,
      icon: veg ? Icons.eco : Icons.set_meal,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      OrderStatus.pending => ('Pending', context.brand.pending, Icons.schedule),
      OrderStatus.today => ('Today', context.brand.info, Icons.local_shipping),
      OrderStatus.delivered => (
          'Delivered',
          context.brand.success,
          Icons.check_circle
        ),
    };
    return _Tag(label: label, color: color, icon: icon);
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, required this.icon});

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.text.labelMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
}

/// Money that counts up or down when it changes.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney(this.amount, {this.style, super.key});

  final int amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
        tween: IntTween(end: amount),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) =>
            Text(pkr(value), style: style, semanticsLabel: pkr(amount)),
      );
}

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
