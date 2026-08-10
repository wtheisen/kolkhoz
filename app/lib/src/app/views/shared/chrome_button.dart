import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:kolkhoz_app/src/app/views/shared/design_tokens.dart';
import 'package:kolkhoz_app/src/app/views/shared/field_plan_assets.dart';
import 'package:kolkhoz_app/src/app/views/shared/field_plan_typography.dart';
import 'package:kolkhoz_app/src/app/views/shared/display_text.dart';

const kolkhozFontStyle = TextStyle(fontFamily: fieldPlanBodyFontFamily);

const commandButtonProminentWidth = commandButtonProminentMinHeight * 4;
const commandButtonProminentMinHeight = 58.0;
const commandButtonProminentHorizontalPadding = 42.0;
const commandButtonProminentTopPadding = 14.0;
const commandButtonProminentBottomPadding = 10.0;
const commandButtonProminentOuterShadowOpacity = 0.34;
const commandButtonProminentOuterShadowRadius = 8.0;
const commandButtonProminentOuterShadowYOffset = 3.0;
const chromeButtonPrimaryAsset = fieldPlanNavigationActiveFramePath;
const chromeButtonSecondaryAsset = fieldPlanNavigationInactiveFramePath;
const chromeIconMutedOpacity = 0.82;
const chromeIconMutedSaturationMatrix = <double>[
  0.76378,
  0.21456,
  0.02166,
  0,
  0,
  0.06378,
  0.91456,
  0.02166,
  0,
  0,
  0.06378,
  0.21456,
  0.72166,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

const tactileControlPressDuration = Duration(milliseconds: 70);
const tactileControlReleaseDuration = Duration(milliseconds: 240);
const tactileControlHoverDuration = Duration(milliseconds: 150);
const tactileControlPressScale = 0.975;
const tactileControlHoverScale = 1.018;
const tactileControlFocusScale = 1.01;
const tactileControlPressTravel = 3.5;
const tactileControlHoverLift = -1.5;

class KolkhozFocusHandoff extends StatefulWidget {
  const KolkhozFocusHandoff({
    required this.handoffKey,
    required this.semanticLabel,
    required this.child,
    super.key,
  });

  final Object handoffKey;
  final String semanticLabel;
  final Widget child;

  @override
  State<KolkhozFocusHandoff> createState() => _KolkhozFocusHandoffState();
}

class KolkhozDirectionalFocusGroup extends StatelessWidget {
  const KolkhozDirectionalFocusGroup({
    required this.child,
    this.axis,
    super.key,
  });

  final Axis? axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: _KolkhozDirectionalFocusTraversalPolicy(axis),
      child: child,
    );
  }
}

class _KolkhozDirectionalFocusTraversalPolicy
    extends WidgetOrderTraversalPolicy {
  _KolkhozDirectionalFocusTraversalPolicy(this.axis);

  final Axis? axis;

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    final vertical = axis == null || axis == Axis.vertical;
    final horizontal = axis == null || axis == Axis.horizontal;
    if ((vertical && direction == TraversalDirection.down) ||
        (horizontal && direction == TraversalDirection.right)) {
      return next(currentNode);
    }
    if ((vertical && direction == TraversalDirection.up) ||
        (horizontal && direction == TraversalDirection.left)) {
      return previous(currentNode);
    }
    return super.inDirection(currentNode, direction);
  }
}

class _KolkhozFocusHandoffState extends State<KolkhozFocusHandoff> {
  final focusNode = FocusNode(debugLabel: 'Kolkhoz panel focus handoff');

  @override
  void didUpdateWidget(KolkhozFocusHandoff oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.handoffKey == widget.handoffKey) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: Semantics(
        container: true,
        label: widget.semanticLabel,
        child: Focus(
          focusNode: focusNode,
          skipTraversal: true,
          child: widget.child,
        ),
      ),
    );
  }
}

class KolkhozAlertDialog extends StatelessWidget {
  const KolkhozAlertDialog({
    required this.tokens,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
    super.key,
  });

  final DesignTokens tokens;
  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: tokens.colors.panel,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.md),
        side: BorderSide(color: tokens.colors.gold.withValues(alpha: 0.7)),
      ),
      titleTextStyle: kolkhozFontStyle.copyWith(
        color: tokens.colors.gold,
        fontSize: 21,
        fontWeight: FontWeight.w900,
      ),
      contentTextStyle: kolkhozFontStyle.copyWith(
        color: tokens.colors.cream,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      title: title,
      content: content,
      actions: actions,
    );
  }
}

class KolkhozDialog extends StatelessWidget {
  const KolkhozDialog({
    required this.tokens,
    required this.child,
    this.constraints = const BoxConstraints(maxWidth: 680, maxHeight: 640),
    this.padding = const EdgeInsets.all(14),
    this.semanticLabel,
    super.key,
  });

  final DesignTokens tokens;
  final Widget child;
  final BoxConstraints constraints;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final body = Padding(padding: padding, child: child);
    return Dialog(
      backgroundColor: tokens.colors.panel,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.md),
        side: BorderSide(color: tokens.colors.gold.withValues(alpha: 0.7)),
      ),
      child: Semantics(
        container: true,
        namesRoute: semanticLabel != null,
        label: semanticLabel,
        child: ConstrainedBox(constraints: constraints, child: body),
      ),
    );
  }
}

Future<bool> showKolkhozConfirmation({
  required BuildContext context,
  required DesignTokens tokens,
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => KolkhozAlertDialog(
      tokens: tokens,
      title: Text(title),
      content: Text(message),
      actions: [
        TactileTextButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        TactileTextButton(
          style: destructive
              ? TextButton.styleFrom(foregroundColor: tokens.colors.redBright)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

SnackBar kolkhozSnackBar({
  required DesignTokens tokens,
  required String message,
  bool isError = false,
}) {
  return SnackBar(
    key: ValueKey(isError ? 'kolkhoz-error-message' : 'kolkhoz-message'),
    behavior: SnackBarBehavior.floating,
    showCloseIcon: true,
    backgroundColor: isError
        ? tokens.colors.redDark
        : tokens.colors.black.withValues(alpha: 0.94),
    content: Semantics(
      container: true,
      liveRegion: true,
      label: message,
      excludeSemantics: true,
      child: Text(message),
    ),
  );
}

/// A Material text form field with the app's visual treatment and native
/// editing, focus, validation, autofill, and keyboard-action behavior.
class KolkhozTextField extends StatelessWidget {
  const KolkhozTextField({
    required this.tokens,
    required this.controller,
    this.labelText,
    this.hintText,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.maxLength,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autovalidateMode,
    this.style,
    this.hintStyle,
    this.fillColor,
    this.borderColor,
    this.contentPadding,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.outlined = true,
    super.key,
  });

  final DesignTokens tokens;
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final int? maxLength;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final Color? fillColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? contentPadding;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(tokens.radius.md);
    final restingColor =
        borderColor ??
        tokens.colors.steel.withValues(alpha: enabled ? 0.48 : 0.24);
    final enabledBorder = outlined
        ? OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: restingColor),
          )
        : UnderlineInputBorder(borderSide: BorderSide(color: restingColor));
    final focusedBorder = outlined
        ? OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: Theme.of(context).focusColor,
              width: 2,
            ),
          )
        : UnderlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context).focusColor,
              width: 2,
            ),
          );
    final errorBorder = outlined
        ? OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: tokens.colors.redBright, width: 1.5),
          )
        : UnderlineInputBorder(
            borderSide: BorderSide(color: tokens.colors.redBright, width: 1.5),
          );
    return TextFormField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      maxLength: maxLength,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      autovalidateMode: autovalidateMode,
      minLines: 1,
      maxLines: 1,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      cursorColor: tokens.colors.redDark,
      style:
          style ??
          kolkhozFontStyle.copyWith(
            color: tokens.colors.cream,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        counterText: '',
        filled: outlined || fillColor != null,
        fillColor: fillColor ?? tokens.colors.black.withValues(alpha: 0.30),
        labelStyle: kolkhozFontStyle.copyWith(
          color: tokens.colors.creamDim.withValues(alpha: 0.78),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: hintStyle,
        contentPadding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        enabledBorder: enabledBorder,
        disabledBorder: enabledBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        errorStyle: kolkhozFontStyle.copyWith(
          color: tokens.colors.redBright,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  const UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(
    text: newValue.text.toUpperCase(),
    composing: TextRange.empty,
  );
}

/// Lets a Material text button own activation, focus, keyboard handling, and
/// semantics while applying the app's tactile motion to its visual surface.
class TactileButton extends StatefulWidget {
  const TactileButton({
    required this.onPressed,
    required this.child,
    this.enabled = true,
    this.selected = false,
    this.style,
    this.pressTravel = tactileControlPressTravel,
    this.hoverLift = tactileControlHoverLift,
    this.pressScale = tactileControlPressScale,
    this.hoverScale = tactileControlHoverScale,
    this.haptics = true,
    this.focusNode,
    this.autofocus = false,
    this.semanticKey,
    this.semanticLabel,
    this.semanticSelected,
    this.semanticToggled,
    this.semanticExpanded,
    this.useDefaultMaterialStyle = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool enabled;
  final bool selected;
  final ButtonStyle? style;
  final double pressTravel;
  final double hoverLift;
  final double pressScale;
  final double hoverScale;
  final bool haptics;
  final FocusNode? focusNode;
  final bool autofocus;
  final Key? semanticKey;
  final String? semanticLabel;
  final bool? semanticSelected;
  final bool? semanticToggled;
  final bool? semanticExpanded;
  final bool useDefaultMaterialStyle;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  late final WidgetStatesController statesController;
  bool wasPressed = false;
  bool rebuildScheduled = false;

  bool get enabled => widget.enabled && widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    statesController = WidgetStatesController();
    statesController.addListener(_handleStatesChanged);
    _synchronizeExternalStates();
  }

  @override
  void didUpdateWidget(covariant TactileButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _synchronizeExternalStates();
  }

  void _synchronizeExternalStates() {
    statesController.update(WidgetState.disabled, !enabled);
    statesController.update(WidgetState.selected, widget.selected);
  }

  void _handleStatesChanged() {
    final pressed = statesController.value.contains(WidgetState.pressed);
    if (pressed && !wasPressed && widget.haptics) {
      unawaited(HapticFeedback.selectionClick());
    }
    wasPressed = pressed;
    if (!mounted) {
      return;
    }
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (rebuildScheduled) {
        return;
      }
      rebuildScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        rebuildScheduled = false;
        if (mounted) {
          setState(() {});
        }
      });
      return;
    }
    setState(() {});
  }

  @override
  void dispose() {
    statesController.removeListener(_handleStatesChanged);
    statesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final states = statesController.value;
    final pressed = enabled && states.contains(WidgetState.pressed);
    final hovered = enabled && states.contains(WidgetState.hovered);
    final focused = enabled && states.contains(WidgetState.focused);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final scale = pressed
        ? widget.pressScale
        : hovered
        ? widget.hoverScale
        : focused
        ? tactileControlFocusScale
        : 1.0;
    final offset = pressed
        ? widget.pressTravel
        : hovered
        ? widget.hoverLift
        : 0.0;
    final duration = reduceMotion
        ? Duration.zero
        : pressed
        ? tactileControlPressDuration
        : hovered
        ? tactileControlHoverDuration
        : tactileControlReleaseDuration;
    final curve = pressed ? Curves.easeOutCubic : Curves.easeOutBack;
    final transform = Matrix4.translationValues(0, offset, 0)
      ..multiply(Matrix4.diagonal3Values(scale, scale, 1));
    final baseStyle = ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: const WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
    );
    // ButtonStyleButton installs its own text and icon themes around its child.
    // Custom-painted controls already own those visuals, so restore the
    // surrounding themes inside the Material button. TactileTextButton opts
    // into the ordinary TextButton styling instead.
    final visualChild = widget.useDefaultMaterialStyle
        ? widget.child
        : DefaultTextStyle(
            style: DefaultTextStyle.of(context).style,
            child: IconTheme(data: IconTheme.of(context), child: widget.child),
          );
    final button = AnimatedContainer(
      key: const Key('tactile-control-transform'),
      duration: duration,
      curve: curve,
      transformAlignment: Alignment.center,
      transform: transform,
      decoration: focused
          ? BoxDecoration(
              border: Border.all(color: Theme.of(context).focusColor, width: 2),
              borderRadius: BorderRadius.circular(4),
            )
          : null,
      child: TextButton(
        statesController: statesController,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onPressed: enabled ? widget.onPressed : null,
        style: widget.useDefaultMaterialStyle
            ? widget.style
            : baseStyle.merge(widget.style),
        child: visualChild,
      ),
    );
    if (widget.semanticLabel == null &&
        widget.semanticSelected == null &&
        widget.semanticToggled == null &&
        widget.semanticExpanded == null) {
      return button;
    }
    return Semantics(
      key: widget.semanticKey,
      label: widget.semanticLabel,
      button: true,
      enabled: enabled,
      focusable: enabled,
      focused: focused,
      selected: widget.semanticSelected,
      toggled: widget.semanticToggled,
      expanded: widget.semanticExpanded,
      onTap: enabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: button,
    );
  }
}

class TactileTextButton extends StatelessWidget {
  const TactileTextButton({
    required this.onPressed,
    required this.child,
    this.style,
    this.autofocus = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TactileButton(
    onPressed: onPressed,
    style: style,
    pressTravel: 2,
    hoverLift: -0.5,
    hoverScale: 1.03,
    autofocus: autofocus,
    useDefaultMaterialStyle: true,
    child: child,
  );
}

/// Adds a short directional handoff between substantial pieces of UI.
class MechanicalPanelSwitcher extends StatelessWidget {
  const MechanicalPanelSwitcher({
    required this.panelKey,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
    this.expand = true,
    super.key,
  });

  final Object panelKey;
  final Widget child;
  final Duration duration;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : duration,
      reverseDuration: reduceMotion
          ? Duration.zero
          : Duration(milliseconds: (duration.inMilliseconds * 0.72).round()),
      switchInCurve: Curves.linear,
      switchOutCurve: Curves.linear,
      layoutBuilder: (currentChild, previousChildren) {
        final children = <Widget>[
          for (final child in previousChildren) ExcludeSemantics(child: child),
        ];
        if (currentChild case final child?) {
          children.add(child);
        }
        return Stack(
          fit: expand ? StackFit.expand : StackFit.loose,
          alignment: Alignment.topLeft,
          children: children,
        );
      },
      transitionBuilder: (child, animation) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.08, 1),
        );
        final settle = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        final slide = Tween<Offset>(
          begin: const Offset(0.025, 0),
          end: Offset.zero,
        ).animate(settle);
        final scale = Tween<double>(begin: 0.985, end: 1).animate(settle);
        return FadeTransition(
          opacity: fade,
          alwaysIncludeSemantics: true,
          child: SlideTransition(
            position: slide,
            child: ScaleTransition(scale: scale, child: child),
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey(panelKey), child: child),
    );
  }
}

class ChromeScaledLabel extends StatelessWidget {
  const ChromeScaledLabel(
    this.text, {
    required this.color,
    required this.size,
    this.variant = DisplayTextWeight.bold,
    this.textAlign = TextAlign.center,
    this.uppercase = true,
    super.key,
  });

  final String text;
  final Color color;
  final DisplayTextSize size;
  final DisplayTextWeight variant;
  final TextAlign textAlign;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DisplayText(
        uppercase ? text.toUpperCase() : text,
        size: size,
        variant: variant,
        color: color,
        textAlign: textAlign,
      ),
    );
  }
}

class ChromeAssetIcon extends StatelessWidget {
  const ChromeAssetIcon({
    required this.asset,
    required this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.opacity = 1,
    this.muted = false,
    this.errorBuilder,
    super.key,
  });

  final String asset;
  final double width;
  final double? height;
  final BoxFit fit;
  final double opacity;
  final bool muted;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final fieldPlanAsset = asset.startsWith('assets/art/field_plan/');
    final image = Image.asset(
      asset,
      width: width,
      height: height ?? width,
      fit: fit,
      filterQuality: fieldPlanAsset ? FilterQuality.high : FilterQuality.none,
      isAntiAlias: fieldPlanAsset,
      errorBuilder: errorBuilder,
    );
    final icon = muted
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix(
              chromeIconMutedSaturationMatrix,
            ),
            child: image,
          )
        : image;
    return Opacity(
      opacity: muted ? chromeIconMutedOpacity : opacity,
      child: icon,
    );
  }
}

class ChromeButtonBackground extends StatelessWidget {
  const ChromeButtonBackground({required this.asset, this.maxScale, super.key});

  final String asset;
  final double? maxScale;

  @override
  Widget build(BuildContext context) {
    final config = chromeButtonNineSliceConfig(asset);
    if (config == null) {
      final fieldPlanAsset = asset.startsWith('assets/art/field_plan/');
      return Image.asset(
        asset,
        fit: BoxFit.fill,
        filterQuality: fieldPlanAsset ? FilterQuality.high : FilterQuality.none,
        isAntiAlias: fieldPlanAsset,
      );
    }
    return FutureBuilder<ui.Image>(
      future: ChromeImageCache.load(context, asset),
      builder: (context, snapshot) {
        final image = snapshot.data;
        if (image == null) {
          return Image.asset(
            asset,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          );
        }
        return CustomPaint(
          painter: ChromeNineSlicePainter(
            image: image,
            config: config,
            maxScale: maxScale,
          ),
        );
      },
    );
  }
}

class ChromeNineSliceConfig {
  const ChromeNineSliceConfig({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.tileSampleSize = 48,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;
  final double tileSampleSize;
}

ChromeNineSliceConfig? chromeButtonNineSliceConfig(String asset) {
  return switch (asset) {
    chromeButtonPrimaryAsset ||
    chromeButtonSecondaryAsset => const ChromeNineSliceConfig(
      left: 32,
      top: 32,
      right: 32,
      bottom: 32,
      tileSampleSize: 64,
    ),
    _ => null,
  };
}

class ChromeImageCache {
  static final Map<String, Future<ui.Image>> _images = {};

  static Future<ui.Image> load(BuildContext context, String asset) {
    return _images.putIfAbsent(asset, () async {
      final bytes = await DefaultAssetBundle.of(context).load(asset);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      return frame.image;
    });
  }
}

class ChromeNineSlicePainter extends CustomPainter {
  const ChromeNineSlicePainter({
    required this.image,
    required this.config,
    required this.maxScale,
  });

  final ui.Image image;
  final ChromeNineSliceConfig config;
  final double? maxScale;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final imageWidth = image.width.toDouble();
    final imageHeight = image.height.toDouble();
    var scale = math.min(size.width / imageWidth, size.height / imageHeight);
    final scaleLimit = maxScale;
    if (scaleLimit != null) {
      scale = math.min(scale, scaleLimit);
    }
    final left = _scaledInset(config.left, scale, size.width);
    final right = _scaledInset(config.right, scale, size.width - left);
    final top = _scaledInset(config.top, scale, size.height);
    final bottom = _scaledInset(config.bottom, scale, size.height - top);

    final srcLeft = config.left;
    final srcRight = imageWidth - config.right;
    final srcTop = config.top;
    final srcBottom = imageHeight - config.bottom;
    final dstLeft = left;
    final dstRight = size.width - right;
    final dstTop = top;
    final dstBottom = size.height - bottom;

    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    _drawPatch(
      canvas,
      paint,
      Rect.fromLTWH(0, 0, srcLeft, srcTop),
      Rect.fromLTWH(0, 0, dstLeft, dstTop),
    );
    _drawPatch(
      canvas,
      paint,
      Rect.fromLTWH(srcRight, 0, config.right, srcTop),
      Rect.fromLTWH(dstRight, 0, right, dstTop),
    );
    _drawPatch(
      canvas,
      paint,
      Rect.fromLTWH(0, srcBottom, srcLeft, config.bottom),
      Rect.fromLTWH(0, dstBottom, dstLeft, bottom),
    );
    _drawPatch(
      canvas,
      paint,
      Rect.fromLTWH(srcRight, srcBottom, config.right, config.bottom),
      Rect.fromLTWH(dstRight, dstBottom, right, bottom),
    );

    _tilePatch(
      canvas,
      paint,
      _horizontalTileSource(imageWidth: imageWidth, top: 0, bottom: srcTop),
      Rect.fromLTRB(dstLeft, 0, dstRight, dstTop),
      scale,
    );
    _tilePatch(
      canvas,
      paint,
      _horizontalTileSource(
        imageWidth: imageWidth,
        top: srcBottom,
        bottom: imageHeight,
      ),
      Rect.fromLTRB(dstLeft, dstBottom, dstRight, size.height),
      scale,
    );
    _tilePatch(
      canvas,
      paint,
      _verticalTileSource(imageHeight: imageHeight, left: 0, right: srcLeft),
      Rect.fromLTRB(0, dstTop, dstLeft, dstBottom),
      scale,
    );
    _tilePatch(
      canvas,
      paint,
      _verticalTileSource(
        imageHeight: imageHeight,
        left: srcRight,
        right: imageWidth,
      ),
      Rect.fromLTRB(dstRight, dstTop, size.width, dstBottom),
      scale,
    );
    _tilePatch(
      canvas,
      paint,
      _centerTileSource(imageWidth: imageWidth, imageHeight: imageHeight),
      Rect.fromLTRB(dstLeft, dstTop, dstRight, dstBottom),
      scale,
    );
  }

  double _scaledInset(double sourceInset, double scale, double available) {
    if (available <= 2) {
      return math.max(0, available / 2);
    }
    return math.min(sourceInset * scale, math.max(1, (available / 2) - 1));
  }

  void _drawPatch(Canvas canvas, Paint paint, Rect source, Rect destination) {
    if (source.isEmpty || destination.isEmpty) {
      return;
    }
    canvas.drawImageRect(image, source, destination, paint);
  }

  void _tilePatch(
    Canvas canvas,
    Paint paint,
    Rect source,
    Rect destination,
    double scale,
  ) {
    if (source.isEmpty || destination.isEmpty) {
      return;
    }
    final tileWidth = math.max(1.0, source.width * scale);
    final tileHeight = math.max(1.0, source.height * scale);
    for (var y = destination.top; y < destination.bottom; y += tileHeight) {
      final drawHeight = math.min(tileHeight, destination.bottom - y);
      final sourceHeight = source.height * (drawHeight / tileHeight);
      for (var x = destination.left; x < destination.right; x += tileWidth) {
        final drawWidth = math.min(tileWidth, destination.right - x);
        final sourceWidth = source.width * (drawWidth / tileWidth);
        _drawPatch(
          canvas,
          paint,
          Rect.fromLTWH(source.left, source.top, sourceWidth, sourceHeight),
          Rect.fromLTWH(x, y, drawWidth, drawHeight),
        );
      }
    }
  }

  Rect _horizontalTileSource({
    required double imageWidth,
    required double top,
    required double bottom,
  }) {
    final left = ((imageWidth - config.tileSampleSize) / 2).roundToDouble();
    return Rect.fromLTRB(
      left,
      top,
      math.min(imageWidth, left + config.tileSampleSize),
      bottom,
    );
  }

  Rect _verticalTileSource({
    required double imageHeight,
    required double left,
    required double right,
  }) {
    final top = ((imageHeight - config.tileSampleSize) / 2).roundToDouble();
    return Rect.fromLTRB(
      left,
      top,
      right,
      math.min(imageHeight, top + config.tileSampleSize),
    );
  }

  Rect _centerTileSource({
    required double imageWidth,
    required double imageHeight,
  }) {
    final left = ((imageWidth - config.tileSampleSize) / 2).roundToDouble();
    final top = ((imageHeight - config.tileSampleSize) / 2).roundToDouble();
    return Rect.fromLTWH(
      left,
      top,
      math.min(config.tileSampleSize, imageWidth - left),
      math.min(config.tileSampleSize, imageHeight - top),
    );
  }

  @override
  bool shouldRepaint(ChromeNineSlicePainter oldDelegate) {
    return image != oldDelegate.image ||
        config != oldDelegate.config ||
        maxScale != oldDelegate.maxScale;
  }
}

class ChromeAssetButton extends StatelessWidget {
  const ChromeAssetButton({
    required this.label,
    required this.tokens,
    required this.textColor,
    required this.textSize,
    this.backgroundAsset,
    this.backgroundColor,
    this.border,
    this.borderRadius,
    this.onPressed,
    this.iconAsset,
    this.iconSize = 20,
    this.iconOpacity = 1,
    this.iconMuted = false,
    this.width,
    this.height,
    this.padding,
    this.boxShadow,
    this.surfaceKey,
    this.uppercase = true,
    this.enabled = true,
    this.disabledOpacity = 0.45,
    this.spacing = 8,
    this.expandLabel = true,
    this.commandProminent = false,
    this.selected = false,
    this.semanticLabel,
    super.key,
  }) : assert(backgroundAsset != null || backgroundColor != null);

  ChromeAssetButton.command({
    required this.label,
    required this.tokens,
    required bool prominent,
    this.textSize = DisplayTextSize.headline,
    this.onPressed,
    this.iconAsset,
    this.iconSize = 20,
    this.iconOpacity = 1,
    this.width,
    this.height,
    this.padding,
    this.boxShadow,
    this.surfaceKey,
    this.uppercase = true,
    this.enabled = true,
    this.disabledOpacity = 0.45,
    this.spacing = 8,
    this.expandLabel = true,
    this.selected = false,
    this.semanticLabel,
    super.key,
  }) : backgroundAsset = prominent
           ? chromeButtonPrimaryAsset
           : chromeButtonSecondaryAsset,
       backgroundColor = null,
       border = null,
       borderRadius = null,
       textColor = prominent ? tokens.colors.onAccent : tokens.colors.cardInk,
       iconMuted = false,
       commandProminent = prominent;

  final String label;
  final DesignTokens tokens;
  final Color textColor;
  final DisplayTextSize textSize;
  final String? backgroundAsset;
  final Color? backgroundColor;
  final BoxBorder? border;
  final BorderRadiusGeometry? borderRadius;
  final VoidCallback? onPressed;
  final String? iconAsset;
  final double iconSize;
  final double iconOpacity;
  final bool iconMuted;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? boxShadow;
  final Key? surfaceKey;
  final bool uppercase;
  final bool enabled;
  final double disabledOpacity;
  final double spacing;
  final bool expandLabel;
  final bool commandProminent;
  final bool selected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final effectiveWidth =
        width ?? (commandProminent ? commandButtonProminentWidth : null);
    final effectiveHeight =
        height ?? (commandProminent ? commandButtonProminentMinHeight : null);
    final effectivePadding =
        padding ??
        (commandProminent
            ? const EdgeInsets.only(
                left: commandButtonProminentHorizontalPadding,
                right: commandButtonProminentHorizontalPadding,
                top: commandButtonProminentTopPadding,
                bottom: commandButtonProminentBottomPadding,
              )
            : null);
    final effectiveBoxShadow =
        boxShadow ??
        (commandProminent
            ? [
                BoxShadow(
                  color: tokens.colors.black.withValues(
                    alpha: commandButtonProminentOuterShadowOpacity,
                  ),
                  blurRadius: commandButtonProminentOuterShadowRadius,
                  offset: const Offset(
                    0,
                    commandButtonProminentOuterShadowYOffset,
                  ),
                ),
              ]
            : null);
    final labelWidget = ChromeScaledLabel(
      label,
      color: textColor,
      size: textSize,
      uppercase: uppercase,
    );
    final iconWidget = iconAsset == null
        ? null
        : ChromeAssetIcon(
            asset: iconAsset!,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.fill,
            opacity: iconOpacity,
            muted: iconMuted,
          );
    final content = Padding(
      padding: effectivePadding ?? EdgeInsets.zero,
      child: iconWidget == null
          ? Center(child: labelWidget)
          : expandLabel
          ? Stack(
              alignment: Alignment.center,
              children: [
                Center(child: labelWidget),
                Align(alignment: Alignment.centerLeft, child: iconWidget),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: spacing,
              children: [
                iconWidget,
                Flexible(child: labelWidget),
              ],
            ),
    );
    final button = Container(
      key: surfaceKey,
      width: effectiveWidth,
      height: effectiveHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: border,
        borderRadius: borderRadius,
        boxShadow: effectiveBoxShadow,
      ),
      child: backgroundAsset == null
          ? content
          : Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: ChromeButtonBackground(asset: backgroundAsset!),
                ),
                Positioned.fill(child: content),
              ],
            ),
    );
    final child = enabled
        ? button
        : Opacity(opacity: disabledOpacity, child: button);
    final canActivate = enabled && onPressed != null;
    return TactileButton(
      enabled: canActivate,
      onPressed: onPressed,
      selected: selected,
      semanticLabel: semanticLabel ?? (uppercase ? label.toUpperCase() : label),
      semanticSelected: selected ? true : null,
      child: child,
    );
  }
}
