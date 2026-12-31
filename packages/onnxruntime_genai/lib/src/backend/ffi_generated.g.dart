// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The generated half of the native backend.
///
/// Marshals Dart values into the arena, forwards to the generated bindings, and
/// turns a failed `OgaResult` into a [GenAiException]. Every call in the header
/// is here, which is why nothing in it needed a decision.
///
/// A mixin rather than the backend itself, so that ffi_calls.dart can override
/// any of it. A call that needs validation, or a lifetime the signature cannot
/// state, is written there and replaces the version below. The compiler checks
/// the two agree, so an override cannot drift from the interface.
library;

import 'dart:ffi';
import 'dart:typed_data';

import '../bindings/genai_bindings.g.dart';
import 'ffi_support.dart';
import 'interface.dart';
import 'types.dart';

/// Every GenAI call, forwarded to the native library.
base mixin GeneratedFfiCalls implements GenAiCalls {
  @override
  void shutdown() => withArena((arena) {
        OgaShutdown();
      });

  @override
  void setTelemetryEnabled(bool enabled) => withArena((arena) {
        OgaSetTelemetryEnabled(enabled);
      });

  @override
  void setLogBool(String name, bool value) => withArena((arena) {
        check(OgaSetLogBool(cString(arena, name), value));
      });

  @override
  void setLogString(String name, String value) => withArena((arena) {
        check(OgaSetLogString(cString(arena, name), cString(arena, value)));
      });

  @override
  void setLogCallback(GenAiPtr callback) => withArena((arena) {
        check(OgaSetLogCallback(
            pointer<NativeFunction<Void Function(Pointer<Char>, Size)>>(
                callback)));
      });

  @override
  void destroyString(String value) => withArena((arena) {
        OgaDestroyString(cString(arena, value));
      });

  @override
  void setCurrentGpuDeviceId(int deviceId) => withArena((arena) {
        check(OgaSetCurrentGpuDeviceId(deviceId));
      });

  @override
  int getCurrentGpuDeviceId() => withArena((arena) {
        final out = arena<Int>();
        check(OgaGetCurrentGpuDeviceId(out));
        return out.value;
      });

  @override
  void registerExecutionProviderLibrary(
          String registrationName, String libraryPath) =>
      withArena((arena) {
        OgaRegisterExecutionProviderLibrary(
            cString(arena, registrationName), cString(arena, libraryPath));
      });

  @override
  void unregisterExecutionProviderLibrary(String registrationName) =>
      withArena((arena) {
        OgaUnregisterExecutionProviderLibrary(cString(arena, registrationName));
      });

  @override
  void destroyGenerator(GenAiPtr handle) =>
      OgaDestroyGenerator(pointer<OgaGenerator>(handle));

  @override
  GenAiPtr createASRPostProcessor(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaASRPostProcessor>>();
        check(OgaCreateASRPostProcessor(pointer<OgaGenerator>(handle), out));
        return handleOf(out.value);
      });

  @override
  bool generatorIsDone(GenAiPtr handle) => withArena((arena) {
        return OgaGenerator_IsDone(pointer<OgaGenerator>(handle));
      });

  @override
  bool generatorIsSessionTerminated(GenAiPtr handle) => withArena((arena) {
        return OgaGenerator_IsSessionTerminated(pointer<OgaGenerator>(handle));
      });

  @override
  void generatorSetModelInput(GenAiPtr handle, String name, GenAiPtr tensor) =>
      withArena((arena) {
        check(OgaGenerator_SetModelInput(pointer<OgaGenerator>(handle),
            cString(arena, name), pointer<OgaTensor>(tensor)));
      });

  @override
  void generatorSetInputs(GenAiPtr handle, GenAiPtr namedTensors) =>
      withArena((arena) {
        check(OgaGenerator_SetInputs(pointer<OgaGenerator>(handle),
            pointer<OgaNamedTensors>(namedTensors)));
      });

  @override
  void generatorAppendTokenSequences(GenAiPtr handle, GenAiPtr pSequences) =>
      withArena((arena) {
        check(OgaGenerator_AppendTokenSequences(
            pointer<OgaGenerator>(handle), pointer<OgaSequences>(pSequences)));
      });

  @override
  void generatorAppendTokens(GenAiPtr handle, List<int> inputIds) =>
      withArena((arena) {
        final inputIdsNative = arena<Int32>(inputIds.length);
        for (var i = 0; i < inputIds.length; i++) {
          inputIdsNative[i] = inputIds[i];
        }
        check(OgaGenerator_AppendTokens(
            pointer<OgaGenerator>(handle), inputIdsNative, inputIds.length));
      });

  @override
  int generatorTokenCount(GenAiPtr handle) => withArena((arena) {
        return OgaGenerator_TokenCount(pointer<OgaGenerator>(handle));
      });

  @override
  void generatorGenerateNextToken(GenAiPtr handle) => withArena((arena) {
        check(OgaGenerator_GenerateNextToken(pointer<OgaGenerator>(handle)));
      });

  @override
  List<int> generatorGetNextTokens(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<Int32>>();
        final count = arena<Size>();
        check(OgaGenerator_GetNextTokens(
            pointer<OgaGenerator>(handle), out, count));
        final data = out.value;
        return List<int>.generate(count.value, (i) => data[i]);
      });

  @override
  void generatorSetRuntimeOption(GenAiPtr handle, String key, String value) =>
      withArena((arena) {
        check(OgaGenerator_SetRuntimeOption(pointer<OgaGenerator>(handle),
            cString(arena, key), cString(arena, value)));
      });

  @override
  void generatorRewindTo(GenAiPtr handle, int newLength) => withArena((arena) {
        check(OgaGenerator_RewindTo(pointer<OgaGenerator>(handle), newLength));
      });

  @override
  void generatorSnapshotState(GenAiPtr handle) => withArena((arena) {
        check(OgaGenerator_SnapshotState(pointer<OgaGenerator>(handle)));
      });

  @override
  void generatorSetHiddenStates(GenAiPtr handle, GenAiPtr hiddenStates) =>
      withArena((arena) {
        check(OgaGenerator_SetHiddenStates(
            pointer<OgaGenerator>(handle), pointer<OgaTensor>(hiddenStates)));
      });

  @override
  GenAiPtr generatorGetInput(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Pointer<OgaTensor>>();
        check(OgaGenerator_GetInput(
            pointer<OgaGenerator>(handle), cString(arena, name), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr generatorGetOutput(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Pointer<OgaTensor>>();
        check(OgaGenerator_GetOutput(
            pointer<OgaGenerator>(handle), cString(arena, name), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr generatorGetLogits(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaTensor>>();
        check(OgaGenerator_GetLogits(pointer<OgaGenerator>(handle), out));
        return handleOf(out.value);
      });

  @override
  void generatorSetLogits(GenAiPtr handle, GenAiPtr tensor) =>
      withArena((arena) {
        check(OgaGenerator_SetLogits(
            pointer<OgaGenerator>(handle), pointer<OgaTensor>(tensor)));
      });

  @override
  int generatorGetSequenceCount(GenAiPtr handle, int index) =>
      withArena((arena) {
        return OgaGenerator_GetSequenceCount(
            pointer<OgaGenerator>(handle), index);
      });

  @override
  List<int> generatorGetSequenceData(GenAiPtr handle, int index) =>
      withArena((arena) {
        final length =
            OgaGenerator_GetSequenceCount(pointer<OgaGenerator>(handle), index);
        final data =
            OgaGenerator_GetSequenceData(pointer<OgaGenerator>(handle), index);
        return List<int>.generate(length, (i) => data[i]);
      });

  @override
  GenAiPtr generatorGetSpeculativeStats(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaSpeculativeStats>>();
        check(OgaGenerator_GetSpeculativeStats(
            pointer<OgaGenerator>(handle), out));
        return handleOf(out.value);
      });

  @override
  void setActiveAdapter(
          GenAiPtr handle, GenAiPtr adapters, String adapterName) =>
      withArena((arena) {
        check(OgaSetActiveAdapter(pointer<OgaGenerator>(handle),
            pointer<OgaAdapters>(adapters), cString(arena, adapterName)));
      });

  @override
  GenAiPtr aSRPostProcessorAsPostProcessor(GenAiPtr handle) =>
      withArena((arena) {
        return handleOf(OgaASRPostProcessorAsPostProcessor(
            pointer<OgaASRPostProcessor>(handle)));
      });

  @override
  int aSRPostProcessorGetResultCount(GenAiPtr handle) => withArena((arena) {
        return OgaASRPostProcessorGetResultCount(
            pointer<OgaASRPostProcessor>(handle));
      });

  @override
  GenAiPtr aSRPostProcessorGetResult(GenAiPtr handle, int index) =>
      withArena((arena) {
        return handleOf(OgaASRPostProcessorGetResult(
            pointer<OgaASRPostProcessor>(handle), index));
      });

  @override
  void destroyPostProcessor(GenAiPtr handle) =>
      OgaDestroyPostProcessor(pointer<OgaPostProcessor>(handle));

  @override
  void postProcessorProcessNext(GenAiPtr handle) => withArena((arena) {
        check(OgaPostProcessorProcessNext(pointer<OgaPostProcessor>(handle)));
      });

  @override
  void postProcessorFinalize(GenAiPtr handle) => withArena((arena) {
        check(OgaPostProcessorFinalize(pointer<OgaPostProcessor>(handle)));
      });

  @override
  void postProcessorReset(GenAiPtr handle) => withArena((arena) {
        check(OgaPostProcessorReset(pointer<OgaPostProcessor>(handle)));
      });

  @override
  String? aSRPostProcessorResultGetText(GenAiPtr handle) => withArena((arena) {
        return readCString(OgaASRPostProcessorResultGetText(
            pointer<OgaASRPostProcessorResult>(handle)));
      });

  @override
  GenAiPtr aSRPostProcessorResultGetTimestampResult(GenAiPtr handle) =>
      withArena((arena) {
        return handleOf(OgaASRPostProcessorResultGetTimestampResult(
            pointer<OgaASRPostProcessorResult>(handle)));
      });

  @override
  int aSRPostProcessorTimestampResultGetWordCount(GenAiPtr handle) =>
      withArena((arena) {
        return OgaASRPostProcessorTimestampResultGetWordCount(
            pointer<OgaASRPostProcessorTimestampResult>(handle));
      });

  @override
  int aSRPostProcessorTimestampResultGetSegmentCount(GenAiPtr handle) =>
      withArena((arena) {
        return OgaASRPostProcessorTimestampResultGetSegmentCount(
            pointer<OgaASRPostProcessorTimestampResult>(handle));
      });

  @override
  GenAiPtr aSRPostProcessorTimestampResultGetTimestampRecord(
          GenAiPtr handle, int kind, int index) =>
      withArena((arena) {
        return handleOf(OgaASRPostProcessorTimestampResultGetTimestampRecord(
            pointer<OgaASRPostProcessorTimestampResult>(handle),
            OgaTimestampRecordKind.fromValue(kind),
            index));
      });

  @override
  String? aSRPostProcessorTimestampRecordGetText(GenAiPtr handle) =>
      withArena((arena) {
        return readCString(OgaASRPostProcessorTimestampRecordGetText(
            pointer<OgaASRPostProcessorTimestampRecord>(handle)));
      });

  @override
  int aSRPostProcessorTimestampRecordGetStartFrame(GenAiPtr handle) =>
      withArena((arena) {
        return OgaASRPostProcessorTimestampRecordGetStartFrame(
            pointer<OgaASRPostProcessorTimestampRecord>(handle));
      });

  @override
  int aSRPostProcessorTimestampRecordGetStopFrame(GenAiPtr handle) =>
      withArena((arena) {
        return OgaASRPostProcessorTimestampRecordGetStopFrame(
            pointer<OgaASRPostProcessorTimestampRecord>(handle));
      });

  @override
  int aSRPostProcessorTimestampRecordGetStartTime(GenAiPtr handle) =>
      withArena((arena) {
        return OgaASRPostProcessorTimestampRecordGetStartTime(
            pointer<OgaASRPostProcessorTimestampRecord>(handle));
      });

  @override
  int aSRPostProcessorTimestampRecordGetStopTime(GenAiPtr handle) =>
      withArena((arena) {
        return OgaASRPostProcessorTimestampRecordGetStopTime(
            pointer<OgaASRPostProcessorTimestampRecord>(handle));
      });

  @override
  void destroyConfig(GenAiPtr handle) =>
      OgaDestroyConfig(pointer<OgaConfig>(handle));

  @override
  GenAiPtr createNonGenerativeSession(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaNonGenerativeSession>>();
        check(OgaCreateNonGenerativeSession(pointer<OgaConfig>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createConfig(String configPath) => withArena((arena) {
        final out = arena<Pointer<OgaConfig>>();
        check(OgaCreateConfig(cString(arena, configPath), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createConfigFromBuffer(String configJson, int configJsonLength) =>
      withArena((arena) {
        final out = arena<Pointer<OgaConfig>>();
        check(OgaCreateConfigFromBuffer(
            cString(arena, configJson), configJsonLength, out));
        return handleOf(out.value);
      });

  @override
  void configAddExternalInitializerData(
          GenAiPtr handle, String filename, Uint8List data) =>
      withArena((arena) {
        final dataNative = arena<Uint8>(data.length);
        for (var i = 0; i < data.length; i++) {
          dataNative[i] = data[i];
        }
        check(OgaConfigAddExternalInitializerData(pointer<OgaConfig>(handle),
            cString(arena, filename), dataNative.cast(), data.length));
      });

  @override
  void configSetTokenizerData(GenAiPtr handle, String configJson,
          int configLength, String tokenizerJson, int tokenizerLength) =>
      withArena((arena) {
        check(OgaConfigSetTokenizerData(
            pointer<OgaConfig>(handle),
            cString(arena, configJson),
            configLength,
            cString(arena, tokenizerJson),
            tokenizerLength));
      });

  @override
  GenAiPtr createConfigFromPackageEp(String configPath, String ep) =>
      withArena((arena) {
        final out = arena<Pointer<OgaConfig>>();
        check(OgaCreateConfigFromPackageEp(
            cString(arena, configPath), cString(arena, ep), out));
        return handleOf(out.value);
      });

  @override
  void configClearProviders(GenAiPtr handle) => withArena((arena) {
        check(OgaConfigClearProviders(pointer<OgaConfig>(handle)));
      });

  @override
  void configAppendProvider(GenAiPtr handle, String provider) =>
      withArena((arena) {
        check(OgaConfigAppendProvider(
            pointer<OgaConfig>(handle), cString(arena, provider)));
      });

  @override
  void configSetProviderOption(
          GenAiPtr handle, String provider, String key, String value) =>
      withArena((arena) {
        check(OgaConfigSetProviderOption(
            pointer<OgaConfig>(handle),
            cString(arena, provider),
            cString(arena, key),
            cString(arena, value)));
      });

  @override
  void configAddModelData(
          GenAiPtr handle, String modelFilename, Uint8List modelData) =>
      withArena((arena) {
        final modelDataNative = arena<Uint8>(modelData.length);
        for (var i = 0; i < modelData.length; i++) {
          modelDataNative[i] = modelData[i];
        }
        check(OgaConfigAddModelData(
            pointer<OgaConfig>(handle),
            cString(arena, modelFilename),
            modelDataNative.cast(),
            modelData.length));
      });

  @override
  void configRemoveModelData(GenAiPtr handle, String modelFilename) =>
      withArena((arena) {
        check(OgaConfigRemoveModelData(
            pointer<OgaConfig>(handle), cString(arena, modelFilename)));
      });

  @override
  void configSetDecoderProviderOptionsHardwareDeviceType(
          GenAiPtr handle, String provider, String hardwareDeviceType) =>
      withArena((arena) {
        check(OgaConfigSetDecoderProviderOptionsHardwareDeviceType(
            pointer<OgaConfig>(handle),
            cString(arena, provider),
            cString(arena, hardwareDeviceType)));
      });

  @override
  void configSetDecoderProviderOptionsHardwareDeviceId(
          GenAiPtr handle, String provider, int hardwareDeviceId) =>
      withArena((arena) {
        check(OgaConfigSetDecoderProviderOptionsHardwareDeviceId(
            pointer<OgaConfig>(handle),
            cString(arena, provider),
            hardwareDeviceId));
      });

  @override
  void configSetDecoderProviderOptionsHardwareVendorId(
          GenAiPtr handle, String provider, int hardwareVendorId) =>
      withArena((arena) {
        check(OgaConfigSetDecoderProviderOptionsHardwareVendorId(
            pointer<OgaConfig>(handle),
            cString(arena, provider),
            hardwareVendorId));
      });

  @override
  void configClearDecoderProviderOptionsHardwareDeviceType(
          GenAiPtr handle, String provider) =>
      withArena((arena) {
        check(OgaConfigClearDecoderProviderOptionsHardwareDeviceType(
            pointer<OgaConfig>(handle), cString(arena, provider)));
      });

  @override
  void configClearDecoderProviderOptionsHardwareDeviceId(
          GenAiPtr handle, String provider) =>
      withArena((arena) {
        check(OgaConfigClearDecoderProviderOptionsHardwareDeviceId(
            pointer<OgaConfig>(handle), cString(arena, provider)));
      });

  @override
  void configClearDecoderProviderOptionsHardwareVendorId(
          GenAiPtr handle, String provider) =>
      withArena((arena) {
        check(OgaConfigClearDecoderProviderOptionsHardwareVendorId(
            pointer<OgaConfig>(handle), cString(arena, provider)));
      });

  @override
  void configOverlay(GenAiPtr handle, String json) => withArena((arena) {
        check(
            OgaConfigOverlay(pointer<OgaConfig>(handle), cString(arena, json)));
      });

  @override
  GenAiPtr createModelFromConfig(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaModel>>();
        check(OgaCreateModelFromConfig(pointer<OgaConfig>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createTokenizerFromConfig(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaTokenizer>>();
        check(OgaCreateTokenizerFromConfig(pointer<OgaConfig>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyNonGenerativeSession(GenAiPtr handle) =>
      OgaDestroyNonGenerativeSession(pointer<OgaNonGenerativeSession>(handle));

  @override
  String nonGenerativeSessionRunJson(
          GenAiPtr handle, String request, int requestLength) =>
      withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaNonGenerativeSessionRunJson(
            pointer<OgaNonGenerativeSession>(handle),
            cString(arena, request),
            requestLength,
            out));
        return borrowedCString(out.value);
      });

  @override
  void destroyNamedTensors(GenAiPtr handle) =>
      OgaDestroyNamedTensors(pointer<OgaNamedTensors>(handle));

  @override
  GenAiPtr createNamedTensors() => withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaCreateNamedTensors(out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr namedTensorsGet(GenAiPtr handle, String name) => withArena((arena) {
        final out = arena<Pointer<OgaTensor>>();
        check(OgaNamedTensorsGet(
            pointer<OgaNamedTensors>(handle), cString(arena, name), out));
        return handleOf(out.value);
      });

  @override
  void namedTensorsSet(GenAiPtr handle, String name, GenAiPtr tensor) =>
      withArena((arena) {
        check(OgaNamedTensorsSet(pointer<OgaNamedTensors>(handle),
            cString(arena, name), pointer<OgaTensor>(tensor)));
      });

  @override
  void namedTensorsDelete(GenAiPtr handle, String name) => withArena((arena) {
        check(OgaNamedTensorsDelete(
            pointer<OgaNamedTensors>(handle), cString(arena, name)));
      });

  @override
  int namedTensorsCount(GenAiPtr handle) => withArena((arena) {
        final out = arena<Size>();
        check(OgaNamedTensorsCount(pointer<OgaNamedTensors>(handle), out));
        return out.value;
      });

  @override
  GenAiPtr namedTensorsGetNames(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaStringArray>>();
        check(OgaNamedTensorsGetNames(pointer<OgaNamedTensors>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroySequences(GenAiPtr handle) =>
      OgaDestroySequences(pointer<OgaSequences>(handle));

  @override
  GenAiPtr createSequences() => withArena((arena) {
        final out = arena<Pointer<OgaSequences>>();
        check(OgaCreateSequences(out));
        return handleOf(out.value);
      });

  @override
  int sequencesCount(GenAiPtr handle) => withArena((arena) {
        return OgaSequencesCount(pointer<OgaSequences>(handle));
      });

  @override
  void appendTokenSequence(GenAiPtr handle, List<int> tokenPtr) =>
      withArena((arena) {
        final tokenPtrNative = arena<Int32>(tokenPtr.length);
        for (var i = 0; i < tokenPtr.length; i++) {
          tokenPtrNative[i] = tokenPtr[i];
        }
        check(OgaAppendTokenSequence(
            tokenPtrNative, tokenPtr.length, pointer<OgaSequences>(handle)));
      });

  @override
  void appendTokenToSequence(GenAiPtr handle, int token, int sequenceIndex) =>
      withArena((arena) {
        check(OgaAppendTokenToSequence(
            token, pointer<OgaSequences>(handle), sequenceIndex));
      });

  @override
  int sequencesGetSequenceCount(GenAiPtr handle, int sequenceIndex) =>
      withArena((arena) {
        return OgaSequencesGetSequenceCount(
            pointer<OgaSequences>(handle), sequenceIndex);
      });

  @override
  List<int> sequencesGetSequenceData(GenAiPtr handle, int sequenceIndex) =>
      withArena((arena) {
        final length = OgaSequencesGetSequenceCount(
            pointer<OgaSequences>(handle), sequenceIndex);
        final data = OgaSequencesGetSequenceData(
            pointer<OgaSequences>(handle), sequenceIndex);
        return List<int>.generate(length, (i) => data[i]);
      });

  @override
  void destroyImages(GenAiPtr handle) =>
      OgaDestroyImages(pointer<OgaImages>(handle));

  @override
  GenAiPtr loadImage(String imagePath) => withArena((arena) {
        final out = arena<Pointer<OgaImages>>();
        check(OgaLoadImage(cString(arena, imagePath), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr loadImagesFromBuffers(List<Uint8List> imageData) =>
      withArena((arena) {
        final imageDataData = arena<Pointer<Void>>(imageData.length);
        final imageDataSizes = arena<Size>(imageData.length);
        for (var i = 0; i < imageData.length; i++) {
          final bytes = arena<Uint8>(imageData[i].length);
          for (var b = 0; b < imageData[i].length; b++) {
            bytes[b] = imageData[i][b];
          }
          imageDataData[i] = bytes.cast();
          imageDataSizes[i] = imageData[i].length;
        }
        final out = arena<Pointer<OgaImages>>();
        check(OgaLoadImagesFromBuffers(
            imageDataData, imageDataSizes, imageData.length, out));
        return handleOf(out.value);
      });

  @override
  void destroyStringArray(GenAiPtr handle) =>
      OgaDestroyStringArray(pointer<OgaStringArray>(handle));

  @override
  GenAiPtr loadImages(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaImages>>();
        check(OgaLoadImages(pointer<OgaStringArray>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr loadAudios(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaAudios>>();
        check(OgaLoadAudios(pointer<OgaStringArray>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createStringArray() => withArena((arena) {
        final out = arena<Pointer<OgaStringArray>>();
        check(OgaCreateStringArray(out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createStringArrayFromStrings(List<String> strs) =>
      withArena((arena) {
        final strsNative = arena<Pointer<Char>>(strs.length);
        for (var i = 0; i < strs.length; i++) {
          strsNative[i] = cString(arena, strs[i]);
        }
        final out = arena<Pointer<OgaStringArray>>();
        check(OgaCreateStringArrayFromStrings(strsNative, strs.length, out));
        return handleOf(out.value);
      });

  @override
  void stringArrayAddString(GenAiPtr handle, String str) => withArena((arena) {
        check(OgaStringArrayAddString(
            pointer<OgaStringArray>(handle), cString(arena, str)));
      });

  @override
  int stringArrayGetCount(GenAiPtr handle) => withArena((arena) {
        final out = arena<Size>();
        check(OgaStringArrayGetCount(pointer<OgaStringArray>(handle), out));
        return out.value;
      });

  @override
  String stringArrayGetString(GenAiPtr handle, int index) => withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaStringArrayGetString(
            pointer<OgaStringArray>(handle), index, out));
        return borrowedCString(out.value);
      });

  @override
  void destroyAudios(GenAiPtr handle) =>
      OgaDestroyAudios(pointer<OgaAudios>(handle));

  @override
  GenAiPtr loadAudio(String audioPath) => withArena((arena) {
        final out = arena<Pointer<OgaAudios>>();
        check(OgaLoadAudio(cString(arena, audioPath), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr loadAudiosFromBuffers(List<Uint8List> audioData) =>
      withArena((arena) {
        final audioDataData = arena<Pointer<Void>>(audioData.length);
        final audioDataSizes = arena<Size>(audioData.length);
        for (var i = 0; i < audioData.length; i++) {
          final bytes = arena<Uint8>(audioData[i].length);
          for (var b = 0; b < audioData[i].length; b++) {
            bytes[b] = audioData[i][b];
          }
          audioDataData[i] = bytes.cast();
          audioDataSizes[i] = audioData[i].length;
        }
        final out = arena<Pointer<OgaAudios>>();
        check(OgaLoadAudiosFromBuffers(
            audioDataData, audioDataSizes, audioData.length, out));
        return handleOf(out.value);
      });

  @override
  void destroyRuntimeSettings(GenAiPtr handle) =>
      OgaDestroyRuntimeSettings(pointer<OgaRuntimeSettings>(handle));

  @override
  GenAiPtr createRuntimeSettings() => withArena((arena) {
        final out = arena<Pointer<OgaRuntimeSettings>>();
        check(OgaCreateRuntimeSettings(out));
        return handleOf(out.value);
      });

  @override
  void runtimeSettingsSetHandle(
          GenAiPtr handle, String handleName, GenAiPtr value) =>
      withArena((arena) {
        check(OgaRuntimeSettingsSetHandle(pointer<OgaRuntimeSettings>(handle),
            cString(arena, handleName), pointer<Void>(value)));
      });

  @override
  GenAiPtr createModelWithRuntimeSettings(GenAiPtr handle, String configPath) =>
      withArena((arena) {
        final out = arena<Pointer<OgaModel>>();
        check(OgaCreateModelWithRuntimeSettings(cString(arena, configPath),
            pointer<OgaRuntimeSettings>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyModel(GenAiPtr handle) =>
      OgaDestroyModel(pointer<OgaModel>(handle));

  @override
  GenAiPtr createModel(String configPath) => withArena((arena) {
        final out = arena<Pointer<OgaModel>>();
        check(OgaCreateModel(cString(arena, configPath), out));
        return handleOf(out.value);
      });

  @override
  String modelGetType(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaModelGetType(pointer<OgaModel>(handle), out));
        return takeCString(out.value);
      });

  @override
  String modelGetDeviceType(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaModelGetDeviceType(pointer<OgaModel>(handle), out));
        return takeCString(out.value);
      });

  @override
  GenAiPtr createGeneratorParams(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaGeneratorParams>>();
        check(OgaCreateGeneratorParams(pointer<OgaModel>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createGenerator(GenAiPtr handle, GenAiPtr params) =>
      withArena((arena) {
        final out = arena<Pointer<OgaGenerator>>();
        check(OgaCreateGenerator(pointer<OgaModel>(handle),
            pointer<OgaGeneratorParams>(params), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createMtpGenerator(
          GenAiPtr handle, GenAiPtr mtpModel, GenAiPtr params) =>
      withArena((arena) {
        final out = arena<Pointer<OgaMtpGenerator>>();
        check(OgaCreateMtpGenerator(
            pointer<OgaModel>(handle),
            pointer<OgaModel>(mtpModel),
            pointer<OgaGeneratorParams>(params),
            out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createTokenizer(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaTokenizer>>();
        check(OgaCreateTokenizer(pointer<OgaModel>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createMultiModalProcessor(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaMultiModalProcessor>>();
        check(OgaCreateMultiModalProcessor(pointer<OgaModel>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createAdapters(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaAdapters>>();
        check(OgaCreateAdapters(pointer<OgaModel>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createEngine(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaEngine>>();
        check(OgaCreateEngine(pointer<OgaModel>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createStreamingProcessor(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaStreamingProcessor>>();
        check(OgaCreateStreamingProcessor(pointer<OgaModel>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyGeneratorParams(GenAiPtr handle) =>
      OgaDestroyGeneratorParams(pointer<OgaGeneratorParams>(handle));

  @override
  void generatorParamsSetSearchNumber(
          GenAiPtr handle, String name, double value) =>
      withArena((arena) {
        check(OgaGeneratorParamsSetSearchNumber(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), value));
      });

  @override
  void generatorParamsSetSearchBool(GenAiPtr handle, String name, bool value) =>
      withArena((arena) {
        check(OgaGeneratorParamsSetSearchBool(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), value));
      });

  @override
  void generatorParamsSetGuidance(
          GenAiPtr handle, String type, String data, bool enableFfTokens) =>
      withArena((arena) {
        check(OgaGeneratorParamsSetGuidance(pointer<OgaGeneratorParams>(handle),
            cString(arena, type), cString(arena, data), enableFfTokens));
      });

  @override
  double generatorParamsGetSearchNumber(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Double>();
        check(OgaGeneratorParamsGetSearchNumber(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  bool generatorParamsGetSearchBool(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Bool>();
        check(OgaGeneratorParamsGetSearchBool(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  void generatorParamsSetSpeculativeNumber(
          GenAiPtr handle, String name, double value) =>
      withArena((arena) {
        check(OgaGeneratorParamsSetSpeculativeNumber(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), value));
      });

  @override
  double generatorParamsGetSpeculativeNumber(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Double>();
        check(OgaGeneratorParamsGetSpeculativeNumber(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  void generatorParamsSetSpeculativeBool(
          GenAiPtr handle, String name, bool value) =>
      withArena((arena) {
        check(OgaGeneratorParamsSetSpeculativeBool(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), value));
      });

  @override
  bool generatorParamsGetSpeculativeBool(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Bool>();
        check(OgaGeneratorParamsGetSpeculativeBool(
            pointer<OgaGeneratorParams>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  void destroyMtpGenerator(GenAiPtr handle) =>
      OgaDestroyMtpGenerator(pointer<OgaMtpGenerator>(handle));

  @override
  void mtpGeneratorAppendTokens(GenAiPtr handle, List<int> inputIds) =>
      withArena((arena) {
        final inputIdsNative = arena<Int32>(inputIds.length);
        for (var i = 0; i < inputIds.length; i++) {
          inputIdsNative[i] = inputIds[i];
        }
        check(OgaMtpGenerator_AppendTokens(
            pointer<OgaMtpGenerator>(handle), inputIdsNative, inputIds.length));
      });

  @override
  void mtpGeneratorGenerateNextToken(GenAiPtr handle) => withArena((arena) {
        check(OgaMtpGenerator_GenerateNextToken(
            pointer<OgaMtpGenerator>(handle)));
      });

  @override
  void mtpGeneratorReset(GenAiPtr handle) => withArena((arena) {
        check(OgaMtpGenerator_Reset(pointer<OgaMtpGenerator>(handle)));
      });

  @override
  bool mtpGeneratorIsDone(GenAiPtr handle) => withArena((arena) {
        return OgaMtpGenerator_IsDone(pointer<OgaMtpGenerator>(handle));
      });

  @override
  int mtpGeneratorGetSequenceCount(GenAiPtr handle) => withArena((arena) {
        return OgaMtpGenerator_GetSequenceCount(
            pointer<OgaMtpGenerator>(handle));
      });

  @override
  List<int> mtpGeneratorGetSequenceData(GenAiPtr handle) => withArena((arena) {
        final length =
            OgaMtpGenerator_GetSequenceCount(pointer<OgaMtpGenerator>(handle));
        final data =
            OgaMtpGenerator_GetSequenceData(pointer<OgaMtpGenerator>(handle));
        return List<int>.generate(length, (i) => data[i]);
      });

  @override
  int mtpGeneratorGetForwardCount(GenAiPtr handle) => withArena((arena) {
        return OgaMtpGenerator_GetForwardCount(
            pointer<OgaMtpGenerator>(handle));
      });

  @override
  int mtpGeneratorGetAcceptCount(GenAiPtr handle) => withArena((arena) {
        return OgaMtpGenerator_GetAcceptCount(pointer<OgaMtpGenerator>(handle));
      });

  @override
  int mtpGeneratorGetTrialCount(GenAiPtr handle) => withArena((arena) {
        return OgaMtpGenerator_GetTrialCount(pointer<OgaMtpGenerator>(handle));
      });

  @override
  GenAiPtr mtpGeneratorGetSpeculativeStats(GenAiPtr handle) =>
      withArena((arena) {
        final out = arena<Pointer<OgaSpeculativeStats>>();
        check(OgaMtpGenerator_GetSpeculativeStats(
            pointer<OgaMtpGenerator>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroySpeculativeStats(GenAiPtr handle) =>
      OgaDestroySpeculativeStats(pointer<OgaSpeculativeStats>(handle));

  @override
  int speculativeStatsGetCount(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Uint64>();
        check(OgaSpeculativeStatsGetCount(
            pointer<OgaSpeculativeStats>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  int speculativeStatsGetAcceptanceLengthCount(
          GenAiPtr handle, int acceptedLength) =>
      withArena((arena) {
        final out = arena<Uint64>();
        check(OgaSpeculativeStatsGetAcceptanceLengthCount(
            pointer<OgaSpeculativeStats>(handle), acceptedLength, out));
        return out.value;
      });

  @override
  int speculativeStatsGetAcceptanceLengthHistogramSize(GenAiPtr handle) =>
      withArena((arena) {
        final out = arena<Size>();
        check(OgaSpeculativeStatsGetAcceptanceLengthHistogramSize(
            pointer<OgaSpeculativeStats>(handle), out));
        return out.value;
      });

  @override
  double speculativeStatsGetNumber(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Double>();
        check(OgaSpeculativeStatsGetNumber(
            pointer<OgaSpeculativeStats>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  bool speculativeStatsGetBool(GenAiPtr handle, String name) =>
      withArena((arena) {
        final out = arena<Bool>();
        check(OgaSpeculativeStatsGetBool(
            pointer<OgaSpeculativeStats>(handle), cString(arena, name), out));
        return out.value;
      });

  @override
  void destroyTokenizer(GenAiPtr handle) =>
      OgaDestroyTokenizer(pointer<OgaTokenizer>(handle));

  @override
  GenAiPtr createTokenizerFromPath(String configPath) => withArena((arena) {
        final out = arena<Pointer<OgaTokenizer>>();
        check(OgaCreateTokenizerFromPath(cString(arena, configPath), out));
        return handleOf(out.value);
      });

  @override
  void updateTokenizerOptions(GenAiPtr handle, Map<String, String> options) =>
      withArena((arena) {
        final keys = arena<Pointer<Char>>(options.length);
        final values = arena<Pointer<Char>>(options.length);
        var n = 0;
        for (final entry in options.entries) {
          keys[n] = cString(arena, entry.key);
          values[n] = cString(arena, entry.value);
          n++;
        }
        check(OgaUpdateTokenizerOptions(
            pointer<OgaTokenizer>(handle), keys, values, options.length));
      });

  @override
  int tokenizerGetBosTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerGetBosTokenId(pointer<OgaTokenizer>(handle), out));
        return out.value;
      });

  @override
  List<int> tokenizerGetEosTokenIds(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<Int32>>();
        final count = arena<Size>();
        check(OgaTokenizerGetEosTokenIds(
            pointer<OgaTokenizer>(handle), out, count));
        final data = out.value;
        return List<int>.generate(count.value, (i) => data[i]);
      });

  @override
  int tokenizerGetPadTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerGetPadTokenId(pointer<OgaTokenizer>(handle), out));
        return out.value;
      });

  @override
  int tokenizerGetBotTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerGetBotTokenId(pointer<OgaTokenizer>(handle), out));
        return out.value;
      });

  @override
  int tokenizerGetEotTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerGetEotTokenId(pointer<OgaTokenizer>(handle), out));
        return out.value;
      });

  @override
  int tokenizerGetBorTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerGetBorTokenId(pointer<OgaTokenizer>(handle), out));
        return out.value;
      });

  @override
  int tokenizerGetEorTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerGetEorTokenId(pointer<OgaTokenizer>(handle), out));
        return out.value;
      });

  @override
  void tokenizerEncode(GenAiPtr handle, String str, GenAiPtr sequences) =>
      withArena((arena) {
        check(OgaTokenizerEncode(pointer<OgaTokenizer>(handle),
            cString(arena, str), pointer<OgaSequences>(sequences)));
      });

  @override
  GenAiPtr tokenizerEncodeBatch(GenAiPtr handle, List<String> strings) =>
      withArena((arena) {
        final stringsNative = arena<Pointer<Char>>(strings.length);
        for (var i = 0; i < strings.length; i++) {
          stringsNative[i] = cString(arena, strings[i]);
        }
        final out = arena<Pointer<OgaTensor>>();
        check(OgaTokenizerEncodeBatch(
            pointer<OgaTokenizer>(handle), stringsNative, strings.length, out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr tokenizerDecodeBatch(GenAiPtr handle, GenAiPtr tensor) =>
      withArena((arena) {
        final out = arena<Pointer<OgaStringArray>>();
        check(OgaTokenizerDecodeBatch(
            pointer<OgaTokenizer>(handle), pointer<OgaTensor>(tensor), out));
        return handleOf(out.value);
      });

  @override
  int tokenizerToTokenId(GenAiPtr handle, String str) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaTokenizerToTokenId(
            pointer<OgaTokenizer>(handle), cString(arena, str), out));
        return out.value;
      });

  @override
  String tokenizerDecode(GenAiPtr handle, List<int> tokens) =>
      withArena((arena) {
        final tokensNative = arena<Int32>(tokens.length);
        for (var i = 0; i < tokens.length; i++) {
          tokensNative[i] = tokens[i];
        }
        final out = arena<Pointer<Char>>();
        check(OgaTokenizerDecode(
            pointer<OgaTokenizer>(handle), tokensNative, tokens.length, out));
        return takeCString(out.value);
      });

  @override
  String tokenizerApplyChatTemplate(GenAiPtr handle, String templateStr,
          String messages, String tools, bool addGenerationPrompt) =>
      withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaTokenizerApplyChatTemplate(
            pointer<OgaTokenizer>(handle),
            cString(arena, templateStr),
            cString(arena, messages),
            cString(arena, tools),
            addGenerationPrompt,
            out));
        return takeCString(out.value);
      });

  @override
  GenAiPtr createTokenizerStream(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaTokenizerStream>>();
        check(OgaCreateTokenizerStream(pointer<OgaTokenizer>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyMultiModalProcessor(GenAiPtr handle) =>
      OgaDestroyMultiModalProcessor(pointer<OgaMultiModalProcessor>(handle));

  @override
  GenAiPtr processorProcessImages(
          GenAiPtr handle, String prompt, GenAiPtr images) =>
      withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaProcessorProcessImages(pointer<OgaMultiModalProcessor>(handle),
            cString(arena, prompt), pointer<OgaImages>(images), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr processorProcessImagesAndPrompts(
          GenAiPtr handle, GenAiPtr prompts, GenAiPtr images) =>
      withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaProcessorProcessImagesAndPrompts(
            pointer<OgaMultiModalProcessor>(handle),
            pointer<OgaStringArray>(prompts),
            pointer<OgaImages>(images),
            out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr processorProcessAudios(
          GenAiPtr handle, String prompt, GenAiPtr audios) =>
      withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaProcessorProcessAudios(pointer<OgaMultiModalProcessor>(handle),
            cString(arena, prompt), pointer<OgaAudios>(audios), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr processorProcessAudiosAndPrompts(
          GenAiPtr handle, GenAiPtr prompts, GenAiPtr audios) =>
      withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaProcessorProcessAudiosAndPrompts(
            pointer<OgaMultiModalProcessor>(handle),
            pointer<OgaStringArray>(prompts),
            pointer<OgaAudios>(audios),
            out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr processorProcessImagesAndAudios(
          GenAiPtr handle, String prompt, GenAiPtr images, GenAiPtr audios) =>
      withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaProcessorProcessImagesAndAudios(
            pointer<OgaMultiModalProcessor>(handle),
            cString(arena, prompt),
            pointer<OgaImages>(images),
            pointer<OgaAudios>(audios),
            out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr processorProcessImagesAndAudiosAndPrompts(GenAiPtr handle,
          GenAiPtr prompts, GenAiPtr images, GenAiPtr audios) =>
      withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaProcessorProcessImagesAndAudiosAndPrompts(
            pointer<OgaMultiModalProcessor>(handle),
            pointer<OgaStringArray>(prompts),
            pointer<OgaImages>(images),
            pointer<OgaAudios>(audios),
            out));
        return handleOf(out.value);
      });

  @override
  String processorDecode(GenAiPtr handle, List<int> tokens) =>
      withArena((arena) {
        final tokensNative = arena<Int32>(tokens.length);
        for (var i = 0; i < tokens.length; i++) {
          tokensNative[i] = tokens[i];
        }
        final out = arena<Pointer<Char>>();
        check(OgaProcessorDecode(pointer<OgaMultiModalProcessor>(handle),
            tokensNative, tokens.length, out));
        return borrowedCString(out.value);
      });

  @override
  GenAiPtr createTokenizerStreamFromProcessor(GenAiPtr handle) =>
      withArena((arena) {
        final out = arena<Pointer<OgaTokenizerStream>>();
        check(OgaCreateTokenizerStreamFromProcessor(
            pointer<OgaMultiModalProcessor>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyTokenizerStream(GenAiPtr handle) =>
      OgaDestroyTokenizerStream(pointer<OgaTokenizerStream>(handle));

  @override
  String tokenizerStreamDecode(GenAiPtr handle, int token) =>
      withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaTokenizerStreamDecode(
            pointer<OgaTokenizerStream>(handle), token, out));
        return borrowedCString(out.value);
      });

  @override
  void tokenizerStreamReset(GenAiPtr handle) => withArena((arena) {
        check(OgaTokenizerStreamReset(pointer<OgaTokenizerStream>(handle)));
      });

  @override
  void destroyTensor(GenAiPtr handle) =>
      OgaDestroyTensor(pointer<OgaTensor>(handle));

  @override
  GenAiPtr createTensorFromBuffer(
          GenAiPtr data, List<int> shapeDims, int elementType) =>
      withArena((arena) {
        final shapeDimsNative = arena<Int64>(shapeDims.length);
        for (var i = 0; i < shapeDims.length; i++) {
          shapeDimsNative[i] = shapeDims[i];
        }
        final out = arena<Pointer<OgaTensor>>();
        check(OgaCreateTensorFromBuffer(pointer<Void>(data), shapeDimsNative,
            shapeDims.length, OgaElementType.fromValue(elementType), out));
        return handleOf(out.value);
      });

  @override
  int tensorGetType(GenAiPtr handle) => withArena((arena) {
        final out = arena<UnsignedInt>();
        check(OgaTensorGetType(pointer<OgaTensor>(handle), out));
        return out.value;
      });

  @override
  int tensorGetShapeRank(GenAiPtr handle) => withArena((arena) {
        final out = arena<Size>();
        check(OgaTensorGetShapeRank(pointer<OgaTensor>(handle), out));
        return out.value;
      });

  @override
  void tensorGetShape(GenAiPtr handle, List<int> shapeDims) =>
      withArena((arena) {
        final shapeDimsNative = arena<Int64>(shapeDims.length);
        for (var i = 0; i < shapeDims.length; i++) {
          shapeDimsNative[i] = shapeDims[i];
        }
        check(OgaTensorGetShape(
            pointer<OgaTensor>(handle), shapeDimsNative, shapeDims.length));
      });

  @override
  GenAiPtr tensorGetData(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<Void>>();
        check(OgaTensorGetData(pointer<OgaTensor>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyAdapters(GenAiPtr handle) =>
      OgaDestroyAdapters(pointer<OgaAdapters>(handle));

  @override
  void loadAdapter(
          GenAiPtr handle, String adapterFilePath, String adapterName) =>
      withArena((arena) {
        check(OgaLoadAdapter(pointer<OgaAdapters>(handle),
            cString(arena, adapterFilePath), cString(arena, adapterName)));
      });

  @override
  void unloadAdapter(GenAiPtr handle, String adapterName) => withArena((arena) {
        check(OgaUnloadAdapter(
            pointer<OgaAdapters>(handle), cString(arena, adapterName)));
      });

  @override
  void destroyEngine(GenAiPtr handle) =>
      OgaDestroyEngine(pointer<OgaEngine>(handle));

  @override
  GenAiPtr engineGetCapabilities(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaEngineCapabilities>>();
        check(OgaEngineGetCapabilities(pointer<OgaEngine>(handle), out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr createEngineEventBuffer(GenAiPtr handle, int capacity) =>
      withArena((arena) {
        final out = arena<Pointer<OgaEngineEventBuffer>>();
        check(OgaCreateEngineEventBuffer(
            pointer<OgaEngine>(handle), capacity, out));
        return handleOf(out.value);
      });

  @override
  void engineRun(GenAiPtr handle, GenAiPtr buffer) => withArena((arena) {
        check(OgaEngineRun(
            pointer<OgaEngine>(handle), pointer<OgaEngineEventBuffer>(buffer)));
      });

  @override
  bool engineHasPendingRequests(GenAiPtr handle) => withArena((arena) {
        final out = arena<Bool>();
        check(OgaEngineHasPendingRequests(pointer<OgaEngine>(handle), out));
        return out.value;
      });

  @override
  GenAiPtr engineCreateRequest(GenAiPtr handle, GenAiPtr options) =>
      withArena((arena) {
        final out = arena<Pointer<OgaRequest>>();
        check(OgaEngineCreateRequest(pointer<OgaEngine>(handle),
            pointer<OgaRequestOptions>(options), out));
        return handleOf(out.value);
      });

  @override
  int engineMaxDraftTokensPerProposal(GenAiPtr handle) => withArena((arena) {
        final out = arena<Size>();
        check(OgaEngineMaxDraftTokensPerProposal(
            pointer<OgaEngine>(handle), out));
        return out.value;
      });

  @override
  GenAiPtr engineGetSpeculativeStats(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaSpeculativeStats>>();
        check(OgaEngineGetSpeculativeStats(pointer<OgaEngine>(handle), out));
        return handleOf(out.value);
      });

  @override
  void destroyEngineCapabilities(GenAiPtr handle) =>
      OgaDestroyEngineCapabilities(pointer<OgaEngineCapabilities>(handle));

  @override
  int engineCapabilitiesGetConfiguredMaxBatchSize(GenAiPtr handle) =>
      withArena((arena) {
        return OgaEngineCapabilitiesGetConfiguredMaxBatchSize(
            pointer<OgaEngineCapabilities>(handle));
      });

  @override
  int engineCapabilitiesGetMaxScheduledTokens(GenAiPtr handle) =>
      withArena((arena) {
        return OgaEngineCapabilitiesGetMaxScheduledTokens(
            pointer<OgaEngineCapabilities>(handle));
      });

  @override
  int engineCapabilitiesGetMaxRequestLength(GenAiPtr handle) =>
      withArena((arena) {
        return OgaEngineCapabilitiesGetMaxRequestLength(
            pointer<OgaEngineCapabilities>(handle));
      });

  @override
  void destroyEngineEventBuffer(GenAiPtr handle) =>
      OgaDestroyEngineEventBuffer(pointer<OgaEngineEventBuffer>(handle));

  @override
  int engineEventBufferGetCount(GenAiPtr handle) => withArena((arena) {
        return OgaEngineEventBufferGetCount(
            pointer<OgaEngineEventBuffer>(handle));
      });

  @override
  GenAiPtr engineEventBufferGet(GenAiPtr handle, int index) =>
      withArena((arena) {
        return handleOf(OgaEngineEventBufferGet(
            pointer<OgaEngineEventBuffer>(handle), index));
      });

  @override
  int engineEventGetFlags(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint32>();
        check(OgaEngineEventGetFlags(pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  GenAiPtr engineEventGetRequest(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaRequest>>();
        check(OgaEngineEventGetRequest(pointer<OgaEngineEvent>(handle), out));
        return handleOf(out.value);
      });

  @override
  int engineEventGetTurnId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint64>();
        check(OgaEngineEventGetTurnId(pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  int engineEventGetToken(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaEngineEventGetToken(pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  int engineEventGetTerminalTokenId(GenAiPtr handle) => withArena((arena) {
        final out = arena<Int32>();
        check(OgaEngineEventGetTerminalTokenId(
            pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  int engineEventGetFinishReason(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint32>();
        check(OgaEngineEventGetFinishReason(
            pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  int engineEventGetMatchedStopStringIndex(GenAiPtr handle) =>
      withArena((arena) {
        final out = arena<Int32>();
        check(OgaEngineEventGetMatchedStopStringIndex(
            pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  int engineEventGetErrorCode(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint32>();
        check(OgaEngineEventGetErrorCode(pointer<OgaEngineEvent>(handle), out));
        return out.value;
      });

  @override
  GenAiPtr engineEventGetUsage(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaTurnUsage>>();
        check(OgaEngineEventGetUsage(pointer<OgaEngineEvent>(handle), out));
        return handleOf(out.value);
      });

  @override
  int turnUsageGetPromptTokens(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint64>();
        check(OgaTurnUsageGetPromptTokens(pointer<OgaTurnUsage>(handle), out));
        return out.value;
      });

  @override
  int turnUsageGetGeneratedTokens(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint64>();
        check(
            OgaTurnUsageGetGeneratedTokens(pointer<OgaTurnUsage>(handle), out));
        return out.value;
      });

  @override
  int turnUsageGetCachedPromptTokens(GenAiPtr handle) => withArena((arena) {
        final out = arena<Uint64>();
        check(OgaTurnUsageGetCachedPromptTokens(
            pointer<OgaTurnUsage>(handle), out));
        return out.value;
      });

  @override
  void destroyRequestOptions(GenAiPtr handle) =>
      OgaDestroyRequestOptions(pointer<OgaRequestOptions>(handle));

  @override
  GenAiPtr createRequestOptions() => withArena((arena) {
        final out = arena<Pointer<OgaRequestOptions>>();
        check(OgaCreateRequestOptions(out));
        return handleOf(out.value);
      });

  @override
  void requestOptionsSetMaxSessionTokens(
          GenAiPtr handle, int maxSessionTokens) =>
      withArena((arena) {
        check(OgaRequestOptionsSetMaxSessionTokens(
            pointer<OgaRequestOptions>(handle), maxSessionTokens));
      });

  @override
  void destroyRequest(GenAiPtr handle) =>
      OgaDestroyRequest(pointer<OgaRequest>(handle));

  @override
  GenAiPtr requestCreateTurnOptions(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaTurnOptions>>();
        check(OgaRequestCreateTurnOptions(pointer<OgaRequest>(handle), out));
        return handleOf(out.value);
      });

  @override
  int requestBeginTurn(
          GenAiPtr handle, GenAiPtr turnOptions, List<int> inputIds) =>
      withArena((arena) {
        final inputIdsNative = arena<Int32>(inputIds.length);
        for (var i = 0; i < inputIds.length; i++) {
          inputIdsNative[i] = inputIds[i];
        }
        final out = arena<Uint64>();
        check(OgaRequestBeginTurn(
            pointer<OgaRequest>(handle),
            pointer<OgaTurnOptions>(turnOptions),
            inputIdsNative,
            inputIds.length,
            out));
        return out.value;
      });

  @override
  int requestBeginTurnWithImages(GenAiPtr handle, GenAiPtr turnOptions,
          String formattedPrompt, GenAiPtr images) =>
      withArena((arena) {
        final out = arena<Uint64>();
        check(OgaRequestBeginTurnWithImages(
            pointer<OgaRequest>(handle),
            pointer<OgaTurnOptions>(turnOptions),
            cString(arena, formattedPrompt),
            pointer<OgaImages>(images),
            out));
        return out.value;
      });

  @override
  bool requestCancelTurn(GenAiPtr handle, int turnId) => withArena((arena) {
        final out = arena<Bool>();
        check(OgaRequestCancelTurn(pointer<OgaRequest>(handle), turnId, out));
        return out.value;
      });

  @override
  void requestRewindToStartOfTurn(GenAiPtr handle, int turnId) =>
      withArena((arena) {
        check(
            OgaRequestRewindToStartOfTurn(pointer<OgaRequest>(handle), turnId));
      });

  @override
  void requestClose(GenAiPtr handle) => withArena((arena) {
        check(OgaRequestClose(pointer<OgaRequest>(handle)));
      });

  @override
  void requestSetDraftTokens(GenAiPtr handle, GenAiPtr tokens) =>
      withArena((arena) {
        check(OgaRequestSetDraftTokens(
            pointer<OgaRequest>(handle), pointer<OgaSequences>(tokens)));
      });

  @override
  void destroyTurnOptions(GenAiPtr handle) =>
      OgaDestroyTurnOptions(pointer<OgaTurnOptions>(handle));

  @override
  void turnOptionsSetMaxGeneratedTokens(
          GenAiPtr handle, int maxGeneratedTokens) =>
      withArena((arena) {
        check(OgaTurnOptionsSetMaxGeneratedTokens(
            pointer<OgaTurnOptions>(handle), maxGeneratedTokens));
      });

  @override
  void turnOptionsSetMinGeneratedTokens(
          GenAiPtr handle, int minGeneratedTokens) =>
      withArena((arena) {
        check(OgaTurnOptionsSetMinGeneratedTokens(
            pointer<OgaTurnOptions>(handle), minGeneratedTokens));
      });

  @override
  void turnOptionsSetDoSample(GenAiPtr handle, bool doSample) =>
      withArena((arena) {
        check(OgaTurnOptionsSetDoSample(
            pointer<OgaTurnOptions>(handle), doSample));
      });

  @override
  void turnOptionsSetTemperature(GenAiPtr handle, double temperature) =>
      withArena((arena) {
        check(OgaTurnOptionsSetTemperature(
            pointer<OgaTurnOptions>(handle), temperature));
      });

  @override
  void turnOptionsSetTopP(GenAiPtr handle, double topP) => withArena((arena) {
        check(OgaTurnOptionsSetTopP(pointer<OgaTurnOptions>(handle), topP));
      });

  @override
  void turnOptionsSetTopK(GenAiPtr handle, int topK) => withArena((arena) {
        check(OgaTurnOptionsSetTopK(pointer<OgaTurnOptions>(handle), topK));
      });

  @override
  void turnOptionsSetRepetitionPenalty(
          GenAiPtr handle, double repetitionPenalty) =>
      withArena((arena) {
        check(OgaTurnOptionsSetRepetitionPenalty(
            pointer<OgaTurnOptions>(handle), repetitionPenalty));
      });

  @override
  void turnOptionsSetNoRepeatNgramSize(
          GenAiPtr handle, int noRepeatNgramSize) =>
      withArena((arena) {
        check(OgaTurnOptionsSetNoRepeatNgramSize(
            pointer<OgaTurnOptions>(handle), noRepeatNgramSize));
      });

  @override
  void turnOptionsSetSeed(GenAiPtr handle, int seed) => withArena((arena) {
        check(OgaTurnOptionsSetSeed(pointer<OgaTurnOptions>(handle), seed));
      });

  @override
  void turnOptionsClearSeed(GenAiPtr handle) => withArena((arena) {
        check(OgaTurnOptionsClearSeed(pointer<OgaTurnOptions>(handle)));
      });

  @override
  void turnOptionsSetStopStrings(GenAiPtr handle, GenAiPtr stopStrings) =>
      withArena((arena) {
        check(OgaTurnOptionsSetStopStrings(pointer<OgaTurnOptions>(handle),
            pointer<OgaStringArray>(stopStrings)));
      });

  @override
  void turnOptionsSetGuidance(
          GenAiPtr handle, String guidanceType, String guidanceData) =>
      withArena((arena) {
        check(OgaTurnOptionsSetGuidance(pointer<OgaTurnOptions>(handle),
            cString(arena, guidanceType), cString(arena, guidanceData)));
      });

  @override
  void turnOptionsClearGuidance(GenAiPtr handle) => withArena((arena) {
        check(OgaTurnOptionsClearGuidance(pointer<OgaTurnOptions>(handle)));
      });

  @override
  void turnOptionsReset(GenAiPtr handle) => withArena((arena) {
        check(OgaTurnOptionsReset(pointer<OgaTurnOptions>(handle)));
      });

  @override
  void turnOptionsSetDelimitedGuidance(GenAiPtr handle, int openingToken,
          int closingToken, String grammar) =>
      withArena((arena) {
        check(OgaTurnOptionsSetDelimitedGuidance(
            pointer<OgaTurnOptions>(handle),
            openingToken,
            closingToken,
            cString(arena, grammar)));
      });

  @override
  void destroyStreamingProcessor(GenAiPtr handle) =>
      OgaDestroyStreamingProcessor(pointer<OgaStreamingProcessor>(handle));

  @override
  GenAiPtr streamingProcessorProcess(GenAiPtr handle, List<double> audioData) =>
      withArena((arena) {
        final audioDataNative = arena<Float>(audioData.length);
        for (var i = 0; i < audioData.length; i++) {
          audioDataNative[i] = audioData[i];
        }
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaStreamingProcessorProcess(
            pointer<OgaStreamingProcessor>(handle),
            audioDataNative,
            audioData.length,
            out));
        return handleOf(out.value);
      });

  @override
  GenAiPtr streamingProcessorFlush(GenAiPtr handle) => withArena((arena) {
        final out = arena<Pointer<OgaNamedTensors>>();
        check(OgaStreamingProcessorFlush(
            pointer<OgaStreamingProcessor>(handle), out));
        return handleOf(out.value);
      });

  @override
  void streamingProcessorSetOption(GenAiPtr handle, String key, String value) =>
      withArena((arena) {
        check(OgaStreamingProcessorSetOption(
            pointer<OgaStreamingProcessor>(handle),
            cString(arena, key),
            cString(arena, value)));
      });

  @override
  String streamingProcessorGetOption(GenAiPtr handle, String key) =>
      withArena((arena) {
        final out = arena<Pointer<Char>>();
        check(OgaStreamingProcessorGetOption(
            pointer<OgaStreamingProcessor>(handle), cString(arena, key), out));
        return takeCString(out.value);
      });
}
