import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:losfer_key/shared/widgets/fluid_sheet.dart';

void main() {
  Widget harness({bool dismissible = true}) {
    return MaterialApp(
      home: FluidSheetHost(
        child: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showFluidSheet<void>(
                  context,
                  (_) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Sheet content'),
                  ),
                  dismissible: dismissible,
                ),
                child: const Text('Open sheet'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('opens from bottom and closes on scrim tap', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Sheet content'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('fluid_sheet_handle')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('fluid_sheet_scrim')));
    await tester.pumpAndSettle();
    expect(find.text('Sheet content'), findsNothing);
  });

  testWidgets('dragging the capsule handle down dismisses the sheet', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey<String>('fluid_sheet_handle')),
      const Offset(0, 420),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sheet content'), findsNothing);
  });

  testWidgets('non-dismissible sheet ignores scrim and drag', (tester) async {
    await tester.pumpWidget(harness(dismissible: false));
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('fluid_sheet_scrim')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey<String>('fluid_sheet_handle')),
      const Offset(0, 420),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sheet content'), findsOneWidget);
  });
}
