import 'package:coparentes/features/messaging/chat_follow_scroll.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('new message scrolls the previous ones up', (tester) async {
    final controller = ScrollController();
    final follow = ChatFollowScroll(controller)..attach();
    addTearDown(() {
      follow.detach();
      controller.dispose();
    });

    var count = 18;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              follow.syncMessages(
                count: count,
                lastMessageId: 'm${count - 1}',
              );
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: count,
                      itemBuilder: (context, index) {
                        return SizedBox(
                          height: 72,
                          child: Text('Wiadomość $index'),
                        );
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => count += 1),
                    child: const Text('add'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.hasClients, isTrue);
    expect(
      controller.position.maxScrollExtent - controller.position.pixels,
      lessThan(2),
    );

    await tester.tap(find.text('add'));
    await tester.pump();
    await tester.pump(ChatFollowScroll.animationDuration);
    await tester.pumpAndSettle();

    expect(find.text('Wiadomość 18'), findsOneWidget);
    expect(
      controller.position.maxScrollExtent - controller.position.pixels,
      lessThan(2),
    );
  });

  testWidgets('does not pull the list down while reading older messages',
      (tester) async {
    final controller = ScrollController();
    final follow = ChatFollowScroll(controller)..attach();
    addTearDown(() {
      follow.detach();
      controller.dispose();
    });

    var count = 18;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              follow.syncMessages(
                count: count,
                lastMessageId: 'm${count - 1}',
              );
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: count,
                      itemBuilder: (context, index) {
                        return SizedBox(
                          height: 72,
                          child: Text('Wiadomość $index'),
                        );
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => count += 1),
                    child: const Text('add'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.jumpTo(0);
    await tester.pump();
    final offsetBefore = controller.position.pixels;

    await tester.tap(find.text('add'));
    await tester.pump();
    await tester.pump(ChatFollowScroll.animationDuration);
    await tester.pumpAndSettle();

    expect(controller.position.pixels, offsetBefore);
  });
}
