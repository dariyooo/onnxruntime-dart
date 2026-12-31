/// The engine, with a model small enough to keep here.
///
/// The model is `engine/synthetic-paged` from GenAI's own tests. It has 64
/// tokens and always answers the same.
library;

import 'dart:ffi';

import 'package:onnxruntime_genai/native.dart' show withArena;
import 'package:onnxruntime_genai/onnxruntime_genai.dart';
import 'package:test/test.dart';

import 'src/genai_library.dart';

@Native<Void Function()>(
  symbol: 'OgaDoesNotExist',
  assetId: 'package:onnxruntime_genai_binaries/genai',
)
external void _doesNotExist();

void main() {
  group('the engine', () {
    late Model model;
    late Engine engine;
    late EngineEventBuffer events;
    late Request request;

    setUp(() {
      model = Model('test/assets/synthetic_paged');
      engine = model.createEngine();
      events = engine.createEngineEventBuffer(8);
      request = engine.createRequest(GenAiPtr.nullPtr);
    });

    tearDown(() {
      if (!events.isReleased) events.release();
      request.release();
      engine.release();
      model.release();
    });

    test('generates tokens and says why it stopped', () {
      final options = request.createTurnOptions()..setMaxGeneratedTokens(5);
      addTearDown(options.release);
      final turn = request.beginTurn(options.handle, [1, 2, 3, 4]);

      final tokens = <int>[];
      var finish = FinishReason.none;
      var usage = (0, 0);
      for (var step = 0; step < 50 && engine.hasPendingRequests(); step++) {
        engine.run(events.handle);
        for (var i = 0; i < events.getCount(); i++) {
          final event = events.get(i)!;
          expect(event.getTurnId(), turn);
          expect(event.getRequest(), request.handle);
          if (event.getFlags() & EngineEventFlags.token != 0) {
            tokens.add(event.getToken());
          }
          if (event.getFlags() & EngineEventFlags.turnFinished != 0) {
            finish = event.getFinishReason();
            final used = event.getUsage()!;
            usage = (used.getPromptTokens(), used.getGeneratedTokens());
          }
        }
      }

      expect(tokens, [9, 15, 22, 30, 39]);
      expect(finish, FinishReason.maxGeneratedTokens);
      expect(usage, (4, 5));
    });

    test('a turn can be cancelled', () {
      final turn = request.beginTurn(GenAiPtr.nullPtr, [1, 2]);
      expect(request.cancelTurn(turn), isTrue);
      expect(request.cancelTurn(turn), isFalse);
    });

    test('there is no event past the last one', () {
      expect(events.getCount(), 0);
      expect(events.get(0), isNull);
    });

    test('an event refuses use once its buffer is released', () {
      request.beginTurn(GenAiPtr.nullPtr, [1, 2]);
      engine.run(events.handle);
      final event = events.get(0)!;
      final usage = event.getUsage()!;

      events.release();
      expect(event.getToken, throwsStateError);
      expect(usage.getPromptTokens, throwsStateError);
    });

    test('takes a seed that does not fit in 32 bits', () {
      final options = request.createTurnOptions()..setSeed(0x7fffffffffffffff);
      options.release();
    });
  }, skip: skipWithoutGenAi);

  test('a function the library lacks is named', () {
    expect(
      () => withArena((_) => _doesNotExist()),
      throwsA(
        isA<GenAiFunctionUnavailable>()
            .having((e) => e.function, 'function', 'OgaDoesNotExist'),
      ),
    );
  }, skip: skipWithoutGenAi);
}
