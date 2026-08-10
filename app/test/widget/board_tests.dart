part of '../widget_test.dart';

void registerBoardTests() {
  test('runtime model is direct Dart state', () {
    final model = runtimeModel();

    expect(model.table.phase, phaseTrick);
    expect(model.table.seats, hasLength(4));
    expect(model.panels.active, panelBrigade);
    expect(model.table.jobs.map((job) => job.suit), displaySuitOrder);
  });

  test('selection state is copied independently from engine state', () {
    final selected = SelectionState.empty.copyWith(
      handCardID: 'wheat-7',
      plotCardID: 'beet-10',
      plotZone: plotZoneHidden,
    );

    expect(selected.handCardID, 'wheat-7');
    expect(selected.plotCardID, 'beet-10');
    expect(selected.plotZone, plotZoneHidden);

    final cleared = selected.copyWith(
      clearHandCardID: true,
      clearPlotCardID: true,
      clearPlotZone: true,
    );

    expect(cleared.handCardID, isNull);
    expect(cleared.plotCardID, isNull);
    expect(cleared.plotZone, isNull);
  });

  test('game ui state owns selection transitions', () {
    final swapSelection = const GameUiState()
        .activatePanel(panelPlot)
        .selectSwapHandCard('wheat-7')
        .selectSwapPlotCard('beet-10', plotZoneHidden);

    expect(swapSelection.activePanel, panelPlot);
    expect(swapSelection.selection.handCardID, 'wheat-7');
    expect(swapSelection.selection.plotCardID, 'beet-10');
    expect(swapSelection.selection.plotZone, plotZoneHidden);

    final afterSwap = swapSelection.clearSelectionAfterAction(actionSwap);

    expect(afterSwap.activePanel, panelPlot);
    expect(afterSwap.selection.handCardID, isNull);
    expect(afterSwap.selection.plotCardID, isNull);
    expect(afterSwap.selection.plotZone, isNull);

    final afterAssignment = const GameUiState()
        .selectAssignmentCard('wheat-9')
        .clearSelectionAfterAction(actionAssign);

    expect(afterAssignment.selection.assignmentCardID, isNull);
  });

  test('game ui state rejects unknown panel and plot zone identifiers', () {
    final emptyRejected = const GameUiState()
        .activatePanel('invented-panel')
        .selectSwapPlotCard('beet-10', 'discard');

    expect(emptyRejected.activePanel, isNull);
    expect(emptyRejected.selection.plotCardID, isNull);
    expect(emptyRejected.selection.plotZone, isNull);

    final existingState = const GameUiState()
        .activatePanel(panelPlot)
        .selectSwapPlotCard('beet-10', plotZoneHidden);

    final rejectedPanel = existingState.activatePanel('invented-panel');
    final rejectedPlot = existingState.selectSwapPlotCard('wheat-9', 'discard');

    expect(rejectedPanel.activePanel, panelPlot);
    expect(rejectedPlot.selection.plotCardID, 'beet-10');
    expect(rejectedPlot.selection.plotZone, plotZoneHidden);
  });

  test('game ui state toggles active panels back to phase default', () {
    final menuOpen = const GameUiState().togglePanel(panelOptions);
    expect(menuOpen.activePanel, panelOptions);

    final menuClosed = menuOpen.togglePanel(panelOptions);
    expect(menuClosed.activePanel, isNull);

    final plotOpen = menuClosed.togglePanel(panelPlot);
    expect(plotOpen.activePanel, panelPlot);
    expect(plotOpen.clearActivePanel().activePanel, isNull);
    expect(plotOpen.togglePanel('invented-panel').activePanel, panelPlot);
  });

  test('manual panel override clears when the game phase changes', () {
    final inspectingPlot = const GameUiState().togglePanel(panelPlot);

    expect(panelsForPhase(inspectingPlot, phaseTrick).active, panelPlot);
    expect(
      inspectingPlot
          .clearActivePanelAfterPhaseChange(
            previousPhase: phaseTrick,
            nextPhase: phaseTrick,
          )
          .activePanel,
      panelPlot,
    );

    final afterPhaseChange = inspectingPlot.clearActivePanelAfterPhaseChange(
      previousPhase: phaseTrick,
      nextPhase: phaseAssignment,
    );

    expect(afterPhaseChange.activePanel, isNull);
    expect(
      panelsForPhase(afterPhaseChange, phaseAssignment).active,
      panelBrigade,
    );
    expect(panelsForPhase(afterPhaseChange, phaseTrick).active, panelBrigade);
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseAssignment,
        seats: [
          testSeat(id: 0, name: 'You', isViewer: true),
          testSeat(id: 1, name: 'Bot 1'),
        ],
        lastTrick: const Trick(plays: [], winnerSeatID: 1),
      ).active,
      panelBrigade,
    );
    expect(actionPanelForPhase(phaseAssignment), panelBrigade);
  });

  test('assignment defaults to Brigade while Fields remains available', () {
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseSwap,
        legalActions: const [],
      ).active,
      panelBrigade,
    );
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseSwap,
        legalActions: [
          testLegalAction(kind: actionConfirmSwap, label: 'Confirm'),
        ],
      ).active,
      panelBrigade,
    );
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseAssignment,
        legalActions: const [],
      ).active,
      panelBrigade,
    );
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseAssignment,
        legalActions: [testLegalAction(kind: actionAssign, label: 'Assign')],
      ).active,
      panelBrigade,
    );
    expect(
      panelsForPhase(
        const GameUiState(activePanel: panelJobs),
        phaseAssignment,
        legalActions: [testLegalAction(kind: actionAssign, label: 'Assign')],
      ).active,
      panelJobs,
    );
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseRequisition,
        legalActions: const [],
      ).active,
      panelBrigade,
    );
    expect(
      panelsForPhase(
        const GameUiState(),
        phaseRequisition,
        legalActions: [
          testLegalAction(
            kind: actionContinueAfterRequisition,
            label: 'Continue',
          ),
        ],
      ).active,
      panelBrigade,
    );
  });

  test('plot opponent row metrics reserve enough portrait label height', () {
    const tokens = defaultDesignTokens;
    final metrics = PlotPanelMetrics.fromSize(const Size(1048, 342), tokens);
    final availablePortraitColumnHeight =
        metrics.opponentHeight - (metrics.panelPadding * 2);

    expect(
      metrics.portraitSize + 3 + 20,
      lessThanOrEqualTo(availablePortraitColumnHeight),
    );
  });

  test('hand tray only taps engine-highlighted cards in swap', () {
    final swapModel = runtimeModelWith(
      phase: phaseSwap,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
    );
    final card = swapModel.table.seats.first.hand.first;

    expect(handCardCanReceiveTap(swapModel, card), isFalse);
    expect(
      handCardCanReceiveTap(
        swapModel,
        cardWithSelection(card, highlighted: true),
      ),
      isTrue,
    );

    expect(
      handCardCanReceiveTap(
        runtimeModelWith(
          phase: phaseAssignment,
          selection: SelectionState.empty,
          jobs: runtimeModel().table.jobs,
        ),
        cardWithSelection(card, highlighted: true),
      ),
      isFalse,
    );
  });

  test('hand display resolves trick card taps to real play actions', () {
    final playAction = testLegalAction(
      kind: actionPlayCard,
      label: 'Play',
      engineAction: const EngineAction(
        kind: actionPlayCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 11),
      ),
    );
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
      legalActions: [playAction],
    );
    final card = model.table.seats.first.hand.first;

    expect(handCardPlayAction(model, card), same(playAction));
    expect(selectedHandCardPlayAction(model), isNull);
    expect(
      selectedHandCardPlayAction(
        runtimeModelWith(
          phase: phaseTrick,
          selection: SelectionState.empty.copyWith(handCardID: 'wheat-11'),
          jobs: runtimeModel().table.jobs,
          legalActions: [playAction],
        ),
      ),
      same(playAction),
    );
    expect(
      handCardPlayAction(
        runtimeModelWith(
          phase: phaseSwap,
          selection: SelectionState.empty,
          jobs: runtimeModel().table.jobs,
          legalActions: [playAction],
        ),
        card,
      ),
      isNull,
    );
  });

  test('game ui state toggles selected trick cards', () {
    final selected = const GameUiState().selectHandCard('wheat-11');
    expect(selected.selection.handCardID, 'wheat-11');
    final cleared = selected.selectHandCard('wheat-11');
    expect(cleared.selection.handCardID, isNull);
  });

  testWidgets('trick hand card tap selects before confirmed play', (
    tester,
  ) async {
    String? selectedCardID;
    LegalAction? confirmedAction;
    final playAction = testLegalAction(
      kind: actionPlayCard,
      label: 'Play',
      engineAction: const EngineAction(
        kind: actionPlayCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 11),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseTrick,
              selection: SelectionState.empty,
              jobs: runtimeModel().table.jobs,
              legalActions: [playAction],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onHandCardTap: (cardID) => selectedCardID = cardID,
            onAction: (action) => confirmedAction = action,
          ),
        ),
      ),
    );

    final handCard = find.byKey(const Key('hand-card-wheat-11'));
    expect(handCard, findsOneWidget);
    expect(find.byKey(const Key('hand-console')), findsOneWidget);
    expect(find.byKey(const Key('hand-console-primary')), findsOneWidget);
    expect(find.byKey(const Key('hand-console-secondary')), findsOneWidget);
    expect(tester.getSemantics(handCard).label, 'J of Wheat, playable');
    final cardControl = tester.widget<HandCardControl>(
      find.byType(HandCardControl),
    );
    expect(cardControl.card.selected, isFalse);
    final materialButton = tester.widget<TextButton>(
      find.descendant(of: handCard, matching: find.byType(TextButton)),
    );
    expect(materialButton.onPressed, isNotNull);

    final draggable = tester.widget<Draggable<CardDragData>>(
      find.ancestor(
        of: handCard,
        matching: find.byType(Draggable<CardDragData>),
      ),
    );
    draggable.data!.onAccepted();
    expect(selectedCardID, 'wheat-11');
    expect(confirmedAction, isNull);
    selectedCardID = null;

    await tester.tap(
      find.descendant(of: handCard, matching: find.byType(GameCard)),
    );
    expect(selectedCardID, 'wheat-11');
    expect(confirmedAction, isNull);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseTrick,
              selection: SelectionState.empty.copyWith(handCardID: 'wheat-11'),
              jobs: runtimeModel().table.jobs,
              legalActions: [playAction],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onHandCardTap: (cardID) => selectedCardID = cardID,
            onAction: (action) => confirmedAction = action,
          ),
        ),
      ),
    );

    expect(handCard, findsNothing);
    expect(find.byType(HandCardControl), findsNothing);

    final primaryButton = tester.widget<ActionIconButton>(
      find.byKey(const Key('hand-console-primary')),
    );
    final secondaryButton = tester.widget<ActionIconButton>(
      find.byKey(const Key('hand-console-secondary')),
    );
    expect(primaryButton.label, 'Confirm');
    expect(primaryButton.onPressed, isNotNull);
    expect(secondaryButton.label, 'Undo');
    expect(secondaryButton.onPressed, isNotNull);

    selectedCardID = null;
    await tester.tap(find.byKey(const Key('hand-console-secondary')));
    expect(selectedCardID, 'wheat-11');
    expect(confirmedAction, isNull);

    await tester.tap(find.byKey(const Key('hand-console-primary')));
    expect(confirmedAction, same(playAction));
  });

  testWidgets('provisional trick play locks the remaining hand until undo', (
    tester,
  ) async {
    String? selectedCardID;
    final base = runtimeModel();
    final viewer = localSeat(base);
    final selectedCard = testCard(id: 'wheat-11', suit: 'wheat', value: 11);
    final remainingCard = testCard(id: 'beet-8', suit: 'beet', value: 8);
    final selectedAction = testLegalAction(
      kind: actionPlayCard,
      label: 'Play',
      engineAction: const EngineAction(
        kind: actionPlayCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 11),
      ),
    );
    final remainingAction = testLegalAction(
      kind: actionPlayCard,
      label: 'Play',
      engineAction: const EngineAction(
        kind: actionPlayCard,
        playerID: 0,
        card: EngineCard(suit: 'beet', value: 8),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 700,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseTrick,
              selection: SelectionState.empty.copyWith(
                handCardID: selectedCard.id,
              ),
              jobs: base.table.jobs,
              seats: [
                for (final seat in base.table.seats)
                  if (seat.id == viewer.id)
                    seatWithHand(seat, [selectedCard, remainingCard])
                  else
                    seat,
              ],
              legalActions: [selectedAction, remainingAction],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onHandCardTap: (cardID) => selectedCardID = cardID,
            onAction: (_) {},
          ),
        ),
      ),
    );

    expect(find.byKey(Key('hand-card-${selectedCard.id}')), findsNothing);
    final remaining = find.byKey(Key('hand-card-${remainingCard.id}'));
    expect(remaining, findsOneWidget);
    final control = tester.widget<HandCardControl>(
      find.ancestor(of: remaining, matching: find.byType(HandCardControl)),
    );
    expect(control.onTap, isNull);
    expect(control.playable, isFalse);
    expect(control.card.highlighted, isFalse);
    expect(control.dragData!.canDrop, isFalse);
    expect(
      find.ancestor(of: remaining, matching: find.byType(TetheredCardSurface)),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: remaining,
        matching: find.byType(Draggable<CardDragData>),
      ),
      findsNothing,
    );

    await tester.tap(remaining);
    control.dragData!.onAccepted();
    expect(selectedCardID, isNull);

    await tester.tap(find.byKey(const Key('hand-console-secondary')));
    expect(selectedCardID, selectedCard.id);
  });

  testWidgets('game log keeps the hand console read only', (tester) async {
    final playAction = testLegalAction(
      kind: actionPlayCard,
      label: 'Play',
      engineAction: const EngineAction(
        kind: actionPlayCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 11),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseTrick,
              selection: SelectionState.empty.copyWith(handCardID: 'wheat-11'),
              jobs: runtimeModel().table.jobs,
              legalActions: [playAction],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onAction: (_) {},
            onHandCardTap: (_) {},
            contentOverride: const SizedBox(key: Key('game-log-reactions')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('game-log-reactions')), findsOneWidget);
    expect(find.byKey(const Key('hand-console')), findsOneWidget);
    expect(
      tester
          .widget<ActionIconButton>(
            find.byKey(const Key('hand-console-primary')),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<ActionIconButton>(
            find.byKey(const Key('hand-console-secondary')),
          )
          .onPressed,
      isNull,
    );
  });

  test('hand console status stays concise when tray height is compact', () {
    final waitingModel = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
      currentPlayerID: 1,
    );
    final assignmentModel = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
      lastTrick: const Trick(plays: [], winnerSeatID: 0),
    );

    expect(
      handConsoleStatus(waitingModel, KolkhozLanguage.en, compact: false),
      'Waiting for Bot to play',
    );
    expect(
      handConsoleStatus(waitingModel, KolkhozLanguage.en, compact: true),
      'Waiting for Bot',
    );
    expect(
      handConsoleStatus(assignmentModel, KolkhozLanguage.en, compact: false),
      'Assign the trick',
    );
  });

  test('pass icons mirror for left-facing even years', () {
    expect(passIconFlipsHorizontally(2), isTrue);
    expect(passIconFlipsHorizontally(3), isFalse);
    expect(passIconFlipsHorizontally(4), isTrue);
    expect(passIconFlipsHorizontally(5), isFalse);
  });

  testWidgets('pass hand card waits for selection and confirmation', (
    tester,
  ) async {
    String? selectedCardID;
    LegalAction? confirmedAction;
    final passAction = testLegalAction(
      kind: actionPassCard,
      label: 'Pass',
      engineAction: const EngineAction(
        kind: actionPassCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 11),
      ),
    );

    Widget tray(SelectionState selection) => MaterialApp(
      home: SizedBox(
        width: 520,
        height: 180,
        child: HandTray(
          model: runtimeModelWith(
            phase: phasePass,
            selection: selection,
            jobs: runtimeModel().table.jobs,
            legalActions: [passAction],
          ),
          tokens: defaultDesignTokens,
          language: KolkhozLanguage.en,
          visibleTrayHeight: 150,
          onHandCardTap: (cardID) => selectedCardID = cardID,
          onAction: (action) => confirmedAction = action,
        ),
      ),
    );

    await tester.pumpWidget(tray(SelectionState.empty));
    expect(
      handConsoleConfirmAction(
        runtimeModelWith(
          phase: phasePass,
          selection: SelectionState.empty,
          jobs: runtimeModel().table.jobs,
          legalActions: [passAction],
        ),
      ),
      isNull,
    );
    await tester.tap(find.byType(GameCard));
    expect(selectedCardID, 'wheat-11');
    expect(confirmedAction, isNull);

    final selected = SelectionState.empty.copyWith(handCardID: 'wheat-11');
    await tester.pumpWidget(tray(selected));
    await tester.tap(find.byKey(const Key('hand-console-primary')));
    expect(confirmedAction, same(passAction));
  });

  test('swap console confirms only before selection or after staged swap', () {
    final confirmAction = testLegalAction(
      kind: actionConfirmSwap,
      label: 'Confirm',
    );
    final swapAction = testLegalAction(kind: actionSwap, label: 'Swap');
    final undoAction = testLegalAction(kind: actionUndoSwap, label: 'Undo');
    TableViewModel swapModel(List<LegalAction> actions) => runtimeModelWith(
      phase: phaseSwap,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
      legalActions: actions,
    );

    expect(handConsoleConfirmAction(swapModel([confirmAction])), confirmAction);
    expect(
      handConsoleConfirmAction(swapModel([swapAction, confirmAction])),
      isNull,
    );
    expect(
      handConsoleSecondaryAction(swapModel([swapAction, confirmAction])),
      swapAction,
    );
    expect(
      handConsoleConfirmAction(swapModel([undoAction, confirmAction])),
      confirmAction,
    );
    expect(
      handConsoleSecondaryAction(swapModel([undoAction, confirmAction])),
      undoAction,
    );
  });

  testWidgets('requisition console confirms left and opens North right', (
    tester,
  ) async {
    LegalAction? confirmedAction;
    String? selectedPanel;
    final continueAction = testLegalAction(
      kind: actionContinueAfterRequisition,
      label: 'Continue',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseRequisition,
              selection: SelectionState.empty,
              jobs: runtimeModel().table.jobs,
              legalActions: [continueAction],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onAction: (action) => confirmedAction = action,
            onPanelSelected: (panel) => selectedPanel = panel,
          ),
        ),
      ),
    );

    final primary = tester.widget<ActionIconButton>(
      find.byKey(const Key('hand-console-primary')),
    );
    final secondary = tester.widget<ActionIconButton>(
      find.byKey(const Key('hand-console-secondary')),
    );
    expect(primary.label, 'Continue');
    expect(secondary.label, 'The North');
    final northMotionTarget = tester.widget<MotionTrackedRegion>(
      find.ancestor(
        of: find.byKey(const Key('hand-console-secondary')),
        matching: find.byType(MotionTrackedRegion),
      ),
    );
    expect(northMotionTarget.motionKey, northConsoleCardMotionTargetKey);

    await tester.tap(find.byKey(const Key('hand-console-primary')));
    expect(confirmedAction, same(continueAction));
    await tester.tap(find.byKey(const Key('hand-console-secondary')));
    expect(selectedPanel, panelNorth);
  });

  testWidgets('requisition nomination uses the normal Confirm command', (
    tester,
  ) async {
    LegalAction? confirmedAction;
    final nomination = testLegalAction(
      kind: actionSelectRequisitionCard,
      label: 'Reveal for requisition',
      engineAction: const EngineAction(
        kind: actionSelectRequisitionCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 9),
        plotZone: plotZoneRevealed,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseRequisition,
              selection: SelectionState.empty.copyWith(
                plotCardID: 'wheat-9',
                plotZone: plotZoneRevealed,
              ),
              jobs: runtimeModel().table.jobs,
              legalActions: [nomination],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onAction: (action) => confirmedAction = action,
          ),
        ),
      ),
    );

    final primary = tester.widget<ActionIconButton>(
      find.byKey(const Key('hand-console-primary')),
    );
    expect(primary.label, 'Confirm');
    await tester.tap(find.byKey(const Key('hand-console-primary')));
    expect(confirmedAction, same(nomination));
  });

  testWidgets('medals pulse when a player is one trick from Hero', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 100,
          height: 30,
          child: HeroMedalPulse(active: true, child: const Text('4/5')),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('hero-medal-warning')), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 100,
          height: 30,
          child: HeroMedalPulse(active: false, child: const Text('4/5')),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('hero-medal-warning')), findsNothing);
  });

  testWidgets('invalid trick hand-card taps can show a Foreman hint', (
    tester,
  ) async {
    var invalidTaps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 360,
          height: 170,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseTrick,
              selection: SelectionState.empty,
              jobs: runtimeModel().table.jobs,
              legalActions: const [],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onInvalidHandCardTap: () => invalidTaps += 1,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GameCard));
    expect(invalidTaps, 1);
  });

  testWidgets('hand cards only act on the phase action panel', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    String? selectedCardID;
    final playAction = testLegalAction(
      kind: actionPlayCard,
      label: 'Play',
      engineAction: const EngineAction(
        kind: actionPlayCard,
        playerID: 0,
        card: EngineCard(suit: 'wheat', value: 11),
      ),
    );
    final trickModel = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
      legalActions: [playAction],
    );

    Future<void> pumpPanel(String panel) => tester.pumpWidget(
      MaterialApp(
        home: KolkhozBoard(
          model: modelWithActivePanel(trickModel, panel),
          tokens: defaultDesignTokens,
          language: KolkhozLanguage.en,
          appearance: KolkhozAppearance.dark,
          animationSpeed: GameAnimationSpeed.instant,
          onHandCardTap: (cardID) => selectedCardID = cardID,
        ),
      ),
    );

    final handCard = find.descendant(
      of: find.byKey(const Key('hand-card-wheat-11')),
      matching: find.byType(GameCard),
    );
    for (final panel in [panelJobs, panelNorth]) {
      selectedCardID = null;
      await pumpPanel(panel);
      expect(
        tester.widget<HandTray>(find.byType(HandTray)).actionsEnabled,
        false,
      );
      await tester.tap(handCard);
      expect(selectedCardID, isNull);
    }

    await pumpPanel(panelBrigade);
    expect(tester.widget<HandTray>(find.byType(HandTray)).actionsEnabled, true);
    await tester.tap(handCard);
    expect(selectedCardID, 'wheat-11');
  });

  test('hand tray uses green playable-card highlights in both appearances', () {
    final base = runtimeModel();
    final card = cardWithSelection(
      base.table.seats.first.hand.first,
      highlighted: true,
    );
    final trickModel = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    final swapModel = runtimeModelWith(
      phase: phaseSwap,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    final planningModel = runtimeModelWith(
      phase: phasePlanning,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    final potatoCard = testCard(id: 'potato-9', suit: 'potato', value: 9);

    expect(lightDesignTokens.colors.green, defaultDesignTokens.colors.green);
    expect(
      handTrayHighlightColor(
        trickModel,
        card,
        swapHighlightColor: defaultDesignTokens.colors.red,
        playableHighlightColor: defaultDesignTokens.colors.green,
      ),
      defaultDesignTokens.colors.green,
    );
    expect(
      handTrayHighlightColor(
        trickModel,
        card,
        swapHighlightColor: lightDesignTokens.colors.red,
        playableHighlightColor: lightDesignTokens.colors.green,
      ),
      lightDesignTokens.colors.green,
    );
    expect(
      handTrayHighlightColor(
        swapModel,
        card,
        swapHighlightColor: defaultDesignTokens.colors.red,
        playableHighlightColor: defaultDesignTokens.colors.green,
      ),
      defaultDesignTokens.colors.red,
    );
    expect(
      handTrayCard(
        planningModel,
        cardWithSelection(card, highlighted: false),
        planningTrumpFocusedSuit: 'wheat',
      ).highlighted,
      isTrue,
    );
    expect(
      handTrayCard(
        planningModel,
        potatoCard,
        planningTrumpFocusedSuit: 'wheat',
      ).highlighted,
      isFalse,
    );
    expect(
      handTrayHighlightColor(
        planningModel,
        cardWithSelection(card, highlighted: false),
        planningTrumpFocusedSuit: 'wheat',
        swapHighlightColor: defaultDesignTokens.colors.red,
        playableHighlightColor: defaultDesignTokens.colors.green,
      ),
      defaultDesignTokens.colors.green,
    );
  });

  testWidgets('hovered hand cards separate their neighbors', (tester) async {
    final base = runtimeModel();
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        seatWithHand(base.table.seats[0], [
          testCard(id: 'wheat-hover-7', suit: 'wheat', value: 7),
          testCard(id: 'sunflower-hover-8', suit: 'sunflower', value: 8),
          testCard(id: 'potato-hover-9', suit: 'potato', value: 9),
        ]),
        ...base.table.seats.skip(1),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 180,
          child: HandTray(
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final controls = tester
        .widgetList<HandCardControl>(find.byType(HandCardControl))
        .toList(growable: false);
    expect(controls.length, greaterThanOrEqualTo(3));
    final hoveredID = controls[1].card.id;
    final beforeID = controls[0].card.id;
    final afterID = controls[2].card.id;
    double position(String cardID) => tester
        .widget<AnimatedPositioned>(
          find.byKey(ValueKey('hand-card-position-$cardID')),
        )
        .left!;
    final beforeStart = position(beforeID);
    final afterStart = position(afterID);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(find.byKey(Key('hand-card-$hoveredID'))),
    );
    await tester.pump();

    expect(position(beforeID), beforeStart - handTrayNeighborSeparation);
    expect(position(afterID), afterStart + handTrayNeighborSeparation);
    await mouse.removePointer();
  });

  testWidgets(
    'planning trump preview changes card inset art and lifts matches',
    (tester) async {
      final base = runtimeModel();
      final model = runtimeModelWith(
        phase: phasePlanning,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [
          seatWithHand(base.table.seats[0], [
            testCard(id: 'wheat-preview-8', suit: 'wheat', value: 8),
            testCard(id: 'beet-preview-8', suit: 'beet', value: 8),
          ]),
          ...base.table.seats.skip(1),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 900,
            height: 180,
            child: HandTray(
              model: model,
              tokens: defaultDesignTokens,
              language: KolkhozLanguage.en,
              visibleTrayHeight: 150,
              planningTrumpFocusedSuit: 'wheat',
            ),
          ),
        ),
      );
      await tester.pump();

      final wheatControl = find.byKey(
        const ValueKey('hand-card-control-wheat-preview-8'),
      );
      final wheatCard = tester.widget<GameCard>(
        find.descendant(of: wheatControl, matching: find.byType(GameCard)),
      );
      final wheatSurface = tester.widget<TactileCardSurface>(
        find.descendant(
          of: wheatControl,
          matching: find.byType(TactileCardSurface),
        ),
      );
      expect(wheatCard.trump, 'wheat');
      expect(wheatSurface.focused, isTrue);
      final wheatDragData = tester
          .widget<HandCardControl>(wheatControl)
          .dragData!;
      expect(
        find.descendant(
          of: wheatControl,
          matching: find.byType(TetheredCardSurface),
        ),
        findsOneWidget,
      );
      expect(wheatDragData.kind, CardDragKind.hand);
      expect(wheatDragData.phase, phasePlanning);
      expect(wheatDragData.canDrop, isFalse);

      final beetControl = find.byKey(
        const ValueKey('hand-card-control-beet-preview-8'),
      );
      final beetCard = tester.widget<GameCard>(
        find.descendant(of: beetControl, matching: find.byType(GameCard)),
      );
      final beetSurface = tester.widget<TactileCardSurface>(
        find.descendant(
          of: beetControl,
          matching: find.byType(TactileCardSurface),
        ),
      );
      expect(
        cardUsesTrumpTemplate(card: beetCard.card, trump: beetCard.trump),
        isFalse,
      );
      expect(beetSurface.focused, isFalse);
    },
  );

  test('English card tooltips use rank-of-suit grammar', () {
    expect(
      handCardAccessibilityLabel(
        testCard(id: 'beet-8', suit: 'beet', value: 8),
        KolkhozLanguage.en,
        playable: true,
        selected: false,
        unavailable: false,
      ),
      '8 of Beets, playable',
    );
    expect(
      assignmentCardAccessibilityLabel(
        testCard(id: 'beet-8', suit: 'beet', value: 8),
        KolkhozLanguage.en,
        selected: false,
      ),
      '8 of Beets, available for assignment',
    );
  });

  testWidgets('transient feedback uses a dismissible live-region SnackBar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                kolkhozSnackBar(
                  tokens: defaultDesignTokens,
                  message: 'Remember, you must follow suit if able.',
                ),
              ),
              child: const Text('SHOW MESSAGE'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('SHOW MESSAGE'));
    await tester.pump();

    expect(
      findAppText('Remember, you must follow suit if able.'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
    final liveRegions = tester
        .widgetList<Semantics>(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Semantics),
          ),
        )
        .where((widget) => widget.properties.liveRegion == true);
    expect(liveRegions, isNotEmpty);
  });

  test(
    'hand tray cards reflect selected hand state without mutating model',
    () {
      final selectedModel = runtimeModelWith(
        phase: phaseSwap,
        selection: SelectionState.empty.copyWith(handCardID: 'wheat-11'),
        jobs: runtimeModel().table.jobs,
      );
      final card = selectedModel.table.seats.first.hand.first;
      final selectedCard = handTrayCard(selectedModel, card);

      expect(card.selected, isFalse);
      expect(selectedCard.selected, isTrue);
      expect(selectedCard.highlighted, isFalse);

      final assignmentCard = handTrayCard(
        runtimeModelWith(
          phase: phaseAssignment,
          selection: SelectionState.empty,
          jobs: runtimeModel().table.jobs,
        ),
        cardWithSelection(card, highlighted: true),
      );

      expect(assignmentCard.highlighted, isFalse);
    },
  );

  test('hand display helpers own tray layout policy', () {
    final metrics = ResponsiveBoardMetrics(
      tokens: defaultDesignTokens,
      scale: 1,
      margin: 0,
    );

    expect(metrics.handTrayLayoutHeightForBoardHeight(420), 64);
    expect(metrics.handTrayLayoutHeightForBoardHeight(620), 184);
    expect(metrics.handTrayLayoutHeightForBoardHeight(970), 390);
    expect(metrics.handTrayLayoutHeightForBoardHeight(1400), 390);
    expect(metrics.handTrayVisibleHeightForBoardHeight(420), 78);
    expect(metrics.handTrayVisibleHeightForBoardHeight(620), 198);
    expect(metrics.handTrayVisibleHeightForBoardHeight(970), 404);
    expect(metrics.handTrayVisibleHeightForBoardHeight(1400), 404);
    expect(
      metrics.fullBleedHandTrayLayoutHeightForBoardHeight(420),
      closeTo(92.4, 0.001),
    );
    expect(
      metrics.fullBleedHandTrayLayoutHeightForBoardHeight(738),
      closeTo(162.36, 0.001),
    );
    expect(
      metrics.fullBleedHandTrayLayoutHeightForBoardHeight(1400),
      closeTo(308, 0.001),
    );
    expect(metrics.handTrayHeightForVisibleHeight(66), 64);
    expect(metrics.handTrayHeightForVisibleHeight(186), 172);
    expect(handTrayCardScale(66, defaultDesignTokens.card.large), 1);
    expect(
      handTrayCardScale(128, defaultDesignTokens.card.large),
      closeTo(1.2072, 0.001),
    );
    expect(
      handTrayCardScale(186, defaultDesignTokens.card.large),
      closeTo(1.7907, 0.001),
    );
    expect(handTrayCardScale(404, defaultDesignTokens.card.large), 3);
    final cardWidth = defaultDesignTokens.card.large.width;
    final fittedStride = handTrayCardStride(390, cardWidth, 5);
    final narrowStride = handTrayCardStride(120, cardWidth, 5);
    expect(fittedStride, cardWidth + handTrayCardSpacing);
    expect(narrowStride, cardWidth * handTrayCardMinimumExposedFraction);
    expect(handTrayCardRailWidth(cardWidth, narrowStride, 5), greaterThan(120));
    expect(handConsoleButtonScale(78), 1);
    expect(handConsoleButtonScale(150), 1);
    expect(
      scaledHandTrayCardSize(defaultDesignTokens.card.large, 404).height,
      closeTo(298.2, 0.001),
    );
    expect(handTrayActionIconSize, lessThan(handTrayActionButtonSize));
    expect(handTrayActionButtonSize, metrics.railButtonSize);
    expect(handTrayActionIconSize, metrics.railIconSize);
    expect(handTrayActionBarPadding, lessThan(handTrayActionButtonSize));
  });

  test('hand cards sort by display suit order then value', () {
    final cards = [
      testCard(id: 'beet-6', suit: 'beet', value: 6),
      testCard(id: 'wheat-12', suit: 'wheat', value: 12),
      testCard(id: 'wheat-7', suit: 'wheat', value: 7),
      testCard(id: 'potato-8', suit: 'potato', value: 8),
    ]..sort(compareCardsForHand);

    expect(cards.map((card) => card.id), [
      'wheat-7',
      'wheat-12',
      'potato-8',
      'beet-6',
    ]);
  });

  test('assignment control cards exclude already assigned trick cards', () {
    final wheat9 = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    final beet10 = testCard(id: 'beet-10', suit: 'beet', value: 10);
    final model = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: [
        Job(
          suit: 'wheat',
          hours: 9,
          requiredHours: jobRequiredHours,
          claimed: false,
          reward: null,
          assignedCards: [wheat9],
          validAssignmentTarget: true,
          highlighted: false,
        ),
      ],
      lastTrick: Trick(
        plays: [
          TrickPlay(seatID: 0, card: wheat9),
          TrickPlay(seatID: 1, card: beet10),
        ],
        winnerSeatID: 0,
      ),
    );

    expect(assignmentControlCards(model).map((card) => card.id), ['beet-10']);
    expect(visibleAssignmentTrick(model).plays.map((play) => play.card.id), [
      'beet-10',
    ]);
    expect(
      assignmentControlCards(
        runtimeModelWith(
          phase: phaseTrick,
          selection: SelectionState.empty,
          jobs: model.table.jobs,
          lastTrick: model.table.lastTrick,
        ),
      ),
      isEmpty,
    );
  });

  test('provisional assignments keep their trick cards visible', () {
    final wheat9 = testCard(
      id: 'wheat-9',
      suit: 'wheat',
      value: 9,
      pending: true,
      provisional: true,
    );
    final model = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: [
        Job(
          suit: 'wheat',
          hours: 0,
          requiredHours: jobRequiredHours,
          claimed: false,
          reward: null,
          assignedCards: [wheat9],
          validAssignmentTarget: true,
          highlighted: false,
        ),
      ],
      lastTrick: Trick(
        plays: [TrickPlay(seatID: 0, card: wheat9)],
        winnerSeatID: 0,
      ),
    );

    expect(assignmentControlCards(model), isEmpty);
    expect(visibleAssignmentTrick(model).plays.single.card, wheat9);
    expect(pendingAssignmentTargets(model), {'wheat-9': 'wheat'});
    expect(visibleAssignedJobCards(model.table.jobs.single), isEmpty);
  });

  test('assignment command bar is only visible for human assignment turns', () {
    final wheat9 = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    final base = runtimeModel();
    final humanAssignment = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      lastTrick: Trick(
        plays: [TrickPlay(seatID: 0, card: wheat9)],
        winnerSeatID: 0,
      ),
    );
    final aiAssignment = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      lastTrick: Trick(
        plays: [TrickPlay(seatID: 1, card: wheat9)],
        winnerSeatID: 1,
      ),
    );
    final remoteAssignment = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        base.table.seats[0],
        seatWithController(
          base.table.seats[1],
          controller: controllerRemoteHuman,
        ),
        base.table.seats[2],
        base.table.seats[3],
      ],
      lastTrick: Trick(
        plays: [TrickPlay(seatID: 1, card: wheat9)],
        winnerSeatID: 1,
      ),
    );

    expect(assignmentCommandBarVisible(humanAssignment), isTrue);
    expect(assignmentCommandBarVisible(aiAssignment), isFalse);
    expect(assignmentControlCards(remoteAssignment), isNotEmpty);
    expect(assignmentCommandBarVisible(remoteAssignment), isFalse);
    final cardWidth = defaultDesignTokens.card.large.width;
    expect(handTrayAssignmentCardStride(cardWidth), lessThan(cardWidth));
    expect(handTrayAssignmentBarWidth(cardWidth, 4), lessThan(290));
  });

  testWidgets('assignment cards use the same responsive size as hand cards', (
    tester,
  ) async {
    final card = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    const visibleHeight = 150.0;

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 300,
          height: 180,
          child: AssignmentCommandBar(
            cards: [card],
            selectedCardID: null,
            trump: 'wheat',
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: visibleHeight,
            onCardTap: (_) {},
          ),
        ),
      ),
    );

    final expected = scaledHandTrayCardSize(
      defaultDesignTokens.card.large,
      visibleHeight,
    );
    final assignmentCard = tester.widget<GameCard>(find.byType(GameCard));
    expect(assignmentCard.sizeOverride?.width, expected.width);
    expect(assignmentCard.sizeOverride?.height, expected.height);
    final assignmentDrag = tester.widget<Draggable<CardDragData>>(
      find.byType(Draggable<CardDragData>),
    );
    expect(assignmentDrag.data!.actionLabel, 'DRAG TO ASSIGN');
    expect(assignmentCardDropLabel(assignmentDrag.data!), 'DRAG TO ASSIGN');
  });

  testWidgets('Brigade poster exposes legal assignment trick drags', (
    tester,
  ) async {
    final base = runtimeModel();
    final card = testCard(id: 'beet-10', suit: 'beet', value: 10);
    final model = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      lastTrick: Trick(
        plays: [TrickPlay(seatID: 0, card: card)],
        winnerSeatID: 0,
      ),
      legalActions: [
        testLegalAction(
          kind: actionAssign,
          label: 'Assign to wheat',
          engineAction: EngineAction(
            kind: actionAssign,
            playerID: 0,
            card: EngineCard(suit: card.suit, value: card.value),
            targetSuit: 'wheat',
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 520,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.brigade,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
          ),
        ),
      ),
    );

    final drag = tester
        .widgetList<Draggable<CardDragData>>(
          find.byType(Draggable<CardDragData>),
        )
        .where((candidate) => candidate.data?.cardID == card.id)
        .single;
    expect(drag.data?.kind, CardDragKind.assignment);
    expect(drag.data?.canDrop, isTrue);
  });

  testWidgets('hand and assignment cards share one vertical baseline', (
    tester,
  ) async {
    final base = runtimeModel();
    final assignmentCard = testCard(id: 'beet-10', suit: 'beet', value: 10);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 180,
          child: HandTray(
            model: modelWithActivePanel(
              runtimeModelWith(
                phase: phaseAssignment,
                selection: SelectionState.empty,
                jobs: base.table.jobs,
                lastTrick: Trick(
                  plays: [TrickPlay(seatID: 1, card: assignmentCard)],
                  winnerSeatID: 0,
                ),
              ),
              panelJobs,
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final handCardID = base.table.seats.first.hand.first.id;
    final handCard = find.byWidgetPredicate(
      (widget) => widget is GameCard && widget.card.id == handCardID,
    );
    final assignment = find.byWidgetPredicate(
      (widget) => widget is GameCard && widget.card.id == assignmentCard.id,
    );
    expect(tester.getTopLeft(handCard).dy, tester.getTopLeft(assignment).dy);
  });

  test('job display helpers order jobs and size tiles', () {
    final jobs = [emptyVisualJob('beet'), emptyVisualJob('wheat')];

    expect(jobsInDisplayOrder(jobs).map((job) => job.suit), [
      'wheat',
      'sunflower',
      'potato',
      'beet',
    ]);
    expect(jobsTileSpacing(100), jobsTileSpacingMin);
    expect(jobsTileSpacing(1000), jobsTileSpacingMax);
    expect(
      jobsTileHeight(
        availableHeight: 20,
        assignmentPhase: true,
        tokens: defaultDesignTokens.layout.jobs,
      ),
      defaultDesignTokens.layout.jobs.assignmentMinTileHeight,
    );
    expect(assignedJobCardRowCount(8), 2);
    expect(
      assignedJobCardRowWidth(
        rowCardCount: 4,
        cardSize: defaultDesignTokens.card.large,
      ),
      lessThan(defaultDesignTokens.card.large.width * 4),
    );
    expect(
      assignedJobCardsContentSize(
        cardCount: 8,
        cardSize: defaultDesignTokens.card.large,
      ).height,
      lessThan(defaultDesignTokens.card.large.height * 2),
    );
    expect(
      assignedJobTrickRows([
        for (var index = 0; index < 6; index += 1)
          testCard(id: 'wheat-$index', suit: 'wheat', value: index + 6),
      ]).map((row) => row.length),
      [4, 2],
    );
    final splitRoundRows = assignedJobTrickRows([
      testCard(id: 'wheat-6', suit: 'wheat', value: 6, assignmentRound: 1),
      testCard(id: 'wheat-7', suit: 'wheat', value: 7, assignmentRound: 2),
      testCard(id: 'wheat-8', suit: 'wheat', value: 8, assignmentRound: 2),
    ]);
    expect(splitRoundRows.map((row) => row.map((card) => card.id).toList()), [
      ['wheat-6'],
      ['wheat-7', 'wheat-8'],
    ]);
    final thirdRoundRows = assignedJobTrickRows([
      testCard(id: 'wheat-9', suit: 'wheat', value: 9, assignmentRound: 3),
    ]);
    expect(thirdRoundRows.map((row) => row.length), [0, 0, 1]);
    expect(
      assignedJobCardRowsContentSize(
        rows: splitRoundRows,
        cardSize: defaultDesignTokens.card.large,
      ).height,
      greaterThan(defaultDesignTokens.card.large.height),
    );
    final assignedCardSize = assignedJobCardSizeForRows(
      availableSize: const Size(420, 260),
      rows: splitRoundRows,
      tokens: defaultDesignTokens,
    );
    expect(assignedCardSize.width, defaultDesignTokens.card.medium.width);
    expect(assignedCardSize.height, defaultDesignTokens.card.medium.height);
    final jobWithPendingAssignment = Job(
      suit: 'wheat',
      hours: 11,
      requiredHours: jobRequiredHours,
      claimed: false,
      reward: null,
      assignedCards: [
        testCard(id: 'wheat-11', suit: 'wheat', value: 11),
        testCard(id: 'beet-12', suit: 'beet', value: 12, pending: true),
      ],
      validAssignmentTarget: true,
      highlighted: false,
    );
    expect(pendingAssignedJobHours(jobWithPendingAssignment), 12);
    expect(displayedJobHours(jobWithPendingAssignment), 23);
    final projectedJobs = buildProjectedJobs(
      legalActions: const [],
      trump: null,
      hoursForSuit: (_) => -20,
      claimedForSuit: (_) => false,
      rewardForSuit: (_) => null,
      assignedCardsForSuit: (_) => const [],
    );
    expect(projectedJobs.map((job) => job.hours), everyElement(0));
    final fullWidth = assignedJobCardsContentSize(
      cardCount: 5,
      cardSize: defaultDesignTokens.card.large,
    ).width;
    expect(
      assignedJobCardLeft(
        indexInRow: 0,
        rowCardCount: 1,
        fullWidth: fullWidth,
        cardSize: defaultDesignTokens.card.large,
      ),
      closeTo((fullWidth - defaultDesignTokens.card.large.width) / 2, 0.001),
    );
    expect(
      assignedJobCardSize(
        availableSize: const Size(420, 260),
        cardCount: 8,
        tokens: defaultDesignTokens,
      ),
      defaultDesignTokens.card.large,
    );
    expect(
      assignedJobCardSize(
        availableSize: const Size(120, 130),
        cardCount: 8,
        tokens: defaultDesignTokens,
      ),
      defaultDesignTokens.card.small,
    );
  });

  testWidgets('job cards fit narrow columns and retain trick row offsets', (
    tester,
  ) async {
    final cards = [
      for (var index = 0; index < 4; index += 1)
        testCard(
          id: 'wheat-${index + 6}',
          suit: 'wheat',
          value: index + 6,
          assignmentRound: 3,
        ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 120,
            height: 180,
            child: AssignedJobCardStack(
              cards: cards,
              tokens: defaultDesignTokens,
              trump: null,
            ),
          ),
        ),
      ),
    );

    final stackRect = tester.getRect(find.byType(AssignedJobCardStack));
    final cardFinders = [
      for (final card in cards)
        find.byKey(ValueKey('assigned-job-card-${card.id}')),
    ];
    for (final cardFinder in cardFinders) {
      final cardRect = tester.getRect(cardFinder);
      expect(cardRect.left, greaterThanOrEqualTo(stackRect.left));
      expect(cardRect.right, lessThanOrEqualTo(stackRect.right));
      expect(cardRect.height, lessThan(defaultDesignTokens.card.large.height));
    }
    expect(
      tester.getTopLeft(cardFinders.first).dy - stackRect.top,
      greaterThan(tester.getSize(cardFinders.first).height),
    );
    expect(tester.takeException(), isNull);
  });

  test('plot display helpers hide exiled cards and project selection', () {
    final wheat9 = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    final beet10 = testCard(id: 'beet-10', suit: 'beet', value: 10);
    final selected = selectedPlotCard(wheat9, 'wheat-9');

    expect(selected.selected, isTrue);
    expect(wheat9.selected, isFalse);
    expect(selectedPlotCard(beet10, 'wheat-9'), same(beet10));
    expect(visiblePlotCards([wheat9, beet10], {'wheat-9'}), [beet10]);
    final visibleStacks = visiblePlotStacks(
      [
        PlotStackState(revealed: [wheat9, beet10], hidden: [wheat9]),
      ],
      {'wheat-9'},
    );
    expect(visibleStacks.single.revealed, [beet10]);
    expect(visibleStacks.single.hidden, isEmpty);
  });

  testWidgets('swap selection frames plot and cellar cards', (tester) async {
    final card = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    String? draggedPlotCardID;
    String? draggedHandCardID;
    (String, String, String)? committedSwap;

    Widget cardView({required bool hidden, bool revealHidden = false}) =>
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: defaultDesignTokens.card.small.width,
              height: defaultDesignTokens.card.small.height,
              child: Stack(
                children: plotOverviewCardItems(
                  cards: [card],
                  stacks: const [],
                  hiddenCards: hidden,
                  revealHiddenCards: revealHidden,
                  splitHiddenCardFront: hidden,
                  cardSize: defaultDesignTokens.card.small,
                  selectedCardID: card.id,
                  selectable: true,
                  zone: hidden ? plotZoneHidden : plotZoneRevealed,
                  exiledCardIDs: const {},
                  tokens: defaultDesignTokens,
                  onPlotCardTap: (cardID, _) => draggedPlotCardID = cardID,
                  onSwapCardDrop: (handCardID, plotCardID, plotZone) =>
                      committedSwap = (handCardID, plotCardID, plotZone),
                ),
              ),
            ),
          ),
        );

    await tester.pumpWidget(cardView(hidden: false));

    expect(
      find.byKey(ValueKey('swap-selected-plot-card-${card.id}')),
      findsOneWidget,
    );
    expect(
      tester.widgetList<GameCard>(find.byType(GameCard)).single.card.selected,
      isTrue,
    );
    final plotDrag = tester.widget<Draggable<CardDragData>>(
      find.byType(Draggable<CardDragData>),
    );
    expect(plotDrag.data!.kind, CardDragKind.plot);
    expect(plotDrag.data!.plotZone, plotZoneRevealed);
    plotDrag.data!.onSwapWith!('beet-8', plotZoneRevealed);
    expect(committedSwap, ('beet-8', card.id, plotZoneRevealed));
    committedSwap = null;
    plotDrag.data!.onAccepted();
    expect(draggedPlotCardID, card.id);
    draggedPlotCardID = null;

    final handDrag = CardDragData(
      cardID: 'beet-8',
      kind: CardDragKind.hand,
      phase: phaseSwap,
      onAccepted: () => draggedHandCardID = 'beet-8',
    );
    final plotDrop = tester.widget<CardDropTarget>(find.byType(CardDropTarget));
    expect(plotDrop.accepts(handDrag), isTrue);
    plotDrop.onAccepted(handDrag);
    expect(draggedHandCardID, handDrag.cardID);
    expect(draggedPlotCardID, card.id);

    await tester.pumpWidget(cardView(hidden: true, revealHidden: true));
    await tester.pump();

    expect(
      find.byKey(ValueKey('swap-selected-plot-card-${card.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('cellar-split-preview-${card.id}')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ScaledHighlightableCardBack>(
            find.byType(ScaledHighlightableCardBack),
          )
          .card
          .selected,
      isTrue,
    );
  });

  testWidgets('swap plot cards can be dropped onto eligible hand cards', (
    tester,
  ) async {
    final base = runtimeModel();
    final handCard = cardWithSelection(
      base.table.seats.first.hand.first,
      highlighted: true,
    );
    String? selectedPlotCardID;
    String? selectedHandCardID;
    (String, String, String)? committedSwap;
    final plotDrag = CardDragData(
      cardID: 'beet-8',
      kind: CardDragKind.plot,
      phase: phaseSwap,
      onAccepted: () => selectedPlotCardID = 'beet-8',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 180,
          child: HandTray(
            model: runtimeModelWith(
              phase: phaseSwap,
              selection: SelectionState.empty,
              jobs: base.table.jobs,
              seats: [
                seatWithHand(base.table.seats.first, [handCard]),
                ...base.table.seats.skip(1),
              ],
            ),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            visibleTrayHeight: 150,
            onSwapHandCardTap: (cardID) => selectedHandCardID = cardID,
            onSwapCardDrop: (handCardID, plotCardID, plotZone) =>
                committedSwap = (handCardID, plotCardID, plotZone),
          ),
        ),
      ),
    );

    final handCardFinder = find.byKey(Key('hand-card-${handCard.id}'));
    final dropTargets = tester
        .widgetList<CardDropTarget>(
          find.ancestor(
            of: handCardFinder,
            matching: find.byType(CardDropTarget),
          ),
        )
        .where((target) => target.accepts(plotDrag))
        .toList(growable: false);
    expect(dropTargets, hasLength(1));

    dropTargets.single.onAccepted(plotDrag);

    expect(selectedPlotCardID, plotDrag.cardID);
    expect(selectedHandCardID, handCard.id);

    selectedPlotCardID = null;
    selectedHandCardID = null;
    final directPlotDrag = CardDragData(
      cardID: 'beet-8',
      kind: CardDragKind.plot,
      phase: phaseSwap,
      plotZone: plotZoneHidden,
      onSwapWith: (droppedHandCardID, _) =>
          committedSwap = (droppedHandCardID, 'beet-8', plotZoneHidden),
      onAccepted: () => selectedPlotCardID = 'beet-8',
    );
    dropTargets.single.onAccepted(directPlotDrag);

    expect(committedSwap, (handCard.id, directPlotDrag.cardID, plotZoneHidden));
    expect(selectedPlotCardID, isNull);
    expect(selectedHandCardID, isNull);

    committedSwap = null;
    final handDrag = tester.widget<Draggable<CardDragData>>(
      find.ancestor(
        of: handCardFinder,
        matching: find.byType(Draggable<CardDragData>),
      ),
    );
    handDrag.data!.onSwapWith!('beet-8', plotZoneHidden);
    expect(committedSwap, (handCard.id, 'beet-8', plotZoneHidden));
  });

  testWidgets('plot stack mini exposes revealed and hidden stack cards', (
    tester,
  ) async {
    final metrics = PlotPanelMetrics.fromSize(
      const Size(640, 360),
      defaultDesignTokens,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: PlotStackMini(
          stack: PlotStackState(
            revealed: [testCard(id: 'wheat-7', suit: 'wheat', value: 7)],
            hidden: [
              testCard(id: 'beet-8', suit: 'beet', value: 8),
              testCard(id: 'potato-9', suit: 'potato', value: 9),
            ],
          ),
          index: 0,
          metrics: metrics,
          tokens: defaultDesignTokens,
        ),
      ),
    );

    expect(find.byKey(const ValueKey('plot-stack-mini-0')), findsOneWidget);
    expect(find.byType(CardBackMini), findsOneWidget);
  });

  test('table display helpers centralize score and local seat policy', () {
    const scores = [
      Score(seatID: 0, visibleScore: 3, finalScore: null),
      Score(seatID: 1, visibleScore: 4, finalScore: 9),
      Score(seatID: 2, visibleScore: 8, finalScore: null),
    ];
    final seats = [
      testSeat(id: 0, name: 'AI', controller: controllerHeuristicAI),
      testSeat(id: 1, name: 'Remote', controller: controllerRemoteHuman),
      testSeat(
        id: 2,
        name: 'Local Human',
        controller: controllerHuman,
        isViewer: true,
      ),
    ];
    final base = runtimeModel();
    final model = TableViewModel(
      viewer: const Viewer(seatID: 2, privacyMode: viewerPrivacyNone),
      table: TableState(
        year: base.table.year,
        phase: base.table.phase,
        phasePrompt: base.table.phasePrompt,
        currentPlayerID: 1,
        trump: base.table.trump,
        isFamine: base.table.isFamine,
        maxTricks: base.table.maxTricks,
        seats: seats,
        jobs: base.table.jobs,
        trick: base.table.trick,
        lastTrick: base.table.lastTrick,
        requisitionEvents: base.table.requisitionEvents,
        exiledByYear: base.table.exiledByYear,
        scoreboard: base.table.scoreboard,
        gameResult: base.table.gameResult,
      ),
      panels: base.panels,
      selection: base.selection,
      legalActions: base.legalActions,
    );

    expect(finalScoreValue(scores[0]), 3);
    expect(finalScoreForSeat(scores, 1), 9);
    expect(inferredWinnerID(scores), 1);
    expect(isHumanControlledSeat(model.table.seats[1]), isTrue);
    expect(isLocalHumanSeat(model.table.seats[1]), isFalse);
    expect(localSeat(model).id, 2);
    expect(seatDisplayName(model.table.seats[2]), 'You');
  });

  test('player panel display helpers clamp compact layout metrics', () {
    expect(playerPanelOuterInset(100), 5);
    expect(playerPanelOuterInset(1000), 7);
    expect(playerPanelPortraitSize(160, 48), 36);
    expect(playerPanelRowSpacing(100), 3);
    expect(playerPanelRowSpacing(1000), 5);
    expect(playerPanelStatColumnWidth(100), 44);
    expect(playerPanelContentNaturalWidth(100), 99);
    expect(playerPanelCellarCardSpacing(100), -5);
    expect(playerPanelContentLeft(300), 105);
    expect(playerPanelContentRight(300), 258);
    expect(playerPanelPortraitLeft(300, 72), 18);
    expect(playerPanelPortraitTop(120, 72), 24);
    expect(playerPanelNameTop(120), 34.8);
    expect(playerPanelScoreTop(120), 26.4);
    expect(playerPanelLowerStatsTop(120), 61.2);
    expect(playerPanelScale(106.6324), closeTo(2.2215, 0.001));
    expect(playerPanelPortraitSize(273.5, 106.6324), closeTo(78.1971, 0.001));
    expect(playerPanelRowSpacing(273.5, 106.6324), closeTo(11.1075, 0.001));
    expect(
      playerPanelStatColumnWidth(273.5, 106.6324),
      closeTo(111.0754, 0.001),
    );
    expect(
      playerPanelContentNaturalWidthForSize(273.5, 106.6324),
      closeTo(241.2583, 0.001),
    );
    expect(
      playerPanelCellarCardSpacing(273.5, 106.6324),
      closeTo(-13.3291, 0.001),
    );
  });

  test('options display helpers clamp menu spacing', () {
    expect(optionsPanelLocalPadding.top, 8);
    expect(optionsPanelSurfaceMinHeight, 230);
    expect(optionsMenuSectionSpacing(100), optionsMenuSectionSpacingMin);
    expect(optionsMenuSectionSpacing(1000), optionsMenuSectionSpacingMax);
    expect(
      const GameMotion(speed: GameAnimationSpeed.normal).trumpSelectorHop,
      const Duration(milliseconds: 350),
    );
    expect(defaultGameAnimationSpeed, GameAnimationSpeed.normal);
    expect(GameAnimationSpeed.instant.automaticStepDelay, Duration.zero);
    expect(
      GameAnimationSpeed.fast.automaticStepDelay,
      const Duration(milliseconds: 340),
    );
    expect(
      GameAnimationSpeed.normal.automaticStepDelay,
      const Duration(milliseconds: 600),
    );
    expect(
      GameAnimationSpeed.normal.automaticTrumpSelectionDelay,
      const Duration(milliseconds: 2200),
    );
    expect(
      GameAnimationSpeed.normal.automaticRewardPlanningDelay,
      const Duration(milliseconds: 1100),
    );
    expect(
      jitteredAutomaticRewardPlanningDelay(GameAnimationSpeed.normal, 0),
      const Duration(milliseconds: 924),
    );
    expect(
      jitteredAutomaticRewardPlanningDelay(GameAnimationSpeed.normal, 1),
      const Duration(milliseconds: 1276),
    );
    expect(
      GameAnimationSpeed.normal.cardFlightDuration,
      const Duration(milliseconds: 520),
    );
    expect(
      GameAnimationSpeed.slow.cardFlightDuration,
      const Duration(milliseconds: 1040),
    );
    expect(
      const GameMotion(speed: GameAnimationSpeed.normal).activeCardSlotPulse,
      const Duration(milliseconds: 1800),
    );
  });

  test('board backgrounds avoid mode-specific gradients', () {
    expect(boardBackdropDecoration(defaultDesignTokens).gradient, isNull);
    expect(boardBackdropDecoration(lightDesignTokens).gradient, isNull);
    expect(playAreaBackdropDecoration(defaultDesignTokens).gradient, isNull);
    expect(playAreaBackdropDecoration(lightDesignTokens).gradient, isNull);
  });

  test('chrome text style avoids collapsed variable font axes', () {
    expect(kolkhozFontStyle.fontFamily, 'PTSans');
    expect(kolkhozFontStyle.fontVariations, isNull);
  });

  test('chrome command buttons use rail underlay assets', () {
    expect(chromeButtonPrimaryAsset, fieldPlanNavigationActiveFramePath);
    expect(chromeButtonSecondaryAsset, fieldPlanNavigationInactiveFramePath);
  });

  test('chrome rail underlays expose tiled nine-slice configs', () {
    final plain = chromeButtonNineSliceConfig(chromeButtonSecondaryAsset);
    expect(plain, isNotNull);
    expect(plain!.left, 32);
    expect(plain.top, 32);
    expect(plain.right, 32);
    expect(plain.bottom, 32);
    expect(plain.tileSampleSize, 64);

    expect(chromeButtonNineSliceConfig(chromeButtonPrimaryAsset), isNotNull);
  });

  testWidgets('chrome command labels use condensed display text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 260,
          height: 80,
          child: ChromeAssetButton(
            label: 'NEW GAME',
            backgroundAsset: chromeButtonPrimaryAsset,
            tokens: defaultDesignTokens,
            textColor: defaultDesignTokens.colors.onAccent,
            textSize: DisplayTextSize.headline,
          ),
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ChromeScaledLabel &&
            widget.text == 'NEW GAME' &&
            widget.size == DisplayTextSize.headline,
      ),
      findsOneWidget,
    );
  });

  test('card motion helpers report primary card zones', () {
    final model = runtimeModel();
    final zones = cardMotionZones(model);
    final cards = cardMotionCards(model);

    expect(zones['wheat-11'], const MotionZone.hand(0));
    expect(cards['wheat-11']?.rank, 'J');
  });

  test('selected trick cards move into the provisional motion zone', () {
    final before = runtimeModel();
    final viewer = localSeat(before);
    final card = viewer.hand.single;
    final selected = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty.copyWith(handCardID: card.id),
      jobs: before.table.jobs,
      seats: before.table.seats,
      trick: before.table.trick,
    );
    final committed = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      seats: [
        seatWithHand(viewer, const []),
        ...before.table.seats.where((seat) => seat.id != viewer.id),
      ],
      trick: Trick(
        plays: [TrickPlay(seatID: viewer.id, card: card)],
        winnerSeatID: null,
      ),
    );

    expect(cardMotionZones(before)[card.id], MotionZone.hand(viewer.id));
    expect(cardMotionZones(selected)[card.id], MotionZone.trick(viewer.id));
    expect(cardMotionZones(committed)[card.id], MotionZone.trick(viewer.id));
  });

  test('game motion disables every gameplay duration for reduced motion', () {
    const motion = GameMotion(
      speed: GameAnimationSpeed.normal,
      disableAnimations: true,
    );

    expect(motion.enabled, isFalse);
    expect(motion.cardFlightDuration, Duration.zero);
    expect(motion.cardLandingHold, Duration.zero);
    expect(motion.cameraFocusIn, Duration.zero);
    expect(motion.cameraFocusOut, Duration.zero);
    expect(motion.gaugeDelta, Duration.zero);
    expect(motion.jobGaugeImpact, Duration.zero);
    expect(motion.consequenceImpact, Duration.zero);
    expect(motion.valueImpact, Duration.zero);
    expect(motion.panelTransition, Duration.zero);
    expect(motion.turnTransition, Duration.zero);
    expect(motion.invalidShake, Duration.zero);
    expect(motion.handInteraction, Duration.zero);
    expect(motion.cardTactileResponse, Duration.zero);
    expect(motion.cardDeal, Duration.zero);
    expect(motion.cardReflow, Duration.zero);
    expect(motion.medalAppear, Duration.zero);
    expect(motion.heroMedalPulse, Duration.zero);
    expect(motion.activeCardSlotPulse, Duration.zero);
    expect(motion.trumpSelectorFrame, Duration.zero);
    expect(motion.rewardFlip, Duration.zero);
  });

  test('card flights arc without an end scale bounce', () {
    const from = Rect.fromLTWH(20, 500, 90, 140);
    const to = Rect.fromLTWH(620, 140, 120, 180);

    expect(cardFlightRectAt(from, to, 0), from);
    expect(cardFlightRectAt(from, to, 1), to);
    final midpoint = cardFlightRectAt(from, to, 0.5);
    final linearMidpoint = Rect.lerp(from, to, 0.5)!;
    expect(midpoint.center.dy, lessThan(linearMidpoint.center.dy));
  });

  testWidgets('tactile cards lift on hover and compress on press', (
    tester,
  ) async {
    const size = TokenCardSize(
      width: 90,
      height: 140,
      faceInset: 0,
      cornerWidth: 0,
      cornerHeight: 0,
      cornerRankFontSize: 0,
      cornerSuitSize: 0,
      topCornerRankSuitSpacing: 0,
      bottomCornerRankSuitSpacing: 0,
      topCornerSuitXOffset: 0,
      bottomCornerSuitXOffset: 0,
      pipSize: 0,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: TactileCardSurface(
            tokens: defaultDesignTokens,
            size: size,
            child: const SizedBox(width: 90, height: 140),
          ),
        ),
      ),
    );

    AnimatedScale scale() => tester.widget<AnimatedScale>(
      find.byKey(const Key('tactile-card-scale')),
    );
    expect(scale().scale, 1);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(TactileCardSurface)));
    await tester.pump();
    expect(scale().scale, tactileCardHoverScale);
    expect(find.byKey(const Key('card-hover-sheen')), findsOneWidget);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(TactileCardSurface)),
    );
    await tester.pump();
    expect(scale().scale, tactileCardPressedScale);
    await press.up();
    await mouse.removePointer();
    await tester.pump();
    expect(find.byKey(const Key('card-hover-sheen')), findsNothing);
  });

  test('planning rewards stay in the popup until planning ends', () {
    final rewards = [
      for (final job in runtimeModel().table.jobs)
        Job(
          suit: job.suit,
          hours: job.hours,
          requiredHours: job.requiredHours,
          claimed: job.claimed,
          reward: testCard(id: '${job.suit}-reward', suit: job.suit, value: 5),
          assignedCards: job.assignedCards,
          validAssignmentTarget: job.validAssignmentTarget,
          highlighted: job.highlighted,
        ),
    ];
    final planning = runtimeModelWith(
      phase: phasePlanning,
      selection: SelectionState.empty,
      jobs: rewards,
    );
    final trick = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: rewards,
    );
    final transition = GamePresentationTransition(
      id: 1,
      before: planning,
      after: trick,
      action: const EngineAction(
        kind: actionSetTrump,
        playerID: 0,
        suit: 'wheat',
      ),
    );

    expect(
      cardMotionZones(planning)['wheat-reward'],
      const MotionZone.rewardReveal('wheat'),
    );
    expect(
      cardMotionZones(trick)['wheat-reward'],
      const MotionZone.reward('wheat'),
    );
    expect(boardVisibleModelDuringTransition(trick, transition), planning);

    final previousGeometry = MotionGeometry({
      for (final (index, suit) in displaySuitOrder.indexed)
        rewardPileMotionSourceKey(suit): Rect.fromLTWH(
          100 + index * 60,
          300,
          42,
          58,
        ),
    });
    final currentGeometry = MotionGeometry({
      for (final (index, suit) in displaySuitOrder.indexed)
        jobGaugeMotionTargetKey(suit): Rect.fromLTWH(
          80 + index * 110,
          20,
          90,
          38,
        ),
    });
    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: planning,
      nextModel: trick,
      previousZones: cardMotionZones(planning),
      nextZones: cardMotionZones(trick),
      previousCards: cardMotionCards(planning),
      nextCards: cardMotionCards(trick),
      previousGeometry: previousGeometry,
      currentGeometry: currentGeometry,
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: transition.id,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.stages, hasLength(1));
    expect(plan.stages.single, hasLength(4));
    expect(
      plan.stages.single.map((flight) => flight.destinationZone),
      containsAll([
        for (final suit in displaySuitOrder) MotionZone.reward(suit),
      ]),
    );
  });

  test('confirming managed rewards leaves all four cards in the popup', () {
    final jobs = [
      for (final job in runtimeModel().table.jobs)
        Job(
          suit: job.suit,
          hours: job.hours,
          requiredHours: job.requiredHours,
          claimed: job.claimed,
          reward: testCard(id: '${job.suit}-reward', suit: job.suit, value: 8),
          assignedCards: job.assignedCards,
          validAssignmentTarget: job.validAssignmentTarget,
          highlighted: job.highlighted,
        ),
    ];
    final planning = runtimeModelWith(
      phase: phasePlanning,
      selection: SelectionState.empty,
      jobs: jobs,
    );
    final previousZones = cardMotionZones(planning);
    final nextZones = cardMotionZones(planning);
    final geometry = MotionGeometry({
      for (final (index, suit) in displaySuitOrder.indexed) ...{
        rewardPileMotionSourceKey(suit): Rect.fromLTWH(
          100 + index * 60,
          300,
          42,
          58,
        ),
        jobGaugeMotionTargetKey(suit): Rect.fromLTWH(
          80 + index * 110,
          20,
          90,
          38,
        ),
      },
    });

    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: planning,
      nextModel: planning,
      previousZones: previousZones,
      nextZones: nextZones,
      previousCards: cardMotionCards(planning),
      nextCards: cardMotionCards(planning),
      previousGeometry: geometry,
      currentGeometry: geometry,
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 2,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.stages, isEmpty);
  });

  test('managed reward swaps use a pronounced two-card exchange', () {
    final outgoing = testCard(id: 'wheat-5', suit: 'wheat', value: 5);
    final incoming = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    const rewardRect = Rect.fromLTWH(280, 220, 42, 58);
    const playerRect = Rect.fromLTWH(80, 40, 42, 58);
    final geometry = MotionGeometry({
      rewardPileMotionSourceKey('wheat'): rewardRect,
      playerCardMotionSourceKey(1): playerRect,
    });
    final previousZones = {
      outgoing.id: const MotionZone.rewardReveal('wheat'),
      incoming.id: const MotionZone.hand(1),
    };
    final nextZones = {
      outgoing.id: const MotionZone.hand(1),
      incoming.id: const MotionZone.rewardReveal('wheat'),
    };
    final cards = {outgoing.id: outgoing, incoming.id: incoming};

    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: runtimeModel(),
      nextModel: runtimeModel(),
      previousZones: previousZones,
      nextZones: nextZones,
      previousCards: cards,
      nextCards: cards,
      previousGeometry: geometry,
      currentGeometry: geometry,
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 3,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
      explicitTransition: true,
    );

    expect(plan.stages, hasLength(1));
    expect(plan.stages.single, hasLength(2));
    expect(plan.stages.single.every((flight) => flight.rewardExchange), isTrue);
    expect(
      plan.stages.single.every(
        (flight) =>
            flight.durationScale ==
            managedRewardExchangeCardFlightDurationScale,
      ),
      isTrue,
    );

    final entering = managedRewardExchangeRectAt(playerRect, rewardRect, 0.5);
    final leaving = managedRewardExchangeRectAt(rewardRect, playerRect, 0.5);
    expect((entering.center - leaving.center).distance, greaterThan(100));
  });

  test('revealed-job events stay in the popup during planning', () {
    expect(
      motionZoneForEngineTransition(
        zone: kcObjectZoneRevealedJob,
        owner: 0,
        targetSuit: 0,
        phase: phasePlanning,
      ),
      const MotionZone.rewardReveal('wheat'),
    );
    expect(
      motionZoneForEngineTransition(
        zone: kcObjectZoneRevealedJob,
        owner: 0,
        targetSuit: 0,
        phase: phaseTrick,
      ),
      const MotionZone.reward('wheat'),
    );
  });

  test('card motion planning is pure and preserves assignment intent', () {
    final before = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
    );
    final card = before.table.seats.first.hand.single;
    final nextZones = <String, MotionZone>{};
    final nextCards = <String, TableCard>{};

    final assigning = planCardMotionChanges(
      previousModel: before,
      nextModel: before,
      nextZones: nextZones,
      previousCards: {card.id: card},
      nextCards: nextCards,
      assignmentTargets: {card.id: card.suit},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
    );

    expect(assigning.nextZones[card.id], MotionZone.job(card.suit));
    expect(assigning.nextCards[card.id], card);
    expect(assigning.presentedAssignmentCardIDs, {card.id});
    expect(nextZones, isEmpty);
    expect(nextCards, isEmpty);
    expect(
      () => assigning.nextZones[card.id] = const MotionZone.hand(0),
      throwsUnsupportedError,
    );

    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
    );
    final leaving = planCardMotionChanges(
      previousModel: before,
      nextModel: after,
      nextZones: const {},
      previousCards: {card.id: card},
      nextCards: const {},
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: {card.id},
    );

    expect(leaving.leavingAssignment, isTrue);
    expect(leaving.suppressedCardIDs, contains(card.id));
    expect(leaving.presentedAssignmentCardIDs, isEmpty);
  });

  test('opponent swaps keep both card flights face down', () {
    final base = runtimeModel();
    final swapModel = runtimeModelWith(
      phase: phaseSwap,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    final handCard = testCard(id: 'wheat-hand', suit: 'wheat', value: 9);
    final cellarCard = testCard(id: 'beet-cellar', suit: 'beet', value: 8);
    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: 1,
      previousModel: swapModel,
      nextModel: swapModel,
      previousZones: {
        handCard.id: const MotionZone.hand(1),
        cellarCard.id: const MotionZone.plotHidden(1),
      },
      nextZones: {
        handCard.id: const MotionZone.plotHidden(1),
        cellarCard.id: const MotionZone.hand(1),
      },
      previousCards: {handCard.id: handCard, cellarCard.id: cellarCard},
      nextCards: {handCard.id: handCard, cellarCard.id: cellarCard},
      previousGeometry: MotionGeometry({
        MotionAnchor.card(handCard.id): const Rect.fromLTWH(20, 20, 48, 68),
        MotionAnchor.card(cellarCard.id): const Rect.fromLTWH(220, 140, 48, 68),
      }),
      currentGeometry: MotionGeometry({
        MotionAnchor.card(handCard.id): const Rect.fromLTWH(220, 140, 48, 68),
        MotionAnchor.card(cellarCard.id): const Rect.fromLTWH(20, 20, 48, 68),
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 1,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.flights, hasLength(2));
    expect(plan.flights.every((flight) => flight.faceDown), isTrue);
    expect(
      cardFlightShouldBeFaceDown(
        previousZone: const MotionZone.hand(1),
        nextZone: const MotionZone.plotRevealed(1),
        previousModel: swapModel,
        nextModel: swapModel,
      ),
      isTrue,
    );
    expect(
      cardFlightShouldBeFaceDown(
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.plotHidden(0),
        previousModel: swapModel,
        nextModel: swapModel,
      ),
      isFalse,
    );
    final postSwapModel = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    expect(
      cardFlightShouldBeFaceDown(
        previousZone: const MotionZone.hand(1),
        nextZone: const MotionZone.plotHidden(1),
        previousModel: swapModel,
        nextModel: postSwapModel,
      ),
      isTrue,
      reason: 'bot swap privacy must survive the final swap phase boundary',
    );
  });

  testWidgets('face-down card flights render the card back', (tester) async {
    final card = testCard(id: 'hidden-swap-card', suit: 'wheat', value: 9);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: Stack(
            children: [
              FlyingCard(
                flight: CardFlight(
                  id: 1,
                  card: card,
                  from: const Rect.fromLTWH(20, 20, 48, 68),
                  to: const Rect.fromLTWH(220, 140, 48, 68),
                  destinationZone: const MotionZone.plotHidden(1),
                  faceDown: true,
                ),
                tokens: defaultDesignTokens,
                duration: const Duration(seconds: 1),
                onDone: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('flying-card-back-hidden-swap-card')),
      findsOneWidget,
    );
    expect(find.byType(GameCard), findsNothing);
  });

  testWidgets('card flights grow continuously into a larger destination', (
    tester,
  ) async {
    final card = testCard(id: 'growing-flight', suit: 'wheat', value: 9);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: Stack(
            children: [
              FlyingCard(
                flight: CardFlight(
                  id: 2,
                  card: card,
                  from: const Rect.fromLTWH(20, 20, 40, 60),
                  to: const Rect.fromLTWH(180, 60, 100, 150),
                  destinationZone: const MotionZone.trick(0),
                ),
                tokens: defaultDesignTokens,
                duration: const Duration(seconds: 1),
                onDone: () {},
              ),
            ],
          ),
        ),
      ),
    );

    Positioned flightPosition() => tester.widget<Positioned>(
      find
          .descendant(
            of: find.byType(FlyingCard),
            matching: find.byType(Positioned),
          )
          .first,
    );

    expect(flightPosition().width, 40);
    expect(flightPosition().height, 60);

    await tester.pump(const Duration(milliseconds: 500));

    expect(flightPosition().width, allOf(greaterThan(40), lessThan(100)));
    expect(flightPosition().height, allOf(greaterThan(60), lessThan(150)));

    await tester.pump(const Duration(milliseconds: 500));

    expect(flightPosition().width, 100);
    expect(flightPosition().height, 150);
  });

  testWidgets(
    'hidden requisition flips at its source before flying with a red frame',
    (tester) async {
      final card = testCard(
        id: 'hidden-requisition-card',
        suit: 'wheat',
        value: 9,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 320,
            height: 240,
            child: Stack(
              children: [
                FlyingCard(
                  flight: CardFlight(
                    id: 2,
                    card: card,
                    from: const Rect.fromLTWH(20, 20, 48, 68),
                    to: const Rect.fromLTWH(220, 140, 48, 68),
                    destinationZone: const MotionZone.northExile(),
                    revealBeforeFlight: true,
                    requisitioned: true,
                  ),
                  tokens: defaultDesignTokens,
                  duration: const Duration(milliseconds: 520),
                  onDone: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey('flying-card-back-hidden-requisition-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey('requisition-card-frame-hidden-requisition-card'),
        ),
        findsOneWidget,
      );
      Positioned flightPosition() => tester
          .widgetList<Positioned>(
            find.descendant(
              of: find.byType(FlyingCard),
              matching: find.byType(Positioned),
            ),
          )
          .firstWhere(
            (positioned) =>
                positioned.left != null &&
                positioned.top != null &&
                positioned.width == 48 &&
                positioned.height == 68,
          );
      var positioned = flightPosition();
      expect(positioned.left, 20);

      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const ValueKey('flying-card-face-hidden-requisition-card')),
        findsOneWidget,
      );
      positioned = flightPosition();
      expect(positioned.left, 20);

      await tester.pump(const Duration(milliseconds: 300));

      positioned = flightPosition();
      expect(positioned.left, greaterThan(20));
      expect(
        find.byKey(
          const ValueKey('requisition-card-frame-hidden-requisition-card'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('requisition winner flashes a snowflake before flying North', (
    tester,
  ) async {
    final card = testCard(
      id: 'high-requisition-card',
      suit: 'wheat',
      value: 11,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: Stack(
            children: [
              FlyingCard(
                flight: CardFlight(
                  id: 3,
                  card: card,
                  from: const Rect.fromLTWH(20, 20, 48, 68),
                  to: const Rect.fromLTWH(220, 140, 48, 68),
                  destinationZone: const MotionZone.northExile(),
                  requisitioned: true,
                  requisitionWinnerCue: true,
                ),
                tokens: defaultDesignTokens,
                duration: const Duration(milliseconds: 520),
                onDone: () {},
              ),
            ],
          ),
        ),
      ),
    );

    Positioned flightPosition() => tester
        .widgetList<Positioned>(
          find.descendant(
            of: find.byType(FlyingCard),
            matching: find.byType(Positioned),
          ),
        )
        .firstWhere(
          (positioned) =>
              positioned.left != null &&
              positioned.top != null &&
              positioned.width == 48 &&
              positioned.height == 68,
        );
    final flash = find.byKey(
      const ValueKey('requisition-high-card-flash-high-requisition-card'),
    );

    expect(flash, findsOneWidget);
    expect(flightPosition().left, 20);
    await tester.pump(const Duration(milliseconds: 240));
    expect(flash, findsOneWidget);
    expect(flightPosition().left, 20);

    await tester.pump(const Duration(milliseconds: 300));
    expect(flash, findsNothing);
    expect(flightPosition().left, greaterThan(20));
  });

  test('fourth card flight precedes prefilled assignment flights', () {
    final base = runtimeModel();
    final finalCard = base.table.seats[0].hand.single;
    final firstAssignment = testCard(
      id: 'sunflower-7',
      suit: 'sunflower',
      value: 7,
      pending: true,
    );
    final secondAssignment = testCard(
      id: 'wheat-8',
      suit: 'wheat',
      value: 8,
      pending: true,
    );
    final before = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    final after = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
    );
    final previousZones = {
      finalCard.id: const MotionZone.hand(0),
      firstAssignment.id: const MotionZone.trick(1),
      secondAssignment.id: const MotionZone.trick(2),
    };
    final nextZones = {finalCard.id: const MotionZone.trick(0)};
    final cards = {
      finalCard.id: finalCard,
      firstAssignment.id: firstAssignment,
      secondAssignment.id: secondAssignment,
    };
    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: before,
      nextModel: after,
      previousZones: previousZones,
      nextZones: nextZones,
      previousCards: cards,
      nextCards: {finalCard.id: finalCard},
      previousGeometry: MotionGeometry({
        handCardMotionSourceKey(0): const Rect.fromLTWH(20, 220, 48, 68),
        trickCardMotionSourceKey(firstAssignment.id): const Rect.fromLTWH(
          150,
          100,
          48,
          68,
        ),
        trickCardMotionSourceKey(secondAssignment.id): const Rect.fromLTWH(
          210,
          100,
          48,
          68,
        ),
      }),
      currentGeometry: MotionGeometry({
        trickCardMotionTargetKey(0): const Rect.fromLTWH(90, 90, 48, 68),
        jobGaugeMotionTargetKey(firstAssignment.suit): const Rect.fromLTWH(
          280,
          20,
          90,
          38,
        ),
        jobGaugeMotionTargetKey(secondAssignment.suit): const Rect.fromLTWH(
          390,
          20,
          90,
          38,
        ),
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 17,
      assignmentCardIDs: [firstAssignment.id, secondAssignment.id],
      assignmentTargets: {
        firstAssignment.id: firstAssignment.suit,
        secondAssignment.id: secondAssignment.suit,
      },
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.stages, hasLength(3));
    expect(plan.stages[0].map((flight) => flight.card.id), [finalCard.id]);
    expect(plan.stages[1].map((flight) => flight.card.id), [
      firstAssignment.id,
    ]);
    expect(plan.stages[2].map((flight) => flight.card.id), [
      secondAssignment.id,
    ]);
  });

  test('final-year worker card flips before settling as trump', () {
    final base = runtimeModel();
    final trumpCard = testCard(
      id: 'final-worker-trump',
      suit: 'beet',
      value: 8,
    );
    final before = runtimeModelWith(
      phase: phasePlanning,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      isFamine: true,
    );
    final after = runtimeModelWith(
      phase: phasePlanning,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      isFamine: true,
      finalYearTrumpCard: trumpCard,
    );
    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: 8,
      previousModel: before,
      nextModel: after,
      previousZones: cardMotionZones(before),
      nextZones: cardMotionZones(after),
      previousCards: cardMotionCards(before),
      nextCards: cardMotionCards(after),
      previousGeometry: MotionGeometry({
        finalTrumpMotionSourceKey: Rect.fromLTWH(20, 20, 48, 68),
      }),
      currentGeometry: MotionGeometry({
        MotionAnchor.card(trumpCard.id): const Rect.fromLTWH(82, 20, 48, 68),
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 1,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.flights, hasLength(1));
    expect(plan.flights.single.destinationZone.kind, MotionZoneKind.finalTrump);
    expect(plan.flights.single.revealBeforeFlight, isTrue);
  });

  test('one-suit trick assignment flights move in parallel', () {
    final base = runtimeModel();
    final cards = [
      for (var index = 0; index < 4; index++)
        testCard(
          id: 'wheat-${index + 6}',
          suit: 'wheat',
          value: index + 6,
          pending: true,
        ),
    ];
    final before = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      lastTrick: Trick(
        plays: [
          for (final (index, card) in cards.indexed)
            TrickPlay(seatID: index, card: card),
        ],
        winnerSeatID: 3,
      ),
    );
    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: before,
      nextModel: before,
      previousZones: {
        for (final (index, card) in cards.indexed)
          card.id: MotionZone.trick(index),
      },
      nextZones: const {},
      previousCards: {for (final card in cards) card.id: card},
      nextCards: const {},
      previousGeometry: MotionGeometry({
        for (final (index, card) in cards.indexed)
          trickCardMotionSourceKey(card.id): Rect.fromLTWH(
            70.0 + index * 60,
            120,
            48,
            68,
          ),
      }),
      currentGeometry: MotionGeometry({
        jobGaugeMotionTargetKey('wheat'): const Rect.fromLTWH(320, 20, 90, 38),
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 18,
      assignmentCardIDs: [for (final card in cards) card.id],
      assignmentTargets: {for (final card in cards) card.id: 'wheat'},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.stages, hasLength(1));
    expect(plan.stages.single.map((flight) => flight.card.id), [
      for (final card in cards) card.id,
    ]);
  });

  testWidgets('card motion layer draws hand-to-trick flights', (tester) async {
    final before = runtimeModel();
    final playedCard = before.table.seats[0].hand.single;
    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      seats: [
        seatWithHand(before.table.seats[0], const []),
        before.table.seats[1],
        before.table.seats[2],
        before.table.seats[3],
      ],
      trick: Trick(
        plays: [TrickPlay(seatID: 0, card: playedCard)],
        winnerSeatID: null,
      ),
    );

    var currentModel = before;
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: currentModel,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                child: _CardMotionTestBoard(model: currentModel),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      currentModel = after;
    });
    await tester.pump();

    final playedStaticCard = find.byWidgetPredicate(
      (widget) => widget is GameCard && widget.card.id == playedCard.id,
    );
    final staticCardOpacity = tester.widget<Opacity>(
      find.descendant(of: playedStaticCard, matching: find.byType(Opacity)),
    );
    expect(staticCardOpacity.opacity, 0);
    expect(find.byType(FlyingCard), findsNothing);

    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsOneWidget);
  });

  testWidgets(
    'provisional trick selection flies once and confirm does not replay it',
    (tester) async {
      final before = runtimeModel();
      final viewer = localSeat(before);
      final card = viewer.hand.single;
      final selected = runtimeModelWith(
        phase: phaseTrick,
        selection: SelectionState.empty.copyWith(handCardID: card.id),
        jobs: before.table.jobs,
        seats: before.table.seats,
        trick: before.table.trick,
      );
      final committed = runtimeModelWith(
        phase: phaseTrick,
        selection: SelectionState.empty,
        jobs: before.table.jobs,
        seats: [
          seatWithHand(viewer, const []),
          ...before.table.seats.where((seat) => seat.id != viewer.id),
        ],
        trick: Trick(
          plays: [TrickPlay(seatID: viewer.id, card: card)],
          winnerSeatID: null,
        ),
      );

      var model = before;
      GamePresentationTransition? transition;
      late StateSetter setMotionState;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setMotionState = setState;
              return SizedBox(
                width: 420,
                height: 280,
                child: CardMotionLayer(
                  model: model,
                  tokens: defaultDesignTokens,
                  speed: GameAnimationSpeed.normal,
                  transition: transition,
                  child: _ProvisionalCardMotionTestBoard(model: model),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      setMotionState(() => model = selected);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.byType(FlyingCard), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.byType(FlyingCard), findsNothing);

      setMotionState(() {
        model = committed;
        transition = GamePresentationTransition(
          id: 29,
          before: selected,
          after: committed,
          event: EngineTransitionEvent(
            kind: kcTransitionCardMoved,
            playerID: viewer.id,
            card: EngineCardValue(
              suit: suitCode(card.suit)!,
              value: card.value,
            ),
            fromZone: kcObjectZoneHand,
            toZone: kcObjectZoneCurrentTrick,
            fromOwner: viewer.id,
            toOwner: viewer.id,
            targetSuit: -1,
          ),
        );
      });
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.byType(FlyingCard), findsNothing);
    },
  );

  testWidgets(
    'forced provisional flight hides its destination and lands at rendered size',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final before = runtimeModel();
      final viewer = localSeat(before);
      final card = viewer.hand.single;
      final selected = runtimeModelWith(
        phase: phaseTrick,
        selection: SelectionState.empty.copyWith(handCardID: card.id),
        jobs: before.table.jobs,
        seats: before.table.seats,
        trick: before.table.trick,
      );
      var model = before;
      late StateSetter setBoardState;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setBoardState = setState;
              return KolkhozBoard(
                model: model,
                tokens: defaultDesignTokens,
                language: KolkhozLanguage.en,
                appearance: KolkhozAppearance.dark,
                animationSpeed: GameAnimationSpeed.normal,
                onHandCardTap: (_) {},
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      setBoardState(() => model = selected);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      final flight = tester.widget<FlyingCard>(find.byType(FlyingCard)).flight;
      final provisionalCard = find.byKey(
        ValueKey('provisional-trick-card-${card.id}'),
      );
      final provisionalRect = tester.getRect(provisionalCard);
      expect(flight.to.width, closeTo(provisionalRect.width, 0.001));
      expect(flight.to.height, closeTo(provisionalRect.height, 0.001));
      expect(
        tester
            .widgetList<Opacity>(
              find.ancestor(
                of: provisionalCard,
                matching: find.byType(Opacity),
              ),
            )
            .any((opacity) => opacity.opacity == 0),
        isTrue,
      );

      await tester.pump(const Duration(milliseconds: 900));

      expect(find.byType(FlyingCard), findsNothing);
      expect(
        tester
            .widgetList<Opacity>(
              find.ancestor(
                of: provisionalCard,
                matching: find.byType(Opacity),
              ),
            )
            .any((opacity) => opacity.opacity == 0),
        isFalse,
      );
    },
  );

  testWidgets('accepted trick drags do not replay a scripted card flight', (
    tester,
  ) async {
    final before = runtimeModel();
    final viewer = localSeat(before);
    final card = viewer.hand.single;
    final selected = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty.copyWith(handCardID: card.id),
      jobs: before.table.jobs,
      seats: before.table.seats,
      trick: before.table.trick,
    );

    var model = before;
    String? draggedCardID;
    late StateSetter setMotionState;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                draggedCardID: draggedCardID,
                child: _ProvisionalCardMotionTestBoard(model: model),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      draggedCardID = card.id;
      model = selected;
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsNothing);
  });

  testWidgets('trick landing shows its winner before the queue advances', (
    tester,
  ) async {
    final before = runtimeModel();
    final playedCard = before.table.seats[0].hand.single;
    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      seats: [
        seatWithHand(before.table.seats[0], const []),
        ...before.table.seats.skip(1),
      ],
      trick: Trick(
        plays: [TrickPlay(seatID: 0, card: playedCard)],
        winnerSeatID: 0,
      ),
    );
    var model = before;
    GamePresentationTransition? transition;
    final completed = <int>[];
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                transition: transition,
                onTransitionComplete: completed.add,
                child: _CardMotionTestBoard(model: model),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      model = after;
      transition = GamePresentationTransition(
        id: 31,
        before: before,
        after: after,
        event: EngineTransitionEvent(
          kind: kcTransitionCardMoved,
          playerID: 0,
          card: EngineCardValue(
            suit: suitCode(playedCard.suit)!,
            value: playedCard.value,
          ),
          fromZone: kcObjectZoneHand,
          toZone: kcObjectZoneCurrentTrick,
          fromOwner: 0,
          toOwner: 0,
          targetSuit: -1,
        ),
      );
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsOneWidget);
    expect(completed, isEmpty);
    final flyingWinner = tester.widget<GameCard>(
      find.descendant(
        of: find.byType(FlyingCard),
        matching: find.byType(GameCard),
      ),
    );
    expect(flyingWinner.winningTrick, isTrue);
    expect(
      find.descendant(
        of: find.byType(FlyingCard),
        matching: find.byKey(const ValueKey('winning-trick-card-frame')),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 521));

    expect(find.byType(FlyingCard), findsNothing);
    expect(
      find.byKey(const ValueKey('winning-trick-card-frame')),
      findsOneWidget,
    );
    final landedCard = find.byWidgetPredicate(
      (widget) =>
          widget is MotionTrackedCard && widget.card.id == playedCard.id,
    );
    expect(landedCard, findsOneWidget);
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: landedCard, matching: find.byType(Opacity)),
          )
          .opacity,
      1,
    );
    expect(completed, isEmpty);

    await tester.pump(const Duration(milliseconds: 139));
    expect(completed, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(completed, [31]);
  });

  testWidgets('fourth trick card flies before assignment changes panels', (
    tester,
  ) async {
    final base = runtimeModel();
    final playedCard = base.table.seats[0].hand.single;
    final earlierPlays = [
      TrickPlay(
        seatID: 1,
        card: testCard(id: 'sunflower-7', suit: 'sunflower', value: 7),
      ),
      TrickPlay(
        seatID: 2,
        card: testCard(id: 'potato-8', suit: 'potato', value: 8),
      ),
      TrickPlay(
        seatID: 3,
        card: testCard(id: 'beet-10', suit: 'beet', value: 10),
      ),
    ];
    final before = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      trick: Trick(plays: earlierPlays, winnerSeatID: null),
    );
    final after = modelWithActivePanel(
      runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [
          seatWithHand(base.table.seats[0], const []),
          ...base.table.seats.skip(1),
        ],
        trick: const Trick(plays: [], winnerSeatID: null),
        lastTrick: Trick(
          plays: [
            ...earlierPlays,
            TrickPlay(seatID: 0, card: playedCard),
          ],
          winnerSeatID: 0,
        ),
      ),
      panelJobs,
    );

    var model = before;
    GamePresentationTransition? transition;
    late StateSetter setMotionState;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            final visibleModel = boardVisibleModelDuringTransition(
              model,
              transition,
            );
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                transition: transition,
                child: visibleModel.panels.active == panelBrigade
                    ? _CardMotionTestBoard(model: visibleModel)
                    : const SizedBox.expand(),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      model = after;
      transition = GamePresentationTransition(
        id: 23,
        before: before,
        after: after,
        event: EngineTransitionEvent(
          kind: kcTransitionCardMoved,
          playerID: 0,
          card: EngineCardValue(
            suit: suitCode(playedCard.suit)!,
            value: playedCard.value,
          ),
          fromZone: kcObjectZoneHand,
          toZone: kcObjectZoneCurrentTrick,
          fromOwner: 0,
          toOwner: 0,
          targetSuit: -1,
        ),
      );
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(
      boardVisibleModelDuringTransition(after, transition).panels.active,
      panelBrigade,
    );
    expect(find.byType(FlyingCard), findsOneWidget);
    expect(
      tester.widget<FlyingCard>(find.byType(FlyingCard)).flight.card.id,
      playedCard.id,
    );
  });

  test('prefilled assignment revision opens Fields before card motion', () {
    final after = modelWithActivePanel(
      runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: runtimeModel().table.jobs,
      ),
      panelJobs,
    );
    final transition = GamePresentationTransition(
      id: 24,
      before: after,
      after: after,
      event: const EngineTransitionEvent(
        kind: kcTransitionAssignmentTargeted,
        playerID: 0,
        card: EngineCardValue(suit: 0, value: 11),
        fromZone: kcObjectZoneLastTrick,
        toZone: kcObjectZonePendingAssignment,
        fromOwner: 0,
        toOwner: 0,
        targetSuit: 0,
      ),
      assignmentCardIDs: const ['wheat-11'],
      assignmentTargets: const {'wheat-11': 'wheat'},
    );

    expect(
      boardVisibleModelDuringTransition(after, transition).panels.active,
      panelJobs,
    );
    final resolved = GamePresentationTransition(
      id: 25,
      before: after,
      after: after,
      event: const EngineTransitionEvent(
        kind: kcTransitionTrickResolved,
        playerID: 0,
        card: EngineCardValue(suit: -1, value: 0),
        fromZone: kcObjectZoneCurrentTrick,
        toZone: kcObjectZoneLastTrick,
        fromOwner: -1,
        toOwner: 0,
        targetSuit: -1,
      ),
    );
    final opened = GamePresentationTransition(
      id: 26,
      before: after,
      after: after,
      event: const EngineTransitionEvent(
        kind: kcTransitionAssignmentOpened,
        playerID: 0,
        card: EngineCardValue(suit: -1, value: 0),
        fromZone: kcObjectZoneLastTrick,
        toZone: kcObjectZonePendingAssignment,
        fromOwner: 0,
        toOwner: 0,
        targetSuit: -1,
      ),
    );

    expect(
      boardVisibleModelDuringTransition(after, resolved).panels.active,
      panelBrigade,
    );
    expect(
      boardVisibleModelDuringTransition(after, opened).panels.active,
      panelJobs,
    );
  });

  testWidgets('Fields pulses only cards assigned during the current trick', (
    tester,
  ) async {
    final base = runtimeModel();
    final pendingCard = testCard(
      id: 'wheat-pending',
      suit: 'wheat',
      value: 9,
      pending: true,
      provisional: true,
    );
    final committedCard = testCard(
      id: 'wheat-committed',
      suit: 'wheat',
      value: 8,
    );
    final model = modelWithActivePanel(
      runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: [
          for (final job in base.table.jobs)
            job.suit == 'wheat'
                ? Job(
                    suit: job.suit,
                    hours: job.hours,
                    requiredHours: job.requiredHours,
                    claimed: job.claimed,
                    reward: job.reward,
                    assignedCards: [committedCard, pendingCard],
                    validAssignmentTarget: job.validAssignmentTarget,
                    highlighted: job.highlighted,
                  )
                : job,
        ],
      ),
      panelJobs,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 600,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.fields,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(const ValueKey('pending-assignment-card-pulse-wheat-pending')),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('provisional-assignment-card-ghost-wheat-pending'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('pending-assignment-card-pulse-wheat-committed'),
      ),
      findsNothing,
    );
  });

  testWidgets('all four sequential trick plays use stable zone anchors', (
    tester,
  ) async {
    final base = runtimeModel();
    final cards = [
      base.table.seats[0].hand.single,
      testCard(id: 'sunflower-7', suit: 'sunflower', value: 7),
      testCard(id: 'potato-8', suit: 'potato', value: 8),
      testCard(id: 'beet-10', suit: 'beet', value: 10),
    ];
    final plays = [
      for (final (seatID, card) in cards.indexed)
        TrickPlay(seatID: seatID, card: card),
    ];
    TableViewModel modelAfterPlays(int count) {
      final model = runtimeModelWith(
        phase: count == 4 ? phaseAssignment : phaseTrick,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [
          seatWithHand(
            base.table.seats[0],
            count == 0 ? base.table.seats[0].hand : const [],
          ),
          ...base.table.seats.skip(1),
        ],
        trick: count == 4
            ? const Trick(plays: [], winnerSeatID: null)
            : Trick(plays: plays.take(count).toList(), winnerSeatID: null),
        lastTrick: count == 4
            ? Trick(plays: plays, winnerSeatID: 0)
            : const Trick(plays: [], winnerSeatID: null),
      );
      return count == 4 ? modelWithActivePanel(model, panelJobs) : model;
    }

    var model = modelAfterPlays(0);
    GamePresentationTransition? transition;
    late StateSetter setMotionState;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            final visibleModel = boardVisibleModelDuringTransition(
              model,
              transition,
            );
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                transition: transition,
                child: _CardMotionTestBoard(model: visibleModel),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    for (var count = 1; count <= 4; count++) {
      final before = model;
      final after = modelAfterPlays(count);
      setMotionState(() {
        model = after;
        transition = GamePresentationTransition(
          id: 40 + count,
          before: before,
          after: after,
        );
      });
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.byType(FlyingCard), findsOneWidget);
      expect(
        tester.widget<FlyingCard>(find.byType(FlyingCard)).flight.card.id,
        cards[count - 1].id,
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.byType(FlyingCard), findsNothing);
    }
  });

  testWidgets('reduced motion completes a card transition without a flight', (
    tester,
  ) async {
    final before = runtimeModel();
    final playedCard = before.table.seats[0].hand.single;
    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      seats: [
        seatWithHand(before.table.seats[0], const []),
        ...before.table.seats.skip(1),
      ],
      trick: Trick(
        plays: [TrickPlay(seatID: 0, card: playedCard)],
        winnerSeatID: null,
      ),
    );
    var model = before;
    GamePresentationTransition? transition;
    final completed = <int>[];
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: StatefulBuilder(
            builder: (context, setState) {
              setMotionState = setState;
              return SizedBox(
                width: 420,
                height: 280,
                child: CardMotionLayer(
                  model: model,
                  tokens: defaultDesignTokens,
                  speed: GameAnimationSpeed.normal,
                  transition: transition,
                  onTransitionComplete: completed.add,
                  child: _CardMotionTestBoard(model: model),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      model = after;
      transition = GamePresentationTransition(
        id: 21,
        before: before,
        after: after,
      );
    });
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsNothing);
    expect(completed, [21]);
  });

  testWidgets('disposing during a card flight cancels playback safely', (
    tester,
  ) async {
    final before = runtimeModel();
    final playedCard = before.table.seats[0].hand.single;
    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      seats: [
        seatWithHand(before.table.seats[0], const []),
        ...before.table.seats.skip(1),
      ],
      trick: Trick(
        plays: [TrickPlay(seatID: 0, card: playedCard)],
        winnerSeatID: null,
      ),
    );
    var model = before;
    GamePresentationTransition? transition;
    final completed = <int>[];
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.slow,
                transition: transition,
                onTransitionComplete: completed.add,
                child: _CardMotionTestBoard(model: model),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      model = after;
      transition = GamePresentationTransition(
        id: 22,
        before: before,
        after: after,
      );
    });
    await tester.pump();
    await tester.pump();
    expect(find.byType(FlyingCard), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    expect(completed, isEmpty);
  });

  testWidgets('card motion layer draws redacted remote trick flights', (
    tester,
  ) async {
    final before = runtimeModel();
    final remoteCard = testCard(id: 'sunflower-7', suit: 'sunflower', value: 7);
    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      trick: Trick(
        plays: [TrickPlay(seatID: 2, card: remoteCard)],
        winnerSeatID: null,
      ),
    );

    var currentModel = before;
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: currentModel,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                child: _CardMotionTestBoard(model: currentModel),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      currentModel = after;
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsOneWidget);
  });

  testWidgets(
    'confirmed assignments animate in action order for the submitting player',
    (tester) async {
      final cards = [
        testCard(id: 'sunflower-7', suit: 'sunflower', value: 7),
        testCard(id: 'wheat-8', suit: 'wheat', value: 8),
      ];
      final before = runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: runtimeModel().table.jobs,
        lastTrick: Trick(
          plays: [
            TrickPlay(seatID: 2, card: cards[0]),
            TrickPlay(seatID: 3, card: cards[1]),
          ],
          winnerSeatID: 2,
        ),
      );
      TableViewModel pendingModel(int count) => runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: [
          for (final job in before.table.jobs)
            cards.take(count).any((card) => card.suit == job.suit)
                ? Job(
                    suit: job.suit,
                    hours: job.hours,
                    requiredHours: job.requiredHours,
                    claimed: job.claimed,
                    assignedCards: [
                      for (final card in cards.take(count))
                        if (card.suit == job.suit)
                          testCard(
                            id: card.id,
                            suit: card.suit,
                            value: card.value,
                            pending: true,
                          ),
                    ],
                    reward: job.reward,
                    validAssignmentTarget: job.validAssignmentTarget,
                    highlighted: job.highlighted,
                  )
                : job,
        ],
        lastTrick: before.table.lastTrick,
      );
      final pendingFirst = pendingModel(1);
      final pendingBoth = pendingModel(2);
      final after = runtimeModelWith(
        phase: phaseTrick,
        selection: SelectionState.empty,
        jobs: [
          for (final job in before.table.jobs)
            cards.any((card) => card.suit == job.suit)
                ? Job(
                    suit: job.suit,
                    hours: cards
                        .where((card) => card.suit == job.suit)
                        .fold(0, (total, card) => total + card.value),
                    requiredHours: job.requiredHours,
                    claimed: job.claimed,
                    assignedCards: [
                      for (final card in cards)
                        if (card.suit == job.suit) card,
                    ],
                    reward: job.reward,
                    validAssignmentTarget: job.validAssignmentTarget,
                    highlighted: job.highlighted,
                  )
                : job,
        ],
        lastTrick: const Trick(plays: [], winnerSeatID: null),
      );

      var currentModel = before;
      GamePresentationTransition? transition;
      final completedRevisions = <int>[];
      late StateSetter setMotionState;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setMotionState = setState;
              return SizedBox(
                width: 420,
                height: 280,
                child: CardMotionLayer(
                  model: currentModel,
                  tokens: defaultDesignTokens,
                  speed: GameAnimationSpeed.normal,
                  transition: transition,
                  onTransitionComplete: completedRevisions.add,
                  child: _CardMotionTestBoard(model: currentModel),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      setMotionState(() {
        currentModel = pendingFirst;
        transition = GamePresentationTransition(
          id: 11,
          before: before,
          after: pendingFirst,
          assignmentCardIDs: [cards[0].id],
          assignmentTargets: {cards[0].id: cards[0].suit},
        );
      });
      await tester.pump();
      await tester.pump();
      expect(find.byType(FlyingCard), findsOneWidget);
      expect(
        tester.widget<FlyingCard>(find.byType(FlyingCard)).flight.card.id,
        cards[0].id,
      );
      expect(completedRevisions, isEmpty);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.byType(FlyingCard), findsOneWidget);
      expect(completedRevisions, isEmpty);
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(FlyingCard), findsNothing);
      expect(completedRevisions, [11]);

      setMotionState(() {
        currentModel = pendingBoth;
        transition = GamePresentationTransition(
          id: 12,
          before: pendingFirst,
          after: pendingBoth,
          assignmentCardIDs: [cards[1].id],
          assignmentTargets: {cards[1].id: cards[1].suit},
        );
      });
      await tester.pump();
      await tester.pump();
      expect(find.byType(FlyingCard), findsOneWidget);
      expect(
        tester.widget<FlyingCard>(find.byType(FlyingCard)).flight.card.id,
        cards[1].id,
      );
      expect(completedRevisions, [11]);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.byType(FlyingCard), findsOneWidget);
      expect(completedRevisions, [11]);
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(FlyingCard), findsNothing);
      expect(completedRevisions, [11, 12]);

      setMotionState(() {
        currentModel = after;
        transition = GamePresentationTransition(
          id: 13,
          before: pendingBoth,
          after: after,
        );
      });
      await tester.pump();
      await tester.pump();
      expect(find.byType(FlyingCard), findsNothing);
      expect(completedRevisions, [11, 12, 13]);
    },
  );

  testWidgets('assignment flights keep running while switching panels', (
    tester,
  ) async {
    final card = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    final base = runtimeModel();
    final before = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      lastTrick: Trick(
        plays: [TrickPlay(seatID: 1, card: card)],
        winnerSeatID: 1,
      ),
    );
    final after = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: [
        for (final job in base.table.jobs)
          job.suit == card.suit
              ? Job(
                  suit: job.suit,
                  hours: job.hours,
                  requiredHours: job.requiredHours,
                  claimed: job.claimed,
                  assignedCards: [
                    testCard(
                      id: card.id,
                      suit: card.suit,
                      value: card.value,
                      pending: true,
                    ),
                  ],
                  reward: job.reward,
                  validAssignmentTarget: job.validAssignmentTarget,
                  highlighted: job.highlighted,
                )
              : job,
      ],
      lastTrick: before.table.lastTrick,
    );
    var model = before;
    GamePresentationTransition? transition;
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.slow,
                transition: transition,
                child: _ParallelAssignmentMotionTestBoard(card: card),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      model = after;
      transition = GamePresentationTransition(
        id: 31,
        before: before,
        after: after,
        assignmentCardIDs: [card.id],
        assignmentTargets: {card.id: card.suit},
      );
    });
    await tester.pump();
    await tester.pump();

    var flights = tester
        .widgetList<FlyingCard>(find.byType(FlyingCard))
        .toList();
    expect(flights, hasLength(2));
    expect(
      flights.singleWhere((flight) => flight.visible).flight.audiencePanel,
      panelBrigade,
    );

    setMotionState(() {
      model = modelWithActivePanel(after, panelJobs);
    });
    await tester.pump(const Duration(milliseconds: 200));

    flights = tester.widgetList<FlyingCard>(find.byType(FlyingCard)).toList();
    expect(flights, hasLength(2));
    expect(
      flights.singleWhere((flight) => flight.visible).flight.audiencePanel,
      panelJobs,
    );

    setMotionState(() {
      model = modelWithActivePanel(after, panelNorth);
    });
    await tester.pump(const Duration(milliseconds: 200));

    flights = tester.widgetList<FlyingCard>(find.byType(FlyingCard)).toList();
    expect(flights.where((flight) => flight.visible), isEmpty);
  });

  testWidgets('a revision without card motion completes after layout', (
    tester,
  ) async {
    GamePresentationTransition? transition;
    final completedRevisions = <int>[];
    late StateSetter setMotionState;
    final model = runtimeModel();

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 420,
              height: 280,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                transition: transition,
                onTransitionComplete: completedRevisions.add,
                child: _CardMotionTestBoard(model: model),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(
      () => transition = GamePresentationTransition(
        id: 2,
        before: model,
        after: model,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(completedRevisions, [2]);
  });

  testWidgets('an already active transition completes after initial layout', (
    tester,
  ) async {
    final model = runtimeModel();
    final completedTransitions = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 420,
          height: 280,
          child: CardMotionLayer(
            model: model,
            tokens: defaultDesignTokens,
            speed: GameAnimationSpeed.normal,
            transition: GamePresentationTransition(
              id: 7,
              before: model,
              after: model,
            ),
            onTransitionComplete: completedTransitions.add,
            child: _CardMotionTestBoard(model: model),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(completedTransitions, [7]);
  });

  testWidgets('reward destination is hidden before its flight starts', (
    tester,
  ) async {
    final base = runtimeModel();
    final reward = testCard(id: 'wheat-4', suit: 'wheat', value: 4);
    final beforeJobs = [
      for (final job in base.table.jobs)
        job.suit == 'wheat'
            ? Job(
                suit: job.suit,
                hours: jobRequiredHours,
                requiredHours: job.requiredHours,
                claimed: false,
                reward: reward,
                assignedCards: job.assignedCards,
                validAssignmentTarget: job.validAssignmentTarget,
                highlighted: job.highlighted,
              )
            : job,
    ];
    final before = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: beforeJobs,
    );
    final after = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: [
        for (final job in beforeJobs)
          job.suit == 'wheat'
              ? Job(
                  suit: job.suit,
                  hours: job.hours,
                  requiredHours: job.requiredHours,
                  claimed: true,
                  reward: null,
                  assignedCards: job.assignedCards,
                  validAssignmentTarget: job.validAssignmentTarget,
                  highlighted: job.highlighted,
                )
              : job,
      ],
      seats: [
        seatWithPlot(
          base.table.seats[0],
          PlotState(revealed: [reward], hidden: const [], stacks: const []),
        ),
        ...base.table.seats.skip(1),
      ],
    );
    var model = before;
    GamePresentationTransition? transition;
    late StateSetter update;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return SizedBox(
              width: 900,
              height: 600,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                transition: transition,
                child: StaticHeroGamePanel(
                  kind: StaticHeroGamePanelKind.brigade,
                  model: model,
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  showPlanningPanel: false,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    update(() {
      model = after;
      transition = GamePresentationTransition(
        id: 91,
        before: before,
        after: after,
        event: const EngineTransitionEvent(
          kind: kcTransitionCardMoved,
          playerID: 0,
          card: EngineCardValue(suit: 0, value: 4),
          fromZone: kcObjectZoneRevealedJob,
          toZone: kcObjectZonePlotRevealed,
          fromOwner: 0,
          toOwner: 0,
          targetSuit: 0,
        ),
      );
    });
    await tester.pump();

    final destination = find.byWidgetPredicate(
      (widget) => widget is MotionTrackedCard && widget.card.id == reward.id,
    );
    expect(destination, findsOneWidget);
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: destination, matching: find.byType(Opacity)),
          )
          .opacity,
      0,
    );
  });

  testWidgets('field-plan requisition flies a local card to North', (
    tester,
  ) async {
    final before = runtimeModel();
    final card = before.table.seats[0].hand.single;
    final seat = before.table.seats[0];
    final after = runtimeModelWith(
      phase: phaseRequisition,
      selection: SelectionState.empty,
      jobs: before.table.jobs,
      seats: [seatWithHand(seat, const []), ...before.table.seats.skip(1)],
      requisitionEvents: [
        RequisitionEvent(
          seatID: seat.id,
          suit: card.suit,
          card: card,
          message: 'Requisitioned.',
        ),
      ],
      exiledByYear: {
        ...before.table.exiledByYear,
        before.table.year: [card],
      },
    );

    var currentModel = before;
    late StateSetter setMotionState;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 900,
              height: 600,
              child: CardMotionLayer(
                model: currentModel,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                child: StaticHeroGamePanel(
                  kind: StaticHeroGamePanelKind.brigade,
                  model: currentModel,
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  showPlanningPanel: false,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      currentModel = after;
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsOneWidget);
    expect(plotSeatIDForMotionCard(after, card.id), 0);
  });

  testWidgets(
    'requisitioned card leaves its retained plot source immediately',
    (tester) async {
      final base = runtimeModel();
      final card = base.table.seats[0].hand.single;
      final seat = seatWithPlot(
        seatWithHand(base.table.seats[0], const []),
        PlotState(revealed: const [], hidden: [card], stacks: const []),
      );
      final before = runtimeModelWith(
        phase: phaseTrick,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [seat, ...base.table.seats.skip(1)],
      );
      final after = runtimeModelWith(
        phase: phaseRequisition,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [seat, ...base.table.seats.skip(1)],
        requisitionEvents: [
          RequisitionEvent(
            seatID: seat.id,
            suit: card.suit,
            card: card,
            message: 'Requisitioned.',
          ),
        ],
        exiledByYear: {
          ...base.table.exiledByYear,
          base.table.year: [card],
        },
      );

      var model = before;
      late StateSetter updateModel;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              updateModel = setState;
              return SizedBox(
                width: 900,
                height: 600,
                child: CardMotionLayer(
                  model: model,
                  tokens: defaultDesignTokens,
                  speed: GameAnimationSpeed.normal,
                  child: StaticHeroGamePanel(
                    kind: StaticHeroGamePanelKind.brigade,
                    model: model,
                    tokens: defaultDesignTokens,
                    language: KolkhozLanguage.en,
                    showPlanningPanel: false,
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      updateModel(() => model = after);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.byType(FlyingCard), findsOneWidget);
      expect(find.byKey(ValueKey('poster-fan-paint-${card.id}')), findsNothing);
      expect(
        find.byKey(const ValueKey('poster-fan-paint-seat-0-cellar-0')),
        findsNothing,
      );
    },
  );

  testWidgets('field-plan requisition flies a redacted online card to North', (
    tester,
  ) async {
    final base = runtimeModel();
    final card = base.table.seats[0].hand.single;
    final before = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        seatWithHand(base.table.seats[0], const []),
        ...base.table.seats.skip(1),
      ],
    );
    final redactedOnlineModel = runtimeModelWith(
      phase: phaseRequisition,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: before.table.seats,
      requisitionEvents: [
        RequisitionEvent(
          seatID: 2,
          suit: card.suit,
          card: card,
          message: 'Requisitioned.',
        ),
      ],
      exiledByYear: {
        ...base.table.exiledByYear,
        base.table.year: [card],
      },
    );

    var currentModel = before;
    late StateSetter setMotionState;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            return SizedBox(
              width: 900,
              height: 600,
              child: CardMotionLayer(
                model: currentModel,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                child: StaticHeroGamePanel(
                  kind: StaticHeroGamePanelKind.brigade,
                  model: currentModel,
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  showPlanningPanel: false,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() {
      currentModel = redactedOnlineModel;
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsOneWidget);
    expect(plotSeatIDForMotionCard(redactedOnlineModel, card.id), 2);
  });

  testWidgets('player profiles keep the cellar stat nearest the board center', (
    tester,
  ) async {
    const size = Size(900, 600);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StaticHeroGamePanel(
          kind: StaticHeroGamePanelKind.brigade,
          model: model,
          tokens: defaultDesignTokens,
          language: KolkhozLanguage.en,
          showPlanningPanel: false,
        ),
      ),
    );
    await tester.pump();

    for (final seat in model.table.seats) {
      final portrait = tester.getCenter(
        find.byKey(Key('player-profile-portrait-${seat.id}')),
      );
      final cellar = tester.getCenter(
        find.byKey(Key('player-profile-cellar-${seat.id}')),
      );
      final plot = tester.getCenter(
        find.byKey(Key('player-profile-plot-${seat.id}')),
      );
      expect(
        (cellar.dx - portrait.dx).abs(),
        lessThan((plot.dx - portrait.dx).abs()),
        reason: 'seat ${seat.id} should place its cellar stat inward',
      );
    }
  });

  testWidgets('viewer cellar stat shows value while rivals show card count', (
    tester,
  ) async {
    const size = Size(900, 600);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final base = runtimeModel();
    final viewer = base.table.seats.singleWhere((seat) => seat.isViewer);
    final rival = base.table.seats.firstWhere((seat) => !seat.isViewer);
    final viewerWithCellar = seatWithPlot(
      viewer,
      PlotState(
        revealed: const [],
        hidden: [
          testCard(id: 'wheat-8', suit: 'wheat', value: 8),
          testCard(id: 'beet-12', suit: 'beet', value: 12),
        ],
        stacks: [
          PlotStackState(
            revealed: const [],
            hidden: [testCard(id: 'potato-5', suit: 'potato', value: 5)],
          ),
        ],
      ),
    );
    final rivalWithCellar = seatWithPlot(
      rival,
      PlotState(
        revealed: const [],
        hidden: [
          testCard(id: 'wheat-7', suit: 'wheat', value: 7),
          testCard(id: 'beet-9', suit: 'beet', value: 9),
        ],
        stacks: const [],
      ),
    );
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        for (final seat in base.table.seats)
          if (seat.id == viewer.id)
            viewerWithCellar
          else if (seat.id == rival.id)
            rivalWithCellar
          else
            seat,
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StaticHeroGamePanel(
          kind: StaticHeroGamePanelKind.brigade,
          model: model,
          tokens: defaultDesignTokens,
          language: KolkhozLanguage.en,
          showPlanningPanel: false,
        ),
      ),
    );
    await tester.pump();

    String cellarText(int seatID) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(Key('player-profile-cellar-$seatID')),
            matching: find.byType(Text),
          ),
        )
        .data!;

    expect(cellarText(viewer.id), '25');
    expect(cellarText(rival.id), '2');
  });

  testWidgets('field-plan cellar cards stay split-visible for their owner', (
    tester,
  ) async {
    final base = runtimeModel();
    final localCard = testCard(id: 'beet-cellar', suit: 'beet', value: 8);
    final opponentCard = testCard(
      id: 'potato-cellar',
      suit: 'potato',
      value: 9,
    );
    final opponentPlotCard = testCard(
      id: 'wheat-opponent-plot',
      suit: 'wheat',
      value: 10,
    );
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        seatWithPlot(
          base.table.seats[0],
          PlotState(revealed: const [], hidden: [localCard], stacks: const []),
        ),
        seatWithPlot(
          base.table.seats[1],
          PlotState(
            revealed: [opponentPlotCard],
            hidden: [opponentCard],
            stacks: const [],
          ),
        ),
        ...base.table.seats.skip(2),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 600,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.brigade,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(InteractiveCardFlip), findsOneWidget);
    expect(find.byKey(ValueKey('cellar-face-${localCard.id}')), findsOneWidget);
    expect(
      find.byKey(ValueKey('cellar-face-${opponentCard.id}')),
      findsNothing,
    );
    expect(
      find.byKey(ValueKey('cellar-split-preview-${localCard.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('cellar-back-wedge-${localCard.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('plot-fidget-${opponentCard.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('plot-fidget-${opponentPlotCard.id}')),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey('plot-fidget-${localCard.id}')), findsOneWidget);

    await tester.tap(find.byKey(Key('static-hero-card-${localCard.id}')));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('cellar-face-${localCard.id}')), findsOneWidget);
    expect(
      find.byKey(ValueKey('cellar-split-preview-${localCard.id}')),
      findsOneWidget,
    );
  });

  testWidgets(
    'Viewer cellar cards remain split-visible throughout swap while rivals stay hidden',
    (tester) async {
      final base = runtimeModel();
      final localCards = [
        testCard(id: 'beet-cellar-8', suit: 'beet', value: 8),
        testCard(id: 'wheat-cellar-7', suit: 'wheat', value: 7),
      ];
      final opponentCard = testCard(
        id: 'potato-cellar-9',
        suit: 'potato',
        value: 9,
      );
      final swappedInCard = testCard(
        id: 'sunflower-cellar-6',
        suit: 'sunflower',
        value: 6,
      );
      TableViewModel modelForPhase(
        String phase, {
        int currentPlayerID = 0,
        List<TableCard>? viewerCards,
      }) => runtimeModelWith(
        phase: phase,
        currentPlayerID: currentPlayerID,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [
          seatWithPlot(
            base.table.seats[0],
            PlotState(
              revealed: const [],
              hidden: viewerCards ?? localCards,
              stacks: const [],
            ),
          ),
          seatWithPlot(
            base.table.seats[1],
            PlotState(
              revealed: const [],
              hidden: [opponentCard],
              stacks: const [],
            ),
          ),
          ...base.table.seats.skip(2),
        ],
      );
      var model = modelForPhase(phaseTrick);
      late StateSetter update;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return SizedBox(
                width: 900,
                height: 600,
                child: StaticHeroGamePanel(
                  kind: StaticHeroGamePanelKind.brigade,
                  model: model,
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  showPlanningPanel: false,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();

      for (final card in localCards) {
        expect(find.byKey(ValueKey('cellar-face-${card.id}')), findsOneWidget);
        expect(
          find.byKey(ValueKey('cellar-split-preview-${card.id}')),
          findsOneWidget,
        );
      }
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ScaledHighlightableCardBack &&
              widget.card.id == opponentCard.id,
        ),
        findsOneWidget,
      );

      update(() => model = modelForPhase(phaseSwap));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));

      for (final card in localCards) {
        expect(
          find.byKey(ValueKey('cellar-split-preview-${card.id}')),
          findsOneWidget,
        );
        expect(find.byKey(ValueKey('cellar-face-${card.id}')), findsOneWidget);
        expect(
          find.byKey(ValueKey('cellar-back-wedge-${card.id}')),
          findsOneWidget,
        );
      }
      final trumpCellarCard = find.descendant(
        of: find.byKey(ValueKey('cellar-face-${localCards.last.id}')),
        matching: find.byType(GameCard),
      );
      expect(trumpCellarCard, findsOneWidget);
      final renderedTrumpCellarCard = tester.widget<GameCard>(trumpCellarCard);
      expect(renderedTrumpCellarCard.trump, model.table.trump);
      expect(
        cardUsesTrumpTemplate(
          card: renderedTrumpCellarCard.card,
          trump: renderedTrumpCellarCard.trump,
        ),
        isTrue,
      );
      await tester.tap(
        find.byKey(Key('static-hero-card-${localCards.first.id}')),
      );
      await tester.pump();
      expect(
        find.byKey(ValueKey('cellar-face-${localCards.first.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('cellar-face-${opponentCard.id}')),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ScaledHighlightableCardBack &&
              widget.card.id == opponentCard.id,
        ),
        findsOneWidget,
      );

      update(
        () => model = modelForPhase(
          phaseSwap,
          viewerCards: [...localCards, swappedInCard],
        ),
      );
      await tester.pump();
      expect(
        find.byKey(ValueKey('cellar-face-${swappedInCard.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('cellar-back-wedge-${swappedInCard.id}')),
        findsOneWidget,
      );

      update(
        () => model = modelForPhase(
          phaseSwap,
          currentPlayerID: 1,
          viewerCards: [...localCards, swappedInCard],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));

      for (final card in [...localCards, swappedInCard]) {
        expect(
          find.byKey(ValueKey('cellar-split-preview-${card.id}')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('cellar-back-wedge-${card.id}')),
          findsOneWidget,
        );
        expect(find.byKey(ValueKey('cellar-face-${card.id}')), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Planning reveals viewer cellar cards while rival cellar cards stay hidden',
    (tester) async {
      final base = runtimeModel();
      final viewerCard = testCard(
        id: 'viewer-planning-cellar',
        suit: 'wheat',
        value: 8,
      );
      final opponentCard = testCard(
        id: 'opponent-planning-cellar',
        suit: 'beet',
        value: 9,
      );
      TableViewModel modelForPhase(String phase) => runtimeModelWith(
        phase: phase,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [
          seatWithPlot(
            base.table.seats[0],
            PlotState(
              revealed: const [],
              hidden: [viewerCard],
              stacks: const [],
            ),
          ),
          seatWithPlot(
            base.table.seats[1],
            PlotState(
              revealed: const [],
              hidden: [opponentCard],
              stacks: const [],
            ),
          ),
          ...base.table.seats.skip(2),
        ],
      );
      var model = modelForPhase(phaseTrick);
      late StateSetter update;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return SizedBox(
                width: 900,
                height: 600,
                child: StaticHeroGamePanel(
                  kind: StaticHeroGamePanelKind.brigade,
                  model: model,
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  showPlanningPanel: false,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byKey(ValueKey('cellar-face-${viewerCard.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('cellar-split-preview-${viewerCard.id}')),
        findsOneWidget,
      );

      update(() => model = modelForPhase(phasePlanning));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));

      expect(
        find.byKey(ValueKey('cellar-face-${viewerCard.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('cellar-split-preview-${viewerCard.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('cellar-face-${opponentCard.id}')),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ScaledHighlightableCardBack &&
              widget.card.id == opponentCard.id,
        ),
        findsOneWidget,
      );

      update(() => model = modelForPhase(phaseTrick));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));
      expect(
        find.byKey(ValueKey('cellar-face-${viewerCard.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('cellar-split-preview-${viewerCard.id}')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Requisition reveals the viewer cellar together while rivals stay hidden',
    (tester) async {
      final base = runtimeModel();
      final viewerCards = [
        testCard(id: 'viewer-requisition-cellar-1', suit: 'wheat', value: 8),
        testCard(id: 'viewer-requisition-cellar-2', suit: 'beet', value: 9),
      ];
      final opponentCard = testCard(
        id: 'opponent-requisition-cellar',
        suit: 'potato',
        value: 10,
      );
      TableViewModel modelForPhase(String phase) => runtimeModelWith(
        phase: phase,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        seats: [
          seatWithPlot(
            base.table.seats[0],
            PlotState(
              revealed: const [],
              hidden: viewerCards,
              stacks: const [],
            ),
          ),
          seatWithPlot(
            base.table.seats[1],
            PlotState(
              revealed: const [],
              hidden: [opponentCard],
              stacks: const [],
            ),
          ),
          ...base.table.seats.skip(2),
        ],
      );
      var model = modelForPhase(phaseTrick);
      late StateSetter update;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return SizedBox(
                width: 900,
                height: 600,
                child: StaticHeroGamePanel(
                  kind: StaticHeroGamePanelKind.brigade,
                  model: model,
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  showPlanningPanel: false,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();

      update(() => model = modelForPhase(phaseRequisition));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));

      for (final card in viewerCards) {
        expect(find.byKey(ValueKey('cellar-face-${card.id}')), findsOneWidget);
        expect(
          find.byKey(ValueKey('cellar-split-preview-${card.id}')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('cellar-back-wedge-${card.id}')),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(ValueKey('cellar-face-${opponentCard.id}')),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ScaledHighlightableCardBack &&
              widget.card.id == opponentCard.id,
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('new face-up plot cards are outermost and topmost', (
    tester,
  ) async {
    final base = runtimeModel();
    final leftOld = testCard(id: 'left-old', suit: 'beet', value: 7);
    final leftNew = testCard(id: 'left-new', suit: 'wheat', value: 8);
    final rightOld = testCard(id: 'right-old', suit: 'potato', value: 9);
    final rightNew = testCard(id: 'right-new', suit: 'sunflower', value: 10);
    final model = runtimeModelWith(
      phase: phaseSwap,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        seatWithPlot(
          base.table.seats[0],
          PlotState(
            revealed: [rightOld, rightNew],
            hidden: const [],
            stacks: const [],
          ),
        ),
        seatWithPlot(
          base.table.seats[1],
          PlotState(
            revealed: [leftOld, leftNew],
            hidden: const [],
            stacks: const [],
          ),
        ),
        ...base.table.seats.skip(2),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 600,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.brigade,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
          ),
        ),
      ),
    );

    Offset cardPosition(TableCard card) =>
        tester.getTopLeft(find.byKey(ValueKey('poster-fan-paint-${card.id}')));
    expect(cardPosition(leftNew).dx, lessThan(cardPosition(leftOld).dx));
    expect(cardPosition(rightNew).dx, greaterThan(cardPosition(rightOld).dx));

    Stack fanFor(TableCard oldCard, TableCard newCard) => tester.widget<Stack>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Stack &&
            widget.children.any(
              (child) =>
                  child.key == ValueKey('poster-fan-layer-${oldCard.id}'),
            ) &&
            widget.children.any(
              (child) =>
                  child.key == ValueKey('poster-fan-layer-${newCard.id}'),
            ),
      ),
    );
    int paintIndex(Stack fan, TableCard card) => fan.children.indexWhere(
      (child) => child.key == ValueKey('poster-fan-layer-${card.id}'),
    );

    for (final (oldCard, newCard) in [
      (leftOld, leftNew),
      (rightOld, rightNew),
    ]) {
      final fan = fanFor(oldCard, newCard);
      expect(paintIndex(fan, newCard), greaterThan(paintIndex(fan, oldCard)));
    }
  });

  testWidgets('plot rows keep growing outward while horizontal space remains', (
    tester,
  ) async {
    final base = runtimeModel();
    final cards = [
      for (var index = 0; index < 7; index++)
        testCard(
          id: 'wide-plot-$index',
          suit: displaySuitOrder[index % displaySuitOrder.length],
          value: index + 2,
        ),
    ];
    final model = runtimeModelWith(
      phase: phaseSwap,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      seats: [
        seatWithPlot(
          base.table.seats[0],
          PlotState(revealed: cards, hidden: const [], stacks: const []),
        ),
        ...base.table.seats.skip(1),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 640,
          height: 360,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.brigade,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
          ),
        ),
      ),
    );

    final positions = [
      for (final card in cards)
        tester.getTopLeft(find.byKey(ValueKey('poster-fan-paint-${card.id}'))),
    ];
    expect(positions.map((position) => position.dy).toSet(), hasLength(1));
    expect(positions.last.dx, greaterThan(positions.first.dx));
  });

  testWidgets('field-plan played cards retain their trump artwork', (
    tester,
  ) async {
    final base = runtimeModel();
    final trumpCard = testCard(id: 'wheat-trump', suit: 'wheat', value: 10);
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: base.table.jobs,
      trick: Trick(
        plays: [TrickPlay(seatID: 1, card: trumpCard)],
        winnerSeatID: null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 600,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.brigade,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
          ),
        ),
      ),
    );

    final playedCard = find.descendant(
      of: find.byKey(Key('static-hero-trick-card-${trumpCard.id}')),
      matching: find.byType(GameCard),
    );
    expect(playedCard, findsOneWidget);
    expect(tester.widget<GameCard>(playedCard).trump, model.table.trump);
    expect(
      cardUsesTrumpTemplate(
        card: tester.widget<GameCard>(playedCard).card,
        trump: tester.widget<GameCard>(playedCard).trump,
      ),
      isTrue,
    );
    expect(
      tester.widget<GameCard>(playedCard).sizeOverride,
      defaultDesignTokens.card.large,
    );
    expect(
      find.descendant(
        of: find.byKey(Key('static-hero-trick-card-${trumpCard.id}')),
        matching: find.byType(TetheredCardSurface),
      ),
      findsOneWidget,
    );
    final emptyTargetSize = tester.getSize(
      find.byKey(const Key('static-hero-trick-target-0')),
    );
    final playedTargetSize = tester.getSize(
      find.byKey(const Key('static-hero-trick-target-1')),
    );
    final playedDropAreaSize = tester.getSize(
      find.byKey(const Key('static-hero-trick-drop-area-1')),
    );
    final playedCardAreaSize = tester.getSize(
      find.byKey(const Key('static-hero-trick-card-area-1')),
    );
    expect(emptyTargetSize, playedTargetSize);
    expect(
      playedCardAreaSize,
      tester.getSize(find.byKey(Key('static-hero-trick-card-${trumpCard.id}'))),
    );
    expect(
      playedTargetSize.width,
      closeTo(playedCardAreaSize.width * 1.2, 0.001),
    );
    expect(
      playedTargetSize.height,
      closeTo(playedCardAreaSize.height * 1.2, 0.001),
    );
    expect(
      (playedDropAreaSize.width * playedDropAreaSize.height) /
          (playedTargetSize.width * playedTargetSize.height),
      closeTo(2, 0.03),
    );
    expect(playedTargetSize.width, lessThan(900 / 4));
    expect(playedTargetSize.height, lessThan(600 / 2));
    final highQualityScale = find.descendant(
      of: find.byKey(Key('static-hero-trick-card-${trumpCard.id}')),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Transform && widget.filterQuality == FilterQuality.high,
      ),
    );
    expect(highQualityScale, findsOneWidget);
  });

  testWidgets('selected trick card sits provisionally in its play zone', (
    tester,
  ) async {
    final base = runtimeModel();
    final viewer = localSeat(base);
    String? returnedCardID;
    final opponent = base.table.seats.firstWhere(
      (seat) => seat.id != viewer.id,
    );
    final suit = base.table.trump ?? 'wheat';
    final selectedCard = testCard(
      id: '$suit-provisional-winner',
      suit: suit,
      value: 12,
    );
    final previousWinner = testCard(
      id: '$suit-previous-winner',
      suit: suit,
      value: 10,
    );
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty.copyWith(handCardID: selectedCard.id),
      jobs: base.table.jobs,
      seats: [
        for (final seat in base.table.seats)
          if (seat.id == viewer.id)
            seatWithHand(seat, [selectedCard])
          else
            seat,
      ],
      trick: Trick(
        plays: [TrickPlay(seatID: opponent.id, card: previousWinner)],
        winnerSeatID: opponent.id,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 600,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.brigade,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
            onHandCardTap: (cardID) => returnedCardID = cardID,
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(Key('static-hero-trick-drop-area-${viewer.id}')),
        matching: find.byKey(
          ValueKey('provisional-trick-card-${selectedCard.id}'),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('static-hero-trick-card-${selectedCard.id}')),
      findsOneWidget,
    );
    final provisionalDrag = tester.widget<Draggable<CardDragData>>(
      find.ancestor(
        of: find.byKey(ValueKey('provisional-trick-card-${selectedCard.id}')),
        matching: find.byType(Draggable<CardDragData>),
      ),
    );
    expect(provisionalDrag.data!.kind, CardDragKind.provisionalTrick);
    provisionalDrag.data!.onAccepted();
    expect(returnedCardID, selectedCard.id);
    final winningCards = tester
        .widgetList<GameCard>(find.byType(GameCard))
        .where((card) => card.winningTrick)
        .toList(growable: false);
    expect(winningCards, hasLength(1));
    expect(winningCards.single.card.id, selectedCard.id);
    expect(
      find.byKey(const ValueKey('winning-trick-card-frame')),
      findsOneWidget,
    );
  });

  test('provisional trick winner mirrors engine suit priority', () {
    final lead = TrickPlay(
      seatID: 1,
      card: testCard(id: 'wheat-12', suit: 'wheat', value: 12),
    );
    final offSuit = TrickPlay(
      seatID: 0,
      card: testCard(id: 'beet-13', suit: 'beet', value: 13),
    );
    final wrecker = TrickPlay(
      seatID: 0,
      card: testCard(id: 'wrecker-0', suit: wreckerSuit, value: 0),
    );

    expect(
      provisionalTrickWinnerSeatID(
        plays: [lead],
        provisionalPlay: offSuit,
        trump: null,
      ),
      1,
    );
    expect(
      provisionalTrickWinnerSeatID(
        plays: [lead],
        provisionalPlay: offSuit,
        trump: 'beet',
      ),
      0,
    );
    expect(
      provisionalTrickWinnerSeatID(
        plays: [lead],
        provisionalPlay: wrecker,
        trump: 'potato',
      ),
      0,
    );
  });

  testWidgets('field-plan Fields cards retain their trump artwork', (
    tester,
  ) async {
    final base = runtimeModel();
    final assignedTrump = testCard(
      id: 'assigned-wheat-trump',
      suit: 'wheat',
      value: 10,
    );
    final rewardTrump = testCard(
      id: 'reward-wheat-trump',
      suit: 'wheat',
      value: 4,
    );
    final model = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: [
        Job(
          suit: 'wheat',
          hours: assignedTrump.value,
          requiredHours: jobRequiredHours,
          claimed: false,
          reward: rewardTrump,
          assignedCards: [assignedTrump],
          validAssignmentTarget: false,
          highlighted: false,
        ),
        ...base.table.jobs.skip(1),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 900,
          height: 600,
          child: StaticHeroGamePanel(
            kind: StaticHeroGamePanelKind.fields,
            model: model,
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            showPlanningPanel: false,
          ),
        ),
      ),
    );

    for (final (zoneKey, card) in [
      ('static-hero-job-assignment-wheat', assignedTrump),
      ('static-hero-job-reward-wheat', rewardTrump),
    ]) {
      final renderedCard = find.descendant(
        of: find.byKey(Key(zoneKey)),
        matching: find.byWidgetPredicate(
          (widget) => widget is GameCard && widget.card.id == card.id,
        ),
      );
      expect(renderedCard, findsOneWidget);
      final gameCard = tester.widget<GameCard>(renderedCard);
      expect(gameCard.trump, model.table.trump);
      expect(
        cardUsesTrumpTemplate(card: gameCard.card, trump: gameCard.trump),
        isTrue,
      );
    }
  });

  testWidgets('top job gauge includes pending assignment hours', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: JobGauge(
          job: Job(
            suit: 'wheat',
            hours: 10,
            requiredHours: jobRequiredHours,
            claimed: false,
            reward: null,
            assignedCards: [
              testCard(id: 'wheat-7', suit: 'wheat', value: 7, pending: true),
            ],
            validAssignmentTarget: false,
            highlighted: false,
          ),
          highlighted: false,
          width: 101,
          height: 38,
          tokens: defaultDesignTokens,
        ),
      ),
    );

    expect(findAppText('17/40'), findsWidgets);
  });

  testWidgets('top job gauge previews a newly drafted assignment immediately', (
    tester,
  ) async {
    Widget gauge(List<TableCard> assignedCards) => MaterialApp(
      home: JobGauge(
        key: const ValueKey('draft-preview-gauge'),
        job: Job(
          suit: 'wheat',
          hours: 10,
          requiredHours: jobRequiredHours,
          claimed: false,
          reward: null,
          assignedCards: assignedCards,
          validAssignmentTarget: false,
          highlighted: false,
        ),
        highlighted: false,
        width: 101,
        height: 38,
        tokens: defaultDesignTokens,
      ),
    );

    await tester.pumpWidget(gauge(const []));
    expect(findAppText('10/40'), findsWidgets);

    await tester.pumpWidget(
      gauge([
        testCard(
          id: 'wheat-7',
          suit: 'wheat',
          value: 7,
          pending: true,
          provisional: true,
        ),
      ]),
    );
    await tester.pump();

    expect(findAppText('17/40'), findsWidgets);
  });

  testWidgets('tapping a top job gauge opens its assigned-card column', (
    tester,
  ) async {
    final base = runtimeModel();
    final wheatJob = Job(
      suit: 'wheat',
      hours: 7,
      requiredHours: jobRequiredHours,
      claimed: false,
      reward: null,
      assignedCards: [testCard(id: 'wheat-7', suit: 'wheat', value: 7)],
      validAssignmentTarget: false,
      highlighted: false,
    );
    final model = runtimeModelWith(
      phase: phaseTrick,
      selection: SelectionState.empty,
      jobs: [wheatJob, ...base.table.jobs.skip(1)],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 500,
            child: TopInfoStrip(
              model: model,
              tokens: defaultDesignTokens,
              metrics: ResponsiveBoardMetrics.fromSize(
                const Size(800, 500),
                defaultDesignTokens,
              ),
              language: KolkhozLanguage.en,
              animationSpeed: defaultGameAnimationSpeed,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('job-gauge-button-wheat')));
    await tester.pump();

    final gauge = find.byKey(const ValueKey('job-gauge-button-wheat'));
    final overlay = find.byKey(const ValueKey('job-gauge-overlay-wheat'));
    expect(overlay, findsOneWidget);
    expect(find.byType(JobTile), findsOneWidget);
    expect(tester.getTopLeft(overlay).dx, greaterThanOrEqualTo(0));
    expect(
      tester.getTopLeft(overlay).dy,
      greaterThan(tester.getBottomLeft(gauge).dy),
    );

    await tester.tapAt(const Offset(700, 450));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('job-gauge-overlay-wheat')), findsNothing);
  });

  testWidgets('top job gauges accept resolved trick cards for assignment', (
    tester,
  ) async {
    final base = runtimeModel();
    final card = testCard(id: 'beet-10', suit: 'beet', value: 10);
    final assignment = testLegalAction(
      kind: actionAssign,
      label: 'Assign to wheat',
      engineAction: EngineAction(
        kind: actionAssign,
        playerID: 0,
        card: EngineCard(suit: card.suit, value: card.value),
        targetSuit: 'wheat',
      ),
    );
    final model = modelWithActivePanel(
      runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        lastTrick: Trick(
          plays: [TrickPlay(seatID: 0, card: card)],
          winnerSeatID: 0,
        ),
        legalActions: [assignment],
      ),
      panelBrigade,
    );
    LegalAction? dispatched;

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 800,
          height: 500,
          child: TopInfoStrip(
            model: model,
            tokens: defaultDesignTokens,
            metrics: ResponsiveBoardMetrics.fromSize(
              const Size(800, 500),
              defaultDesignTokens,
            ),
            language: KolkhozLanguage.en,
            animationSpeed: defaultGameAnimationSpeed,
            onAction: (action) => dispatched = action,
          ),
        ),
      ),
    );

    final target = tester.widget<CardDropTarget>(
      find.byKey(const ValueKey('assignment-gauge-drop-wheat')),
    );
    final drag = CardDragData(
      cardID: card.id,
      kind: CardDragKind.assignment,
      phase: phaseAssignment,
      onAccepted: () {},
    );
    expect(target.accepts(drag), isTrue);
    target.onAccepted(drag);
    expect(dispatched, same(assignment));
  });

  testWidgets('phone board drags a resolved trick card onto a job gauge', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final base = runtimeModel();
    final card = testCard(id: 'beet-10', suit: 'beet', value: 10);
    final assignment = testLegalAction(
      kind: actionAssign,
      label: 'Assign to wheat',
      engineAction: EngineAction(
        kind: actionAssign,
        playerID: 0,
        card: EngineCard(suit: card.suit, value: card.value),
        targetSuit: 'wheat',
      ),
    );
    final model = modelWithActivePanel(
      runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        lastTrick: Trick(
          plays: [TrickPlay(seatID: 0, card: card)],
          winnerSeatID: 0,
        ),
        legalActions: [assignment],
      ),
      panelBrigade,
    );
    LegalAction? dispatched;

    await tester.pumpWidget(
      MaterialApp(
        home: KolkhozBoard(
          model: model,
          tokens: defaultDesignTokens,
          language: KolkhozLanguage.en,
          appearance: KolkhozAppearance.dark,
          animationSpeed: GameAnimationSpeed.instant,
          onAction: (action) => dispatched = action,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final source = find.byKey(const Key('static-hero-trick-card-beet-10'));
    final target = find.byKey(const ValueKey('assignment-gauge-drop-wheat'));
    expect(source, findsOneWidget);
    expect(target, findsOneWidget);

    final sourceCenter = tester.getCenter(source);
    final touch = await tester.startGesture(sourceCenter);
    await touch.moveBy(const Offset(0, -24));
    await tester.pump();
    expect(activeCardDrag.value?.cardID, card.id);
    await touch.moveTo(tester.getCenter(target));
    await tester.pump();
    expect(find.byKey(const Key('card-drop-zone-highlight')), findsOneWidget);
    await touch.up();
    await tester.pump();

    expect(dispatched, same(assignment));
  });

  testWidgets('online turn clock uses the server clock anchor', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 1200,
          height: 500,
          child: TopInfoStrip(
            model: runtimeModel(),
            tokens: defaultDesignTokens,
            metrics: ResponsiveBoardMetrics.fromSize(
              const Size(1200, 500),
              defaultDesignTokens,
            ),
            language: KolkhozLanguage.en,
            animationSpeed: defaultGameAnimationSpeed,
            turnDeadlineAt: 1030,
            serverTime: 1000,
          ),
        ),
      ),
    );

    final clock = find.byKey(const Key('online-turn-clock'));
    expect(clock, findsOneWidget);
    expect(
      tester
          .widget<TopInfoCell>(
            find.descendant(of: clock, matching: find.byType(TopInfoCell)),
          )
          .value,
      '30s',
    );
  });

  testWidgets('top info hides job gauges on the Fields panel', (tester) async {
    final metrics = ResponsiveBoardMetrics.fromSize(
      const Size(800, 500),
      defaultDesignTokens,
    );

    Future<void> pumpPanel(String panel) => tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 800,
          height: 500,
          child: TopInfoStrip(
            model: modelWithActivePanel(runtimeModel(), panel),
            tokens: defaultDesignTokens,
            metrics: metrics,
            language: KolkhozLanguage.en,
            animationSpeed: defaultGameAnimationSpeed,
            floating: true,
            includeYear: true,
          ),
        ),
      ),
    );

    await pumpPanel(panelJobs);
    expect(find.byKey(const ValueKey('job-gauge-button-wheat')), findsNothing);
    final strip = tester.getRect(find.byType(TopInfoStrip));
    final year = tester.getRect(find.byType(RailStatusIcon));
    final scores = tester
        .widgetList<TopInfoCell>(find.byType(TopInfoCell))
        .toList();
    final plot = tester.getRect(find.byWidget(scores.last));
    expect(year.left, lessThanOrEqualTo(strip.left + 12));
    expect(plot.right, greaterThanOrEqualTo(strip.right - 12));

    await pumpPanel(panelBrigade);
    expect(
      find.byKey(const ValueKey('job-gauge-button-wheat')),
      findsOneWidget,
    );
  });

  testWidgets('job gauge marks a pile containing the saboteur', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: JobGauge(
          job: Job(
            suit: 'wheat',
            hours: 21,
            requiredHours: jobRequiredHours,
            claimed: false,
            reward: testCard(id: 'wheat-1', suit: 'wheat', value: 1),
            assignedCards: [
              testCard(id: 'wrecker-0', suit: wreckerSuit, value: 0),
            ],
            validAssignmentTarget: false,
            highlighted: false,
          ),
          highlighted: false,
          width: 101,
          height: 38,
          tokens: defaultDesignTokens,
        ),
      ),
    );

    final saboteurIcon = tester.widget<Image>(
      find.byKey(const ValueKey('job-gauge-wrecker-wheat')),
    );
    expect(
      (saboteurIcon.image as AssetImage).assetName,
      fieldPlanVariantSaboteur.fieldPlanPath,
    );
    expect(
      find.byKey(const ValueKey('job-gauge-reward-wheat')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('job-gauge-reward-suit-wheat')),
      findsOneWidget,
    );
    expect(find.byType(MiniRewardCard), findsNothing);
    expect(findAppText('21/40'), findsOneWidget);
  });

  testWidgets('job gauge delta waits for assignment flight to finish', (
    tester,
  ) async {
    final controller = CardMotionController();
    final rootKey = GlobalKey();
    final wheat7 = testCard(id: 'wheat-7', suit: 'wheat', value: 7);
    final wheat8 = testCard(id: 'wheat-8', suit: 'wheat', value: 8);

    Widget gaugeWithCards(List<TableCard> cards, {bool claimed = false}) {
      return MaterialApp(
        home: CardMotionScope(
          controller: controller,
          frame: 0,
          rootKey: rootKey,
          activeCardIDs: const {},
          child: Align(
            alignment: Alignment.topCenter,
            child: ClipRect(
              child: SizedBox(
                width: 118,
                height: 38,
                child: JobGauge(
                  job: Job(
                    suit: 'wheat',
                    hours: cards
                        .where((card) => !card.pending)
                        .fold(10, (total, card) => total + card.value),
                    requiredHours: jobRequiredHours,
                    claimed: claimed,
                    reward: testCard(id: 'wheat-1', suit: 'wheat', value: 1),
                    assignedCards: cards,
                    validAssignmentTarget: false,
                    highlighted: false,
                  ),
                  highlighted: false,
                  width: 118,
                  height: 38,
                  tokens: defaultDesignTokens,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final pendingWheat7 = testCard(
      id: 'wheat-7',
      suit: 'wheat',
      value: 7,
      pending: true,
    );
    final pendingWheat8 = testCard(
      id: 'wheat-8',
      suit: 'wheat',
      value: 8,
      pending: true,
    );
    await tester.pumpWidget(gaugeWithCards(const []));
    await tester.pumpWidget(gaugeWithCards([pendingWheat7]));

    expect(findAppText('10/40'), findsWidgets);
    expect(findAppText('+7'), findsNothing);
    final impactFinder = find.byKey(const ValueKey('job-gauge-impact-wheat'));
    expect(
      tester.widget<Transform>(impactFinder).transform.storage[13],
      closeTo(0, 0.001),
    );

    controller.recordJobCardArrival(
      const JobCardArrival(cardID: 'wheat-7', suit: 'wheat'),
    );
    await tester.pump();
    await tester.pump();
    expect(findAppText('17/40'), findsWidgets);
    expect(findAppText('+7'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 80));
    final impactTransform = tester.widget<Transform>(impactFinder).transform;
    expect(impactTransform.storage[0], closeTo(1, 0.001));
    expect(impactTransform.storage[5], closeTo(1, 0.001));
    expect(impactTransform.storage[13], closeTo(4, 0.1));
    await tester.pump(const Duration(milliseconds: 400));
    final deltaFinder = findAppText('+7');
    expect(
      find.ancestor(of: deltaFinder, matching: find.byType(Overlay)),
      findsWidgets,
    );
    expect(
      tester.getBottomRight(deltaFinder).dy,
      greaterThan(tester.getBottomRight(impactFinder).dy),
    );
    await tester.pumpAndSettle();
    final settledTransform = tester.widget<Transform>(impactFinder).transform;
    expect(settledTransform.storage[13], closeTo(0, 0.001));

    await tester.pumpWidget(gaugeWithCards([pendingWheat7, pendingWheat8]));
    expect(findAppText('17/40'), findsWidgets);

    controller.recordJobCardArrival(
      const JobCardArrival(cardID: 'wheat-8', suit: 'wheat'),
    );
    await tester.pump();
    await tester.pump();
    expect(findAppText('25/40'), findsWidgets);
    expect(findAppText('+8'), findsWidgets);
    await tester.pumpAndSettle();

    await tester.pumpWidget(gaugeWithCards([wheat7, wheat8]));
    controller.recordJobCardArrival(
      const JobCardArrival(cardID: 'wheat-7', suit: 'wheat'),
    );
    controller.recordJobCardArrival(
      const JobCardArrival(cardID: 'wheat-8', suit: 'wheat'),
    );
    await tester.pump();
    expect(findAppText('+7'), findsNothing);
    expect(findAppText('+8'), findsNothing);

    await tester.pumpWidget(
      gaugeWithCards([
        wheat7,
        wheat8,
        testCard(id: 'wheat-15', suit: 'wheat', value: 15),
      ], claimed: true),
    );
    expect(findAppText('25/40'), findsWidgets);
    controller.recordJobCardArrival(
      const JobCardArrival(cardID: 'wheat-15', suit: 'wheat'),
    );
    await tester.pump();
    await tester.pump();
    expect(findAppText('40/40'), findsWidgets);
  });

  testWidgets('job gauge never shows negative hours between flight frames', (
    tester,
  ) async {
    const pending = TableCard(
      id: 'wheat-8',
      suit: 'wheat',
      value: 8,
      rank: '8',
      selected: false,
      highlighted: false,
      pending: true,
    );

    Widget gauge(List<TableCard> cards) => MaterialApp(
      home: JobGauge(
        job: Job(
          suit: 'wheat',
          hours: 0,
          requiredHours: jobRequiredHours,
          claimed: false,
          reward: null,
          assignedCards: cards,
          validAssignmentTarget: false,
          highlighted: false,
        ),
        highlighted: false,
        width: 118,
        height: 38,
        tokens: defaultDesignTokens,
      ),
    );

    await tester.pumpWidget(gauge(const []));
    await tester.pumpWidget(gauge(const [pending]));
    await tester.pumpWidget(gauge(const []));

    expect(findAppText('0/40'), findsWidgets);
    expect(findAppText('-8/40'), findsNothing);
  });

  testWidgets('first assignment flight lands without Flutter error UI', (
    tester,
  ) async {
    final base = runtimeModel();
    final card = testCard(id: 'wheat-8', suit: 'wheat', value: 8);
    final pendingCard = testCard(
      id: card.id,
      suit: card.suit,
      value: card.value,
      pending: true,
    );
    final draftCard = testCard(
      id: card.id,
      suit: card.suit,
      value: card.value,
      pending: true,
      provisional: true,
    );
    final before = modelWithActivePanel(
      runtimeModelWith(
        phase: phaseAssignment,
        selection: SelectionState.empty,
        jobs: base.table.jobs,
        lastTrick: Trick(
          plays: [TrickPlay(seatID: 0, card: card)],
          winnerSeatID: 0,
        ),
      ),
      panelBrigade,
    );
    final after = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: [
        for (final job in base.table.jobs)
          job.suit == 'wheat'
              ? Job(
                  suit: job.suit,
                  hours: job.hours,
                  requiredHours: job.requiredHours,
                  claimed: job.claimed,
                  reward: job.reward,
                  assignedCards: [pendingCard],
                  validAssignmentTarget: job.validAssignmentTarget,
                  highlighted: job.highlighted,
                )
              : job,
      ],
      lastTrick: before.table.lastTrick,
    );
    final draft = runtimeModelWith(
      phase: phaseAssignment,
      selection: SelectionState.empty,
      jobs: [
        for (final job in base.table.jobs)
          job.suit == 'wheat'
              ? Job(
                  suit: job.suit,
                  hours: job.hours,
                  requiredHours: job.requiredHours,
                  claimed: job.claimed,
                  reward: job.reward,
                  assignedCards: [draftCard],
                  validAssignmentTarget: job.validAssignmentTarget,
                  highlighted: job.highlighted,
                )
              : job,
      ],
      lastTrick: before.table.lastTrick,
    );
    var model = before;
    GamePresentationTransition? transition;
    late StateSetter setMotionState;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setMotionState = setState;
            final wheatJob = model.table.jobs.singleWhere(
              (job) => job.suit == 'wheat',
            );
            return SizedBox(
              width: 500,
              height: 300,
              child: CardMotionLayer(
                model: model,
                tokens: defaultDesignTokens,
                speed: GameAnimationSpeed.normal,
                transition: transition,
                child: Stack(
                  children: [
                    Positioned(
                      left: 40,
                      top: 180,
                      child: MotionTrackedRegion(
                        motionKey: trickCardMotionSourceKey(card.id),
                        child: GameCard(
                          card: card,
                          tokens: defaultDesignTokens,
                          sizeOverride: defaultDesignTokens.card.small,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 300,
                      top: 20,
                      child: MotionTrackedRegion(
                        motionKey: jobGaugeMotionTargetKey('wheat'),
                        child: JobGauge(
                          job: wheatJob,
                          highlighted: false,
                          width: 118,
                          height: 38,
                          tokens: defaultDesignTokens,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    setMotionState(() => model = draft);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(FlyingCard), findsNothing);
    expect(
      find.byKey(const ValueKey('assignment-preview-arrows')),
      findsOneWidget,
    );
    final previewPaint = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('assignment-preview-arrows')),
    );
    final previewPainter = previewPaint.painter! as AssignmentPreviewPainter;
    expect(previewPainter.routes, hasLength(1));
    expect(previewPainter.routes.single.cardID, card.id);
    expect(previewPainter.routes.single.suit, 'wheat');

    setMotionState(() {
      model = after;
      transition = GamePresentationTransition(
        id: 901,
        before: before,
        after: after,
        event: EngineTransitionEvent(
          kind: kcTransitionAssignmentTargeted,
          playerID: 0,
          card: EngineCardValue(suit: 0, value: 8),
          fromZone: kcObjectZoneLastTrick,
          toZone: kcObjectZonePendingAssignment,
          fromOwner: 0,
          toOwner: 0,
          targetSuit: 0,
        ),
      );
    });
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('assignment-preview-arrows')),
      findsNothing,
    );
    expect(find.byType(FlyingCard), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(ErrorWidget), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('drag target scaling rejects transient layout extremes', () {
    expect(
      cardDragTargetScale(const Size(0, 0), const Size(100, 140)),
      cardDragFeedbackScale,
    );
    expect(
      cardDragTargetScale(const Size(2, 2), const Size(1200, 900)),
      cardDragMaximumTargetScale,
    );
    expect(
      cardDragTargetScale(const Size(1000, 1000), const Size(10, 10)),
      cardDragMinimumTargetScale,
    );
  });

  test('AI card flights originate from the player info card', () {
    const badgeRect = Rect.fromLTWH(100, 40, 220, 88);
    final model = runtimeModel();
    final source = cardFlightSourceRect(
      cardID: 'sunflower-7',
      previousZone: const MotionZone.hand(2),
      nextZone: const MotionZone.trick(2),
      previousRects: MotionGeometry({
        const MotionAnchor.card('sunflower-7'): const Rect.fromLTWH(
          10,
          10,
          70,
          99,
        ),
        playerCardMotionSourceKey(2): badgeRect,
      }),
      model: model,
      tokens: defaultDesignTokens,
    );

    expect(source, isNotNull);
    expect(source!.center, badgeRect.center);
    expect(source.width, defaultDesignTokens.card.small.width);
    expect(
      source.height,
      closeTo(defaultDesignTokens.card.small.height, 0.001),
    );
    expect(
      cardFlightSourceRect(
        cardID: 'sunflower-7',
        previousZone: const MotionZone.hand(2),
        nextZone: const MotionZone.trick(1),
        previousRects: MotionGeometry({
          playerCardMotionSourceKey(2): badgeRect,
        }),
        model: model,
        tokens: defaultDesignTokens,
      ),
      isNull,
    );
    expect(
      cardFlightDurationScale(
        previousZone: const MotionZone.hand(2),
        nextZone: const MotionZone.trick(2),
        model: model,
      ),
      playerInfoCardFlightDurationScale,
    );
    expect(
      cardFlightDurationScale(
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.trick(0),
        model: model,
      ),
      1,
    );
    expect(
      scaledDuration(
        const Duration(milliseconds: 520),
        playerInfoCardFlightDurationScale,
      ),
      const Duration(milliseconds: 780),
    );
  });

  test(
    'trick flights prefer the played card then fall back to hand anchors',
    () {
      const playerRect = Rect.fromLTWH(24, 208, 96, 42);
      const handRect = Rect.fromLTWH(18, 220, 280, 72);
      const playedCardRect = Rect.fromLTWH(360, 220, 42, 60);
      const trickRect = Rect.fromLTWH(220, 76, 42, 60);
      const finalTrickCardRect = Rect.fromLTWH(205, 54, 72, 104);
      final exactCardSource = cardFlightSourceRect(
        cardID: 'wheat-11',
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.trick(0),
        previousRects: MotionGeometry({
          handCardMotionSourceKey(0): handRect,
          const MotionAnchor.card('wheat-11'): playedCardRect,
        }),
        model: runtimeModel(),
        tokens: defaultDesignTokens,
      );
      final stableHandSource = cardFlightSourceRect(
        cardID: 'wheat-11',
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.trick(0),
        previousRects: MotionGeometry({handCardMotionSourceKey(0): handRect}),
        model: runtimeModel(),
        tokens: defaultDesignTokens,
      );
      final source = cardFlightFallbackSourceRect(
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.trick(0),
        currentRects: MotionGeometry({
          playerCardMotionSourceKey(0): playerRect,
        }),
        tokens: defaultDesignTokens,
      );
      final destination = cardFlightDestinationRect(
        cardID: 'wheat-11',
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.trick(0),
        currentRects: MotionGeometry({
          trickCardMotionTargetKey(0): trickRect,
          const MotionAnchor.card('wheat-11'): finalTrickCardRect,
        }),
        tokens: defaultDesignTokens,
      );
      final fallbackDestination = cardFlightDestinationRect(
        cardID: 'wheat-11',
        previousZone: const MotionZone.hand(0),
        nextZone: const MotionZone.trick(0),
        currentRects: MotionGeometry({trickCardMotionTargetKey(0): trickRect}),
        tokens: defaultDesignTokens,
      );

      expect(exactCardSource, playedCardRect);
      expect(stableHandSource, isNotNull);
      expect(stableHandSource!.center, handRect.center);
      expect(source, isNotNull);
      expect(source!.center, playerRect.center);
      expect(destination, finalTrickCardRect);
      expect(fallbackDestination, isNotNull);
      expect(fallbackDestination, trickRect);
    },
  );

  test('requisition card flights use the shared North motion route', () {
    const northConsoleRect = Rect.fromLTWH(820, 528, 42, 42);
    const northIconRect = Rect.fromLTWH(8, 128, 42, 42);
    const oldTopTarget = Rect.fromLTWH(400, 0, 42, 42);
    final destination = cardFlightDestinationRect(
      cardID: 'wheat-9',
      previousZone: const MotionZone.plotRevealed(0),
      nextZone: const MotionZone.exiled(1),
      currentRects: MotionGeometry({
        northConsoleCardMotionTargetKey: northConsoleRect,
        northRailCardMotionTargetKey: northIconRect,
        northCardMotionTargetKey: oldTopTarget,
      }),
      tokens: defaultDesignTokens,
    );

    expect(destination, isNotNull);
    expect(destination!.center, northConsoleRect.center);
    expect(
      destination.width,
      closeTo(defaultDesignTokens.card.small.width, 0.001),
    );
    expect(
      destination.height,
      closeTo(defaultDesignTokens.card.small.height, 0.001),
    );
    expect(const MotionZone.plotStackRevealed(2, 0).seatID, 2);

    const plotRect = Rect.fromLTWH(120, 240, 320, 180);
    final fallbackSource = cardFlightFallbackSourceRect(
      previousZone: const MotionZone.plotRevealed(2),
      nextZone: const MotionZone.exiled(1),
      currentRects: MotionGeometry({plotCardMotionSourceKey(2): plotRect}),
      tokens: defaultDesignTokens,
    );

    expect(fallbackSource, isNotNull);
    expect(fallbackSource!.center, plotRect.center);
    expect(
      cardFlightDurationScale(
        previousZone: const MotionZone.plotRevealed(2),
        nextZone: const MotionZone.exiled(1),
        model: runtimeModel(),
      ),
      requisitionCardFlightDurationScale,
    );
    expect(
      cardFlightDurationScale(
        previousZone: const MotionZone.hand(2),
        nextZone: const MotionZone.northExile(),
        model: runtimeModel(),
      ),
      requisitionCardFlightDurationScale,
    );

    final card = testCard(id: 'hidden-wheat-9', suit: 'wheat', value: 9);
    final plan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: runtimeModel(),
      nextModel: runtimeModel(),
      previousZones: {card.id: const MotionZone.plotHidden(0)},
      nextZones: {card.id: const MotionZone.northExile()},
      previousCards: {card.id: card},
      nextCards: {card.id: card},
      previousGeometry: MotionGeometry({
        MotionAnchor.card(card.id): const Rect.fromLTWH(120, 240, 48, 68),
      }),
      currentGeometry: MotionGeometry({
        northConsoleCardMotionTargetKey: northConsoleRect,
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 1,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 0,
    );

    expect(plan.flights.single.revealBeforeFlight, isTrue);
    expect(plan.flights.single.requisitioned, isTrue);
    expect(plan.flights.single.requisitionWinnerCue, isFalse);

    final requisitionModel = runtimeModelWith(
      phase: phaseRequisition,
      selection: SelectionState.empty,
      jobs: runtimeModel().table.jobs,
    );
    final nominationPlan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: requisitionModel,
      nextModel: requisitionModel,
      previousZones: {card.id: const MotionZone.plotHidden(1)},
      nextZones: {card.id: const MotionZone.trick(1)},
      previousCards: {card.id: card},
      nextCards: {card.id: card},
      previousGeometry: MotionGeometry({
        MotionAnchor.card(card.id): const Rect.fromLTWH(120, 240, 48, 68),
      }),
      currentGeometry: MotionGeometry({
        trickCardMotionTargetKey(1): const Rect.fromLTWH(420, 240, 48, 68),
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 2,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 1,
    );

    expect(nominationPlan.flights.single.requisitioned, isTrue);
    expect(nominationPlan.flights.single.requisitionWinnerCue, isFalse);
    expect(nominationPlan.flights.single.revealBeforeFlight, isTrue);
    expect(
      nominationPlan.flights.single.destinationZone.kind,
      MotionZoneKind.trick,
    );

    final winnerPlan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: requisitionModel,
      nextModel: requisitionModel,
      previousZones: {card.id: const MotionZone.trick(1)},
      nextZones: {card.id: const MotionZone.northExile()},
      previousCards: {card.id: card},
      nextCards: {card.id: card},
      previousGeometry: MotionGeometry({
        MotionAnchor.card(card.id): const Rect.fromLTWH(420, 240, 48, 68),
      }),
      currentGeometry: MotionGeometry({
        northConsoleCardMotionTargetKey: northConsoleRect,
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 3,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 2,
    );

    expect(winnerPlan.flights.single.requisitioned, isTrue);
    expect(winnerPlan.flights.single.requisitionWinnerCue, isTrue);

    final alreadyRevealedPlan = planCardFlights(
      motionEnabled: true,
      minimumFlightDistance: GameMotion.minimumFlightDistance,
      previousModel: requisitionModel,
      nextModel: requisitionModel,
      previousZones: {card.id: const MotionZone.plotHidden(0)},
      nextZones: {card.id: const MotionZone.northExile()},
      previousCards: {card.id: card},
      nextCards: {card.id: card},
      previousGeometry: MotionGeometry({
        MotionAnchor.card(card.id): const Rect.fromLTWH(120, 240, 48, 68),
      }),
      currentGeometry: MotionGeometry({
        northConsoleCardMotionTargetKey: northConsoleRect,
      }),
      geometry: const DefaultCardMotionGeometryResolver(defaultDesignTokens),
      transitionID: 3,
      assignmentCardIDs: const [],
      assignmentTargets: const {},
      suppressedCardIDs: const {},
      presentedAssignmentCardIDs: const {},
      initialFlightID: 2,
    );

    expect(alreadyRevealedPlan.flights.single.revealBeforeFlight, isFalse);
  });

  test('job assignment flights can target top gauges', () {
    const gaugeRect = Rect.fromLTWH(220, 12, 112, 38);
    const assignedCardRect = Rect.fromLTWH(16, 420, 74, 104);
    const trickCardRect = Rect.fromLTWH(260, 180, 136, 192);
    final source = cardFlightSourceRect(
      cardID: 'wheat-9',
      previousZone: const MotionZone.trick(1),
      nextZone: const MotionZone.job('wheat'),
      previousRects: MotionGeometry({
        const MotionAnchor.card('wheat-9'): assignedCardRect,
        trickCardMotionSourceKey('wheat-9'): trickCardRect,
      }),
      model: runtimeModel(),
      tokens: defaultDesignTokens,
    );
    final destination = cardFlightDestinationRect(
      cardID: 'wheat-9',
      previousZone: const MotionZone.trick(1),
      nextZone: const MotionZone.job('wheat'),
      currentRects: MotionGeometry({
        const MotionAnchor.card('wheat-9'): assignedCardRect,
        jobGaugeMotionTargetKey('wheat'): gaugeRect,
      }),
      tokens: defaultDesignTokens,
    );

    expect(source, trickCardRect);
    expect(destination, isNotNull);
    expect(destination!.center, gaugeRect.center);
    expect(
      destination.width,
      closeTo(defaultDesignTokens.card.small.width, 0.001),
    );
    expect(
      cardFlightDurationScale(
        previousZone: const MotionZone.trick(1),
        nextZone: const MotionZone.job('wheat'),
        model: runtimeModel(),
      ),
      jobAssignmentCardFlightDurationScale,
    );
    expect(
      scaledDuration(
        const Duration(milliseconds: 520),
        jobAssignmentCardFlightDurationScale,
      ),
      const Duration(milliseconds: 1040),
    );
  });

  test('brigade job flights angle and disappear into the gauge', () {
    final card = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    final gaugeFlight = CardFlight(
      id: 1,
      card: card,
      from: const Rect.fromLTWH(80, 320, 92, 130),
      to: const Rect.fromLTWH(240, 20, 42, 60),
      destinationZone: const MotionZone.job('wheat'),
      audiencePanel: panelBrigade,
    );
    final fieldsFlight = CardFlight(
      id: 2,
      card: card,
      from: gaugeFlight.from,
      to: gaugeFlight.to,
      destinationZone: gaugeFlight.destinationZone,
      audiencePanel: panelJobs,
    );

    expect(isJobGaugeInsertionFlight(gaugeFlight), isTrue);
    expect(isJobGaugeInsertionFlight(fieldsFlight), isFalse);
    expect(jobGaugeInsertionProgress(0.69), 0);
    expect(jobGaugeInsertionProgress(1), 1);
    expect(jobGaugeEntryAngle(gaugeFlight, 0), 0);
    expect(jobGaugeEntryAngle(gaugeFlight, 0.8), lessThan(0));
    expect(jobGaugeEntryOpacity(0.8), 1);
    expect(jobGaugeEntryOpacity(1), 0);
    expect(jobGaugeFlightRectAt(gaugeFlight, 0), gaugeFlight.from);
    final atSlot = jobGaugeFlightRectAt(gaugeFlight, 0.72);
    expect(atSlot.top, closeTo(gaugeFlight.to.center.dy, 0.001));
    expect(atSlot.width, closeTo(gaugeFlight.from.width * 0.82, 0.001));
    final inserted = jobGaugeFlightRectAt(gaugeFlight, 1);
    expect(inserted.bottom, closeTo(gaugeFlight.to.center.dy, 0.001));
  });

  test('claimed reward cards fly from their job gauge to the player plot', () {
    const gaugeRect = Rect.fromLTWH(220, 12, 112, 38);
    const plotCardRect = Rect.fromLTWH(96, 320, 74, 104);
    final model = runtimeModel();
    final source = cardFlightSourceRect(
      cardID: 'wheat-9',
      previousZone: const MotionZone.reward('wheat'),
      nextZone: const MotionZone.plotRevealed(2),
      previousRects: MotionGeometry({
        jobGaugeMotionTargetKey('wheat'): gaugeRect,
      }),
      model: model,
      tokens: defaultDesignTokens,
    );
    final destination = cardFlightDestinationRect(
      cardID: 'wheat-9',
      previousZone: const MotionZone.reward('wheat'),
      nextZone: const MotionZone.plotRevealed(2),
      currentRects: MotionGeometry({
        const MotionAnchor.card('wheat-9'): plotCardRect,
      }),
      tokens: defaultDesignTokens,
    );

    expect(source, isNotNull);
    expect(source!.center, gaugeRect.center);
    expect(source.width, closeTo(defaultDesignTokens.card.small.width, 0.001));
    expect(destination, plotCardRect);
  });

  testWidgets('active reward flight hides its revealed plot destination', (
    tester,
  ) async {
    final reward = testCard(id: 'wheat-reward-9', suit: 'wheat', value: 9);
    final controller = CardMotionController();
    final rootKey = GlobalKey();
    var activeCardIDs = {reward.id};
    var frame = 0;
    late StateSetter updateMotion;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            updateMotion = setState;
            return CardMotionScope(
              controller: controller,
              frame: frame,
              rootKey: rootKey,
              activeCardIDs: activeCardIDs,
              child: SizedBox(
                key: rootKey,
                width: 240,
                height: 160,
                child: Stack(
                  children: plotOverviewCardItems(
                    cards: [reward],
                    stacks: const [],
                    hiddenCards: false,
                    cardSize: defaultDesignTokens.card.small,
                    selectedCardID: null,
                    selectable: false,
                    zone: plotZoneRevealed,
                    exiledCardIDs: const {},
                    tokens: defaultDesignTokens,
                    onPlotCardTap: null,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    final trackedReward = find.byWidgetPredicate(
      (widget) => widget is MotionTrackedCard && widget.card.id == reward.id,
    );
    expect(trackedReward, findsOneWidget);
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: trackedReward, matching: find.byType(Opacity)),
          )
          .opacity,
      0,
    );

    updateMotion(() {
      activeCardIDs = const {};
      frame += 1;
    });
    await tester.pump();

    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: trackedReward, matching: find.byType(Opacity)),
          )
          .opacity,
      1,
    );
  });

  test('job assignments produce parallel brigade and fields flights', () {
    const gaugeTarget = Rect.fromLTWH(220, 12, 74, 104);
    const fieldRect = Rect.fromLTWH(16, 220, 240, 160);
    const assignedCardRect = Rect.fromLTWH(98, 238, 94, 132);
    final card = testCard(id: 'wheat-9', suit: 'wheat', value: 9);
    final plan = addParallelJobPanelFlights(
      plan: CardMotionPlan(
        transitionID: 9,
        stages: [
          [
            CardFlight(
              id: 4,
              card: card,
              from: const Rect.fromLTWH(300, 120, 74, 104),
              to: gaugeTarget,
              destinationZone: const MotionZone.job('wheat'),
            ),
          ],
        ],
        immediateJobArrivals: const [],
        presentedAssignmentCardIDs: {card.id},
        nextFlightID: 5,
      ),
      currentGeometry: MotionGeometry({
        jobFieldMotionTargetKey('wheat'): fieldRect,
        MotionAnchor.card(card.id): assignedCardRect,
      }),
      tokens: defaultDesignTokens,
    );

    final flights = plan.stages.single;
    expect(flights, hasLength(2));
    expect(flights[0].audiencePanel, panelBrigade);
    expect(flights[0].to, gaugeTarget);
    expect(flights[0].reportsJobArrival, isTrue);
    expect(flights[1].audiencePanel, panelJobs);
    expect(flights[1].to, assignedCardRect);
    expect(flights[1].reportsJobArrival, isFalse);
    expect(plan.nextFlightID, 6);
  });

  test('job field flights fall back to a small card centered on the field', () {
    const fieldRect = Rect.fromLTWH(16, 220, 240, 160);

    final target = jobFieldCardMotionTargetRect(
      cardID: 'wheat-9',
      suit: 'wheat',
      currentRects: MotionGeometry({
        jobFieldMotionTargetKey('wheat'): fieldRect,
      }),
      tokens: defaultDesignTokens,
    );

    expect(target, isNotNull);
    expect(target!.center, fieldRect.center);
    expect(target.width, closeTo(defaultDesignTokens.card.small.width, 0.001));
    expect(
      target.height,
      closeTo(defaultDesignTokens.card.small.height, 0.001),
    );
  });

  testWidgets('rejected card drags animate back to their source', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: DraggableCardSurface(
            data: CardDragData(
              cardID: 'wheat-8',
              kind: CardDragKind.hand,
              phase: phaseTrick,
              onAccepted: () {},
            ),
            feedback: const SizedBox(
              key: Key('drag-feedback'),
              width: 60,
              height: 90,
              child: ColoredBox(color: Colors.red),
            ),
            child: const SizedBox(
              key: Key('drag-source'),
              width: 60,
              height: 90,
              child: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    );

    final mouse = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('drag-source'))),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(0, -20));
    await tester.pump();
    await mouse.moveBy(const Offset(0, -80));
    await tester.pump();
    expect(find.byKey(const Key('drag-feedback')), findsOneWidget);

    await mouse.up();
    await tester.pump();
    expect(find.byKey(const Key('drag-feedback')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('drag-feedback')), findsNothing);
  });

  testWidgets('fidget-only cards resist travel and snap back quickly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: DraggableCardSurface(
            data: CardDragData(
              cardID: 'fidget-card',
              kind: CardDragKind.hand,
              phase: phaseTrick,
              canDrop: false,
              onAccepted: () {},
            ),
            feedback: const SizedBox(width: 60, height: 90),
            child: const SizedBox(
              key: Key('fidget-card'),
              width: 60,
              height: 90,
              child: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    );

    final start = tester.getCenter(find.byKey(const Key('fidget-card')));
    final mouse = await tester.startGesture(
      start,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(200, -120));
    await tester.pump();
    final displaced = tester.getCenter(find.byKey(const Key('fidget-card')));
    expect((displaced - start).distance, greaterThan(0));
    expect(
      (displaced - start).distance,
      lessThanOrEqualTo(cardFidgetMaximumDistance + 0.01),
    );
    expect(find.byType(Draggable<CardDragData>), findsNothing);

    await mouse.up();
    await tester.pump();
    await tester.pump(cardFidgetSnapBackDuration);
    expect(tester.getCenter(find.byKey(const Key('fidget-card'))), start);
  });

  testWidgets('provisional trick card can be dragged back to the hand', (
    tester,
  ) async {
    var returned = false;
    final base = runtimeModel();
    final selectedCard = localSeat(base).hand.first;

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 700,
          height: 400,
          child: Column(
            children: [
              DraggableCardSurface(
                data: CardDragData(
                  cardID: selectedCard.id,
                  kind: CardDragKind.provisionalTrick,
                  phase: phaseTrick,
                  onAccepted: () => returned = true,
                ),
                feedback: const SizedBox(
                  width: 60,
                  height: 90,
                  child: ColoredBox(color: Colors.red),
                ),
                child: const SizedBox(
                  key: Key('provisional-drag-source'),
                  width: 60,
                  height: 90,
                  child: ColoredBox(color: Colors.blue),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 180,
                child: HandTray(
                  model: runtimeModelWith(
                    phase: phaseTrick,
                    selection: SelectionState.empty.copyWith(
                      handCardID: selectedCard.id,
                    ),
                    jobs: base.table.jobs,
                  ),
                  tokens: defaultDesignTokens,
                  language: KolkhozLanguage.en,
                  visibleTrayHeight: 150,
                  onHandCardTap: (_) {},
                  onAction: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final handTarget = find.byType(CardDropTarget).first;
    final mouse = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('provisional-drag-source'))),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(handTarget));
    await tester.pump();
    expect(find.byKey(const Key('card-drop-zone-highlight')), findsOneWidget);
    await mouse.up();
    await tester.pump();
    expect(returned, isTrue);
  });

  testWidgets('valid card drop targets accept mouse drags without snap-back', (
    tester,
  ) async {
    var accepted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CardDropTarget(
              highlightColor: defaultDesignTokens.colors.green,
              highlightInsets: const EdgeInsets.all(20),
              dragFeedbackSize: const Size(30, 45),
              accepts: (data) => data.phase == phaseTrick,
              labelBuilder: (data) => data.actionLabel!,
              onAccepted: (data) => data.onAccepted(),
              child: const SizedBox(
                key: Key('drag-target'),
                width: 100,
                height: 100,
                child: ColoredBox(color: Colors.green),
              ),
            ),
            const SizedBox(height: 30),
            DraggableCardSurface(
              data: CardDragData(
                cardID: 'wheat-8',
                kind: CardDragKind.hand,
                phase: phaseTrick,
                actionLabel: 'Play Card',
                onAccepted: () => accepted = true,
              ),
              feedback: const SizedBox(
                key: Key('accepted-feedback'),
                width: 60,
                height: 90,
                child: ColoredBox(color: Colors.red),
              ),
              child: const SizedBox(
                key: Key('accepted-source'),
                width: 60,
                height: 90,
                child: ColoredBox(color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );

    final mouse = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('accepted-source'))),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(0, -20));
    await tester.pump(cardDragTargetScaleDuration);
    expect(find.byKey(const Key('card-drop-zone-highlight')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('card-drop-zone-highlight'))),
      const Size(60, 60),
    );
    final approachingScale = tester.widget<AnimatedScale>(
      find.ancestor(
        of: find.byKey(const Key('accepted-feedback')),
        matching: find.byType(AnimatedScale),
      ),
    );
    expect(approachingScale.scale, lessThan(cardDragFeedbackScale));
    expect(approachingScale.scale, greaterThan(0.5));
    expect(
      tester
          .widget<DisplayText>(
            find.descendant(
              of: find.byKey(const Key('card-drop-zone-highlight')),
              matching: find.byType(DisplayText),
            ),
          )
          .text,
      'Play Card',
    );
    await mouse.moveTo(tester.getCenter(find.byKey(const Key('drag-target'))));
    await tester.pump(cardDragTargetScaleDuration);
    final feedbackScale = tester.widget<AnimatedScale>(
      find.ancestor(
        of: find.byKey(const Key('accepted-feedback')),
        matching: find.byType(AnimatedScale),
      ),
    );
    expect(feedbackScale.scale, cardDragMinimumTargetScale);
    await mouse.up();

    expect(activeCardDrag.value?.cardID, 'wheat-8');
    await tester.pump();

    expect(accepted, isTrue);
    expect(activeCardDrag.value, isNull);
    expect(find.byKey(const Key('accepted-feedback')), findsNothing);
  });

  testWidgets('options panel tabs expose game controls and settings', (
    tester,
  ) async {
    final calls = <String>[];
    GameAnimationSpeed? selectedSpeed;
    bool? confirmNewGame;
    bool? confirmMainMenu;
    bool? showInvalidTapHints;
    KolkhozCardBack? selectedCardBack;

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 430,
          child: OptionsPanel(
            model: runtimeModel(),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            appearance: KolkhozAppearance.dark,
            animationSpeed: GameAnimationSpeed.normal,
            onNewGame: () => calls.add('new'),
            onTutorial: () => calls.add('tutorial'),
            onReturnToLobby: () => calls.add('menu'),
            onConfirmNewGameChanged: (value) => confirmNewGame = value,
            onConfirmMainMenuChanged: (value) => confirmMainMenu = value,
            onShowInvalidTapHintsChanged: (value) =>
                showInvalidTapHints = value,
            onLanguageToggle: () => calls.add('language'),
            onAppearanceToggle: () => calls.add('appearance'),
            onCardBackChanged: (cardBack) => selectedCardBack = cardBack,
            onAnimationSpeedChanged: (speed) => selectedSpeed = speed,
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('NEW GAME'));
    await tester.tap(find.bySemanticsLabel('HOW TO PLAY'));
    await tester.tap(find.bySemanticsLabel('MAIN MENU'));
    await tester.tap(find.byType(SwitchListTile).at(0));
    await tester.tap(find.byType(SwitchListTile).at(1));

    await tester.tap(find.bySemanticsLabel('Assist'));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile).last);

    await tester.tap(find.bySemanticsLabel('Display'));
    await tester.pump();
    await tester.tap(find.byTooltip('Switch to Russian'));
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.tap(find.bySemanticsLabel('SLOW'));

    expect(calls, ['new', 'tutorial', 'menu', 'language', 'appearance']);
    expect(confirmNewGame, isFalse);
    expect(confirmMainMenu, isFalse);
    expect(showInvalidTapHints, isFalse);
    expect(selectedSpeed, GameAnimationSpeed.slow);
    expect(selectedCardBack, isNull);
  });

  testWidgets('minimal options panel exposes only four display settings', (
    tester,
  ) async {
    final calls = <String>[];
    GameAnimationSpeed? selectedSpeed;
    bool? soundEnabled;

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 520,
          height: 430,
          child: OptionsPanel(
            model: runtimeModel(),
            tokens: defaultDesignTokens,
            language: KolkhozLanguage.en,
            appearance: KolkhozAppearance.dark,
            minimalSettings: true,
            soundEnabled: true,
            animationSpeed: GameAnimationSpeed.normal,
            onLanguageToggle: () => calls.add('language'),
            onAppearanceToggle: () => calls.add('appearance'),
            onSoundEnabledChanged: (value) => soundEnabled = value,
            onAnimationSpeedChanged: (speed) => selectedSpeed = speed,
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Assist'), findsNothing);
    expect(find.bySemanticsLabel('Rules'), findsNothing);
    expect(find.bySemanticsLabel('NEW GAME'), findsNothing);
    expect(find.bySemanticsLabel('MAIN MENU'), findsNothing);

    await tester.tap(find.byTooltip('Switch to Russian'));
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.tap(find.byTooltip('Mute sound cues'));
    await tester.tap(find.bySemanticsLabel('SLOW'));

    expect(calls, ['language', 'appearance']);
    expect(soundEnabled, isFalse);
    expect(selectedSpeed, GameAnimationSpeed.slow);
  });
}
