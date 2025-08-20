import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:fekra/models/idea.dart';
import 'package:fekra/models/category.dart';
import 'package:fekra/widgets/ideas/idea_list_item.dart';
import 'package:fekra/widgets/ideas/ideas_empty_state.dart';
import 'package:fekra/widgets/categories/category_list_item.dart';
import 'package:fekra/constants/app_theme.dart';

void main() {
  group('UI Component Tests', () {
    testWidgets('IdeaListItem displays correctly', (WidgetTester tester) async {
      // Create a test idea
      final testIdea = Idea(
        id: 'test-id',
        title: 'Test Idea',
        transcript: 'This is a test transcript',
        summary: 'Test summary',
        categoryIds: ['cat1'],
        status: IdeaStatus.completed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        userId: 'user-id',
      );

      // Build the widget
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: IdeaListItem(idea: testIdea),
          ),
        ),
      );

      // Verify the idea title is displayed
      expect(find.text('Test Idea'), findsOneWidget);
      expect(find.text('Test summary'), findsOneWidget);
      expect(find.text('Complete'), findsOneWidget);
    });

    testWidgets('IdeasEmptyState displays correctly', (WidgetTester tester) async {
      bool recordPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: IdeasEmptyState(
              onRecordPressed: () {
                recordPressed = true;
              },
            ),
          ),
        ),
      );

      // Verify empty state content
      expect(find.text('No ideas yet'), findsOneWidget);
      expect(find.text('Record Your First Idea'), findsOneWidget);
      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);

      // Test button tap
      await tester.tap(find.text('Record Your First Idea'));
      await tester.pump();

      expect(recordPressed, isTrue);
    });

    testWidgets('CategoryListItem displays correctly', (WidgetTester tester) async {
      // Create a test category
      final testCategory = Category(
        id: 'test-cat-id',
        name: 'Test Category',
        description: 'Test description',
        color: Colors.blue,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryListItem(category: testCategory),
          ),
        ),
      );

      // Verify category content
      expect(find.text('Test Category'), findsOneWidget);
      expect(find.text('Test description'), findsOneWidget);
    });

    testWidgets('Search empty state displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: IdeasEmptyState(
              isSearching: true,
              searchQuery: 'test query',
            ),
          ),
        ),
      );

      // Verify search empty state content
      expect(find.text('No results found'), findsOneWidget);
      expect(find.textContaining('test query'), findsOneWidget);
      expect(find.byIcon(Icons.search_off), findsOneWidget);
    });
  });

  group('Responsive Design Tests', () {
    testWidgets('IdeaListItem adapts to different screen sizes', (WidgetTester tester) async {
      final testIdea = Idea(
        id: 'test-id',
        title: 'Very Long Test Idea Title That Should Be Truncated Properly',
        transcript: 'This is a test transcript',
        summary: 'Very long test summary that should be truncated properly when displayed in the list item to ensure good user experience',
        categoryIds: [],
        status: IdeaStatus.draft,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        userId: 'user-id',
      );

      // Test on small screen
      await tester.binding.setSurfaceSize(const Size(320, 568));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: IdeaListItem(idea: testIdea),
          ),
        ),
      );

      // Verify the widget renders without overflow
      expect(tester.takeException(), isNull);

      // Test on large screen
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: IdeaListItem(idea: testIdea),
          ),
        ),
      );

      // Verify the widget renders without overflow
      expect(tester.takeException(), isNull);
    });
  });
}
