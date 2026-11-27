import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/ui.dart';

/// Breakpoint sederhana untuk layout adaptif (HP kecil, HP besar, tablet).
abstract final class AppBreakpoints {
  static const double compact = 360;
  static const double tablet = 720;
  static const double desktop = 1100;
}

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isCompact => screenWidth < AppBreakpoints.compact;

  bool get isTablet => screenWidth >= AppBreakpoints.tablet;

  /// Padding horizontal layar.
  EdgeInsets get pagePadding =>
      EdgeInsets.symmetric(horizontal: isTablet ? 32 : AppSpacing.screenX);

  /// Lebar maksimum konten agar tetap nyaman di tablet.
  double get contentMaxWidth => 640;
}

/// Membatasi lebar konten dan menengahkan pada layar lebar.
class PageContent extends StatelessWidget {
  const PageContent({required this.child, this.maxWidth, super.key});

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? context.contentMaxWidth,
        ),
        child: child,
      ),
    );
  }
}
