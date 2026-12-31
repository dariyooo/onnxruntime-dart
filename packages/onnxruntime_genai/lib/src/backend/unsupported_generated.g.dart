// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The backend for a platform GenAI has no build for.
///
/// Upstream publishes no WebAssembly library, so every call refuses rather
/// than pretending. The point is that the package still compiles into a web
/// application: an application that uses GenAI on native and something else on
/// the web should not fail to build because of an import.
///
/// It names nothing native, which is what lets it be the web half of the
/// conditional export in calls.dart.
library;

import 'dart:typed_data';

import 'interface.dart';
import 'types.dart';

/// Every GenAI call, refusing.
base mixin GeneratedUnsupportedCalls implements GenAiCalls {
  @override
  void shutdown() => throw const GenAiUnsupported('shutdown');

  @override
  void setTelemetryEnabled(bool enabled) =>
      throw const GenAiUnsupported('setTelemetryEnabled');

  @override
  void setLogBool(String name, bool value) =>
      throw const GenAiUnsupported('setLogBool');

  @override
  void setLogString(String name, String value) =>
      throw const GenAiUnsupported('setLogString');

  @override
  void setLogCallback(GenAiPtr callback) =>
      throw const GenAiUnsupported('setLogCallback');

  @override
  void destroyString(String value) =>
      throw const GenAiUnsupported('destroyString');

  @override
  void setCurrentGpuDeviceId(int deviceId) =>
      throw const GenAiUnsupported('setCurrentGpuDeviceId');

  @override
  int getCurrentGpuDeviceId() =>
      throw const GenAiUnsupported('getCurrentGpuDeviceId');

  @override
  void registerExecutionProviderLibrary(
          String registrationName, String libraryPath) =>
      throw const GenAiUnsupported('registerExecutionProviderLibrary');

  @override
  void unregisterExecutionProviderLibrary(String registrationName) =>
      throw const GenAiUnsupported('unregisterExecutionProviderLibrary');

  @override
  void destroyGenerator(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyGenerator');

  @override
  GenAiPtr createASRPostProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('createASRPostProcessor');

  @override
  bool generatorIsDone(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorIsDone');

  @override
  bool generatorIsSessionTerminated(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorIsSessionTerminated');

  @override
  void generatorSetModelInput(GenAiPtr handle, String name, GenAiPtr tensor) =>
      throw const GenAiUnsupported('generatorSetModelInput');

  @override
  void generatorSetInputs(GenAiPtr handle, GenAiPtr namedTensors) =>
      throw const GenAiUnsupported('generatorSetInputs');

  @override
  void generatorAppendTokenSequences(GenAiPtr handle, GenAiPtr pSequences) =>
      throw const GenAiUnsupported('generatorAppendTokenSequences');

  @override
  void generatorAppendTokens(GenAiPtr handle, List<int> inputIds) =>
      throw const GenAiUnsupported('generatorAppendTokens');

  @override
  int generatorTokenCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorTokenCount');

  @override
  void generatorGenerateNextToken(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorGenerateNextToken');

  @override
  List<int> generatorGetNextTokens(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorGetNextTokens');

  @override
  void generatorSetRuntimeOption(GenAiPtr handle, String key, String value) =>
      throw const GenAiUnsupported('generatorSetRuntimeOption');

  @override
  void generatorRewindTo(GenAiPtr handle, int newLength) =>
      throw const GenAiUnsupported('generatorRewindTo');

  @override
  void generatorSnapshotState(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorSnapshotState');

  @override
  void generatorSetHiddenStates(GenAiPtr handle, GenAiPtr hiddenStates) =>
      throw const GenAiUnsupported('generatorSetHiddenStates');

  @override
  GenAiPtr generatorGetInput(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('generatorGetInput');

  @override
  GenAiPtr generatorGetOutput(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('generatorGetOutput');

  @override
  GenAiPtr generatorGetLogits(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorGetLogits');

  @override
  void generatorSetLogits(GenAiPtr handle, GenAiPtr tensor) =>
      throw const GenAiUnsupported('generatorSetLogits');

  @override
  int generatorGetSequenceCount(GenAiPtr handle, int index) =>
      throw const GenAiUnsupported('generatorGetSequenceCount');

  @override
  List<int> generatorGetSequenceData(GenAiPtr handle, int index) =>
      throw const GenAiUnsupported('generatorGetSequenceData');

  @override
  GenAiPtr generatorGetSpeculativeStats(GenAiPtr handle) =>
      throw const GenAiUnsupported('generatorGetSpeculativeStats');

  @override
  void setActiveAdapter(
          GenAiPtr handle, GenAiPtr adapters, String adapterName) =>
      throw const GenAiUnsupported('setActiveAdapter');

  @override
  GenAiPtr aSRPostProcessorAsPostProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('aSRPostProcessorAsPostProcessor');

  @override
  int aSRPostProcessorGetResultCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('aSRPostProcessorGetResultCount');

  @override
  GenAiPtr aSRPostProcessorGetResult(GenAiPtr handle, int index) =>
      throw const GenAiUnsupported('aSRPostProcessorGetResult');

  @override
  void destroyPostProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyPostProcessor');

  @override
  void postProcessorProcessNext(GenAiPtr handle) =>
      throw const GenAiUnsupported('postProcessorProcessNext');

  @override
  void postProcessorFinalize(GenAiPtr handle) =>
      throw const GenAiUnsupported('postProcessorFinalize');

  @override
  void postProcessorReset(GenAiPtr handle) =>
      throw const GenAiUnsupported('postProcessorReset');

  @override
  String? aSRPostProcessorResultGetText(GenAiPtr handle) =>
      throw const GenAiUnsupported('aSRPostProcessorResultGetText');

  @override
  GenAiPtr aSRPostProcessorResultGetTimestampResult(GenAiPtr handle) =>
      throw const GenAiUnsupported('aSRPostProcessorResultGetTimestampResult');

  @override
  int aSRPostProcessorTimestampResultGetWordCount(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampResultGetWordCount');

  @override
  int aSRPostProcessorTimestampResultGetSegmentCount(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampResultGetSegmentCount');

  @override
  GenAiPtr aSRPostProcessorTimestampResultGetTimestampRecord(
          GenAiPtr handle, int kind, int index) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampResultGetTimestampRecord');

  @override
  String? aSRPostProcessorTimestampRecordGetText(GenAiPtr handle) =>
      throw const GenAiUnsupported('aSRPostProcessorTimestampRecordGetText');

  @override
  int aSRPostProcessorTimestampRecordGetStartFrame(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampRecordGetStartFrame');

  @override
  int aSRPostProcessorTimestampRecordGetStopFrame(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampRecordGetStopFrame');

  @override
  int aSRPostProcessorTimestampRecordGetStartTime(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampRecordGetStartTime');

  @override
  int aSRPostProcessorTimestampRecordGetStopTime(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'aSRPostProcessorTimestampRecordGetStopTime');

  @override
  void destroyConfig(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyConfig');

  @override
  GenAiPtr createNonGenerativeSession(GenAiPtr handle) =>
      throw const GenAiUnsupported('createNonGenerativeSession');

  @override
  GenAiPtr createConfig(String configPath) =>
      throw const GenAiUnsupported('createConfig');

  @override
  GenAiPtr createConfigFromBuffer(String configJson, int configJsonLength) =>
      throw const GenAiUnsupported('createConfigFromBuffer');

  @override
  void configAddExternalInitializerData(
          GenAiPtr handle, String filename, Uint8List data) =>
      throw const GenAiUnsupported('configAddExternalInitializerData');

  @override
  void configSetTokenizerData(GenAiPtr handle, String configJson,
          int configLength, String tokenizerJson, int tokenizerLength) =>
      throw const GenAiUnsupported('configSetTokenizerData');

  @override
  GenAiPtr createConfigFromPackageEp(String configPath, String ep) =>
      throw const GenAiUnsupported('createConfigFromPackageEp');

  @override
  void configClearProviders(GenAiPtr handle) =>
      throw const GenAiUnsupported('configClearProviders');

  @override
  void configAppendProvider(GenAiPtr handle, String provider) =>
      throw const GenAiUnsupported('configAppendProvider');

  @override
  void configSetProviderOption(
          GenAiPtr handle, String provider, String key, String value) =>
      throw const GenAiUnsupported('configSetProviderOption');

  @override
  void configAddModelData(
          GenAiPtr handle, String modelFilename, Uint8List modelData) =>
      throw const GenAiUnsupported('configAddModelData');

  @override
  void configRemoveModelData(GenAiPtr handle, String modelFilename) =>
      throw const GenAiUnsupported('configRemoveModelData');

  @override
  void configSetDecoderProviderOptionsHardwareDeviceType(
          GenAiPtr handle, String provider, String hardwareDeviceType) =>
      throw const GenAiUnsupported(
          'configSetDecoderProviderOptionsHardwareDeviceType');

  @override
  void configSetDecoderProviderOptionsHardwareDeviceId(
          GenAiPtr handle, String provider, int hardwareDeviceId) =>
      throw const GenAiUnsupported(
          'configSetDecoderProviderOptionsHardwareDeviceId');

  @override
  void configSetDecoderProviderOptionsHardwareVendorId(
          GenAiPtr handle, String provider, int hardwareVendorId) =>
      throw const GenAiUnsupported(
          'configSetDecoderProviderOptionsHardwareVendorId');

  @override
  void configClearDecoderProviderOptionsHardwareDeviceType(
          GenAiPtr handle, String provider) =>
      throw const GenAiUnsupported(
          'configClearDecoderProviderOptionsHardwareDeviceType');

  @override
  void configClearDecoderProviderOptionsHardwareDeviceId(
          GenAiPtr handle, String provider) =>
      throw const GenAiUnsupported(
          'configClearDecoderProviderOptionsHardwareDeviceId');

  @override
  void configClearDecoderProviderOptionsHardwareVendorId(
          GenAiPtr handle, String provider) =>
      throw const GenAiUnsupported(
          'configClearDecoderProviderOptionsHardwareVendorId');

  @override
  void configOverlay(GenAiPtr handle, String json) =>
      throw const GenAiUnsupported('configOverlay');

  @override
  GenAiPtr createModelFromConfig(GenAiPtr handle) =>
      throw const GenAiUnsupported('createModelFromConfig');

  @override
  GenAiPtr createTokenizerFromConfig(GenAiPtr handle) =>
      throw const GenAiUnsupported('createTokenizerFromConfig');

  @override
  void destroyNonGenerativeSession(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyNonGenerativeSession');

  @override
  String nonGenerativeSessionRunJson(
          GenAiPtr handle, String request, int requestLength) =>
      throw const GenAiUnsupported('nonGenerativeSessionRunJson');

  @override
  void destroyNamedTensors(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyNamedTensors');

  @override
  GenAiPtr createNamedTensors() =>
      throw const GenAiUnsupported('createNamedTensors');

  @override
  GenAiPtr namedTensorsGet(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('namedTensorsGet');

  @override
  void namedTensorsSet(GenAiPtr handle, String name, GenAiPtr tensor) =>
      throw const GenAiUnsupported('namedTensorsSet');

  @override
  void namedTensorsDelete(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('namedTensorsDelete');

  @override
  int namedTensorsCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('namedTensorsCount');

  @override
  GenAiPtr namedTensorsGetNames(GenAiPtr handle) =>
      throw const GenAiUnsupported('namedTensorsGetNames');

  @override
  void destroySequences(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroySequences');

  @override
  GenAiPtr createSequences() => throw const GenAiUnsupported('createSequences');

  @override
  int sequencesCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('sequencesCount');

  @override
  void appendTokenSequence(GenAiPtr handle, List<int> tokenPtr) =>
      throw const GenAiUnsupported('appendTokenSequence');

  @override
  void appendTokenToSequence(GenAiPtr handle, int token, int sequenceIndex) =>
      throw const GenAiUnsupported('appendTokenToSequence');

  @override
  int sequencesGetSequenceCount(GenAiPtr handle, int sequenceIndex) =>
      throw const GenAiUnsupported('sequencesGetSequenceCount');

  @override
  List<int> sequencesGetSequenceData(GenAiPtr handle, int sequenceIndex) =>
      throw const GenAiUnsupported('sequencesGetSequenceData');

  @override
  void destroyImages(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyImages');

  @override
  GenAiPtr loadImage(String imagePath) =>
      throw const GenAiUnsupported('loadImage');

  @override
  GenAiPtr loadImagesFromBuffers(List<Uint8List> imageData) =>
      throw const GenAiUnsupported('loadImagesFromBuffers');

  @override
  void destroyStringArray(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyStringArray');

  @override
  GenAiPtr loadImages(GenAiPtr handle) =>
      throw const GenAiUnsupported('loadImages');

  @override
  GenAiPtr loadAudios(GenAiPtr handle) =>
      throw const GenAiUnsupported('loadAudios');

  @override
  GenAiPtr createStringArray() =>
      throw const GenAiUnsupported('createStringArray');

  @override
  GenAiPtr createStringArrayFromStrings(List<String> strs) =>
      throw const GenAiUnsupported('createStringArrayFromStrings');

  @override
  void stringArrayAddString(GenAiPtr handle, String str) =>
      throw const GenAiUnsupported('stringArrayAddString');

  @override
  int stringArrayGetCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('stringArrayGetCount');

  @override
  String stringArrayGetString(GenAiPtr handle, int index) =>
      throw const GenAiUnsupported('stringArrayGetString');

  @override
  void destroyAudios(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyAudios');

  @override
  GenAiPtr loadAudio(String audioPath) =>
      throw const GenAiUnsupported('loadAudio');

  @override
  GenAiPtr loadAudiosFromBuffers(List<Uint8List> audioData) =>
      throw const GenAiUnsupported('loadAudiosFromBuffers');

  @override
  void destroyRuntimeSettings(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyRuntimeSettings');

  @override
  GenAiPtr createRuntimeSettings() =>
      throw const GenAiUnsupported('createRuntimeSettings');

  @override
  void runtimeSettingsSetHandle(
          GenAiPtr handle, String handleName, GenAiPtr value) =>
      throw const GenAiUnsupported('runtimeSettingsSetHandle');

  @override
  GenAiPtr createModelWithRuntimeSettings(GenAiPtr handle, String configPath) =>
      throw const GenAiUnsupported('createModelWithRuntimeSettings');

  @override
  void destroyModel(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyModel');

  @override
  GenAiPtr createModel(String configPath) =>
      throw const GenAiUnsupported('createModel');

  @override
  String modelGetType(GenAiPtr handle) =>
      throw const GenAiUnsupported('modelGetType');

  @override
  String modelGetDeviceType(GenAiPtr handle) =>
      throw const GenAiUnsupported('modelGetDeviceType');

  @override
  GenAiPtr createGeneratorParams(GenAiPtr handle) =>
      throw const GenAiUnsupported('createGeneratorParams');

  @override
  GenAiPtr createGenerator(GenAiPtr handle, GenAiPtr params) =>
      throw const GenAiUnsupported('createGenerator');

  @override
  GenAiPtr createMtpGenerator(
          GenAiPtr handle, GenAiPtr mtpModel, GenAiPtr params) =>
      throw const GenAiUnsupported('createMtpGenerator');

  @override
  GenAiPtr createTokenizer(GenAiPtr handle) =>
      throw const GenAiUnsupported('createTokenizer');

  @override
  GenAiPtr createMultiModalProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('createMultiModalProcessor');

  @override
  GenAiPtr createAdapters(GenAiPtr handle) =>
      throw const GenAiUnsupported('createAdapters');

  @override
  GenAiPtr createEngine(GenAiPtr handle) =>
      throw const GenAiUnsupported('createEngine');

  @override
  GenAiPtr createStreamingProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('createStreamingProcessor');

  @override
  void destroyGeneratorParams(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyGeneratorParams');

  @override
  void generatorParamsSetSearchNumber(
          GenAiPtr handle, String name, double value) =>
      throw const GenAiUnsupported('generatorParamsSetSearchNumber');

  @override
  void generatorParamsSetSearchBool(GenAiPtr handle, String name, bool value) =>
      throw const GenAiUnsupported('generatorParamsSetSearchBool');

  @override
  void generatorParamsSetGuidance(
          GenAiPtr handle, String type, String data, bool enableFfTokens) =>
      throw const GenAiUnsupported('generatorParamsSetGuidance');

  @override
  double generatorParamsGetSearchNumber(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('generatorParamsGetSearchNumber');

  @override
  bool generatorParamsGetSearchBool(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('generatorParamsGetSearchBool');

  @override
  void generatorParamsSetSpeculativeNumber(
          GenAiPtr handle, String name, double value) =>
      throw const GenAiUnsupported('generatorParamsSetSpeculativeNumber');

  @override
  double generatorParamsGetSpeculativeNumber(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('generatorParamsGetSpeculativeNumber');

  @override
  void generatorParamsSetSpeculativeBool(
          GenAiPtr handle, String name, bool value) =>
      throw const GenAiUnsupported('generatorParamsSetSpeculativeBool');

  @override
  bool generatorParamsGetSpeculativeBool(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('generatorParamsGetSpeculativeBool');

  @override
  void destroyMtpGenerator(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyMtpGenerator');

  @override
  void mtpGeneratorAppendTokens(GenAiPtr handle, List<int> inputIds) =>
      throw const GenAiUnsupported('mtpGeneratorAppendTokens');

  @override
  void mtpGeneratorGenerateNextToken(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGenerateNextToken');

  @override
  void mtpGeneratorReset(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorReset');

  @override
  bool mtpGeneratorIsDone(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorIsDone');

  @override
  int mtpGeneratorGetSequenceCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGetSequenceCount');

  @override
  List<int> mtpGeneratorGetSequenceData(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGetSequenceData');

  @override
  int mtpGeneratorGetForwardCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGetForwardCount');

  @override
  int mtpGeneratorGetAcceptCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGetAcceptCount');

  @override
  int mtpGeneratorGetTrialCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGetTrialCount');

  @override
  GenAiPtr mtpGeneratorGetSpeculativeStats(GenAiPtr handle) =>
      throw const GenAiUnsupported('mtpGeneratorGetSpeculativeStats');

  @override
  void destroySpeculativeStats(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroySpeculativeStats');

  @override
  int speculativeStatsGetCount(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('speculativeStatsGetCount');

  @override
  int speculativeStatsGetAcceptanceLengthCount(
          GenAiPtr handle, int acceptedLength) =>
      throw const GenAiUnsupported('speculativeStatsGetAcceptanceLengthCount');

  @override
  int speculativeStatsGetAcceptanceLengthHistogramSize(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'speculativeStatsGetAcceptanceLengthHistogramSize');

  @override
  double speculativeStatsGetNumber(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('speculativeStatsGetNumber');

  @override
  bool speculativeStatsGetBool(GenAiPtr handle, String name) =>
      throw const GenAiUnsupported('speculativeStatsGetBool');

  @override
  void destroyTokenizer(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyTokenizer');

  @override
  GenAiPtr createTokenizerFromPath(String configPath) =>
      throw const GenAiUnsupported('createTokenizerFromPath');

  @override
  void updateTokenizerOptions(GenAiPtr handle, Map<String, String> options) =>
      throw const GenAiUnsupported('updateTokenizerOptions');

  @override
  int tokenizerGetBosTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetBosTokenId');

  @override
  List<int> tokenizerGetEosTokenIds(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetEosTokenIds');

  @override
  int tokenizerGetPadTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetPadTokenId');

  @override
  int tokenizerGetBotTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetBotTokenId');

  @override
  int tokenizerGetEotTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetEotTokenId');

  @override
  int tokenizerGetBorTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetBorTokenId');

  @override
  int tokenizerGetEorTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerGetEorTokenId');

  @override
  void tokenizerEncode(GenAiPtr handle, String str, GenAiPtr sequences) =>
      throw const GenAiUnsupported('tokenizerEncode');

  @override
  GenAiPtr tokenizerEncodeBatch(GenAiPtr handle, List<String> strings) =>
      throw const GenAiUnsupported('tokenizerEncodeBatch');

  @override
  GenAiPtr tokenizerDecodeBatch(GenAiPtr handle, GenAiPtr tensor) =>
      throw const GenAiUnsupported('tokenizerDecodeBatch');

  @override
  int tokenizerToTokenId(GenAiPtr handle, String str) =>
      throw const GenAiUnsupported('tokenizerToTokenId');

  @override
  String tokenizerDecode(GenAiPtr handle, List<int> tokens) =>
      throw const GenAiUnsupported('tokenizerDecode');

  @override
  String tokenizerApplyChatTemplate(GenAiPtr handle, String templateStr,
          String messages, String tools, bool addGenerationPrompt) =>
      throw const GenAiUnsupported('tokenizerApplyChatTemplate');

  @override
  GenAiPtr createTokenizerStream(GenAiPtr handle) =>
      throw const GenAiUnsupported('createTokenizerStream');

  @override
  void destroyMultiModalProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyMultiModalProcessor');

  @override
  GenAiPtr processorProcessImages(
          GenAiPtr handle, String prompt, GenAiPtr images) =>
      throw const GenAiUnsupported('processorProcessImages');

  @override
  GenAiPtr processorProcessImagesAndPrompts(
          GenAiPtr handle, GenAiPtr prompts, GenAiPtr images) =>
      throw const GenAiUnsupported('processorProcessImagesAndPrompts');

  @override
  GenAiPtr processorProcessAudios(
          GenAiPtr handle, String prompt, GenAiPtr audios) =>
      throw const GenAiUnsupported('processorProcessAudios');

  @override
  GenAiPtr processorProcessAudiosAndPrompts(
          GenAiPtr handle, GenAiPtr prompts, GenAiPtr audios) =>
      throw const GenAiUnsupported('processorProcessAudiosAndPrompts');

  @override
  GenAiPtr processorProcessImagesAndAudios(
          GenAiPtr handle, String prompt, GenAiPtr images, GenAiPtr audios) =>
      throw const GenAiUnsupported('processorProcessImagesAndAudios');

  @override
  GenAiPtr processorProcessImagesAndAudiosAndPrompts(GenAiPtr handle,
          GenAiPtr prompts, GenAiPtr images, GenAiPtr audios) =>
      throw const GenAiUnsupported('processorProcessImagesAndAudiosAndPrompts');

  @override
  String processorDecode(GenAiPtr handle, List<int> tokens) =>
      throw const GenAiUnsupported('processorDecode');

  @override
  GenAiPtr createTokenizerStreamFromProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('createTokenizerStreamFromProcessor');

  @override
  void destroyTokenizerStream(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyTokenizerStream');

  @override
  String tokenizerStreamDecode(GenAiPtr handle, int token) =>
      throw const GenAiUnsupported('tokenizerStreamDecode');

  @override
  void tokenizerStreamReset(GenAiPtr handle) =>
      throw const GenAiUnsupported('tokenizerStreamReset');

  @override
  void destroyTensor(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyTensor');

  @override
  GenAiPtr createTensorFromBuffer(
          GenAiPtr data, List<int> shapeDims, int elementType) =>
      throw const GenAiUnsupported('createTensorFromBuffer');

  @override
  int tensorGetType(GenAiPtr handle) =>
      throw const GenAiUnsupported('tensorGetType');

  @override
  int tensorGetShapeRank(GenAiPtr handle) =>
      throw const GenAiUnsupported('tensorGetShapeRank');

  @override
  void tensorGetShape(GenAiPtr handle, List<int> shapeDims) =>
      throw const GenAiUnsupported('tensorGetShape');

  @override
  GenAiPtr tensorGetData(GenAiPtr handle) =>
      throw const GenAiUnsupported('tensorGetData');

  @override
  void destroyAdapters(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyAdapters');

  @override
  void loadAdapter(
          GenAiPtr handle, String adapterFilePath, String adapterName) =>
      throw const GenAiUnsupported('loadAdapter');

  @override
  void unloadAdapter(GenAiPtr handle, String adapterName) =>
      throw const GenAiUnsupported('unloadAdapter');

  @override
  void destroyEngine(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyEngine');

  @override
  GenAiPtr engineGetCapabilities(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineGetCapabilities');

  @override
  GenAiPtr createEngineEventBuffer(GenAiPtr handle, int capacity) =>
      throw const GenAiUnsupported('createEngineEventBuffer');

  @override
  void engineRun(GenAiPtr handle, GenAiPtr buffer) =>
      throw const GenAiUnsupported('engineRun');

  @override
  bool engineHasPendingRequests(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineHasPendingRequests');

  @override
  GenAiPtr engineCreateRequest(GenAiPtr handle, GenAiPtr options) =>
      throw const GenAiUnsupported('engineCreateRequest');

  @override
  int engineMaxDraftTokensPerProposal(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineMaxDraftTokensPerProposal');

  @override
  GenAiPtr engineGetSpeculativeStats(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineGetSpeculativeStats');

  @override
  void destroyEngineCapabilities(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyEngineCapabilities');

  @override
  int engineCapabilitiesGetConfiguredMaxBatchSize(GenAiPtr handle) =>
      throw const GenAiUnsupported(
          'engineCapabilitiesGetConfiguredMaxBatchSize');

  @override
  int engineCapabilitiesGetMaxScheduledTokens(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineCapabilitiesGetMaxScheduledTokens');

  @override
  int engineCapabilitiesGetMaxRequestLength(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineCapabilitiesGetMaxRequestLength');

  @override
  void destroyEngineEventBuffer(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyEngineEventBuffer');

  @override
  int engineEventBufferGetCount(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventBufferGetCount');

  @override
  GenAiPtr engineEventBufferGet(GenAiPtr handle, int index) =>
      throw const GenAiUnsupported('engineEventBufferGet');

  @override
  int engineEventGetFlags(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetFlags');

  @override
  GenAiPtr engineEventGetRequest(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetRequest');

  @override
  int engineEventGetTurnId(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetTurnId');

  @override
  int engineEventGetToken(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetToken');

  @override
  int engineEventGetTerminalTokenId(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetTerminalTokenId');

  @override
  int engineEventGetFinishReason(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetFinishReason');

  @override
  int engineEventGetMatchedStopStringIndex(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetMatchedStopStringIndex');

  @override
  int engineEventGetErrorCode(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetErrorCode');

  @override
  GenAiPtr engineEventGetUsage(GenAiPtr handle) =>
      throw const GenAiUnsupported('engineEventGetUsage');

  @override
  int turnUsageGetPromptTokens(GenAiPtr handle) =>
      throw const GenAiUnsupported('turnUsageGetPromptTokens');

  @override
  int turnUsageGetGeneratedTokens(GenAiPtr handle) =>
      throw const GenAiUnsupported('turnUsageGetGeneratedTokens');

  @override
  int turnUsageGetCachedPromptTokens(GenAiPtr handle) =>
      throw const GenAiUnsupported('turnUsageGetCachedPromptTokens');

  @override
  void destroyRequestOptions(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyRequestOptions');

  @override
  GenAiPtr createRequestOptions() =>
      throw const GenAiUnsupported('createRequestOptions');

  @override
  void requestOptionsSetMaxSessionTokens(
          GenAiPtr handle, int maxSessionTokens) =>
      throw const GenAiUnsupported('requestOptionsSetMaxSessionTokens');

  @override
  void destroyRequest(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyRequest');

  @override
  GenAiPtr requestCreateTurnOptions(GenAiPtr handle) =>
      throw const GenAiUnsupported('requestCreateTurnOptions');

  @override
  int requestBeginTurn(
          GenAiPtr handle, GenAiPtr turnOptions, List<int> inputIds) =>
      throw const GenAiUnsupported('requestBeginTurn');

  @override
  int requestBeginTurnWithImages(GenAiPtr handle, GenAiPtr turnOptions,
          String formattedPrompt, GenAiPtr images) =>
      throw const GenAiUnsupported('requestBeginTurnWithImages');

  @override
  bool requestCancelTurn(GenAiPtr handle, int turnId) =>
      throw const GenAiUnsupported('requestCancelTurn');

  @override
  void requestRewindToStartOfTurn(GenAiPtr handle, int turnId) =>
      throw const GenAiUnsupported('requestRewindToStartOfTurn');

  @override
  void requestClose(GenAiPtr handle) =>
      throw const GenAiUnsupported('requestClose');

  @override
  void requestSetDraftTokens(GenAiPtr handle, GenAiPtr tokens) =>
      throw const GenAiUnsupported('requestSetDraftTokens');

  @override
  void destroyTurnOptions(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyTurnOptions');

  @override
  void turnOptionsSetMaxGeneratedTokens(
          GenAiPtr handle, int maxGeneratedTokens) =>
      throw const GenAiUnsupported('turnOptionsSetMaxGeneratedTokens');

  @override
  void turnOptionsSetMinGeneratedTokens(
          GenAiPtr handle, int minGeneratedTokens) =>
      throw const GenAiUnsupported('turnOptionsSetMinGeneratedTokens');

  @override
  void turnOptionsSetDoSample(GenAiPtr handle, bool doSample) =>
      throw const GenAiUnsupported('turnOptionsSetDoSample');

  @override
  void turnOptionsSetTemperature(GenAiPtr handle, double temperature) =>
      throw const GenAiUnsupported('turnOptionsSetTemperature');

  @override
  void turnOptionsSetTopP(GenAiPtr handle, double topP) =>
      throw const GenAiUnsupported('turnOptionsSetTopP');

  @override
  void turnOptionsSetTopK(GenAiPtr handle, int topK) =>
      throw const GenAiUnsupported('turnOptionsSetTopK');

  @override
  void turnOptionsSetRepetitionPenalty(
          GenAiPtr handle, double repetitionPenalty) =>
      throw const GenAiUnsupported('turnOptionsSetRepetitionPenalty');

  @override
  void turnOptionsSetNoRepeatNgramSize(
          GenAiPtr handle, int noRepeatNgramSize) =>
      throw const GenAiUnsupported('turnOptionsSetNoRepeatNgramSize');

  @override
  void turnOptionsSetSeed(GenAiPtr handle, int seed) =>
      throw const GenAiUnsupported('turnOptionsSetSeed');

  @override
  void turnOptionsClearSeed(GenAiPtr handle) =>
      throw const GenAiUnsupported('turnOptionsClearSeed');

  @override
  void turnOptionsSetStopStrings(GenAiPtr handle, GenAiPtr stopStrings) =>
      throw const GenAiUnsupported('turnOptionsSetStopStrings');

  @override
  void turnOptionsSetGuidance(
          GenAiPtr handle, String guidanceType, String guidanceData) =>
      throw const GenAiUnsupported('turnOptionsSetGuidance');

  @override
  void turnOptionsClearGuidance(GenAiPtr handle) =>
      throw const GenAiUnsupported('turnOptionsClearGuidance');

  @override
  void turnOptionsReset(GenAiPtr handle) =>
      throw const GenAiUnsupported('turnOptionsReset');

  @override
  void turnOptionsSetDelimitedGuidance(GenAiPtr handle, int openingToken,
          int closingToken, String grammar) =>
      throw const GenAiUnsupported('turnOptionsSetDelimitedGuidance');

  @override
  void destroyStreamingProcessor(GenAiPtr handle) =>
      throw const GenAiUnsupported('destroyStreamingProcessor');

  @override
  GenAiPtr streamingProcessorProcess(GenAiPtr handle, List<double> audioData) =>
      throw const GenAiUnsupported('streamingProcessorProcess');

  @override
  GenAiPtr streamingProcessorFlush(GenAiPtr handle) =>
      throw const GenAiUnsupported('streamingProcessorFlush');

  @override
  void streamingProcessorSetOption(GenAiPtr handle, String key, String value) =>
      throw const GenAiUnsupported('streamingProcessorSetOption');

  @override
  String streamingProcessorGetOption(GenAiPtr handle, String key) =>
      throw const GenAiUnsupported('streamingProcessorGetOption');
}
