import 'dart:io';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/app/app.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/search/search.dart';
import 'package:cantapp/song/song.dart';
import 'package:cantapp/song/widgets/score_sliver.dart';
import 'package:cantapp/songbook/songbook.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoIcons,
        CupertinoTextField;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show StandardMessageCodec;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_database/library_database.dart';
import 'package:library_repository/library_repository.dart';
import 'package:library_storage/library_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:song_format/song_format.dart';
import 'package:voice_repository/voice_repository.dart';

import '../../helpers/helpers.dart';

class _MockImportRepository extends Mock implements ImportRepository;

class _MockVoiceRepository extends Mock implements VoiceRepository;

/// The app on a real library, in memory.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group(App, () {
    late LibraryDatabase db;
    late LibraryRepository library;
    late ImportRepository imports;

    setUp(() {
      final platform = TestWidgetsFlutterBinding.instance.platformDispatcher
        ..localesTestValue = [const Locale('it')];
      addTearDown(platform.clearLocalesTestValue);
      // Songs keep the screen on.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface'
            '.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]),
          );
      imports = _MockImportRepository();
      when(() => imports.received).thenAnswer((_) => const Stream.empty());
      db = LibraryDatabase(NativeDatabase.memory());
      library = LibraryRepository(
        database: db,
        storage: LibraryStorage(
          support: () async => Directory.systemTemp,
          temporary: () async => Directory.systemTemp,
        ),
      );
    });
    tearDown(() => db.close());

    Widget app() => App(
      libraryRepository: library,
      settingsRepository: SettingsRepository(database: db),
      importRepository: imports,
      voiceRepository: _MockVoiceRepository(),
      settings: const Settings(),
    );

    Widget sheet(int id) => Scaffold(
      body: SongScope(key: ValueKey(id), songId: id, child: const SongSheet()),
    );

    Future<void> settle(WidgetTester tester) async {
      // Drift streams resolve on real async work.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    // Drift closes each query stream on a zero-delay timer, one after the
    // other: let them run.
    Future<void> dispose(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
    }

    testWidgets('animations paint, they never build or lay out', (
      tester,
    ) async {
      when(imports.canScan).thenAnswer((_) async => true);
      await tester.pumpWidget(app());
      await settle(tester);
      await tester.tap(find.text('Aggiungi un libretto'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      final work = <String>[];
      final render = RendererBinding.instance;
      debugOnRebuildDirtyWidget = (element, _) =>
          work.add('build ${element.widget.runtimeType}');
      debugPrintLayouts = true;
      final print = debugPrint;
      debugPrint = (message, {wrapWidth}) => work.add('$message');
      addTearDown(() {
        debugOnRebuildDirtyWidget = null;
        debugPrintLayouts = false;
        debugPrint = print;
      });
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(render.hasScheduledFrame, isTrue, reason: 'it is moving');
      debugOnRebuildDirtyWidget = null;
      debugPrintLayouts = false;
      debugPrint = print;
      expect(work, isEmpty);
      await dispose(tester);
    });

    testWidgets('a page at rest draws nothing', (tester) async {
      await tester.pumpWidget(app());
      await settle(tester);
      for (final tab in ['Brani', 'Libretti', 'Scalette']) {
        await tester.tap(find.text(tab).last);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
        expect(tester.binding.hasScheduledFrame, isFalse, reason: tab);
      }
      await dispose(tester);
    });

    testWidgets('adding a songbook takes the whole screen', (tester) async {
      // An iPhone: status bar at the top, home indicator at the bottom.
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(393, 852)
        ..padding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(tester.view.reset);
      when(imports.canScan).thenAnswer((_) async => true);
      await tester.pumpWidget(app());
      await settle(tester);

      await tester.tap(find.text('Aggiungi un libretto'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      final scrollable = find.descendant(
        of: find.byType(ImportPage),
        matching: find.byType(SingleChildScrollView),
      );
      expect(tester.getRect(scrollable), Offset.zero & const Size(393, 852));
      // Nothing cuts it, and it can be touched down to the choices.
      expect(find.byType(ImportChooseStep).hitTestable(), findsOneWidget);
      expect(find.text('Scegli un file').hitTestable(), findsOneWidget);
      expect(
        tester.getSize(
          find.ancestor(of: scrollable, matching: find.byType(Stack)).first,
        ),
        const Size(393, 852),
      );
      await dispose(tester);
    });

    testWidgets(
      'empty library invites to import, then lists and searches songs',
      (tester) async {
        await tester.pumpWidget(app());
        await settle(tester);
        expect(find.text('La libreria è vuota'), findsOneWidget);

        await tester.runAsync(
          () => library.addSongbook(
            title: 'Messa',
            kind: SourceKind.text,
            songs: const [
              NewSong(title: 'Santo', body: '[G]Santo'),
              NewSong(title: 'Gloria', body: 'Gloria a Dio'),
            ],
          ),
        );
        await settle(tester);
        expect(find.text('Santo'), findsOneWidget);
        expect(find.text('Gloria'), findsOneWidget);

        Future<void> arrive() async {
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 200));
            await settle(tester);
          }
        }

        // The search is a page of its own, ready to type.
        await tester.tap(find.byType(SearchButton));
        await arrive();
        expect(find.text('Cosa ti ricordi?'), findsOneWidget);
        expect(tester.testTextInput.isVisible, isTrue);
        final results = find.descendant(
          of: find.byType(SearchPage),
          matching: find.byType(SongTile),
        );
        await tester.enterText(find.byType(TextField), 'dop'); // One slip.
        await arrive();
        expect(results, findsNothing); // Too short to guess.
        await tester.enterText(find.byType(TextField), 'golria');
        await arrive();
        expect(tester.widget<SongTile>(results).song.title, 'Gloria');

        await tester.tap(find.byIcon(CupertinoIcons.xmark_circle_fill));
        await arrive();
        expect(find.text('Cosa ti ricordi?'), findsOneWidget);
        await tester.tap(find.byIcon(CupertinoIcons.xmark));
        await arrive();
        expect(find.byType(SearchPage), findsNothing);
        expect(find.text('Santo'), findsOneWidget);

        // The star shows the favorites only, and the title says so.
        await tester.tap(find.byIcon(CupertinoIcons.star).first);
        await arrive();
        expect(find.text('Preferiti'), findsWidgets);
        expect(find.text('Nessun preferito'), findsOneWidget);
        await dispose(tester);
      },
    );

    testWidgets('songs with the same title are versions of one', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await settle(tester);
      for (final (book, title) in [
        ('Messa', 'Santo'),
        ('Campo', 'SANTO!'),
        ('Coro', 'Gloria'),
      ]) {
        await tester.runAsync(
          () => library.addSongbook(
            title: book,
            kind: SourceKind.text,
            songs: [NewSong(title: title, body: '[G]Canto di $book')],
          ),
        );
        await settle(tester);
      }
      Future<void> arrive() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
      }

      await arrive();
      expect(find.byType(VersionsTile), findsOneWidget);
      expect(find.text('Gloria'), findsOneWidget);
      await tester.tap(find.byType(VersionsTile));
      await arrive();
      expect(find.text('Canto di Messa'), findsOneWidget);
      await tester.tap(find.text('Canto di Campo'));
      await arrive();
      expect(find.byType(SongPage), findsOneWidget);
      expect(find.byType(ChordLyricLine), findsOneWidget);

      // Who sings puts the chords away, and back.
      await tester.tap(find.bySemanticsLabel('Nascondi accordi'));
      await arrive();
      expect(find.byType(ChordLyricLine), findsNothing);
      expect(find.text('Tonalità'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Mostra accordi'));
      await arrive();
      expect(find.byType(ChordLyricLine), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('songs are seen by category, given by hand', (tester) async {
      await tester.pumpWidget(app());
      await settle(tester);
      await tester.runAsync(
        () => library.addSongbook(
          title: 'Messa',
          kind: SourceKind.text,
          songs: const [
            NewSong(title: 'Ponte', body: 'Uno', categories: ['Ingresso']),
            NewSong(title: 'Fiume', body: 'Due'),
          ],
        ),
      );
      Future<void> arrive() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
      }

      await arrive();
      await tester.longPress(find.text('Fiume'));
      await arrive();
      await tester.tap(find.text('Categorie'));
      await arrive();
      await tester.tap(find.text('Nuova categoria'));
      await arrive();
      await tester.enterText(find.byType(CupertinoTextField), 'Natale');
      await tester.pump();
      await tester.tap(find.byType(CupertinoDialogAction).last);
      await arrive();
      expect(find.byIcon(CupertinoIcons.checkmark), findsNWidgets(2));
      await tester.tap(find.byIcon(CupertinoIcons.checkmark).first);
      await arrive();

      await tester.tap(find.byIcon(CupertinoIcons.tag));
      await arrive();
      await tester.tap(find.text('Natale'));
      await arrive();
      expect(find.text('Fiume'), findsOneWidget);
      expect(find.text('Ponte'), findsNothing);
      // Large on the page and small in its bar.
      expect(find.text('Natale'), findsNWidgets(2));

      await tester.tap(find.byIcon(CupertinoIcons.tag_fill));
      await arrive();
      await tester.tap(find.byIcon(CupertinoIcons.ellipsis).last);
      await arrive();
      await tester.tap(find.text('Rinomina'));
      await arrive();
      await tester.enterText(find.byType(CupertinoTextField), 'Avvento');
      await tester.pump();
      await tester.tap(find.byType(CupertinoDialogAction).last);
      await arrive();
      expect(find.text('Avvento'), findsNWidgets(2));
      expect(find.text('Fiume'), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.tag_fill));
      await arrive();
      await tester.tap(find.text('Tutti i brani'));
      await arrive();
      expect(find.text('Ponte'), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('a songbook that is held rises over its menu', (tester) async {
      await tester.runAsync(
        () => library.addSongbook(
          title: 'Canti',
          kind: SourceKind.text,
          songs: const [NewSong(title: 'Ponte', body: 'Uno')],
        ),
      );
      await tester.pumpWidget(app());
      Future<void> arrive() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
      }

      await arrive();
      await tester.tap(find.byIcon(CupertinoIcons.book_fill));
      await arrive();
      final cover = find.byType(NotebookCover);
      final place = tester.getRect(cover);

      Future<void> hold() async {
        final finger = await tester.startGesture(place.center);
        await tester.pump(const Duration(milliseconds: 700));
        expect(find.text('Rinomina'), findsNothing);
        await tester.pump(const Duration(milliseconds: 400));
        await finger.up();
        await arrive();
      }

      // Larger than on the shelf, where its place is empty.
      await hold();
      expect(find.text('Condividi'), findsOneWidget);
      expect(cover.hitTestable(), findsNothing);
      expect(tester.getRect(cover.last).width, greaterThan(place.width));

      // Touching elsewhere puts it back, and at no frame its place is empty.
      await tester.tapAt(const Offset(4, 4));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final onShelf = tester
            .widget<Visibility>(
              find.ancestor(of: cover.first, matching: find.byType(Visibility)),
            )
            .visible;
        expect(onShelf || cover.evaluate().length == 2, isTrue);
      }
      expect(find.text('Condividi'), findsNothing);
      expect(tester.getRect(cover), place);

      await hold();
      await tester.tap(find.text('Rinomina'));
      await arrive();
      await tester.enterText(find.byType(CupertinoTextField), 'Raccolta');
      await tester.pump();
      await tester.tap(find.byType(CupertinoDialogAction).last);
      await arrive();
      expect(find.text('Raccolta'), findsOneWidget);

      await hold();
      await tester.tap(find.text('Elimina'));
      await arrive();
      await tester.tap(find.byType(CupertinoDialogAction).last);
      await arrive();
      await arrive();
      await arrive();
      expect(cover, findsNothing);
      await dispose(tester);
    });

    testWidgets('a deleted songbook goes away, the next takes its place', (
      tester,
    ) async {
      await tester.runAsync(() async {
        for (final title in ['Uno', 'Due']) {
          await library.addSongbook(
            title: title,
            kind: SourceKind.text,
            songs: const [NewSong(title: 'Ponte', body: 'Uno')],
          );
        }
      });
      await tester.pumpWidget(app());
      Future<void> arrive() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
      }

      await arrive();
      await tester.tap(find.byIcon(CupertinoIcons.book_fill));
      await arrive();
      final covers = find.byType(NotebookCover);
      final books = tester.widgetList<NotebookCover>(covers).toList();
      final first = tester.getRect(covers.first);
      final second = tester.getRect(covers.last);
      expect(first, isNot(second));

      await tester.runAsync(
        () => library.deleteSongbook(books.first.songbookId),
      );
      // Never a frame without it, until its copy is there.
      final farewell = find.byWidgetPredicate(
        (w) => w is NotebookCover && w.part == NotebookPart.block,
      );
      for (var i = 0; i < 20 && farewell.evaluate().isEmpty; i++) {
        expect(covers, findsNWidgets(2));
        await settle(tester);
      }
      expect(tester.getRect(farewell), first);
      final next = find.byWidgetPredicate(
        (w) =>
            w is NotebookCover &&
            w.part == NotebookPart.whole &&
            w.songbookId == books.last.songbookId,
      );
      // The other waits, then takes the place that was left.
      expect(tester.getRect(next), second);

      final work = <String>[];
      debugOnRebuildDirtyWidget = (element, _) =>
          work.add('${element.widget.runtimeType}');
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      for (var i = 0; i < 150; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      debugOnRebuildDirtyWidget = null;
      expect(work, isEmpty, reason: 'it only paints');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(farewell, findsNothing);
      expect(tester.getRect(next), first);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await dispose(tester);
    });

    testWidgets('an opening notebook never shows a strip beside its page', (
      tester,
    ) async {
      await tester.runAsync(() async {
        for (final title in ['Uno', 'Due']) {
          await library.addSongbook(
            title: title,
            kind: SourceKind.text,
            songs: const [NewSong(title: 'Ponte', body: 'Uno')],
          );
        }
      });
      await tester.pumpWidget(app());
      Future<void> arrive() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
      }

      await arrive();
      await tester.tap(find.byIcon(CupertinoIcons.book_fill));
      await arrive();
      final covers = find.byType(NotebookCover);
      // Its shadow is wider than its place.
      final place = find.ancestor(of: covers.last, matching: find.byType(Flow));
      expect(tester.widget<Flow>(place.first).clipBehavior, Clip.none);

      // The one on the right has the longest way to go.
      await tester.tap(covers.last);
      await tester.pump();
      final lining = find.byType(NotebookLining);
      var seen = 0;
      Future<void> watch() async {
        for (var i = 0; i < 90; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          if (lining.evaluate().isEmpty) continue;
          seen++;
          expect(tester.getRect(lining).right, lessThan(0.5));
        }
      }

      await watch();
      expect(seen, greaterThan(10));
      await arrive();
      seen = 0;
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back).last);
      await tester.pump();
      await watch();
      expect(seen, greaterThan(10));
      await arrive();
      await dispose(tester);
    });

    testWidgets('a songbook deleted from inside closes, then goes away', (
      tester,
    ) async {
      await tester.runAsync(
        () => library.addSongbook(
          title: 'Canti',
          kind: SourceKind.text,
          songs: const [NewSong(title: 'Ponte', body: 'Uno')],
        ),
      );
      await tester.pumpWidget(app());
      Future<void> arrive() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
          await settle(tester);
        }
      }

      await arrive();
      await tester.tap(find.byIcon(CupertinoIcons.book_fill));
      await arrive();
      final place = tester.getRect(find.byType(NotebookCover));
      await tester.tap(find.byType(NotebookCover));
      await arrive();
      expect(find.byType(SongbookPage), findsOneWidget);
      await tester.tap(find.byIcon(CupertinoIcons.ellipsis).last);
      await arrive();
      await tester.tap(find.text('Elimina'));
      await arrive();
      await tester.tap(find.byType(CupertinoDialogAction).last);
      final farewell = find.byWidgetPredicate(
        (w) => w is NotebookCover && w.part == NotebookPart.block,
      );
      for (var i = 0; i < 120 && farewell.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await settle(tester);
      }
      expect(find.byType(SongbookPage), findsNothing);
      expect(tester.getRect(farewell), place);
      await arrive();
      await arrive();
      expect(find.byType(NotebookCover), findsNothing);
      expect(find.text('Aggiungi un libretto'), findsWidgets);
      await dispose(tester);
    });

    testWidgets(
      'swiping back from a song turns the sheet under the finger',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        addTearDown(tester.view.reset);
        await tester.runAsync(
          () => library.addSongbook(
            title: 'Canti',
            kind: SourceKind.text,
            songs: const [
              NewSong(number: '22', title: 'Ponte', body: 'Ci vediamo'),
            ],
          ),
        );
        await tester.pumpWidget(app());
        Future<void> arrive() async {
          for (var i = 0; i < 12; i++) {
            await settle(tester);
            await tester.pump(const Duration(milliseconds: 150));
          }
        }

        await arrive();
        await tester.tap(find.byIcon(CupertinoIcons.book_fill));
        await arrive();
        await tester.tap(find.byType(NotebookCover));
        await arrive();
        await tester.tap(find.text('Ponte'));
        await arrive();
        final turn = ModalRoute.of(tester.element(find.byType(SongPage)))!
            .animation!;

        Future<TestGesture> swipe(double distance) async {
          final finger = await tester.startGesture(const Offset(4, 400));
          for (var x = 0.0; x < distance; x += 20) {
            await finger.moveBy(const Offset(20, 0));
            await tester.pump(const Duration(milliseconds: 100));
          }
          return finger;
        }

        // Its edge comes in with the finger, and the page stays if let go.
        final short = await swipe(100);
        expect(turn.value, closeTo(leafFollowing(80 / 390), 0.04));
        expect(turn.value, lessThan(0.7));
        await short.up();
        await arrive();
        expect(turn.isCompleted, isTrue);

        await (await swipe(300)).up();
        await tester.pump();
        expect(turn.value, inExclusiveRange(0, 1));
        await arrive();
        expect(find.byType(SongPage), findsNothing);
        expect(find.byType(SongbookPage), findsOneWidget);
        expect(
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .userGestureInProgress,
          isFalse,
        );

        // The notebook closes the same way, and goes back on the shelf.
        final book = ModalRoute.of(tester.element(find.byType(SongbookPage)))!
            .animation!;
        final page = tester.state(find.byType(BackEdge));
        final little = await swipe(100);
        expect(tester.state(find.byType(BackEdge)), same(page));
        expect(book.value, inExclusiveRange(0.6, 0.95));
        // The cover it closes with, over the one on the shelf.
        expect(find.byType(NotebookLining), findsOneWidget);
        expect(BookOpening.away.value, isNotNull);
        await little.up();
        await arrive();
        expect(book.isCompleted, isTrue);
        expect(find.byType(SongbookPage), findsOneWidget);

        final place = BookOpening.places.values.single()!;
        await (await swipe(300)).up();
        await tester.pump();
        expect(book.status, AnimationStatus.reverse);
        expect(book.value, inExclusiveRange(0.4, 0.8));
        var last = Rect.zero;
        while (!book.isDismissed) {
          await tester.pump(const Duration(milliseconds: 16));
          if (book.value > 0) {
            last = tester.getRect(find.byType(NotebookCover).last);
          }
        }
        expect(last.center, offsetMoreOrLessEquals(place.center, epsilon: 6));
        await arrive();
        expect(find.byType(SongbookPage), findsNothing);
        expect(BookOpening.away.value, isNull);
        expect(BookOpening.progress.value, 0);
        await dispose(tester);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    testWidgets('a score is seen, its words only when asked', (tester) async {
      final id = await tester.runAsync(() async {
        final book = await library.addSongbook(
          title: 'Spartiti',
          kind: SourceKind.pdf,
          sourceFile: 'missing.pdf',
          songs: const [
            NewSong(
              title: 'Santo',
              body: 'San-to',
              score: [
                ScorePart(
                  page: 1,
                  left: 0,
                  top: 0.1,
                  right: 1,
                  bottom: 0.6,
                  ratio: 1.4,
                ),
              ],
            ),
          ],
        );
        return (await library.watchSongbookSongs(book).first).single.id;
      });
      await tester.pumpApp(sheet(id!), libraryRepository: library);
      for (
        var i = 0;
        i < 40 && find.byType(ScoreSliver).evaluate().isEmpty;
        i++
      ) {
        await settle(tester);
      }
      expect(find.byType(ScoreSliver), findsOneWidget);
      expect(find.text('San-to'), findsNothing);
      final cubit = tester.element(find.byType(SongSheet)).read<SongCubit>()
        ..toggleScore();
      await tester.pump(const Duration(milliseconds: 500));
      expect(cubit.state.showsScore, isFalse);
      expect(find.byType(ScoreSliver), findsNothing);
      expect(find.text('San-to'), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('a song is written by hand, its chords put on the words', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      addTearDown(tester.view.reset);
      Future<void> arrive() async {
        for (var i = 0; i < 4; i++) {
          await settle(tester);
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      await tester.pumpWidget(app());
      await settle(tester);
      await tester.tap(find.byIcon(CupertinoIcons.add));
      await arrive();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Fiume');
      // Pasted with the chords above the words.
      await tester.enterText(
        fields.at(2),
        'Do        Sol\nScende il fiume piano',
      );
      expect(
        tester.widget<TextField>(fields.at(2)).controller!.text,
        '[Do]Scende il [Sol]fiume piano',
      );

      await tester.tap(find.text('Accordi'));
      await arrive();
      await tester.tap(find.text('piano'));
      await arrive();
      expect(find.text('Accordo su "piano"'), findsOneWidget);
      await tester.tap(find.text('La').last);
      await arrive();
      await tester.tap(find.text('La-'));
      await arrive();
      expect(find.text('La-'), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.checkmark));
      await arrive();
      expect(find.byType(SongSheet), findsOneWidget);
      final saved = await tester.runAsync(() => library.song(1));
      expect(saved!.body, '[Do]Scende il [Sol]fiume [La-]piano');
      expect(tester.takeException(), isNull);
      await dispose(tester);
    });

    testWidgets('a file opened with the app is shown, then added', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      addTearDown(tester.view.reset);
      final source = ImportSource.temporary('/tmp/x', name: 'Canti.cantapp');
      when(() => imports.received).thenAnswer((_) => Stream.value(source));
      when(() => imports.read(source, onProgress: any(named: 'onProgress')))
          .thenAnswer(
            (_) async => const ImportedSongbook(
              title: 'Canti di Marta',
              kind: ImportedKind.shared,
              songs: [
                SongDraft(title: 'Aria', body: 'Uno'),
                SongDraft(title: 'Neve', body: 'Due'),
              ],
            ),
          );
      Future<void> arrive() async {
        for (var i = 0; i < 6; i++) {
          await settle(tester);
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      await tester.pumpWidget(app());
      await arrive();
      expect(find.text('Canti di Marta'), findsWidgets);
      expect(find.text('Neve'), findsOneWidget);
      expect(await tester.runAsync(() => library.watchSongs().first), isEmpty);

      await tester.tap(find.text('Aggiungi alla libreria'));
      await arrive();
      expect(find.byType(SongbookPage), findsOneWidget);
      expect(
        await tester.runAsync(() => library.watchSongs().first),
        hasLength(2),
      );
      await dispose(tester);
    });

    testWidgets('sheet renders chords transposed and capo-adjusted', (
      tester,
    ) async {
      final id = await tester.runAsync(() async {
        final repo = library;
        await repo.addSongbook(
          title: 'B',
          kind: SourceKind.text,
          songs: const [
            NewSong(
              title: 'Santo',
              body: '{soc}\n[G]Santo, [D]santo\n{eoc}',
              songKey: 'G',
            ),
          ],
        );
        final song = (await repo.watchSongs().first).single;
        await repo.updatePerformance(song.id, transpose: 2); // G -> A
        return song.id;
      });
      await tester.pumpApp(sheet(id!), libraryRepository: library);
      await settle(tester);

      List<String> chords() {
        final line = tester.widget<ChordLyricLine>(find.byType(ChordLyricLine));
        return [
          for (final c in line.cells)
            if (c.chord != null) line.display.format(c.chord!),
        ];
      }

      expect(find.textContaining('Tonalità La'), findsOneWidget);
      expect(chords(), ['La', 'Mi']);

      await tester.runAsync(
        () => library.updatePerformance(id, capo: 2),
      ); // shapes back to G
      await settle(tester);
      expect(chords(), ['Sol', 'Re']);
      expect(find.textContaining('Capotasto 2'), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('one kind of song: chords appear only where there are any', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      addTearDown(tester.view.reset);
      final ids = await tester.runAsync(() async {
        final repo = library;
        final book = await repo.addSongbook(
          title: 'Canti',
          kind: SourceKind.text,
          songs: const [
            NewSong(
              number: '9',
              title: 'Fiume',
              songKey: 'Em',
              body: '{c: Strofa}\n[Em]Scende piano il [G]fiume',
            ),
            NewSong(
              number: '22',
              title: 'Ponte',
              body: '{c: Strofa}\nCi vediamo a metà',
            ),
          ],
        );
        return [
          for (final s in await repo.watchSongbookSongs(book).first) s.id,
        ];
      });

      await tester.pumpApp(
        const SongbookPage(songbookId: 1),
        libraryRepository: library,
      );
      await settle(tester);
      expect(
        find.byType(ChordsMark),
        findsOneWidget,
      ); // Only the song with chords.
      expect(
        find.text('Ci vediamo a metà'),
        findsOneWidget,
      ); // First line, not the "Strofa" label.

      await tester.tap(find.byIcon(CupertinoIcons.number));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '22');
      await tester.pump();
      expect(find.text('Fiume'), findsNothing);
      expect(find.text('Ponte'), findsOneWidget);

      await tester.pumpApp(sheet(ids![1]), libraryRepository: library);
      await settle(tester);
      expect(find.text('Tonalità'), findsNothing);
      expect(find.byType(ChordStrip), findsNothing);
      expect(find.text('Ci vediamo a metà'), findsOneWidget);

      await tester.pumpApp(sheet(ids[0]), libraryRepository: library);
      await settle(tester);
      expect(find.text('Tonalità'), findsOneWidget);
      expect(find.byType(ChordStrip), findsOneWidget);

      // Touching a chord in the words opens its position.
      await tester.tapAt(
        tester.getTopLeft(find.byType(ChordLyricLine)) + const Offset(10, 8),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mi minore'), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('a new setlist can be made from the empty list', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await settle(tester);
      await tester.tap(find.byIcon(CupertinoIcons.list_number));
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Nuova scaletta'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      await dispose(tester);
    });

    testWidgets('a setlist goes on from where it was left', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await library.addSongbook(
          title: 'Canti',
          kind: SourceKind.text,
          songs: const [
            NewSong(title: 'Aria', body: 'Uno'),
            NewSong(title: 'Luce', body: 'Due'),
            NewSong(title: 'Neve', body: 'Tre'),
          ],
        );
        final id = await library.createSetlist('Sabato');
        for (final song in await library.watchSongs().first) {
          await library.addToSetlist(id, song.id);
        }
      });
      Future<void> arrive() async {
        for (var i = 0; i < 4; i++) {
          await settle(tester);
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      await tester.pumpWidget(app());
      await settle(tester);
      await tester.tap(find.byIcon(CupertinoIcons.list_number));
      await arrive();
      await tester.tap(find.text('Sabato'));
      await arrive();

      await tester.tap(find.text('Suona'));
      await arrive();
      expect(find.text('1 di 3'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await arrive();
      expect(find.text('2 di 3'), findsOneWidget);
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back).last);
      await arrive();
      expect(find.text('Continua dal 2'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.checkmark), findsOneWidget);

      // Without the song it had got to, it goes on from the one after.
      await tester.tap(find.text('Modifica'));
      await arrive();
      await tester.tap(find.byIcon(CupertinoIcons.minus_circle_fill).at(1));
      await arrive();
      expect(find.text('Luce'), findsNothing);
      await tester.tap(find.text('Fine'));
      await arrive();
      await tester.tap(find.text('Continua dal 2'));
      await arrive();
      expect(find.text('2 di 2'), findsOneWidget);
      await dispose(tester);
    });

    testWidgets(
      'a notebook leaves the shelf, opens into its index and goes back',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        addTearDown(tester.view.reset);
        await tester.runAsync(
          () => library.addSongbook(
            title: 'Canti',
            kind: SourceKind.text,
            songs: const [
              NewSong(number: '22', title: 'Ponte', body: 'Ci vediamo'),
            ],
          ),
        );
        await tester.pumpWidget(app());
        await settle(tester);
        await tester.tap(find.byIcon(CupertinoIcons.book_fill));
        await settle(tester);
        await tester.pump(const Duration(milliseconds: 400));

        final cover = find.byType(NotebookCover);
        final place = tester.getRect(cover);
        bool onShelf() =>
            tester.widget<Visibility>(find.byType(Visibility).first).visible;

        // It gives way under the finger first, however quick the tap.
        await tester.tap(cover);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 110));
        expect(tester.getRect(cover).width, lessThan(place.width * 0.95));
        expect(find.byType(SongbookPage), findsNothing);
        // From here on the tab bar only goes down: it never jumps back.
        var bar = tester.getTopLeft(find.byIcon(CupertinoIcons.gear_alt)).dy;
        final start = bar;
        for (final ms in const [20, 0, 16, 0]) {
          await tester.pump(Duration(milliseconds: ms));
          bar = tester.getTopLeft(find.byIcon(CupertinoIcons.gear_alt)).dy;
          expect(bar, moreOrLessEquals(start, epsilon: 2));
        }
        expect(onShelf(), isFalse); // One notebook, not two.
        expect(
          tester.getRect(cover.last).center,
          offsetMoreOrLessEquals(place.center, epsilon: 4),
        );
        await settle(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.getRect(find.byType(SongbookPage)),
          Offset.zero & const Size(390, 844),
        );
        expect(find.text('Ponte'), findsOneWidget);

        // The bar comes in only once the notebook is open.
        final back = find.byIcon(CupertinoIcons.chevron_back);
        expect(tester.getCenter(back).dy, isNegative);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
        expect(tester.getCenter(back).dy, isPositive);

        await tester.tap(back);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 845));
        expect(
          tester.getRect(cover.last).topLeft,
          offsetMoreOrLessEquals(place.topLeft, epsilon: 2),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();
        expect(onShelf(), isTrue);
        expect(find.byType(SongbookPage), findsNothing);
        await dispose(tester);
      },
    );
  });
}
