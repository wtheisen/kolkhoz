import 'dart:ui' show clampDouble;

import 'package:flutter/material.dart';

import 'package:kolkhoz_app/src/app/settings/animation_speed.dart';
import 'package:kolkhoz_app/src/app/settings/settings.dart';
import 'package:kolkhoz_app/src/app/views/shared/chrome_button.dart';
import 'package:kolkhoz_app/src/app/views/shared/design_tokens.dart';
import 'package:kolkhoz_app/src/app/views/shared/field_plan_assets.dart';
import 'package:kolkhoz_app/src/app/views/shared/display_text.dart';
import 'package:kolkhoz_app/src/app/views/game/game_controller/models/render_model.dart';
import 'package:kolkhoz_app/src/app/views/shared/rule_content.dart';
import 'package:kolkhoz_app/src/app/views/game/views/components/board_widgets.dart';

const optionsPanelLocalPadding = EdgeInsets.only(top: 8);
const optionsPanelSurfaceMinHeight = 230.0;
const optionsMenuTabSpacing = 6.0;
const optionsMenuTabHeight = 32.0;
const optionsMenuTabIconSize = 18.0;
const optionsMenuTabContentSpacing = 5.0;
const optionsMenuSettingSpacing = 8.0;
const optionsMenuSettingPadding = EdgeInsets.symmetric(
  horizontal: 10,
  vertical: 7,
);
const optionsMenuSectionSpacingFactor = 0.035;
const optionsMenuSectionSpacingMin = 7.0;
const optionsMenuSectionSpacingMax = 10.0;
const optionsMenuActionsSpacing = 10.0;
const optionsMenuControlsSpacing = 8.0;
const optionsMenuRulesSpacing = 8.0;
const optionsMenuChromeToggleSpacing = 8.0;
const optionsMenuContentBottomPadding = 24.0;
const optionsMenuHeaderIconSize = 18.0;
const optionsMenuHeaderSpacing = 8.0;
const optionsMenuActionWidth = 170.0;
const optionsMenuActionHeight = 34.0;
const optionsMenuActionHorizontalPadding = 12.0;
const optionsMenuActionContentSpacing = 7.0;
const optionsMenuActionIconSize = 15.0;
const optionsChromeToggleWidth = 82.0;
const optionsChromeToggleHeight = 68.0;
const optionsChromeToggleIconSize = 25.0;
const optionsCardBackPreviewWidth = 34.0;
const optionsCardBackPreviewHeight = 48.0;
const optionsCardBackChoiceWidth = 60.0;
const optionsSessionTwoColumnMinWidth = 720.0;
const optionsSessionColumnSpacing = 16.0;

double optionsMenuSectionSpacing(double height) {
  return clampDouble(
    height * optionsMenuSectionSpacingFactor,
    optionsMenuSectionSpacingMin,
    optionsMenuSectionSpacingMax,
  );
}

String animationSpeedLabel(GameAnimationSpeed speed, KolkhozLanguage language) {
  return switch (speed) {
    GameAnimationSpeed.instant => language.strings.boardOptionspanelInstant,
    GameAnimationSpeed.fast => language.strings.boardOptionspanelFast,
    GameAnimationSpeed.normal => language.strings.boardOptionspanelNormal,
    GameAnimationSpeed.slow => language.strings.boardOptionspanelSlow,
  };
}

const optionsAnimationSpeedControlWidth = 246.0;
const optionsAnimationSpeedPadding = 6.0;
const optionsAnimationSpeedSpacing = 5.0;
const optionsAnimationSpeedSegmentHeight = 28.0;

const menuRuleBodyFontSize = 13.0;

enum OptionsMenuTab {
  assist,
  display,
  rules;

  String title(KolkhozLanguage language) {
    return switch (this) {
      OptionsMenuTab.assist => language.strings.boardOptionspanelAssist,
      OptionsMenuTab.display => language.strings.boardOptionspanelDisplay,
      OptionsMenuTab.rules => language.strings.boardOptionspanelRules,
    };
  }

  String get iconAsset {
    return switch (this) {
      OptionsMenuTab.assist =>
        'assets/art/field_plan/shared/pictograms/settings-assist.png',
      OptionsMenuTab.display =>
        'assets/art/field_plan/shared/pictograms/settings-display.png',
      OptionsMenuTab.rules =>
        'assets/art/field_plan/shared/pictograms/settings-rules.png',
    };
  }
}

class OptionsPanel extends StatefulWidget {
  const OptionsPanel({
    required this.model,
    required this.tokens,
    this.onNewGame,
    this.onReturnToLobby,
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
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    this.unlockedCardBacks = const {
      KolkhozCardBack.classic,
      KolkhozCardBack.harvest,
      KolkhozCardBack.granary,
      KolkhozCardBack.winter,
    },
    super.key,
  });

  final TableViewModel model;
  final DesignTokens tokens;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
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
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;
  final Set<KolkhozCardBack> unlockedCardBacks;

  @override
  State<OptionsPanel> createState() => _OptionsPanelState();
}

class _OptionsPanelState extends State<OptionsPanel> {
  OptionsMenuTab selectedTab = OptionsMenuTab.assist;

  @override
  Widget build(BuildContext context) {
    if (widget.minimalSettings) {
      return Padding(
        padding: optionsPanelLocalPadding,
        child: PanelStyleSurface(
          tokens: widget.tokens,
          constraints: const BoxConstraints(minWidth: double.infinity),
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            child: OptionsDisplayControls(
              tokens: widget.tokens,
              language: widget.language,
              appearance: widget.appearance,
              animationSpeed: widget.animationSpeed,
              soundEnabled: widget.soundEnabled,
              onSoundEnabledChanged: widget.onSoundEnabledChanged,
              onAnimationSpeedChanged: widget.onAnimationSpeedChanged,
              onLanguageToggle: widget.onLanguageToggle,
              onAppearanceToggle: widget.onAppearanceToggle,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: optionsPanelLocalPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : optionsPanelSurfaceMinHeight;
          final surfaceHeight = clampDouble(
            availableHeight,
            optionsPanelSurfaceMinHeight,
            double.infinity,
          );
          final sectionSpacing = optionsMenuSectionSpacing(surfaceHeight);
          return PanelStyleSurface(
            tokens: widget.tokens,
            constraints: BoxConstraints(
              minWidth: double.infinity,
              minHeight: surfaceHeight,
              maxHeight: surfaceHeight,
            ),
            padding: const EdgeInsets.all(12),
            child: KolkhozScrollbar(
              tokens: widget.tokens,
              childBuilder: (context, scrollController) =>
                  SingleChildScrollView(
                    controller: scrollController,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        right: 10,
                        bottom: optionsMenuContentBottomPadding,
                      ),
                      child: OptionsMenuContent(
                        tokens: widget.tokens,
                        language: widget.language,
                        appearance: widget.appearance,
                        cardBack: widget.cardBack,
                        selectedTab: selectedTab,
                        onTabSelected: (tab) =>
                            setState(() => selectedTab = tab),
                        sectionSpacing: sectionSpacing,
                        onNewGame: widget.onNewGame,
                        onReturnToLobby: widget.onReturnToLobby,
                        onTutorial: widget.onTutorial,
                        animationSpeed: widget.animationSpeed,
                        onAnimationSpeedChanged: widget.onAnimationSpeedChanged,
                        confirmNewGame: widget.confirmNewGame,
                        onConfirmNewGameChanged: widget.onConfirmNewGameChanged,
                        confirmMainMenu: widget.confirmMainMenu,
                        onConfirmMainMenuChanged:
                            widget.onConfirmMainMenuChanged,
                        showInvalidTapHints: widget.showInvalidTapHints,
                        onShowInvalidTapHintsChanged:
                            widget.onShowInvalidTapHintsChanged,
                        onLanguageToggle: widget.onLanguageToggle,
                        onAppearanceToggle: widget.onAppearanceToggle,
                        onCardBackChanged: widget.onCardBackChanged,
                      ),
                    ),
                  ),
            ),
          );
        },
      ),
    );
  }
}

class OptionsMenuContent extends StatelessWidget {
  const OptionsMenuContent({
    required this.tokens,
    required this.language,
    required this.appearance,
    this.cardBack = KolkhozCardBack.classic,
    required this.selectedTab,
    required this.onTabSelected,
    required this.sectionSpacing,
    this.onNewGame,
    this.onReturnToLobby,
    this.onTutorial,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.onAnimationSpeedChanged,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final KolkhozCardBack cardBack;
  final OptionsMenuTab selectedTab;
  final ValueChanged<OptionsMenuTab> onTabSelected;
  final double sectionSpacing;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onTutorial;
  final GameAnimationSpeed animationSpeed;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: sectionSpacing,
      children: [
        OptionsMenuHeader(tokens: tokens, language: language),
        OptionsMenuTabs(
          tokens: tokens,
          language: language,
          selectedTab: selectedTab,
          onTabSelected: onTabSelected,
        ),
        MechanicalPanelSwitcher(
          panelKey: selectedTab,
          expand: false,
          child: OptionsMenuTabBody(
            tokens: tokens,
            language: language,
            appearance: appearance,
            cardBack: cardBack,
            selectedTab: selectedTab,
            onNewGame: onNewGame,
            onReturnToLobby: onReturnToLobby,
            onTutorial: onTutorial,
            animationSpeed: animationSpeed,
            onAnimationSpeedChanged: onAnimationSpeedChanged,
            confirmNewGame: confirmNewGame,
            onConfirmNewGameChanged: onConfirmNewGameChanged,
            confirmMainMenu: confirmMainMenu,
            onConfirmMainMenuChanged: onConfirmMainMenuChanged,
            showInvalidTapHints: showInvalidTapHints,
            onShowInvalidTapHintsChanged: onShowInvalidTapHintsChanged,
            onLanguageToggle: onLanguageToggle,
            onAppearanceToggle: onAppearanceToggle,
            onCardBackChanged: onCardBackChanged,
          ),
        ),
      ],
    );
  }
}

class OptionsMenuTabs extends StatelessWidget {
  const OptionsMenuTabs({
    required this.tokens,
    required this.language,
    required this.selectedTab,
    required this.onTabSelected,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;
  final OptionsMenuTab selectedTab;
  final ValueChanged<OptionsMenuTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: optionsMenuTabSpacing,
      children: [
        for (final tab in OptionsMenuTab.values)
          Expanded(
            child: OptionsMenuTabButton(
              tokens: tokens,
              label: tab.title(language),
              iconAsset: tab.iconAsset,
              selected: selectedTab == tab,
              onPressed: () => onTabSelected(tab),
            ),
          ),
      ],
    );
  }
}

class OptionsMenuTabButton extends StatelessWidget {
  const OptionsMenuTabButton({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.iconAsset,
    super.key,
  });

  final DesignTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 120.0;
        final height = (width * 0.30).clamp(38.0, 52.0);
        final iconSize = (height * 0.72).clamp(24.0, 38.0);
        return Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: ChromeAssetButton(
            label: label,
            tokens: tokens,
            backgroundAsset: selected
                ? chromeButtonPrimaryAsset
                : chromeButtonSecondaryAsset,
            textColor: selected
                ? tokens.colors.onAccent
                : tokens.colors.cardInk,
            textSize: _optionsMenuTabTextSize(height),
            onPressed: onPressed,
            iconAsset: iconAsset,
            iconSize: iconSize,
            height: height,
            padding: EdgeInsets.symmetric(
              horizontal: (height * 0.08).clamp(3.0, 6.0),
            ),
            spacing: (height * 0.08).clamp(3.0, 5.0),
            expandLabel: false,
            selected: selected,
            semanticLabel: label,
          ),
        );
      },
    );
  }
}

DisplayTextSize _optionsMenuTabTextSize(double height) {
  final targetFontSize = height * 0.58;
  if (targetFontSize <= 10.5) {
    return DisplayTextSize.small;
  }
  if (targetFontSize <= 12) {
    return DisplayTextSize.caption2;
  }
  if (targetFontSize <= 15) {
    return DisplayTextSize.caption;
  }
  if (targetFontSize <= 18.5) {
    return DisplayTextSize.headline;
  }
  return DisplayTextSize.title;
}

class OptionsMenuTabBody extends StatelessWidget {
  const OptionsMenuTabBody({
    required this.tokens,
    required this.language,
    required this.appearance,
    this.cardBack = KolkhozCardBack.classic,
    required this.selectedTab,
    this.onNewGame,
    this.onReturnToLobby,
    this.onTutorial,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.onAnimationSpeedChanged,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final KolkhozCardBack cardBack;
  final OptionsMenuTab selectedTab;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onTutorial;
  final GameAnimationSpeed animationSpeed;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;

  @override
  Widget build(BuildContext context) {
    return switch (selectedTab) {
      OptionsMenuTab.assist => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          OptionsSessionControls(
            tokens: tokens,
            language: language,
            onNewGame: onNewGame,
            onReturnToLobby: onReturnToLobby,
            onTutorial: onTutorial,
            confirmNewGame: confirmNewGame,
            onConfirmNewGameChanged: onConfirmNewGameChanged,
            confirmMainMenu: confirmMainMenu,
            onConfirmMainMenuChanged: onConfirmMainMenuChanged,
          ),
          Divider(color: tokens.colors.gold.withValues(alpha: 0.28)),
          OptionsAssistControls(
            tokens: tokens,
            language: language,
            showInvalidTapHints: showInvalidTapHints,
            onShowInvalidTapHintsChanged: onShowInvalidTapHintsChanged,
          ),
        ],
      ),
      OptionsMenuTab.display => OptionsDisplayControls(
        tokens: tokens,
        language: language,
        appearance: appearance,
        cardBack: cardBack,
        animationSpeed: animationSpeed,
        onAnimationSpeedChanged: onAnimationSpeedChanged,
        onLanguageToggle: onLanguageToggle,
        onAppearanceToggle: onAppearanceToggle,
        onCardBackChanged: onCardBackChanged,
      ),
      OptionsMenuTab.rules => OptionsMenuRules(
        tokens: tokens,
        language: language,
      ),
    };
  }
}

class OptionsMenuHeader extends StatelessWidget {
  const OptionsMenuHeader({
    required this.tokens,
    required this.language,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: optionsMenuHeaderSpacing,
      children: [
        Image.asset(
          fieldPlanNavigationMenuPath,
          width: optionsMenuHeaderIconSize,
          height: optionsMenuHeaderIconSize,
          filterQuality: FilterQuality.none,
        ),
        ChromePixelLabel(
          language.strings.boardOptionspanelMenu,
          size: DisplayTextSize.title,
          color: tokens.colors.gold,
        ),
      ],
    );
  }
}

class OptionsSessionControls extends StatelessWidget {
  const OptionsSessionControls({
    required this.tokens,
    required this.language,
    this.onNewGame,
    this.onReturnToLobby,
    this.onTutorial,
    this.confirmNewGame = true,
    this.onConfirmNewGameChanged,
    this.confirmMainMenu = true,
    this.onConfirmMainMenuChanged,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;
  final VoidCallback? onNewGame;
  final VoidCallback? onReturnToLobby;
  final VoidCallback? onTutorial;
  final bool confirmNewGame;
  final ValueChanged<bool>? onConfirmNewGameChanged;
  final bool confirmMainMenu;
  final ValueChanged<bool>? onConfirmMainMenuChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final controls = _sessionControls();
        final safeguards = _sessionSafeguards();
        if (constraints.maxWidth >= optionsSessionTwoColumnMinWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: controls),
              SizedBox(width: optionsSessionColumnSpacing),
              Expanded(child: safeguards),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: optionsMenuActionsSpacing,
          children: [
            controls,
            Divider(color: tokens.colors.gold.withValues(alpha: 0.28)),
            safeguards,
          ],
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return ChromePixelLabel(
      text,
      size: DisplayTextSize.caption,
      variant: DisplayTextWeight.regular,
      color: tokens.colors.smoke,
    );
  }

  Widget _sessionControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: optionsMenuActionsSpacing,
      children: [
        _sectionTitle(language.strings.boardOptionspanelGameControls),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: optionsMenuControlsSpacing,
          children: [
            Center(
              child: ChromeAssetButton.command(
                label: language.strings.kolkhozappNewGame2,
                prominent: true,
                tokens: tokens,
                onPressed: onNewGame,
                surfaceKey: const Key('command-surface-button'),
              ),
            ),
            Center(
              child: ChromeAssetButton(
                label: language.strings.boardOptionspanelHowToPlay,
                tokens: tokens,
                backgroundColor: tokens.colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: tokens.colors.gold.withValues(alpha: 0.42),
                ),
                textColor: tokens.colors.creamDim,
                textSize: DisplayTextSize.caption,
                onPressed: onTutorial,
                iconAsset: fieldPlanHowToPlayPictogram.fieldPlanPath,
                iconMuted: true,
                iconSize: optionsMenuActionIconSize,
                width: optionsMenuActionWidth,
                height: optionsMenuActionHeight,
                padding: const EdgeInsets.symmetric(
                  horizontal: optionsMenuActionHorizontalPadding,
                ),
                spacing: optionsMenuActionContentSpacing,
              ),
            ),
            Center(
              child: ChromeAssetButton(
                label: language.strings.kolkhozappMainMenu2,
                tokens: tokens,
                backgroundColor: tokens.colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: tokens.colors.steel.withValues(alpha: 0.5),
                ),
                textColor: tokens.colors.creamDim,
                textSize: DisplayTextSize.caption,
                onPressed: onReturnToLobby,
                iconAsset: fieldPlanNavigationMenuPath,
                iconMuted: true,
                iconSize: optionsMenuActionIconSize,
                width: optionsMenuActionWidth,
                height: optionsMenuActionHeight,
                padding: const EdgeInsets.symmetric(
                  horizontal: optionsMenuActionHorizontalPadding,
                ),
                spacing: optionsMenuActionContentSpacing,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sessionSafeguards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: optionsMenuActionsSpacing,
      children: [
        _sectionTitle(language.strings.boardOptionspanelSafeguards),
        OptionsSettingToggle(
          tokens: tokens,
          label: language.strings.boardOptionspanelConfirmNewGame,
          body: language
              .strings
              .boardOptionspanelAskBeforeReplacingTheCurrentGame,
          value: confirmNewGame,
          onChanged: onConfirmNewGameChanged,
        ),
        OptionsSettingToggle(
          tokens: tokens,
          label: language.strings.boardOptionspanelConfirmMainMenu,
          body:
              language.strings.boardOptionspanelAskBeforeLeavingTheCurrentGame,
          value: confirmMainMenu,
          onChanged: onConfirmMainMenuChanged,
        ),
      ],
    );
  }
}

class OptionsAssistControls extends StatelessWidget {
  const OptionsAssistControls({
    required this.tokens,
    required this.language,
    this.showInvalidTapHints = true,
    this.onShowInvalidTapHintsChanged,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;
  final bool showInvalidTapHints;
  final ValueChanged<bool>? onShowInvalidTapHintsChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: optionsMenuSettingSpacing,
      children: [
        ChromePixelLabel(
          language.strings.boardOptionspanelMoveHelp,
          size: DisplayTextSize.caption,
          variant: DisplayTextWeight.regular,
          color: tokens.colors.smoke,
        ),
        OptionsSettingToggle(
          tokens: tokens,
          label: language.strings.boardOptionspanelInvalidTapHints,
          body: language
              .strings
              .boardOptionspanelShowTheForemanReminderWhenYouTapAnIllegalC,
          value: showInvalidTapHints,
          onChanged: onShowInvalidTapHintsChanged,
        ),
      ],
    );
  }
}

class OptionsDisplayControls extends StatelessWidget {
  const OptionsDisplayControls({
    required this.tokens,
    required this.language,
    required this.appearance,
    this.cardBack = KolkhozCardBack.classic,
    this.animationSpeed = defaultGameAnimationSpeed,
    this.soundEnabled = true,
    this.onSoundEnabledChanged,
    this.onAnimationSpeedChanged,
    this.onLanguageToggle,
    this.onAppearanceToggle,
    this.onCardBackChanged,
    this.unlockedCardBacks = const {
      KolkhozCardBack.classic,
      KolkhozCardBack.harvest,
      KolkhozCardBack.granary,
      KolkhozCardBack.winter,
    },
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;
  final KolkhozAppearance appearance;
  final KolkhozCardBack cardBack;
  final GameAnimationSpeed animationSpeed;
  final bool soundEnabled;
  final ValueChanged<bool>? onSoundEnabledChanged;
  final ValueChanged<GameAnimationSpeed>? onAnimationSpeedChanged;
  final VoidCallback? onLanguageToggle;
  final VoidCallback? onAppearanceToggle;
  final ValueChanged<KolkhozCardBack>? onCardBackChanged;
  final Set<KolkhozCardBack> unlockedCardBacks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: optionsMenuActionsSpacing,
      children: [
        ChromePixelLabel(
          language.strings.boardOptionspanelDisplay,
          size: DisplayTextSize.caption,
          variant: DisplayTextWeight.regular,
          color: tokens.colors.smoke,
        ),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: optionsMenuChromeToggleSpacing,
            children: [
              OptionsChromeToggle(
                iconPath: language.toggleIconAsset,
                label: language.toggleTitle,
                caption: language.strings.lobbyLanguage,
                tokens: tokens,
                onPressed: onLanguageToggle,
              ),
              OptionsChromeToggle(
                iconPath: appearance.toggleIconAsset,
                label: appearance.toggleTitle(language),
                caption: language.strings.lobbyTheme,
                tokens: tokens,
                onPressed: onAppearanceToggle,
              ),
              OptionsChromeToggle(
                iconPath: soundEnabled
                    ? 'assets/art/field_plan/shared/pictograms/sound-on.png'
                    : 'assets/art/field_plan/shared/pictograms/sound-off.png',
                label: language == KolkhozLanguage.en
                    ? soundEnabled
                          ? 'Mute sound cues'
                          : 'Enable sound cues'
                    : soundEnabled
                    ? 'Выключить звуковые сигналы'
                    : 'Включить звуковые сигналы',
                caption: language == KolkhozLanguage.en ? 'Sound' : 'Звук',
                tokens: tokens,
                onPressed: onSoundEnabledChanged == null
                    ? null
                    : () => onSoundEnabledChanged!(!soundEnabled),
              ),
            ],
          ),
        ),
        Center(
          child: AnimationSpeedControl(
            selected: animationSpeed,
            tokens: tokens,
            language: language,
            onChanged: onAnimationSpeedChanged,
          ),
        ),
        if (onCardBackChanged != null) ...[
          Divider(color: tokens.colors.gold.withValues(alpha: 0.28)),
          Padding(
            padding: const EdgeInsets.only(left: 56),
            child: OptionsCardBackPicker(
              selected: cardBack,
              tokens: tokens,
              language: language,
              onChanged: onCardBackChanged,
              unlockedCardBacks: unlockedCardBacks,
            ),
          ),
        ],
      ],
    );
  }
}

class OptionsCardBackPicker extends StatelessWidget {
  const OptionsCardBackPicker({
    required this.selected,
    required this.tokens,
    required this.language,
    this.onChanged,
    this.unlockedCardBacks = const {
      KolkhozCardBack.classic,
      KolkhozCardBack.harvest,
      KolkhozCardBack.granary,
      KolkhozCardBack.winter,
    },
    super.key,
  });

  final KolkhozCardBack selected;
  final DesignTokens tokens;
  final KolkhozLanguage language;
  final ValueChanged<KolkhozCardBack>? onChanged;
  final Set<KolkhozCardBack> unlockedCardBacks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: optionsMenuSettingSpacing,
      children: [
        ChromePixelLabel(
          language.strings.appsettingsCardBacks,
          size: DisplayTextSize.caption,
          variant: DisplayTextWeight.regular,
          color: tokens.colors.smoke,
        ),
        Wrap(
          spacing: optionsMenuChromeToggleSpacing,
          runSpacing: optionsMenuChromeToggleSpacing,
          children: [
            for (final cardBack in KolkhozCardBack.values)
              OptionsCardBackButton(
                cardBack: cardBack,
                selected: selected == cardBack,
                unlocked: unlockedCardBacks.contains(cardBack),
                tokens: tokens,
                language: language,
                onPressed:
                    onChanged == null || !unlockedCardBacks.contains(cardBack)
                    ? null
                    : () => onChanged!(cardBack),
              ),
          ],
        ),
      ],
    );
  }
}

class OptionsCardBackButton extends StatelessWidget {
  const OptionsCardBackButton({
    required this.cardBack,
    required this.selected,
    this.unlocked = true,
    required this.tokens,
    required this.language,
    this.onPressed,
    super.key,
  });

  final KolkhozCardBack cardBack;
  final bool selected;
  final bool unlocked;
  final DesignTokens tokens;
  final KolkhozLanguage language;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cardBackLabel = cardBack.label(language);
    final lockedLabel = language == KolkhozLanguage.en ? 'locked' : 'закрыто';
    final label = unlocked ? cardBackLabel : '$cardBackLabel ($lockedLabel)';
    final borderColor = selected
        ? tokens.colors.gold
        : tokens.colors.gold.withValues(alpha: 0.32);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: TactileButton(
        selected: selected,
        semanticSelected: selected,
        semanticLabel: label,
        enabled: onPressed != null,
        onPressed: onPressed,
        child: SizedBox(
          width: optionsCardBackChoiceWidth,
          child: Column(
            spacing: 4,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: borderColor,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: SizedBox(
                    width: optionsCardBackPreviewWidth,
                    height: optionsCardBackPreviewHeight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            cardBack.displayedAssetPathFor(
                              dark: !tokens.usesLightAppearance,
                            ),
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.medium,
                            color: unlocked
                                ? null
                                : tokens.colors.black.withValues(alpha: 0.58),
                            colorBlendMode: unlocked ? null : BlendMode.srcATop,
                          ),
                          if (!unlocked)
                            Center(
                              child: Image.asset(
                                'assets/ui/Icons/icon-lock.png',
                                width: 20,
                                height: 20,
                                filterQuality: FilterQuality.none,
                              ),
                            ),
                          if (selected)
                            Align(
                              alignment: Alignment.topRight,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: tokens.colors.gold,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: 13,
                                  color: tokens.colors.cardInk,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ChromePixelLabel(
                cardBackLabel.toUpperCase(),
                size: DisplayTextSize.caption2,
                variant: selected
                    ? DisplayTextWeight.bold
                    : DisplayTextWeight.regular,
                color: selected ? tokens.colors.gold : tokens.colors.creamDim,
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OptionsSettingToggle extends StatelessWidget {
  const OptionsSettingToggle({
    required this.tokens,
    required this.label,
    required this.body,
    required this.value,
    this.onChanged,
    super.key,
  });

  final DesignTokens tokens;
  final String label;
  final String body;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final foreground = enabled
        ? tokens.colors.creamDim
        : tokens.colors.creamDim.withValues(alpha: 0.5);
    return Container(
      decoration: BoxDecoration(
        color: tokens.colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: value
              ? tokens.colors.gold.withValues(alpha: 0.58)
              : tokens.colors.steel.withValues(alpha: 0.45),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          contentPadding: optionsMenuSettingPadding,
          activeThumbColor: tokens.colors.gold,
          activeTrackColor: tokens.colors.gold.withValues(alpha: 0.32),
          inactiveThumbColor: tokens.colors.steel,
          inactiveTrackColor: tokens.colors.black.withValues(alpha: 0.16),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              ChromePixelLabel(
                label,
                size: DisplayTextSize.caption,
                color: value ? tokens.colors.gold : foreground,
              ),
              Text(
                body,
                softWrap: true,
                style: kolkhozFontStyle.copyWith(
                  color: foreground,
                  fontSize: menuRuleBodyFontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OptionsMenuRules extends StatelessWidget {
  const OptionsMenuRules({
    required this.tokens,
    required this.language,
    super.key,
  });

  final DesignTokens tokens;
  final KolkhozLanguage language;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: optionsMenuRulesSpacing,
      children: [
        ChromePixelLabel(
          language.strings.boardOptionspanelRules,
          size: DisplayTextSize.headline,
          color: tokens.colors.gold,
        ),
        for (final rule in optionsRuleSummaries)
          MenuRuleRow(
            iconPath: rule.iconPath,
            title: rule.title(language),
            body: rule.body(language),
            tokens: tokens,
          ),
      ],
    );
  }
}

class OptionsChromeToggle extends StatelessWidget {
  const OptionsChromeToggle({
    required this.iconPath,
    required this.label,
    required this.caption,
    required this.tokens,
    this.onPressed,
    super.key,
  });

  final String iconPath;
  final String label;
  final String caption;
  final DesignTokens tokens;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final fieldPlanIcon = iconPath.startsWith('assets/art/field_plan/');
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: TactileButton(
        enabled: onPressed != null,
        onPressed: onPressed,
        semanticLabel: label,
        pressTravel: 3,
        hoverScale: 1.06,
        child: SizedBox(
          width: optionsChromeToggleWidth,
          height: optionsChromeToggleHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: ChromeButtonBackground(
                  asset: chromeButtonSecondaryAsset,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 7, 6, 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 3,
                  children: [
                    Image.asset(
                      iconPath,
                      width: optionsChromeToggleIconSize,
                      height: optionsChromeToggleIconSize,
                      filterQuality: fieldPlanIcon
                          ? FilterQuality.medium
                          : FilterQuality.none,
                      isAntiAlias: fieldPlanIcon,
                    ),
                    ChromePixelLabel(
                      caption.toUpperCase(),
                      size: DisplayTextSize.caption2,
                      color: tokens.colors.cardInk,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimationSpeedControl extends StatelessWidget {
  const AnimationSpeedControl({
    required this.selected,
    required this.tokens,
    required this.language,
    this.onChanged,
    super.key,
  });

  final GameAnimationSpeed selected;
  final DesignTokens tokens;
  final KolkhozLanguage language;
  final ValueChanged<GameAnimationSpeed>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: optionsAnimationSpeedControlWidth,
      padding: const EdgeInsets.all(optionsAnimationSpeedPadding),
      decoration: BoxDecoration(
        color: tokens.colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: tokens.colors.gold.withValues(alpha: 0.42)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: optionsAnimationSpeedSpacing,
        children: [
          ChromePixelLabel(
            language.strings.boardOptionspanelAnimationSpeed,
            size: DisplayTextSize.caption,
            color: tokens.colors.smoke,
          ),
          SegmentedButton<GameAnimationSpeed>(
            segments: [
              for (final speed in GameAnimationSpeed.values)
                ButtonSegment(
                  value: speed,
                  label: ChromePixelLabel(
                    animationSpeedLabel(speed, language).toUpperCase(),
                    size: DisplayTextSize.caption2,
                    color: speed == selected
                        ? tokens.colors.gold
                        : tokens.colors.creamDim,
                  ),
                ),
            ],
            selected: {selected},
            onSelectionChanged: onChanged == null
                ? null
                : (selection) => onChanged!(selection.single),
            showSelectedIcon: false,
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(
                Size(0, optionsAnimationSpeedSegmentHeight),
              ),
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? tokens.colors.gold.withValues(alpha: 0.18)
                    : Colors.transparent,
              ),
              side: WidgetStateProperty.resolveWith(
                (states) => BorderSide(
                  color: states.contains(WidgetState.selected)
                      ? tokens.colors.gold
                      : tokens.colors.steel.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MenuRuleRow extends StatelessWidget {
  const MenuRuleRow({
    required this.iconPath,
    required this.title,
    required this.body,
    required this.tokens,
    super.key,
  });

  final String iconPath;
  final String title;
  final String body;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: tokens.colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: tokens.colors.steel.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Center(
              child: ChromeAssetIcon(
                asset: iconPath,
                width: 17,
                height: 17,
                muted: true,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                ChromePixelLabel(
                  title.toUpperCase(),
                  size: DisplayTextSize.caption,
                  color: tokens.colors.gold,
                ),
                Text(
                  body,
                  softWrap: true,
                  style: kolkhozFontStyle.copyWith(
                    color: tokens.colors.creamDim,
                    fontSize: menuRuleBodyFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
