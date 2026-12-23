import 'package:flutter/widgets.dart';

/// The widest a full-screen form gets on a tablet.
const formBodyMaxWidth = 480.0;

/// The page's normal side padding.
const _sidePadding = 24.0;

/// Padding that keeps a full-screen form at most [formBodyMaxWidth] wide,
/// centred, with the page's side padding on a phone.
///
/// Used in place of a centred `ConstrainedBox`: these forms sit in a
/// `SliverFillRemaining`, which sizes them by their intrinsic height, and a
/// `ConstrainedBox` measures that at the full screen width. On a wide screen
/// the text then wraps less than it really does, the form is measured too
/// short and it overflows instead of scrolling. Padding is measured at the
/// width the form really gets.
EdgeInsets formBodyPadding(
  BuildContext context, {
  required double top,
  required double bottom,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final centring = (width - formBodyMaxWidth) / 2;
  final side = centring > 0 ? centring + _sidePadding : _sidePadding;
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}
