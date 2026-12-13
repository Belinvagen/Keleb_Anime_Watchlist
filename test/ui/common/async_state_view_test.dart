import 'package:anime_watchlist/ui/common/async_state_view.dart';
import 'package:anime_watchlist/ui/common/ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  UiState<String> state, {
  VoidCallback? onRetry,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AsyncStateView<String>(
          state: state,
          onRetry: onRetry,
          emptyTitle: 'Nothing yet',
          emptyMessage: 'Add something.',
          dataBuilder: (context, data) => Text('data: $data'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loading shows a labelled spinner', (tester) async {
    await _pump(tester, const UiLoading());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('error shows the message and a Retry button that works',
      (tester) async {
    var retries = 0;
    await _pump(tester, const UiError('No internet connection.'),
        onRetry: () => retries++);

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('No internet connection.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('error without onRetry has no button', (tester) async {
    await _pump(tester, const UiError('Oops'));

    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('empty shows the title and message', (tester) async {
    await _pump(tester, const UiEmpty());

    expect(find.text('Nothing yet'), findsOneWidget);
    expect(find.text('Add something.'), findsOneWidget);
  });

  testWidgets('data is drawn by dataBuilder', (tester) async {
    await _pump(tester, const UiData('hello'));

    expect(find.text('data: hello'), findsOneWidget);
  });
}
