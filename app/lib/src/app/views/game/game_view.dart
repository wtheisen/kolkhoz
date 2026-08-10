import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show clampDouble;

import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:kolkhoz_app/src/app/settings/animation_speed.dart';
import 'package:kolkhoz_app/src/app/settings/game_motion.dart';
import 'package:kolkhoz_app/src/app/settings/settings.dart';
import 'package:kolkhoz_app/src/app/views/shared/chrome_button.dart';
import 'package:kolkhoz_app/src/app/views/shared/deadline_countdown.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/models/render_model.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/models/assignment_projection.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/game_presentation_transition.dart';
import 'package:kolkhoz_app/src/app/views/shared/design_tokens.dart';
import 'package:kolkhoz_app/src/app/views/shared/field_plan_assets.dart';
import 'package:kolkhoz_app/src/app/views/shared/field_plan_typography.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/models/game_constants.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/models/engine_values.dart';
import 'package:kolkhoz_app/src/app/views/shared/field_plan_world_scene.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/remote_game_engine/game_session_models.dart';
import 'package:kolkhoz_app/src/app/views/shared/display_text.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/display/table_display.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/models/table_projection_helpers.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/board_chrome.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/board_metrics.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/board_rail.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/board_widgets.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/card_motion.dart';
import 'package:kolkhoz_app/src/app/views/game/views/game_log/game_log_view.dart';
import 'package:kolkhoz_app/src/app/views/game/views/brigade/hand_tray.dart';
import 'package:kolkhoz_app/src/app/views/game/views/brigade/brigade_fields_scope.dart';
import 'package:kolkhoz_app/src/app/views/game/views/brigade/brigade_layout.dart';
import 'package:kolkhoz_app/src/app/views/game/views/brigade/planning_phase_view.dart';
import 'package:kolkhoz_app/src/app/views/game/views/fields/fields_view.dart';
import 'package:kolkhoz_app/src/app/views/game/views/settings/game_settings_view.dart';
import 'package:kolkhoz_app/src/app/views/game/views/static_hero/static_hero_game_panel.dart';
import 'package:kolkhoz_app/src/app/views/game/views/plots/game_over_plot_panel.dart';

export 'package:kolkhoz_app/src/app/views/game/views/components/board_chrome.dart';
export 'package:kolkhoz_app/src/app/views/game/views/components/board_metrics.dart';
export 'package:kolkhoz_app/src/app/views/game/views/components/board_rail.dart';
export 'package:kolkhoz_app/src/app/views/game/views/components/board_widgets.dart';
export 'package:kolkhoz_app/src/app/views/game/views/components/card_motion.dart';
export 'package:kolkhoz_app/src/app/views/game/views/brigade/hand_tray.dart';
export 'package:kolkhoz_app/src/app/views/game/views/brigade/brigade_fields_scope.dart';
export 'package:kolkhoz_app/src/app/views/game/views/brigade/brigade_layout.dart';
export 'package:kolkhoz_app/src/app/views/game/views/brigade/planning_phase_view.dart';
export 'package:kolkhoz_app/src/app/views/game/views/fields/fields_view.dart';
export 'package:kolkhoz_app/src/app/views/game/views/settings/game_settings_view.dart';
export 'package:kolkhoz_app/src/app/views/game/views/plots/game_over_plot_panel.dart';
export 'package:kolkhoz_app/src/app/views/game/views/plots/plots_view.dart';
export 'package:kolkhoz_app/src/app/views/shared/chrome_button.dart';

String hotSeatPhaseLine(TableViewModel model, {KolkhozLanguage? language}) {
  final resolvedLanguage = language ?? KolkhozLanguage.en;
  final phaseName = resolvedLanguage.phaseName(model.table.phase);
  return resolvedLanguage.strings.phasedisplayYearValue1Phasename(
    value1: model.table.year,
    phaseName: phaseName,
  );
}

const hotSeatScrimOpacity = 0.96;
const hotSeatPanelWidthFactor = 0.58;
const hotSeatPanelMinWidth = 300.0;
const hotSeatPanelMaxWidth = 470.0;
const hotSeatPanelHorizontalPadding = 20.0;
const hotSeatPanelVerticalPadding = 18.0;
const hotSeatContentSpacing = 14.0;
const hotSeatTitleRowHeight = 62.0;
const hotSeatPlacardMaxWidth = 310.0;
const hotSeatPlacardMaxHeight = 78.0;
const hotSeatPlacardOpacity = 0.92;
const hotSeatPortraitHeightFactor = 0.20;
const hotSeatPortraitMinSize = 58.0;
const hotSeatPortraitMaxSize = 86.0;
const hotSeatPortraitShadowOpacity = 0.35;
const hotSeatPortraitShadowRadius = 8.0;
const hotSeatPortraitShadowYOffset = 4.0;
const hotSeatLabelSpacing = 4.0;
const hotSeatPhaseLineFontSize = 13.0;
const hotSeatReadyButtonMaxWidth = 210.0;

double hotSeatPanelWidth(double availableWidth) {
  return clampDouble(
    availableWidth * hotSeatPanelWidthFactor,
    hotSeatPanelMinWidth,
    hotSeatPanelMaxWidth,
  );
}

double hotSeatPortraitSlotSize(double availableHeight) {
  return clampDouble(
    availableHeight * hotSeatPortraitHeightFactor,
    hotSeatPortraitMinSize,
    hotSeatPortraitMaxSize,
  );
}

Seat hotSeatPrivacyPlayer(TableViewModel model) {
  return localSeat(model);
}

BoxDecoration boardBackdropDecoration(DesignTokens tokens) {
  return BoxDecoration(color: tokens.colors.table);
}

BoxDecoration playAreaBackdropDecoration(DesignTokens tokens) {
  return BoxDecoration(
    color: tokens.colors.table,
    borderRadius: BorderRadius.circular(playAreaPanelCornerRadius),
  );
}

const double boardContentWidthMax = 1320;
const double compactBoardWidthBreakpoint = 720;

double boardPlayableContentWidth(double contentWidth) {
  return math.min(contentWidth, boardContentWidthMax).toDouble();
}

bool shouldUseCompactBoardShell({
  required double contentWidth,
  required double contentHeight,
}) {
  return contentWidth < compactBoardWidthBreakpoint &&
      contentHeight >= contentWidth;
}

double fieldPlanCameraTravelProgress(double dragProgress) {
  final progress = clampDouble(dragProgress, 0, 1);
  return progress * progress * (3 - 2 * progress);
}

Duration fieldPlanCameraTravelDuration(
  double distance, {
  int minimumMilliseconds = 80,
}) {
  return Duration(
    milliseconds: math.max(
      minimumMilliseconds,
      (GameMotion.cameraFullTravelDuration.inMilliseconds *
              clampDouble(distance, 0, 1))
          .round(),
    ),
  );
}

class BrigadeFieldsCoordinator extends StatefulWidget {
  const BrigadeFieldsCoordinator({
    required this.active,
    required this.builder,
    super.key,
  });

  final bool active;
  final Widget Function(BuildContext context, int verticalPage) builder;

  @override
  State<BrigadeFieldsCoordinator> createState() =>
      _BrigadeFieldsCoordinatorState();
}

class _BrigadeFieldsCoordinatorState extends State<BrigadeFieldsCoordinator>
    with TickerProviderStateMixin {
  int verticalPage = 0;
  late final AnimationController snapController;
  late final AnimationController focusController;
  double cameraPosition = 0;
  double rawCameraPosition = 0;
  int? dragStartPage;
  bool settlingTransition = false;
  String? focusedSurfaceID;

  @override
  void initState() {
    super.initState();
    snapController = AnimationController(vsync: this, upperBound: 2)
      ..addListener(() {
        if (mounted) {
          setState(() => cameraPosition = snapController.value);
        }
      });
    focusController = AnimationController(vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = GameMotion.of(context);
    focusController
      ..duration = motion.cameraFocusIn
      ..reverseDuration = motion.cameraFocusOut;
  }

  @override
  void didUpdateWidget(BrigadeFieldsCoordinator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active && verticalPage != 0) {
      verticalPage = 0;
    }
    if (!widget.active &&
        (dragStartPage != null ||
            cameraPosition != 0 ||
            focusedSurfaceID != null)) {
      snapController.stop();
      focusController.stop();
      dragStartPage = null;
      cameraPosition = 0;
      rawCameraPosition = 0;
      snapController.value = 0;
      focusController.value = 0;
      focusedSurfaceID = null;
      settlingTransition = false;
    }
  }

  void handleVerticalDragUpdate(DragUpdateDetails details) {
    if (!widget.active || settlingTransition || focusedSurfaceID != null) {
      return;
    }
    final delta = details.primaryDelta ?? 0;
    if (delta == 0) return;
    if (dragStartPage == null) {
      final targetPage = verticalPage + (delta > 0 ? 1 : -1);
      if (targetPage < 0 || targetPage > 2) return;
      dragStartPage = verticalPage;
      rawCameraPosition = verticalPage.toDouble();
      snapController.value = rawCameraPosition;
    }

    final dragDistance = math.max(1.0, (context.size?.height ?? 600) * 0.8);
    rawCameraPosition = clampDouble(
      rawCameraPosition + delta / dragDistance,
      0,
      2,
    );
    final followDistance = (snapController.value - rawCameraPosition).abs();
    unawaited(
      snapController.animateTo(
        rawCameraPosition,
        duration: GameMotion.of(context).duration(
          Duration(milliseconds: math.max(45, (180 * followDistance).round())),
        ),
        curve: GameMotion.cameraFollowCurve,
      ),
    );
  }

  void handleVerticalDragEnd(DragEndDetails details) {
    if (!widget.active || settlingTransition) return;
    final startPage = dragStartPage;
    if (startPage == null) return;
    final velocity = details.primaryVelocity ?? 0;
    final movement = rawCameraPosition - startPage;
    final direction = movement == 0
        ? (velocity >= 0 ? 1 : -1)
        : movement.sign.toInt();
    final complete = movement.abs() >= 0.35 || velocity.abs() > 250;
    final target = complete ? (startPage + direction).clamp(0, 2) : startPage;
    unawaited(_settleTransition(target));
  }

  void handleVerticalDragCancel() {
    final startPage = dragStartPage;
    if (startPage != null && !settlingTransition) {
      unawaited(_settleTransition(startPage));
    }
  }

  Future<void> _settleTransition(int targetPage) async {
    settlingTransition = true;
    final target = targetPage.toDouble();
    final distance = (cameraPosition - target).abs();
    await snapController.animateTo(
      target,
      duration: GameMotion.of(context).duration(
        fieldPlanCameraTravelDuration(distance, minimumMilliseconds: 180),
      ),
      curve: GameMotion.cameraTravelCurve,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      verticalPage = targetPage;
      cameraPosition = target;
      rawCameraPosition = target;
      dragStartPage = null;
      settlingTransition = false;
    });
  }

  Future<void> focusSurface(String? surfaceID) async {
    if (surfaceID == focusedSurfaceID && surfaceID != null) surfaceID = null;
    if (surfaceID == null) {
      await focusController.reverse();
      if (mounted) setState(() => focusedSurfaceID = null);
      return;
    }
    setState(() => focusedSurfaceID = surfaceID);
    await focusController.forward(from: 0);
  }

  @override
  void dispose() {
    snapController.dispose();
    focusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        BrigadeFieldsScope(
          verticalPage: verticalPage,
          transitionProgress: dragStartPage == null && !settlingTransition
              ? null
              : cameraPosition,
          focusedSurfaceID: focusedSurfaceID,
          focusProgress: focusController.value,
          onFocusSurface: focusSurface,
          child: GestureDetector(
            key: const Key('brigade-fields-swipe-surface'),
            behavior: HitTestBehavior.translucent,
            onVerticalDragUpdate: widget.active
                ? handleVerticalDragUpdate
                : null,
            onVerticalDragEnd: widget.active ? handleVerticalDragEnd : null,
            onVerticalDragCancel: widget.active
                ? handleVerticalDragCancel
                : null,
            child: Builder(
              builder: (context) => widget.builder(context, verticalPage),
            ),
          ),
        ),
      ],
    );
  }
}

class KolkhozBoard extends StatelessWidget {
  const KolkhozBoard({
    required this.model,
    required this.tokens,
    required this.language,
    required this.appearance,
    this.heroOfSovietUnion = true,
    this.cardBack = KolkhozCardBack.classic,
    this.onAction,
    this.onPanelSelected,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    this.onSwapHandCardTap,
    this.onSwapCardDrop,
    this.onHandCardTap,
    this.onPlotCardTap,
    this.onAssignmentCardTap,
    this.onInvalidHandCardTap,
    this.canUndo = false,
    this.onUndo,
    this.onHotSeatReady,
    this.onNewGame,
    this.onReturnToLobby,
    this.onCopyGameResult,
    this.onSaveGameLog,
    this.gameLogActions = const [],
    this.gameReactions = const [],
    this.hasUnreadLogMessages = false,
    this.canSendReaction = false,
    this.onReaction,
    this.activeReaction,
    this.turnDeadlineAt,
    this.serverTime,
    this.gameOverReturnsToLobby = false,
    this.onTutorial,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.minimalSettings = false,
    this.soundEnabled = true,
    this.onSoundEnabledChanged,
    this.transition,
    this.onTransitionComplete,
    this.onAnimationSpeedChanged,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    this.currentProfileUserID,
    this.comradeUserIDs = const {},
    this.incomingComradeRequestUserIDs = const {},
    this.outgoingComradeRequestUserIDs = const {},
    this.onComradeRequestToUser,
    this.suppressPlanningOverlay = false,
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final bool heroOfSovietUnion;
  final KolkhozCardBack cardBack;
  final ValueChanged<LegalAction>? onAction;
  final ValueChanged<String>? onPanelSelected;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;
  final ValueChanged<String>? onSwapHandCardTap;
  final SwapCardDropCallback? onSwapCardDrop;
  final ValueChanged<String>? onHandCardTap;
  final void Function(String cardID, String zone)? onPlotCardTap;
  final ValueChanged<String>? onAssignmentCardTap;
  final VoidCallback? onInvalidHandCardTap;
  final bool canUndo;
  final VoidCallback? onUndo;
  final VoidCallback? onHotSeatReady;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onCopyGameResult;
  final VoidCallback? onSaveGameLog;
  final List<EngineAction> gameLogActions;
  final List<OnlineReaction> gameReactions;
  final bool hasUnreadLogMessages;
  final bool canSendReaction;
  final ValueChanged<String>? onReaction;
  final OnlineReaction? activeReaction;
  final double? turnDeadlineAt;
  final double? serverTime;
  final bool gameOverReturnsToLobby;
  final VoidCallback? onTutorial;
  final GameAnimationSpeed animationSpeed;
  final bool minimalSettings;
  final bool soundEnabled;
  final ValueChanged<bool>? onSoundEnabledChanged;
  final GamePresentationTransition? transition;
  final ValueChanged<int>? onTransitionComplete;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;
  final String? currentProfileUserID;
  final Set<String> comradeUserIDs;
  final Set<String> incomingComradeRequestUserIDs;
  final Set<String> outgoingComradeRequestUserIDs;
  final Future<void> Function(String userID)? onComradeRequestToUser;
  final bool suppressPlanningOverlay;
  @override
  Widget build(BuildContext context) {
    final visibleModel = boardVisibleModelDuringTransition(model, transition);
    return BrigadeFieldsScope(
      verticalPage: 0,
      transitionProgress: null,
      focusedSurfaceID: null,
      focusProgress: 0,
      onFocusSurface: (_) {},
      child: KolkhozCardBackScope(
        cardBack: cardBack,
        child: DefaultTextStyle.merge(
          style: kolkhozFontStyle,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final metrics = ResponsiveBoardMetrics.fromSize(
                constraints.biggest,
                tokens,
              );
              final margin = metrics.margin;
              final contentWidth = constraints.maxWidth - margin * 2;
              final contentHeight = constraints.maxHeight - margin * 2;
              final boardWidth = boardPlayableContentWidth(contentWidth);
              final safePadding = MediaQuery.paddingOf(context);
              final compact = shouldUseCompactBoardShell(
                contentWidth: contentWidth,
                contentHeight: contentHeight,
              );

              return DecoratedBox(
                decoration: boardBackdropDecoration(tokens),
                child: CardMotionLayer(
                  model: model,
                  tokens: tokens,
                  speed: animationSpeed,
                  transition: transition,
                  draggedCardID: activeCardDrag.value?.cardID,
                  onTransitionComplete: onTransitionComplete,
                  child: Stack(
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,
                    children: [
                      if (safePadding.left > 0)
                        Positioned(
                          left: boardLeftGutterOffset(safePadding.left),
                          top: 0,
                          bottom: 0,
                          child: BoardGutterInfill(
                            side: BoardGutterInfillSide.left,
                            width: boardLeftGutterWidth(safePadding.left),
                            light: appearance == KolkhozAppearance.light,
                          ),
                        ),
                      if (safePadding.right > 0)
                        Positioned(
                          right: boardRightGutterOffset(safePadding.right),
                          top: 0,
                          bottom: 0,
                          child: BoardGutterInfill(
                            side: BoardGutterInfillSide.right,
                            width: boardRightGutterWidth(safePadding.right),
                            light: appearance == KolkhozAppearance.light,
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.all(margin),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: boardWidth,
                            height: contentHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (compact)
                                  CompactBoardShell(
                                    model: visibleModel,
                                    tokens: tokens,
                                    metrics: metrics,
                                    language: language,
                                    appearance: appearance,
                                    heroOfSovietUnion: heroOfSovietUnion,
                                    cardBack: cardBack,
                                    onAction: onAction,
                                    onPanelSelected: onPanelSelected,
                                    onSwapHandCardTap: onSwapHandCardTap,
                                    onSwapCardDrop: onSwapCardDrop,
                                    onHandCardTap: onHandCardTap,
                                    onPlotCardTap: onPlotCardTap,
                                    onAssignmentCardTap: onAssignmentCardTap,
                                    onInvalidHandCardTap: onInvalidHandCardTap,
                                    canUndo: canUndo,
                                    onUndo: onUndo,
                                    onNewGame: onNewGame,
                                    onReturnToLobby: onReturnToLobby,
                                    onCopyGameResult: onCopyGameResult,
                                    onSaveGameLog: onSaveGameLog,
                                    gameLogActions: gameLogActions,
                                    gameReactions: gameReactions,
                                    hasUnreadLogMessages: hasUnreadLogMessages,
                                    canSendReaction: canSendReaction,
                                    onReaction: onReaction,
                                    activeReaction: activeReaction,
                                    turnDeadlineAt: turnDeadlineAt,
                                    serverTime: serverTime,
                                    gameOverReturnsToLobby:
                                        gameOverReturnsToLobby,
                                    onTutorial: onTutorial,
                                    animationSpeed: animationSpeed,
                                    minimalSettings: minimalSettings,
                                    soundEnabled: soundEnabled,
                                    onSoundEnabledChanged:
                                        onSoundEnabledChanged,
                                    onAnimationSpeedChanged:
                                        onAnimationSpeedChanged,
                                    confirmNewGame: confirmNewGame,
                                    onConfirmNewGameChanged:
                                        onConfirmNewGameChanged,
                                    confirmMainMenu: confirmMainMenu,
                                    onConfirmMainMenuChanged:
                                        onConfirmMainMenuChanged,
                                    showInvalidTapHints: showInvalidTapHints,
                                    onShowInvalidTapHintsChanged:
                                        onShowInvalidTapHintsChanged,
                                    currentProfileUserID: currentProfileUserID,
                                    comradeUserIDs: comradeUserIDs,
                                    incomingComradeRequestUserIDs:
                                        incomingComradeRequestUserIDs,
                                    outgoingComradeRequestUserIDs:
                                        outgoingComradeRequestUserIDs,
                                    onComradeRequestToUser:
                                        onComradeRequestToUser,
                                    onLanguageToggle: onLanguageToggle,
                                    onAppearanceToggle: onAppearanceToggle,
                                    onCardBackChanged: onCardBackChanged,
                                    suppressPlanningOverlay:
                                        suppressPlanningOverlay,
                                  )
                                else
                                  SizedBox(
                                    width: boardWidth,
                                    height: contentHeight,
                                    child: BoardPlayArea(
                                      model: visibleModel,
                                      tokens: tokens,
                                      metrics: metrics,
                                      fieldPlanBoardWidth: boardWidth,
                                      fieldPlanBoardHeight: contentHeight,
                                      heroOfSovietUnion: heroOfSovietUnion,
                                      onAction: onAction,
                                      onPanelSelected: onPanelSelected,
                                      onSwapHandCardTap: onSwapHandCardTap,
                                      onSwapCardDrop: onSwapCardDrop,
                                      onHandCardTap: onHandCardTap,
                                      onPlotCardTap: onPlotCardTap,
                                      onAssignmentCardTap: onAssignmentCardTap,
                                      onInvalidHandCardTap:
                                          onInvalidHandCardTap,
                                      canUndo: canUndo,
                                      onUndo: onUndo,
                                      onNewGame: onNewGame,
                                      onReturnToLobby: onReturnToLobby,
                                      onCopyGameResult: onCopyGameResult,
                                      onSaveGameLog: onSaveGameLog,
                                      gameLogActions: gameLogActions,
                                      gameReactions: gameReactions,
                                      hasUnreadLogMessages:
                                          hasUnreadLogMessages,
                                      canSendReaction: canSendReaction,
                                      onReaction: onReaction,
                                      activeReaction: activeReaction,
                                      turnDeadlineAt: turnDeadlineAt,
                                      serverTime: serverTime,
                                      gameOverReturnsToLobby:
                                          gameOverReturnsToLobby,
                                      onTutorial: onTutorial,
                                      animationSpeed: animationSpeed,
                                      minimalSettings: minimalSettings,
                                      soundEnabled: soundEnabled,
                                      onSoundEnabledChanged:
                                          onSoundEnabledChanged,
                                      onAnimationSpeedChanged:
                                          onAnimationSpeedChanged,
                                      confirmNewGame: confirmNewGame,
                                      onConfirmNewGameChanged:
                                          onConfirmNewGameChanged,
                                      confirmMainMenu: confirmMainMenu,
                                      onConfirmMainMenuChanged:
                                          onConfirmMainMenuChanged,
                                      showInvalidTapHints: showInvalidTapHints,
                                      onShowInvalidTapHintsChanged:
                                          onShowInvalidTapHintsChanged,
                                      currentProfileUserID:
                                          currentProfileUserID,
                                      comradeUserIDs: comradeUserIDs,
                                      incomingComradeRequestUserIDs:
                                          incomingComradeRequestUserIDs,
                                      outgoingComradeRequestUserIDs:
                                          outgoingComradeRequestUserIDs,
                                      onComradeRequestToUser:
                                          onComradeRequestToUser,
                                      language: language,
                                      appearance: appearance,
                                      cardBack: cardBack,
                                      onLanguageToggle: onLanguageToggle,
                                      onAppearanceToggle: onAppearanceToggle,
                                      onCardBackChanged: onCardBackChanged,
                                      suppressPlanningOverlay:
                                          suppressPlanningOverlay,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (visibleModel.viewer.privacyMode ==
                          viewerPrivacyHotSeatHidden)
                        Positioned.fill(
                          child: HotSeatPrivacyOverlay(
                            model: visibleModel,
                            tokens: tokens,
                            language: language,
                            onReady: onHotSeatReady,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

TableViewModel boardVisibleModelDuringTransition(
  TableViewModel model,
  GamePresentationTransition? transition,
) {
  final event = transition?.event;
  if (event != null &&
      (event.kind == kcTransitionTrickResolved ||
          (event.kind == kcTransitionCardMoved &&
              event.toZone == kcObjectZoneCurrentTrick))) {
    final after = transition!.after;
    return TableViewModel(
      viewer: after.viewer,
      table: after.table,
      panels: Panels(active: panelBrigade, available: after.panels.available),
      selection: after.selection,
      legalActions: after.legalActions,
      seed: after.seed,
    );
  }
  if (transition?.before.table.phase == phasePlanning &&
      transition?.after.table.phase != phasePlanning) {
    return transition!.before;
  }
  if (event == null &&
      transition != null &&
      transitionAddsTrickCard(transition)) {
    final after = transition.after;
    return TableViewModel(
      viewer: after.viewer,
      table: after.table,
      panels: Panels(active: panelBrigade, available: after.panels.available),
      selection: after.selection,
      legalActions: after.legalActions,
      seed: after.seed,
    );
  }
  return model;
}

bool transitionAddsTrickCard(GamePresentationTransition transition) {
  final beforeCardIDs = {
    for (final play in transition.before.table.trick.plays) play.card.id,
    for (final play in transition.before.table.lastTrick.plays) play.card.id,
  };
  return transition.after.table.trick.plays.any(
        (play) => !beforeCardIDs.contains(play.card.id),
      ) ||
      transition.after.table.lastTrick.plays.any(
        (play) => !beforeCardIDs.contains(play.card.id),
      );
}

class CompactBoardShell extends StatelessWidget {
  const CompactBoardShell({
    required this.model,
    required this.tokens,
    required this.metrics,
    required this.language,
    required this.appearance,
    required this.heroOfSovietUnion,
    this.cardBack = KolkhozCardBack.classic,
    this.onAction,
    this.onPanelSelected,
    this.onSwapHandCardTap,
    this.onSwapCardDrop,
    this.onHandCardTap,
    this.onPlotCardTap,
    this.onAssignmentCardTap,
    this.onInvalidHandCardTap,
    this.canUndo = false,
    this.onUndo,
    this.onNewGame,
    this.onReturnToLobby,
    this.onCopyGameResult,
    this.onSaveGameLog,
    this.gameLogActions = const [],
    this.gameReactions = const [],
    this.hasUnreadLogMessages = false,
    this.canSendReaction = false,
    this.onReaction,
    this.activeReaction,
    this.turnDeadlineAt,
    this.serverTime,
    this.gameOverReturnsToLobby = false,
    this.onTutorial,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.minimalSettings = false,
    this.soundEnabled = true,
    this.onSoundEnabledChanged,
    this.onAnimationSpeedChanged,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    this.currentProfileUserID,
    this.comradeUserIDs = const {},
    this.incomingComradeRequestUserIDs = const {},
    this.outgoingComradeRequestUserIDs = const {},
    this.onComradeRequestToUser,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    this.suppressPlanningOverlay = false,
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final ResponsiveBoardMetrics metrics;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final bool heroOfSovietUnion;
  final KolkhozCardBack cardBack;
  final ValueChanged<LegalAction>? onAction;
  final ValueChanged<String>? onPanelSelected;
  final ValueChanged<String>? onSwapHandCardTap;
  final SwapCardDropCallback? onSwapCardDrop;
  final ValueChanged<String>? onHandCardTap;
  final void Function(String cardID, String zone)? onPlotCardTap;
  final ValueChanged<String>? onAssignmentCardTap;
  final VoidCallback? onInvalidHandCardTap;
  final bool canUndo;
  final VoidCallback? onUndo;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onCopyGameResult;
  final VoidCallback? onSaveGameLog;
  final List<EngineAction> gameLogActions;
  final List<OnlineReaction> gameReactions;
  final bool hasUnreadLogMessages;
  final bool canSendReaction;
  final ValueChanged<String>? onReaction;
  final OnlineReaction? activeReaction;
  final double? turnDeadlineAt;
  final double? serverTime;
  final bool gameOverReturnsToLobby;
  final VoidCallback? onTutorial;
  final GameAnimationSpeed animationSpeed;
  final bool minimalSettings;
  final bool soundEnabled;
  final ValueChanged<bool>? onSoundEnabledChanged;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;
  final String? currentProfileUserID;
  final Set<String> comradeUserIDs;
  final Set<String> incomingComradeRequestUserIDs;
  final Set<String> outgoingComradeRequestUserIDs;
  final Future<void> Function(String userID)? onComradeRequestToUser;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;
  final bool suppressPlanningOverlay;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BoardPlayArea(
            model: model,
            tokens: tokens,
            metrics: metrics,
            heroOfSovietUnion: heroOfSovietUnion,
            compact: true,
            onAction: onAction,
            onPanelSelected: onPanelSelected,
            onSwapHandCardTap: onSwapHandCardTap,
            onSwapCardDrop: onSwapCardDrop,
            onHandCardTap: onHandCardTap,
            onPlotCardTap: onPlotCardTap,
            onAssignmentCardTap: onAssignmentCardTap,
            onInvalidHandCardTap: onInvalidHandCardTap,
            canUndo: canUndo,
            onUndo: onUndo,
            onNewGame: onNewGame,
            onReturnToLobby: onReturnToLobby,
            onCopyGameResult: onCopyGameResult,
            onSaveGameLog: onSaveGameLog,
            gameLogActions: gameLogActions,
            gameReactions: gameReactions,
            hasUnreadLogMessages: hasUnreadLogMessages,
            canSendReaction: canSendReaction,
            onReaction: onReaction,
            activeReaction: activeReaction,
            turnDeadlineAt: turnDeadlineAt,
            serverTime: serverTime,
            gameOverReturnsToLobby: gameOverReturnsToLobby,
            onTutorial: onTutorial,
            animationSpeed: animationSpeed,
            minimalSettings: minimalSettings,
            soundEnabled: soundEnabled,
            onSoundEnabledChanged: onSoundEnabledChanged,
            onAnimationSpeedChanged: onAnimationSpeedChanged,
            confirmNewGame: confirmNewGame,
            onConfirmNewGameChanged: onConfirmNewGameChanged,
            confirmMainMenu: confirmMainMenu,
            onConfirmMainMenuChanged: onConfirmMainMenuChanged,
            showInvalidTapHints: showInvalidTapHints,
            onShowInvalidTapHintsChanged: onShowInvalidTapHintsChanged,
            currentProfileUserID: currentProfileUserID,
            comradeUserIDs: comradeUserIDs,
            incomingComradeRequestUserIDs: incomingComradeRequestUserIDs,
            outgoingComradeRequestUserIDs: outgoingComradeRequestUserIDs,
            onComradeRequestToUser: onComradeRequestToUser,
            language: language,
            appearance: appearance,
            cardBack: cardBack,
            onLanguageToggle: onLanguageToggle,
            onAppearanceToggle: onAppearanceToggle,
            onCardBackChanged: onCardBackChanged,
            suppressPlanningOverlay: suppressPlanningOverlay,
          ),
        ),
        BoardSeparator(tokens: tokens, thickness: metrics.separatorWidth),
        CompactBoardToolbar(
          activePanel: model.panels.active,
          actionPanel: actionPanelForPhase(model.table.phase),
          tokens: tokens,
          metrics: metrics,
          language: language,
          year: model.table.year,
          hasUnreadLogMessages: hasUnreadLogMessages,
          onPanelSelected: onPanelSelected,
        ),
      ],
    );
  }
}

class HotSeatPrivacyOverlay extends StatelessWidget {
  const HotSeatPrivacyOverlay({
    required this.model,
    required this.tokens,
    required this.language,
    this.onReady,
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final KolkhozLanguage language;
  final VoidCallback? onReady;

  @override
  Widget build(BuildContext context) {
    final player = hotSeatPrivacyPlayer(model);
    return ColoredBox(
      color: tokens.colors.black.withValues(alpha: hotSeatScrimOpacity),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final panelWidth = hotSeatPanelWidth(constraints.maxWidth);
          final portraitSlotSize = hotSeatPortraitSlotSize(
            constraints.maxHeight,
          );
          return Center(
            child: SizedBox(
              width: panelWidth,
              child: PanelStyleSurface(
                tokens: tokens,
                padding: const EdgeInsets.symmetric(
                  horizontal: hotSeatPanelHorizontalPadding,
                  vertical: hotSeatPanelVerticalPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: hotSeatContentSpacing,
                  children: [
                    SizedBox(
                      height: hotSeatTitleRowHeight,
                      child: PanelTitleRow(
                        title: language.strings.boardviewPassDevice,
                        subtitle: language.strings.boardviewSeatValue1IsUp(
                          value1: player.id + 1,
                        ),
                        iconPath: 'assets/ui/Icons/icon-pass-device.png',
                        tokens: tokens,
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: hotSeatPlacardMaxWidth,
                        maxHeight: hotSeatPlacardMaxHeight,
                      ),
                      child: Opacity(
                        opacity: hotSeatPlacardOpacity,
                        child: Image.asset(
                          'assets/ui/Embellishments/art-pass-device-placard.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: portraitSlotSize,
                      height: portraitSlotSize,
                      child: Center(
                        child: DecoratedBox(
                          key: const Key('hot-seat-portrait-shadow'),
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: tokens.colors.black.withValues(
                                  alpha: hotSeatPortraitShadowOpacity,
                                ),
                                blurRadius: hotSeatPortraitShadowRadius,
                                offset: const Offset(
                                  0,
                                  hotSeatPortraitShadowYOffset,
                                ),
                              ),
                            ],
                          ),
                          child: PlayerPortrait(
                            seat: player,
                            tokens: tokens,
                            width: playerPortraitFrameWidth,
                            height: playerPortraitFrameHeight,
                            badgeVisible: true,
                          ),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: hotSeatLabelSpacing,
                      children: [
                        DisplayText(
                          player.name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          size: DisplayTextSize.title,
                          variant: DisplayTextWeight.bold,
                          color: tokens.colors.gold,
                        ),
                        Text(
                          hotSeatPhaseLine(
                            model,
                            language: language,
                          ).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: kolkhozFontStyle.copyWith(
                            color: tokens.colors.creamDim,
                            fontSize: hotSeatPhaseLineFontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: hotSeatReadyButtonMaxWidth,
                      child: HotSeatReadyButton(
                        tokens: tokens,
                        label: language.strings.boardviewReady,
                        onPressed: onReady,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class HotSeatReadyButton extends StatelessWidget {
  const HotSeatReadyButton({
    required this.tokens,
    required this.label,
    this.onPressed,
    super.key,
  });

  final DesignTokens tokens;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ChromeAssetButton.command(
      label: label,
      prominent: true,
      tokens: tokens,
      onPressed: onPressed,
      width: double.infinity,
      surfaceKey: const Key('hot-seat-ready-button'),
    );
  }
}

const playAreaPanelCornerRadius = 10.0;

double? activePanelPreferredHeight({
  required TableViewModel model,
  required DesignTokens tokens,
  required double width,
}) {
  if (model.panels.active != panelBrigade) {
    return null;
  }
  return brigadePanelHeightForWidth(
    maxWidth: width,
    columnCount: model.table.seats.length,
    minCardWidth: tokens.card.large.width,
    cardAspectRatio: tokens.card.aspectRatio,
  );
}

double planningPhaseOverlayInsetForSize(Size size) =>
    clampDouble(size.height * 0.12, 12, 72);

enum PlanningPhaseOverlayPlacement { leading, top }

PlanningPhaseOverlayPlacement planningPhaseOverlayPlacementForSize(
  Size size, {
  required double panelWidth,
}) {
  final inset = planningPhaseOverlayInsetForSize(size);
  final remainingBoardWidth = size.width - panelWidth - inset * 2;
  return remainingBoardWidth >= size.height
      ? PlanningPhaseOverlayPlacement.leading
      : PlanningPhaseOverlayPlacement.top;
}

double planningPhaseOverlayTopClearance(ResponsiveBoardMetrics metrics) =>
    metrics.playAreaHorizontalPadding +
    metrics.topInfoHeight +
    metrics.panelContentBottomPadding;

class BoardPlayArea extends StatelessWidget {
  const BoardPlayArea({
    required this.model,
    required this.tokens,
    required this.metrics,
    this.fieldPlanBoardWidth,
    this.fieldPlanBoardHeight,
    this.fieldPlanBoardLeftInset = 0,
    this.fieldPlanEnvironmentPage,
    this.heroOfSovietUnion = true,
    this.onAction,
    this.onPanelSelected,
    this.onSwapHandCardTap,
    this.onSwapCardDrop,
    this.onHandCardTap,
    this.onPlotCardTap,
    this.onAssignmentCardTap,
    this.onInvalidHandCardTap,
    this.canUndo = false,
    this.onUndo,
    this.onNewGame,
    this.onReturnToLobby,
    this.onCopyGameResult,
    this.onSaveGameLog,
    this.gameLogActions = const [],
    this.gameReactions = const [],
    this.hasUnreadLogMessages = false,
    this.canSendReaction = false,
    this.onReaction,
    this.activeReaction,
    this.turnDeadlineAt,
    this.serverTime,
    this.gameOverReturnsToLobby = false,
    this.onTutorial,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.minimalSettings = false,
    this.soundEnabled = true,
    this.onSoundEnabledChanged,
    this.onAnimationSpeedChanged,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    this.currentProfileUserID,
    this.comradeUserIDs = const {},
    this.incomingComradeRequestUserIDs = const {},
    this.outgoingComradeRequestUserIDs = const {},
    this.onComradeRequestToUser,
    this.suppressPlanningOverlay = false,
    this.compact = false,
    required this.language,
    required this.appearance,
    this.cardBack = KolkhozCardBack.classic,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final ResponsiveBoardMetrics metrics;
  final double? fieldPlanBoardWidth;
  final double? fieldPlanBoardHeight;
  final double fieldPlanBoardLeftInset;
  final int? fieldPlanEnvironmentPage;
  final bool heroOfSovietUnion;
  final ValueChanged<LegalAction>? onAction;
  final ValueChanged<String>? onPanelSelected;
  final ValueChanged<String>? onSwapHandCardTap;
  final SwapCardDropCallback? onSwapCardDrop;
  final ValueChanged<String>? onHandCardTap;
  final void Function(String cardID, String zone)? onPlotCardTap;
  final ValueChanged<String>? onAssignmentCardTap;
  final VoidCallback? onInvalidHandCardTap;
  final bool canUndo;
  final VoidCallback? onUndo;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onCopyGameResult;
  final VoidCallback? onSaveGameLog;
  final List<EngineAction> gameLogActions;
  final List<OnlineReaction> gameReactions;
  final bool hasUnreadLogMessages;
  final bool canSendReaction;
  final ValueChanged<String>? onReaction;
  final OnlineReaction? activeReaction;
  final double? turnDeadlineAt;
  final double? serverTime;
  final bool gameOverReturnsToLobby;
  final VoidCallback? onTutorial;
  final GameAnimationSpeed animationSpeed;
  final bool minimalSettings;
  final bool soundEnabled;
  final ValueChanged<bool>? onSoundEnabledChanged;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;
  final String? currentProfileUserID;
  final Set<String> comradeUserIDs;
  final Set<String> incomingComradeRequestUserIDs;
  final Set<String> outgoingComradeRequestUserIDs;
  final Future<void> Function(String userID)? onComradeRequestToUser;
  final bool suppressPlanningOverlay;
  final bool compact;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final KolkhozCardBack cardBack;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;

  @override
  Widget build(BuildContext context) {
    final fieldPlanEnvironmentActive = fieldPlanEnvironmentPage != null;
    final fullBleedChrome = !compact && !fieldPlanEnvironmentActive;
    final topInfoHeight = fieldPlanEnvironmentActive || fullBleedChrome
        ? 0.0
        : metrics.topInfoHeight;
    final fieldPlanTransitionProgress = BrigadeFieldsScope.transitionProgressOf(
      context,
    );
    final fieldPlanCameraPosition = BrigadeFieldsScope.cameraPositionOf(
      context,
    );
    final fieldPlanFocusedSurface = BrigadeFieldsScope.focusedSurfaceOf(
      context,
    );
    final fieldPlanFocusProgress = BrigadeFieldsScope.focusProgressOf(context);
    final fieldPlanFocusHandler = BrigadeFieldsScope.focusSurfaceHandlerOf(
      context,
    );
    final handActionsEnabled =
        model.panels.active == actionPanelForPhase(model.table.phase) ||
        (model.table.phase == phaseAssignment &&
            model.panels.active == panelJobs);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? metrics.playAreaHorizontalPadding : 0,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final denseFullBleedChrome =
              fullBleedChrome && constraints.maxHeight < 500;
          final preferredPanelHeight = compact || fullBleedChrome
              ? null
              : activePanelPreferredHeight(
                  model: model,
                  tokens: tokens,
                  width: constraints.maxWidth,
                );
          final gameOver = model.table.phase == phaseGameOver;
          final remainingHeight = math.max(
            0.0,
            constraints.maxHeight - topInfoHeight,
          );
          final fullBleedHandTrayHeight = fullBleedChrome && !gameOver
              ? math.min(
                  remainingHeight,
                  metrics.fullBleedHandTrayLayoutHeightForBoardHeight(
                    constraints.maxHeight,
                  ),
                )
              : null;
          final panelHeight = gameOver
              ? remainingHeight
              : fullBleedHandTrayHeight != null
              ? math.max(0.0, remainingHeight - fullBleedHandTrayHeight)
              : preferredPanelHeight == null
              ? null
              : math.max(
                  0.0,
                  math.min(
                    remainingHeight - metrics.handTrayHeight,
                    preferredPanelHeight + metrics.panelContentBottomPadding,
                  ),
                );
          final handTrayHeight = gameOver
              ? 0.0
              : fullBleedHandTrayHeight ??
                    (preferredPanelHeight == null
                        ? metrics.handTrayLayoutHeightForBoardHeight(
                            constraints.maxHeight,
                          )
                        : clampDouble(
                            remainingHeight - panelHeight!,
                            metrics.handTrayHeight,
                            handTrayLayoutHeightMax,
                          ));
          final handTrayVisibleHeight = gameOver
              ? 0.0
              : metrics.handTrayVisibleHeightForLayoutHeight(handTrayHeight);
          final denseMenuButtonSize = denseFullBleedChrome
              ? clampDouble(
                  (handTrayHeight - 2) / 2,
                  28,
                  metrics.railButtonSize,
                )
              : null;
          return PlanningTrumpFocusHost(
            model: model,
            builder:
                (
                  context,
                  planningTrumpFocusedSuit,
                  planningTrumpAction,
                  onPlanningTrumpActionSelected,
                  onPlanningTrumpSuitHovered,
                  onPlanningRewardsRevealed,
                ) {
                  final activePanelWithFocus = IgnorePointer(
                    ignoring: fieldPlanTransitionProgress != null,
                    child: Stack(
                      children: [
                        if (fieldPlanEnvironmentPage == null)
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: playAreaBackdropDecoration(tokens),
                            ),
                          ),
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.only(
                              bottom: metrics.panelContentBottomPadding,
                            ),
                            child: ActivePanelView(
                              model: model,
                              tokens: tokens,
                              heroOfSovietUnion: heroOfSovietUnion,
                              onAction: onAction,
                              onHandCardTap: onHandCardTap,
                              onPlotCardTap: onPlotCardTap,
                              onSwapCardDrop: onSwapCardDrop,
                              onNewGame: onNewGame,
                              onReturnToLobby: onReturnToLobby,
                              onCopyGameResult: onCopyGameResult,
                              onSaveGameLog: onSaveGameLog,
                              gameLogActions: gameLogActions,
                              gameReactions: gameReactions,
                              activeReaction: activeReaction,
                              gameOverReturnsToLobby: gameOverReturnsToLobby,
                              onTutorial: onTutorial,
                              animationSpeed: animationSpeed,
                              minimalSettings: minimalSettings,
                              soundEnabled: soundEnabled,
                              onSoundEnabledChanged: onSoundEnabledChanged,
                              onAnimationSpeedChanged: onAnimationSpeedChanged,
                              confirmNewGame: confirmNewGame,
                              onConfirmNewGameChanged: onConfirmNewGameChanged,
                              confirmMainMenu: confirmMainMenu,
                              onConfirmMainMenuChanged:
                                  onConfirmMainMenuChanged,
                              showInvalidTapHints: showInvalidTapHints,
                              onShowInvalidTapHintsChanged:
                                  onShowInvalidTapHintsChanged,
                              language: language,
                              appearance: appearance,
                              cardBack: cardBack,
                              compact: compact,
                              planningTrumpFocusedSuit:
                                  planningTrumpFocusedSuit,
                              onPlanningTrumpActionSelected:
                                  onPlanningTrumpActionSelected,
                              currentProfileUserID: currentProfileUserID,
                              comradeUserIDs: comradeUserIDs,
                              incomingComradeRequestUserIDs:
                                  incomingComradeRequestUserIDs,
                              outgoingComradeRequestUserIDs:
                                  outgoingComradeRequestUserIDs,
                              onComradeRequestToUser: onComradeRequestToUser,
                              onLanguageToggle: onLanguageToggle,
                              onAppearanceToggle: onAppearanceToggle,
                              onCardBackChanged: onCardBackChanged,
                              fieldPlanBoardWidth: fieldPlanBoardWidth,
                              fieldPlanBoardHeight: fieldPlanBoardHeight,
                              fieldPlanBoardLeftInset:
                                  fieldPlanBoardLeftInset +
                                  metrics.playAreaHorizontalPadding,
                              fieldPlanBoardTopInset: topInfoHeight,
                              fieldPlanEnvironmentPage:
                                  fieldPlanEnvironmentPage,
                            ),
                          ),
                        ),
                        if (model.panels.active == panelBrigade &&
                            model.table.phase == phasePlanning &&
                            !suppressPlanningOverlay)
                          Positioned.fill(
                            key: const Key('planning-phase-overlay'),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: ColoredBox(
                                      color: tokens.colors.black.withValues(
                                        alpha: 0.22,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  key: const Key(
                                    'planning-phase-content-bounds',
                                  ),
                                  left: 0,
                                  top: fullBleedChrome
                                      ? planningPhaseOverlayTopClearance(
                                          metrics,
                                        )
                                      : 0,
                                  right: 0,
                                  bottom: 0,
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final size = constraints.biggest;
                                      final inset =
                                          planningPhaseOverlayInsetForSize(
                                            size,
                                          );
                                      final placement =
                                          planningPhaseOverlayPlacementForSize(
                                            size,
                                            panelWidth:
                                                planningRewardPanelWidth(
                                                  baseCardWidth:
                                                      tokens.card.small.width,
                                                  cardScale:
                                                      planningRewardCardScale,
                                                  columnCount: 4,
                                                ),
                                          );
                                      final availableWidth = math.max(
                                        0.0,
                                        size.width - inset * 2,
                                      );
                                      final rewardColumnCount =
                                          placement ==
                                              PlanningPhaseOverlayPlacement.top
                                          ? planningRewardColumnCountForWidth(
                                              availableWidth: availableWidth,
                                              baseCardWidth:
                                                  tokens.card.small.width,
                                            )
                                          : 4;
                                      final rewardCardScale =
                                          placement ==
                                              PlanningPhaseOverlayPlacement.top
                                          ? planningRewardCardScaleForWidth(
                                              availableWidth: availableWidth,
                                              baseCardWidth:
                                                  tokens.card.small.width,
                                              columnCount: rewardColumnCount,
                                            )
                                          : planningRewardCardScale;
                                      final panel = PlanningPhasePanel(
                                        model: model,
                                        tokens: tokens,
                                        language: language,
                                        focusedSuit: planningTrumpFocusedSuit,
                                        onAction: (action) =>
                                            dispatchPlanningPanelAction(
                                              action: action,
                                              onRewardAction: onAction,
                                              onTrumpActionSelected:
                                                  onPlanningTrumpActionSelected,
                                            ),
                                        onSuitHovered:
                                            onPlanningTrumpSuitHovered,
                                        onRewardsRevealed:
                                            onPlanningRewardsRevealed,
                                        rewardCardScale: rewardCardScale,
                                        rewardColumnCount: rewardColumnCount,
                                      );
                                      return Stack(
                                        key: const Key(
                                          'planning-phase-panel-position',
                                        ),
                                        children: [
                                          if (placement ==
                                              PlanningPhaseOverlayPlacement
                                                  .leading)
                                            Positioned(
                                              key: const Key(
                                                'planning-phase-panel-insets',
                                              ),
                                              left: inset,
                                              top: inset,
                                              bottom: inset,
                                              child: FittedBox(
                                                key: const Key(
                                                  'planning-phase-panel-fit',
                                                ),
                                                fit: BoxFit.contain,
                                                alignment: Alignment.centerLeft,
                                                child: panel,
                                              ),
                                            )
                                          else
                                            Positioned(
                                              key: const Key(
                                                'planning-phase-panel-insets',
                                              ),
                                              left: inset,
                                              top: inset,
                                              right: inset,
                                              child: FittedBox(
                                                key: const Key(
                                                  'planning-phase-panel-fit',
                                                ),
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.topCenter,
                                                child: panel,
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Positioned.fill(
                          child: IgnorePointer(
                            child: Opacity(
                              opacity: 0,
                              child: StaticHeroJobMotionTargets(),
                            ),
                          ),
                        ),
                        if (!fieldPlanEnvironmentActive) ...[
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: BoardSeparator(
                              tokens: tokens,
                              thickness: metrics.playAreaSeparatorThickness,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: BoardSeparator(
                              tokens: tokens,
                              thickness: metrics.playAreaSeparatorThickness,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (fieldPlanEnvironmentPage case final page?)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          bottom: handTrayHeight,
                          child: FieldPlanWorldScene(
                            key: const Key('field-plan-world-scene'),
                            cameraPosition: fieldPlanCameraPosition,
                            overlayPage: page,
                            focusedSurfaceID: fieldPlanFocusedSurface,
                            focusProgress: fieldPlanFocusProgress,
                            onFocusSurface: fieldPlanFocusHandler ?? (_) {},
                            overlay: activePanelWithFocus,
                          ),
                        ),
                      Column(
                        children: [
                          if (topInfoHeight > 0)
                            SizedBox(height: topInfoHeight),
                          if (panelHeight == null)
                            Expanded(
                              child: fieldPlanEnvironmentActive
                                  ? const SizedBox.expand()
                                  : activePanelWithFocus,
                            )
                          else
                            SizedBox(
                              height: panelHeight,
                              child: fieldPlanEnvironmentActive
                                  ? const SizedBox.expand()
                                  : activePanelWithFocus,
                            ),
                          if (!gameOver)
                            SizedBox(
                              height: handTrayHeight,
                              child: OverflowBox(
                                alignment: Alignment.topCenter,
                                minHeight: handTrayVisibleHeight,
                                maxHeight: handTrayVisibleHeight,
                                child: MotionTrackedRegion(
                                  motionKey: handCardMotionSourceKey(
                                    localSeat(model).id,
                                  ),
                                  child: HandTray(
                                    model: model,
                                    tokens: tokens,
                                    language: language,
                                    visibleTrayHeight: handTrayVisibleHeight,
                                    actionsEnabled: handActionsEnabled,
                                    leadingInset: fullBleedChrome
                                        ? denseFullBleedChrome
                                              ? denseMenuButtonSize! +
                                                    metrics
                                                        .playAreaHorizontalPadding +
                                                    4
                                              : metrics.railButtonSize +
                                                    metrics
                                                        .playAreaHorizontalPadding +
                                                    metrics.railSpacing
                                        : 0,
                                    planningTrumpFocusedSuit:
                                        planningTrumpFocusedSuit,
                                    confirmActionOverride: planningTrumpAction,
                                    onAction: onAction,
                                    onPanelSelected: onPanelSelected,
                                    onSwapHandCardTap: onSwapHandCardTap,
                                    onSwapCardDrop: onSwapCardDrop,
                                    onHandCardTap: onHandCardTap,
                                    onAssignmentCardTap: onAssignmentCardTap,
                                    onInvalidHandCardTap: onInvalidHandCardTap,
                                    canUndo: canUndo,
                                    onUndo: onUndo,
                                    contentOverride:
                                        model.panels.active == panelLog
                                        ? ReactionTray(
                                            tokens: tokens,
                                            language: language,
                                            enabled: canSendReaction,
                                            onReaction: onReaction,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (!fieldPlanEnvironmentActive && !gameOver)
                        Positioned(
                          top: fullBleedChrome
                              ? metrics.playAreaHorizontalPadding
                              : 0,
                          left: 0,
                          right: 0,
                          child: compact
                              ? SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: math.max(640, constraints.maxWidth),
                                    child: TopInfoStrip(
                                      model: model,
                                      tokens: tokens,
                                      metrics: metrics,
                                      language: language,
                                      animationSpeed: animationSpeed,
                                      onAction: onAction,
                                      turnDeadlineAt: turnDeadlineAt,
                                      serverTime: serverTime,
                                    ),
                                  ),
                                )
                              : TopInfoStrip(
                                  model: model,
                                  tokens: tokens,
                                  metrics: metrics,
                                  language: language,
                                  animationSpeed: animationSpeed,
                                  onAction: onAction,
                                  turnDeadlineAt: turnDeadlineAt,
                                  serverTime: serverTime,
                                  floating: true,
                                  includeYear: true,
                                ),
                        ),
                      if (fullBleedChrome && !gameOver)
                        Positioned(
                          left: metrics.playAreaHorizontalPadding,
                          bottom: 0,
                          child: BoardViewMenu(
                            activePanel: model.panels.active,
                            actionPanel: actionPanelForPhase(model.table.phase),
                            tokens: tokens,
                            metrics: metrics,
                            language: language,
                            hasUnreadLogMessages: hasUnreadLogMessages,
                            dense: denseFullBleedChrome,
                            denseButtonSize: denseMenuButtonSize,
                            onPanelSelected: onPanelSelected,
                          ),
                        ),
                    ],
                  );
                },
          );
        },
      ),
    );
  }
}

class PlanningTrumpFocusHost extends StatefulWidget {
  const PlanningTrumpFocusHost({
    required this.model,
    required this.builder,
    super.key,
  });

  final TableViewModel model;
  final Widget Function(
    BuildContext context,
    String? focusedSuit,
    LegalAction? selectedAction,
    ValueChanged<LegalAction> onActionSelected,
    ValueChanged<String?> onSuitHovered,
    VoidCallback onRewardsRevealed,
  )
  builder;

  @override
  State<PlanningTrumpFocusHost> createState() => _PlanningTrumpFocusHostState();
}

void dispatchPlanningPanelAction({
  required LegalAction action,
  required ValueChanged<LegalAction>? onRewardAction,
  required ValueChanged<LegalAction> onTrumpActionSelected,
}) {
  if (action.kind == actionAssignReward) {
    onRewardAction?.call(action);
    return;
  }
  onTrumpActionSelected(action);
}

class _PlanningTrumpFocusHostState extends State<PlanningTrumpFocusHost> {
  final math.Random selectorRandom = math.Random();
  Timer? selectorTimer;
  int selectorIndex = 0;
  LegalAction? selectedAction;
  String? hoveredSuit;
  bool rewardsRevealed = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    syncSelectorTimer();
  }

  @override
  void didUpdateWidget(PlanningTrumpFocusHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSelectorIsAI = planningTrumpSelectorIsAI(oldWidget.model);
    final nextSelectorIsAI = planningTrumpSelectorIsAI(widget.model);
    final planningPhaseChanged =
        oldWidget.model.table.phase != widget.model.table.phase;
    final selectorContextChanged =
        oldSelectorIsAI != nextSelectorIsAI ||
        oldWidget.model.table.currentPlayerID !=
            widget.model.table.currentPlayerID ||
        planningPhaseChanged;
    if (selectorContextChanged) {
      selectedAction = null;
      hoveredSuit = null;
    }
    if (planningPhaseChanged) {
      rewardsRevealed = false;
    }
    if (selectorContextChanged ||
        planningTrumpSelectionIsReadyForAI(oldWidget.model) !=
            planningTrumpSelectionIsReadyForAI(widget.model)) {
      syncSelectorTimer();
    }
  }

  @override
  void dispose() {
    selectorTimer?.cancel();
    super.dispose();
  }

  void syncSelectorTimer() {
    selectorTimer?.cancel();
    selectorTimer = null;
    final motion = GameMotion.of(context);
    if (!planningTrumpSelectionIsReadyForAI(widget.model) ||
        !rewardsRevealed ||
        !motion.enabled) {
      return;
    }
    selectorIndex = selectorRandom.nextInt(displaySuitOrder.length);
    selectorTimer = Timer.periodic(motion.trumpSelectorHop, (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        var nextIndex = selectorRandom.nextInt(displaySuitOrder.length);
        if (displaySuitOrder.length > 1 && nextIndex == selectorIndex) {
          nextIndex = (nextIndex + 1) % displaySuitOrder.length;
        }
        selectorIndex = nextIndex;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final focusedSuit =
        planningTrumpSelectionIsReadyForAI(widget.model) && rewardsRevealed
        ? displaySuitOrder[selectorIndex]
        : hoveredSuit ??
              (selectedAction?.kind == actionSetTrump
                  ? selectedAction!.engineAction.suit
                  : null);
    return widget.builder(
      context,
      focusedSuit,
      selectedAction,
      (action) => setState(() {
        selectedAction = action.kind == actionSetTrump ? action : null;
        hoveredSuit = null;
      }),
      (suit) {
        if (planningTrumpSelectionIsReadyForAI(widget.model) ||
            hoveredSuit == suit) {
          return;
        }
        setState(() => hoveredSuit = suit);
      },
      () {
        if (rewardsRevealed) {
          return;
        }
        setState(() => rewardsRevealed = true);
        syncSelectorTimer();
      },
    );
  }
}

class TopInfoStrip extends StatefulWidget {
  const TopInfoStrip({
    required this.model,
    required this.tokens,
    required this.metrics,
    required this.language,
    required this.animationSpeed,
    this.onAction,
    this.turnDeadlineAt,
    this.serverTime,
    this.floating = false,
    this.includeYear = false,
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final ResponsiveBoardMetrics metrics;
  final KolkhozLanguage language;
  final GameAnimationSpeed animationSpeed;
  final ValueChanged<LegalAction>? onAction;
  final double? turnDeadlineAt;
  final double? serverTime;
  final bool floating;
  final bool includeYear;

  @override
  State<TopInfoStrip> createState() => _TopInfoStripState();
}

class _TopInfoStripState extends State<TopInfoStrip> {
  final Map<String, MenuController> jobMenuControllers = {
    for (final suit in displaySuitOrder) suit: MenuController(),
  };
  String? openJobSuit;

  @override
  void didUpdateWidget(TopInfoStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.model.panels.active == panelJobs && openJobSuit != null) {
      closeJobMenu();
    } else if (openJobSuit != null &&
        !widget.model.table.jobs.any((job) => job.suit == openJobSuit)) {
      closeJobMenu();
    }
  }

  void toggleJobMenu(String suit) {
    final controller = jobMenuControllers[suit]!;
    if (openJobSuit == suit) {
      controller.close();
      return;
    }
    closeJobMenu();
    controller.open();
  }

  void closeJobMenu() {
    final suit = openJobSuit;
    if (suit != null) {
      jobMenuControllers[suit]?.close();
    }
  }

  Widget buildJobMenu(Job job, Widget gauge) {
    final suit = job.suit;
    final screenSize = MediaQuery.sizeOf(context);
    final width = math.min(240.0, screenSize.width - 16);
    final height = math.min(320.0, screenSize.height * 0.56);
    return MenuAnchor(
      controller: jobMenuControllers[suit],
      alignmentOffset: const Offset(0, 7),
      consumeOutsideTap: false,
      onOpen: () => setState(() => openJobSuit = suit),
      onClose: () {
        if (mounted && openJobSuit == suit) {
          setState(() => openJobSuit = null);
        }
      },
      style: MenuStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        fixedSize: WidgetStatePropertyAll(Size(width, height)),
      ),
      menuChildren: [
        SizedBox(
          key: ValueKey('job-gauge-overlay-$suit'),
          width: width,
          height: height,
          child: JobTile(
            job: job,
            assignmentPhase: false,
            trump: widget.model.table.trump,
            tokens: widget.tokens,
            language: widget.language,
          ),
        ),
      ],
      builder: (context, controller, child) => gauge,
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final tokens = widget.tokens;
    final metrics = widget.metrics;
    final localPlayer = localSeat(model);
    final jobs = jobsInDisplayOrder(model.table.jobs);
    final showJobGauges = model.panels.active != panelJobs;
    final cellarScore = localPlayer.plot.hidden.fold<int>(
      0,
      (score, card) => score + card.value,
    );
    final plotScore = localPlayer.plot.revealed.fold<int>(
      0,
      (score, card) => score + card.value,
    );
    final showTurnClock = widget.turnDeadlineAt != null;
    final topInfo = tokens.layout.topInfo;
    return SizedBox(
      height: metrics.topInfoHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rowSpacing = clampDouble(
            constraints.maxWidth * topInfo.rowSpacingFactor,
            topInfo.rowSpacingMin,
            topInfo.rowSpacingMax,
          );
          final gaugeWidth = clampDouble(
            constraints.maxWidth * topInfo.gaugeWidthFactor,
            topInfo.gaugeWidthMin,
            topInfo.gaugeWidthMax,
          );
          final gaugeHeight = clampDouble(
            constraints.maxHeight * topInfo.gaugeHeightFactor,
            topInfo.gaugeHeightMin,
            topInfo.gaugeHeightMax,
          );
          final gaugeSpacing = clampDouble(
            constraints.maxWidth * topInfo.gaugeSpacingFactor,
            topInfo.gaugeSpacingMin,
            topInfo.gaugeSpacingMax,
          );
          final gaugeFrameWidth =
              gaugeWidth * topInfo.gaugeFrameWidthMultiplier;
          final gaugesWidth = showJobGauges
              ? gaugeFrameWidth * jobs.length + gaugeSpacing * (jobs.length - 1)
              : 0.0;
          final scoreWidth = clampDouble(
            constraints.maxWidth * topInfo.scoreWidthFactor,
            topInfo.scoreWidthMin,
            topInfo.scoreWidthMax,
          );
          final scoreGroupWidth = scoreWidth * 2 + rowSpacing;
          final yearWidth = widget.includeYear
              ? metrics.railButtonSize + rowSpacing
              : 0.0;
          final horizontalPadding = widget.floating ? 8.0 : 0.0;
          final contentWidth = showJobGauges
              ? yearWidth +
                    gaugesWidth +
                    scoreGroupWidth +
                    rowSpacing +
                    (showTurnClock ? scoreWidth + rowSpacing * 2 : 0)
              : math.max(0, constraints.maxWidth - horizontalPadding * 2);

          return ClipRect(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: widget.floating
                  ? Alignment.center
                  : Alignment.centerLeft,
              child: Container(
                width: contentWidth + horizontalPadding * 2,
                height: constraints.maxHeight,
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Row(
                  spacing: rowSpacing,
                  children: [
                    if (widget.includeYear)
                      RailStatusIcon(
                        asset: fieldPlanYearIconPath(model.table.year),
                        label: widget.language.strings
                            .lowerbaractionsYearValue1(
                              value1: model.table.year,
                            ),
                        tokens: tokens,
                        metrics: metrics,
                      ),
                    if (showJobGauges)
                      SizedBox(
                        width: gaugesWidth,
                        height: gaugeHeight,
                        child: Row(
                          spacing: gaugeSpacing,
                          children: [
                            for (final job in jobs)
                              SizedBox(
                                width: gaugeFrameWidth,
                                child: Center(
                                  child: buildJobMenu(
                                    job,
                                    _TopInfoJobGaugeControl(
                                      model: model,
                                      job: job,
                                      tokens: tokens,
                                      language: widget.language,
                                      gaugeWidth:
                                          gaugeWidth *
                                          topInfo.gaugeContentWidthMultiplier,
                                      gaugeHeight: gaugeHeight,
                                      expanded: openJobSuit == job.suit,
                                      onInspect: () => toggleJobMenu(job.suit),
                                      onAction: widget.onAction,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (!showJobGauges) const Spacer(),
                    SizedBox(
                      width: scoreGroupWidth,
                      child: Row(
                        spacing: rowSpacing,
                        children: [
                          SizedBox(
                            width: scoreWidth,
                            child: _TopInfoUnderlay(
                              tokens: tokens,
                              child: TopInfoCell(
                                icon: fieldPlanCellarIconPath,
                                value: '$cellarScore',
                                iconSize: gaugeHeight * 0.8,
                                contentSpacing: rowSpacing,
                                height: gaugeHeight,
                                tokens: tokens,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: scoreWidth,
                            child: _TopInfoUnderlay(
                              tokens: tokens,
                              child: TopInfoCell(
                                icon: fieldPlanPlotIconPath,
                                value: '$plotScore',
                                iconSize: gaugeHeight * 0.8,
                                contentSpacing: rowSpacing,
                                height: gaugeHeight,
                                tokens: tokens,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showTurnClock) ...[
                      if (showJobGauges) const Spacer(),
                      SizedBox(
                        key: const Key('online-turn-clock'),
                        width: scoreWidth,
                        child: DeadlineCountdownBuilder(
                          deadlineEpochSeconds: widget.turnDeadlineAt,
                          serverEpochSeconds: widget.serverTime,
                          builder: (context, seconds) => _TopInfoUnderlay(
                            tokens: tokens,
                            child: TopInfoCell(
                              icon:
                                  'assets/art/field_plan/shared/pictograms/'
                                  'turn-timer-clock.png',
                              value: '${seconds ?? 0}s',
                              iconSize: gaugeHeight * 0.68,
                              contentSpacing: rowSpacing,
                              height: gaugeHeight,
                              tokens: tokens,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TopInfoUnderlay extends StatelessWidget {
  const _TopInfoUnderlay({required this.tokens, required this.child});

  final DesignTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.table.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(tokens.radius.sm),
        border: Border.all(color: tokens.colors.gold.withValues(alpha: 0.62)),
      ),
      child: child,
    );
  }
}

class _TopInfoJobGaugeControl extends StatelessWidget {
  const _TopInfoJobGaugeControl({
    required this.model,
    required this.job,
    required this.tokens,
    required this.language,
    required this.gaugeWidth,
    required this.gaugeHeight,
    required this.expanded,
    required this.onInspect,
    this.onAction,
  });

  final TableViewModel model;
  final Job job;
  final DesignTokens tokens;
  final KolkhozLanguage language;
  final double gaugeWidth;
  final double gaugeHeight;
  final bool expanded;
  final VoidCallback onInspect;
  final ValueChanged<LegalAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final control = TactileButton(
      key: ValueKey('job-gauge-button-${job.suit}'),
      onPressed: onInspect,
      semanticLabel: '${language.suitName(job.suit)} job',
      semanticExpanded: expanded,
      pressTravel: 2,
      hoverLift: -1,
      hoverScale: 1.025,
      child: MotionTrackedRegion(
        motionKey: jobGaugeMotionTargetKey(job.suit),
        child: JobGauge(
          job: job,
          highlighted: model.table.trump == job.suit,
          width: gaugeWidth,
          height: gaugeHeight,
          tokens: tokens,
          hideReward: model.table.phase == phasePlanning,
        ),
      ),
    );
    if (model.table.phase != phaseAssignment || onAction == null) {
      return control;
    }
    return CardDropTarget(
      key: ValueKey('assignment-gauge-drop-${job.suit}'),
      highlightColor: tokens.colors.green,
      borderRadius: tokens.radius.sm,
      dragFeedbackSize: Size(gaugeWidth, gaugeHeight),
      labelBuilder: assignmentCardDropLabel,
      accepts: (data) =>
          data.kind == CardDragKind.assignment &&
          data.phase == phaseAssignment &&
          assignmentActionForCardAndJob(model, data.cardID, job) != null,
      onAccepted: (data) {
        final action = assignmentActionForCardAndJob(model, data.cardID, job);
        if (action != null) {
          onAction!(action);
        }
      },
      child: control,
    );
  }
}

class TopInfoCell extends StatelessWidget {
  const TopInfoCell({
    required this.icon,
    required this.value,
    required this.tokens,
    required this.height,
    this.iconSize = 24,
    this.contentSpacing = 5,
    this.horizontalPadding = 6,
    super.key,
  });

  final String icon;
  final String value;
  final DesignTokens tokens;
  final double height;
  final double iconSize;
  final double contentSpacing;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Row(
          spacing: contentSpacing,
          children: [
            Image.asset(
              icon.startsWith('assets/') ? icon : 'assets/ui/Icons/$icon',
              width: iconSize,
              height: iconSize,
              filterQuality: icon.startsWith('assets/art/field_plan/')
                  ? FilterQuality.high
                  : FilterQuality.none,
              isAntiAlias: icon.startsWith('assets/art/field_plan/'),
            ),
            if (value.isNotEmpty)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ValueImpactSurface<String>(
                    value: value,
                    impactKey: 'top-info-$icon',
                    alignment: Alignment.centerLeft,
                    child: DisplayText(
                      value,
                      size: DisplayTextSize.cardRank,
                      variant: DisplayTextWeight.bold,
                      color: tokens.colors.gold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class JobGauge extends StatefulWidget {
  const JobGauge({
    required this.job,
    required this.highlighted,
    required this.width,
    required this.height,
    required this.tokens,
    this.hideReward = false,
    super.key,
  });

  final Job job;
  final bool highlighted;
  final double width;
  final double height;
  final DesignTokens tokens;
  final bool hideReward;

  @override
  State<JobGauge> createState() => _JobGaugeState();
}

class _JobGaugeState extends State<JobGauge>
    with SingleTickerProviderStateMixin {
  int deltaSerial = 0;
  CardMotionController? motionController;
  final Map<String, int> pendingCardDeltas = {};
  final List<_VisibleJobGaugeDelta> visibleDeltas = [];
  final LayerLink deltaLink = LayerLink();
  OverlayEntry? deltaOverlayEntry;
  bool deltaOverlayInserted = false;
  late final AnimationController impactController;

  @override
  void initState() {
    super.initState();
    impactController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = CardMotionScope.maybeOf(context)?.controller;
    if (identical(next, motionController)) {
      return;
    }
    motionController?.jobCardArrival.removeListener(_handleJobCardArrival);
    motionController = next;
    motionController?.jobCardArrival.addListener(_handleJobCardArrival);
  }

  @override
  void didUpdateWidget(JobGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previousCardIDs = {
      for (final card in oldWidget.job.assignedCards) card.id,
    };
    for (final card in widget.job.assignedCards) {
      if (!card.provisional && !previousCardIDs.contains(card.id)) {
        pendingCardDeltas[card.id] = card.value;
      }
    }
    if (deltaOverlayInserted) {
      deltaOverlayEntry?.markNeedsBuild();
    }
  }

  @override
  void dispose() {
    motionController?.jobCardArrival.removeListener(_handleJobCardArrival);
    if (deltaOverlayInserted) {
      deltaOverlayEntry?.remove();
    }
    impactController.dispose();
    super.dispose();
  }

  void _showDeltaOverlay() {
    if (deltaOverlayEntry != null) {
      if (deltaOverlayInserted) {
        deltaOverlayEntry!.markNeedsBuild();
      }
      return;
    }
    final entry = OverlayEntry(builder: _buildDeltaOverlay);
    deltaOverlayEntry = entry;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(deltaOverlayEntry, entry)) {
        return;
      }
      final overlay = Overlay.maybeOf(context);
      if (overlay == null) {
        deltaOverlayEntry = null;
        return;
      }
      overlay.insert(entry);
      deltaOverlayInserted = true;
    });
  }

  Widget _buildDeltaOverlay(BuildContext context) {
    final height = widget.height;
    return ExcludeSemantics(
      child: CompositedTransformFollower(
        link: deltaLink,
        targetAnchor: Alignment.topRight,
        followerAnchor: Alignment.topRight,
        offset: const Offset(-6, 0),
        showWhenUnlinked: false,
        child: SizedBox(
          width: 80,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (index, delta) in visibleDeltas.indexed)
                Positioned(
                  key: ValueKey(delta.serial),
                  right: 0,
                  top: index * 8,
                  child: JobGaugeDeltaBadge(
                    delta: delta.delta,
                    tokens: widget.tokens,
                    onDone: () => _removeVisibleDelta(delta.serial),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleJobCardArrival() {
    final arrival = motionController?.jobCardArrival.value;
    if (!mounted || arrival == null || arrival.suit != widget.job.suit) {
      return;
    }
    final delta = pendingCardDeltas.remove(arrival.cardID);
    if (delta == null) {
      return;
    }
    setState(() {
      visibleDeltas.add(
        _VisibleJobGaugeDelta(serial: deltaSerial++, delta: delta),
      );
    });
    _showDeltaOverlay();
    final motion = GameMotion.of(context);
    if (motion.enabled) {
      impactController
        ..duration = motion.jobGaugeImpact
        ..forward(from: 0);
    }
  }

  void _removeVisibleDelta(int serial) {
    if (!mounted) {
      return;
    }
    setState(
      () => visibleDeltas.removeWhere((entry) => entry.serial == serial),
    );
    if (visibleDeltas.isEmpty) {
      if (deltaOverlayInserted) {
        deltaOverlayEntry?.remove();
      }
      deltaOverlayEntry = null;
      deltaOverlayInserted = false;
    } else {
      if (deltaOverlayInserted) {
        deltaOverlayEntry?.markNeedsBuild();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final tokens = widget.tokens;
    final height = widget.height;
    final width = widget.width;
    final rewardMarkerWidth =
        height * tokens.layout.topInfo.rewardMarkerHeightMultiplier + 3;
    final containsWrecker = jobContainsWrecker(job);
    final pileEffectIconSize = height * 0.4;
    final nomenklaturaValues = jobNomenklaturaValues(job);
    final reward = widget.hideReward ? null : job.reward;
    final markerWidth =
        rewardMarkerWidth +
        (job.claimed ? 3 : 0) +
        (containsWrecker ? pileEffectIconSize + 2 : 0) +
        nomenklaturaValues.length * (pileEffectIconSize + 2);
    final pendingArrivalHours = pendingCardDeltas.values.fold<int>(
      0,
      (total, value) => total + value,
    );
    final displayedHours = math.max(
      0,
      displayedJobHours(job) - pendingArrivalHours,
    );
    final progress = (displayedHours / jobRequiredHours).clamp(0.0, 1.0);
    const paper = Color(0xffe2d1a8);
    const ink = Color(0xff2b2c26);
    const red = Color(0xffa82e21);
    const olive = Color(0xff6f7848);
    final accent = widget.highlighted ? red : olive;
    final trailingWidth = math.min(markerWidth, width * 0.42);
    return Builder(
      builder: (context) => CompositedTransformTarget(
        link: deltaLink,
        child: AnimatedBuilder(
          animation: impactController,
          child: SizedBox(
            width: width,
            height: height,
            child: Container(
              decoration: BoxDecoration(
                color: paper,
                border: Border.all(
                  color: widget.highlighted ? red : ink,
                  width: widget.highlighted ? 2 : 1.4,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x6613120f), offset: Offset(2, 2)),
                ],
              ),
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: 0.12,
                      child: Image.asset(
                        'assets/art/field_plan/shared/textures/paper-light.png',
                        fit: BoxFit.none,
                        repeat: ImageRepeat.repeat,
                        filterQuality: FilterQuality.low,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: math.max(3, height * 0.1),
                        child: ColoredBox(color: accent),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        height * 0.16,
                        2,
                        height * 0.1,
                        2,
                      ),
                      child: Row(
                        children: [
                          SuitMark(
                            key: job.claimed
                                ? ValueKey(
                                    'job-gauge-completed-suit-${job.suit}',
                                  )
                                : null,
                            suit: job.suit,
                            tokens: tokens,
                            size: height * 0.52,
                          ),
                          SizedBox(width: height * 0.1),
                          Container(
                            width: 1,
                            height: height * 0.58,
                            color: ink.withValues(alpha: 0.42),
                          ),
                          SizedBox(width: height * 0.1),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '$displayedHours/$jobRequiredHours',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    style: fieldPlanDisplayTextStyle.copyWith(
                                      color: widget.highlighted ? red : ink,
                                      fontSize: height * 0.46,
                                      height: 0.9,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                                SizedBox(height: math.max(1, height * 0.04)),
                                ClipRect(
                                  child: SizedBox(
                                    height: math.max(2, height * 0.07),
                                    child: ColoredBox(
                                      color: ink.withValues(alpha: 0.18),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: FractionallySizedBox(
                                          widthFactor: progress,
                                          child: ColoredBox(color: accent),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (trailingWidth > 0) ...[
                            SizedBox(width: height * 0.1),
                            Container(
                              width: 1,
                              height: height * 0.58,
                              color: ink.withValues(alpha: 0.42),
                            ),
                            SizedBox(
                              width: trailingWidth,
                              height: height,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    spacing: containsWrecker ? 2 : 0,
                                    children: [
                                      if (job.claimed)
                                        Image.asset(
                                          fieldPlanToolbarConfirmIconPath,
                                          width:
                                              height *
                                              tokens
                                                  .layout
                                                  .topInfo
                                                  .checkIconHeightMultiplier,
                                          height:
                                              height *
                                              tokens
                                                  .layout
                                                  .topInfo
                                                  .checkIconHeightMultiplier,
                                          filterQuality: FilterQuality.none,
                                        )
                                      else if (reward == null)
                                        Text(
                                          '—',
                                          style: fieldPlanDisplayTextStyle
                                              .copyWith(
                                                color: ink.withValues(
                                                  alpha: 0.6,
                                                ),
                                                fontSize: height * 0.42,
                                                height: 1,
                                              ),
                                        )
                                      else
                                        Row(
                                          key: ValueKey(
                                            'job-gauge-reward-${job.suit}',
                                          ),
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: 2,
                                          children: [
                                            Text(
                                              reward.rank,
                                              style: fieldPlanDisplayTextStyle
                                                  .copyWith(
                                                    color: ink,
                                                    fontSize: height * 0.38,
                                                    height: 1,
                                                  ),
                                            ),
                                            SuitMark(
                                              key: ValueKey(
                                                'job-gauge-reward-suit-${job.suit}',
                                              ),
                                              suit: reward.suit,
                                              tokens: tokens,
                                              size: height * 0.36,
                                            ),
                                          ],
                                        ),
                                      if (containsWrecker)
                                        Image.asset(
                                          fieldPlanVariantSaboteur
                                              .fieldPlanPath,
                                          key: ValueKey(
                                            'job-gauge-wrecker-${job.suit}',
                                          ),
                                          width: pileEffectIconSize,
                                          height: pileEffectIconSize,
                                          fit: BoxFit.contain,
                                          filterQuality: FilterQuality.none,
                                        ),
                                      for (final value in nomenklaturaValues)
                                        Image.asset(
                                          nomenklaturaPileIconAsset(value),
                                          key: ValueKey(
                                            'job-gauge-nomenklatura-$value-${job.suit}',
                                          ),
                                          width: pileEffectIconSize,
                                          height: pileEffectIconSize,
                                          fit: BoxFit.contain,
                                          filterQuality: FilterQuality.none,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          builder: (context, child) {
            final offsetY = _jobGaugeImpactOffset(impactController.value);
            final glowOpacity = _jobGaugeImpactGlow(impactController.value);
            return Transform.translate(
              key: ValueKey('job-gauge-impact-${job.suit}'),
              offset: Offset(0, offsetY),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  boxShadow: glowOpacity == 0
                      ? const []
                      : [
                          BoxShadow(
                            color: accent.withValues(alpha: glowOpacity),
                            blurRadius: 12,
                            spreadRadius: 3,
                          ),
                        ],
                ),
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}

double _jobGaugeImpactGlow(double value) =>
    value <= 0 || value >= 1 ? 0 : math.sin(math.pi * value) * 0.42;

double _jobGaugeImpactOffset(double value) {
  final clamped = value.clamp(0.0, 1.0);
  if (clamped <= 0 || clamped >= 1) {
    return 0;
  }
  if (clamped < 0.14) {
    return 4 * Curves.easeOutCubic.transform(clamped / 0.14);
  }
  if (clamped < 0.32) {
    return 4;
  }
  return 4 * (1 - Curves.easeOutCubic.transform((clamped - 0.32) / 0.68));
}

class _VisibleJobGaugeDelta {
  const _VisibleJobGaugeDelta({required this.serial, required this.delta});

  final int serial;
  final int delta;
}

class JobGaugeDeltaBadge extends StatelessWidget {
  const JobGaugeDeltaBadge({
    required this.delta,
    required this.tokens,
    required this.onDone,
    super.key,
  });

  final int delta;
  final DesignTokens tokens;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final motion = GameMotion.of(context);
    if (!motion.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onDone());
      return const SizedBox.shrink();
    }
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion.gaugeDelta,
      curve: GameMotion.gaugeDeltaCurve,
      onCompleted: onDone,
      builder: (context, value, child) => Opacity(
        opacity: (1 - value).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, jobGaugeDeltaDropDistance * value),
          child: child,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.panel,
          border: Border.all(color: tokens.colors.green, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: tokens.colors.black.withValues(alpha: 0.4),
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: Text(
            '+$delta',
            style: fieldPlanDisplayTextStyle.copyWith(
              color: tokens.colors.green,
              fontSize: 13,
              height: 0.9,
            ),
          ),
        ),
      ),
    );
  }
}

const jobGaugeDeltaDropDistance = 46.0;

class ActivePanelView extends StatelessWidget {
  const ActivePanelView({
    required this.model,
    required this.tokens,
    required this.heroOfSovietUnion,
    this.onAction,
    this.onHandCardTap,
    this.onPlotCardTap,
    this.onSwapCardDrop,
    this.onNewGame,
    this.onReturnToLobby,
    this.onCopyGameResult,
    this.onSaveGameLog,
    this.gameLogActions = const [],
    this.gameReactions = const [],
    this.activeReaction,
    this.gameOverReturnsToLobby = false,
    this.onTutorial,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.minimalSettings = false,
    this.soundEnabled = true,
    this.onSoundEnabledChanged,
    this.onAnimationSpeedChanged,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    required this.language,
    required this.appearance,
    this.cardBack = KolkhozCardBack.classic,
    this.compact = false,
    this.planningTrumpFocusedSuit,
    this.onPlanningTrumpActionSelected,
    this.currentProfileUserID,
    this.comradeUserIDs = const {},
    this.incomingComradeRequestUserIDs = const {},
    this.outgoingComradeRequestUserIDs = const {},
    this.onComradeRequestToUser,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    this.fieldPlanBoardWidth,
    this.fieldPlanBoardHeight,
    this.fieldPlanBoardLeftInset = 0,
    this.fieldPlanBoardTopInset = 0,
    this.fieldPlanEnvironmentPage,
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final bool heroOfSovietUnion;
  final ValueChanged<LegalAction>? onAction;
  final ValueChanged<String>? onHandCardTap;
  final void Function(String cardID, String zone)? onPlotCardTap;
  final SwapCardDropCallback? onSwapCardDrop;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onCopyGameResult;
  final VoidCallback? onSaveGameLog;
  final List<EngineAction> gameLogActions;
  final List<OnlineReaction> gameReactions;
  final OnlineReaction? activeReaction;
  final bool gameOverReturnsToLobby;
  final VoidCallback? onTutorial;
  final GameAnimationSpeed animationSpeed;
  final bool minimalSettings;
  final bool soundEnabled;
  final ValueChanged<bool>? onSoundEnabledChanged;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final KolkhozCardBack cardBack;
  final bool compact;
  final String? planningTrumpFocusedSuit;
  final ValueChanged<LegalAction>? onPlanningTrumpActionSelected;
  final String? currentProfileUserID;
  final Set<String> comradeUserIDs;
  final Set<String> incomingComradeRequestUserIDs;
  final Set<String> outgoingComradeRequestUserIDs;
  final Future<void> Function(String userID)? onComradeRequestToUser;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;
  final double? fieldPlanBoardWidth;
  final double? fieldPlanBoardHeight;
  final double fieldPlanBoardLeftInset;
  final double fieldPlanBoardTopInset;
  final int? fieldPlanEnvironmentPage;

  @override
  Widget build(BuildContext context) {
    if (model.table.phase == phaseGameOver) {
      return GameOverPlotPanel(
        model: model,
        tokens: tokens,
        language: language,
        onNewGame: onNewGame,
        onReturnToLobby: onReturnToLobby,
        onCopyGameResult: onCopyGameResult,
        onSaveGameLog: onSaveGameLog,
        returnsToLobby: gameOverReturnsToLobby,
      );
    }
    switch (model.panels.active) {
      case panelLog:
        return GameLogPanel(
          model: model,
          tokens: tokens,
          language: language,
          actions: gameLogActions,
          reactions: gameReactions,
        );
      case panelJobs:
        return StaticHeroGamePanel(
          kind: StaticHeroGamePanelKind.fields,
          model: model,
          tokens: tokens,
          language: language,
          compact: compact,
          heroOfSovietUnion: heroOfSovietUnion,
          showPlanningPanel: false,
          onAction: onAction,
        );
      case panelPlot:
        return StaticHeroGamePanel(
          kind: StaticHeroGamePanelKind.brigade,
          model: model,
          tokens: tokens,
          language: language,
          compact: compact,
          heroOfSovietUnion: heroOfSovietUnion,
          showPlanningPanel: false,
          planningTrumpFocusedSuit: planningTrumpFocusedSuit,
          onPlanningTrumpActionSelected: onPlanningTrumpActionSelected,
          onHandCardTap: onHandCardTap,
          onPlotCardTap: onPlotCardTap,
          onSwapCardDrop: onSwapCardDrop,
          currentProfileUserID: currentProfileUserID,
          comradeUserIDs: comradeUserIDs,
          incomingComradeRequestUserIDs: incomingComradeRequestUserIDs,
          outgoingComradeRequestUserIDs: outgoingComradeRequestUserIDs,
          onComradeRequestToUser: onComradeRequestToUser,
        );
      case panelNorth:
        return StaticHeroGamePanel(
          kind: StaticHeroGamePanelKind.north,
          model: model,
          tokens: tokens,
          language: language,
          compact: compact,
        );
      case panelOptions:
        return OptionsPanel(
          model: model,
          tokens: tokens,
          onNewGame: onNewGame,
          onReturnToLobby: onReturnToLobby,
          onTutorial: onTutorial,
          animationSpeed: animationSpeed,
          minimalSettings: minimalSettings,
          soundEnabled: soundEnabled,
          onSoundEnabledChanged: onSoundEnabledChanged,
          onAnimationSpeedChanged: onAnimationSpeedChanged,
          confirmNewGame: confirmNewGame,
          onConfirmNewGameChanged: onConfirmNewGameChanged,
          confirmMainMenu: confirmMainMenu,
          onConfirmMainMenuChanged: onConfirmMainMenuChanged,
          showInvalidTapHints: showInvalidTapHints,
          onShowInvalidTapHintsChanged: onShowInvalidTapHintsChanged,
          language: language,
          appearance: appearance,
          cardBack: cardBack,
          onLanguageToggle: onLanguageToggle,
          onAppearanceToggle: onAppearanceToggle,
          onCardBackChanged: onCardBackChanged,
        );
      default:
        return StaticHeroGamePanel(
          kind: StaticHeroGamePanelKind.brigade,
          model: model,
          tokens: tokens,
          language: language,
          compact: compact,
          heroOfSovietUnion: heroOfSovietUnion,
          showPlanningPanel: false,
          planningTrumpFocusedSuit: planningTrumpFocusedSuit,
          onPlanningTrumpActionSelected: onPlanningTrumpActionSelected,
          onHandCardTap: onHandCardTap,
          onPlotCardTap: onPlotCardTap,
          onSwapCardDrop: onSwapCardDrop,
          currentProfileUserID: currentProfileUserID,
          comradeUserIDs: comradeUserIDs,
          incomingComradeRequestUserIDs: incomingComradeRequestUserIDs,
          outgoingComradeRequestUserIDs: outgoingComradeRequestUserIDs,
          onComradeRequestToUser: onComradeRequestToUser,
        );
    }
  }
}
