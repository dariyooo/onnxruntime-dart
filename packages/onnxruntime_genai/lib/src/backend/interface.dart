// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The boundary between the shared code and a backend.
///
/// One interface, taking Dart types and [GenAiPtr]. Nothing here mentions
/// `dart:ffi`, so everything above this line compiles for the web as well as
/// for native. Only handles cross as [GenAiPtr]; everything else crosses as a
/// Dart value.
library;

import 'dart:typed_data';

import 'types.dart';

/// The calls a backend has to be able to make.
///
/// Failures throw [GenAiException]. The C API reports them by returning a
/// result object that has to be read and released, and the backend does that;
/// nothing above this line sees one.
abstract interface class GenAiCalls {
  /// Wraps `OgaShutdown`.
  void shutdown();

  /// Wraps `OgaSetTelemetryEnabled`.
  void setTelemetryEnabled(bool enabled);

  /// Wraps `OgaSetLogBool`.
  void setLogBool(String name, bool value);

  /// Wraps `OgaSetLogString`.
  void setLogString(String name, String value);

  /// Wraps `OgaSetLogCallback`.
  void setLogCallback(GenAiPtr callback);

  /// Wraps `OgaDestroyString`.
  void destroyString(String value);

  /// Wraps `OgaSetCurrentGpuDeviceId`.
  void setCurrentGpuDeviceId(int deviceId);

  /// Wraps `OgaGetCurrentGpuDeviceId`.
  int getCurrentGpuDeviceId();

  /// Wraps `OgaRegisterExecutionProviderLibrary`.
  void registerExecutionProviderLibrary(
      String registrationName, String libraryPath);

  /// Wraps `OgaUnregisterExecutionProviderLibrary`.
  void unregisterExecutionProviderLibrary(String registrationName);

  /// Wraps `OgaDestroyGenerator`.
  void destroyGenerator(GenAiPtr handle);

  /// Wraps `OgaCreateASRPostProcessor`.
  GenAiPtr createASRPostProcessor(GenAiPtr handle);

  /// Wraps `OgaGenerator_IsDone`.
  bool generatorIsDone(GenAiPtr handle);

  /// Wraps `OgaGenerator_IsSessionTerminated`.
  bool generatorIsSessionTerminated(GenAiPtr handle);

  /// Wraps `OgaGenerator_SetModelInput`.
  void generatorSetModelInput(GenAiPtr handle, String name, GenAiPtr tensor);

  /// Wraps `OgaGenerator_SetInputs`.
  void generatorSetInputs(GenAiPtr handle, GenAiPtr namedTensors);

  /// Wraps `OgaGenerator_AppendTokenSequences`.
  void generatorAppendTokenSequences(GenAiPtr handle, GenAiPtr pSequences);

  /// Wraps `OgaGenerator_AppendTokens`.
  void generatorAppendTokens(GenAiPtr handle, List<int> inputIds);

  /// Wraps `OgaGenerator_TokenCount`.
  int generatorTokenCount(GenAiPtr handle);

  /// Wraps `OgaGenerator_GenerateNextToken`.
  void generatorGenerateNextToken(GenAiPtr handle);

  /// Wraps `OgaGenerator_GetNextTokens`.
  List<int> generatorGetNextTokens(GenAiPtr handle);

  /// Wraps `OgaGenerator_SetRuntimeOption`.
  void generatorSetRuntimeOption(GenAiPtr handle, String key, String value);

  /// Wraps `OgaGenerator_RewindTo`.
  void generatorRewindTo(GenAiPtr handle, int newLength);

  /// Wraps `OgaGenerator_SnapshotState`.
  void generatorSnapshotState(GenAiPtr handle);

  /// Wraps `OgaGenerator_SetHiddenStates`.
  void generatorSetHiddenStates(GenAiPtr handle, GenAiPtr hiddenStates);

  /// Wraps `OgaGenerator_GetInput`.
  GenAiPtr generatorGetInput(GenAiPtr handle, String name);

  /// Wraps `OgaGenerator_GetOutput`.
  GenAiPtr generatorGetOutput(GenAiPtr handle, String name);

  /// Wraps `OgaGenerator_GetLogits`.
  GenAiPtr generatorGetLogits(GenAiPtr handle);

  /// Wraps `OgaGenerator_SetLogits`.
  void generatorSetLogits(GenAiPtr handle, GenAiPtr tensor);

  /// Wraps `OgaGenerator_GetSequenceCount`.
  int generatorGetSequenceCount(GenAiPtr handle, int index);

  /// Wraps `OgaGenerator_GetSequenceData`.
  List<int> generatorGetSequenceData(GenAiPtr handle, int index);

  /// Wraps `OgaGenerator_GetSpeculativeStats`.
  GenAiPtr generatorGetSpeculativeStats(GenAiPtr handle);

  /// Wraps `OgaSetActiveAdapter`.
  void setActiveAdapter(GenAiPtr handle, GenAiPtr adapters, String adapterName);

  /// Wraps `OgaASRPostProcessorAsPostProcessor`.
  GenAiPtr aSRPostProcessorAsPostProcessor(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorGetResultCount`.
  int aSRPostProcessorGetResultCount(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorGetResult`.
  GenAiPtr aSRPostProcessorGetResult(GenAiPtr handle, int index);

  /// Wraps `OgaDestroyPostProcessor`.
  void destroyPostProcessor(GenAiPtr handle);

  /// Wraps `OgaPostProcessorProcessNext`.
  void postProcessorProcessNext(GenAiPtr handle);

  /// Wraps `OgaPostProcessorFinalize`.
  void postProcessorFinalize(GenAiPtr handle);

  /// Wraps `OgaPostProcessorReset`.
  void postProcessorReset(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorResultGetText`.
  String? aSRPostProcessorResultGetText(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorResultGetTimestampResult`.
  GenAiPtr aSRPostProcessorResultGetTimestampResult(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampResultGetWordCount`.
  int aSRPostProcessorTimestampResultGetWordCount(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampResultGetSegmentCount`.
  int aSRPostProcessorTimestampResultGetSegmentCount(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampResultGetTimestampRecord`.
  GenAiPtr aSRPostProcessorTimestampResultGetTimestampRecord(
      GenAiPtr handle, int kind, int index);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetText`.
  String? aSRPostProcessorTimestampRecordGetText(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStartFrame`.
  int aSRPostProcessorTimestampRecordGetStartFrame(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStopFrame`.
  int aSRPostProcessorTimestampRecordGetStopFrame(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStartTime`.
  int aSRPostProcessorTimestampRecordGetStartTime(GenAiPtr handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStopTime`.
  int aSRPostProcessorTimestampRecordGetStopTime(GenAiPtr handle);

  /// Wraps `OgaDestroyConfig`.
  void destroyConfig(GenAiPtr handle);

  /// Wraps `OgaCreateNonGenerativeSession`.
  GenAiPtr createNonGenerativeSession(GenAiPtr handle);

  /// Wraps `OgaCreateConfig`.
  GenAiPtr createConfig(String configPath);

  /// Wraps `OgaCreateConfigFromBuffer`.
  GenAiPtr createConfigFromBuffer(String configJson, int configJsonLength);

  /// Wraps `OgaConfigAddExternalInitializerData`.
  void configAddExternalInitializerData(
      GenAiPtr handle, String filename, Uint8List data);

  /// Wraps `OgaConfigSetTokenizerData`.
  void configSetTokenizerData(GenAiPtr handle, String configJson,
      int configLength, String tokenizerJson, int tokenizerLength);

  /// Wraps `OgaCreateConfigFromPackageEp`.
  GenAiPtr createConfigFromPackageEp(String configPath, String ep);

  /// Wraps `OgaConfigClearProviders`.
  void configClearProviders(GenAiPtr handle);

  /// Wraps `OgaConfigAppendProvider`.
  void configAppendProvider(GenAiPtr handle, String provider);

  /// Wraps `OgaConfigSetProviderOption`.
  void configSetProviderOption(
      GenAiPtr handle, String provider, String key, String value);

  /// Wraps `OgaConfigAddModelData`.
  ///
  /// Keeps the buffer it is given rather than copying it, so that
  /// memory must outlive the handle. It is the caller's to allocate
  /// and to free, and freeing it first leaves the handle pointing
  /// at nothing.
  void configAddModelData(
      GenAiPtr handle, String modelFilename, Uint8List modelData);

  /// Wraps `OgaConfigRemoveModelData`.
  void configRemoveModelData(GenAiPtr handle, String modelFilename);

  /// Wraps `OgaConfigSetDecoderProviderOptionsHardwareDeviceType`.
  void configSetDecoderProviderOptionsHardwareDeviceType(
      GenAiPtr handle, String provider, String hardwareDeviceType);

  /// Wraps `OgaConfigSetDecoderProviderOptionsHardwareDeviceId`.
  void configSetDecoderProviderOptionsHardwareDeviceId(
      GenAiPtr handle, String provider, int hardwareDeviceId);

  /// Wraps `OgaConfigSetDecoderProviderOptionsHardwareVendorId`.
  void configSetDecoderProviderOptionsHardwareVendorId(
      GenAiPtr handle, String provider, int hardwareVendorId);

  /// Wraps `OgaConfigClearDecoderProviderOptionsHardwareDeviceType`.
  void configClearDecoderProviderOptionsHardwareDeviceType(
      GenAiPtr handle, String provider);

  /// Wraps `OgaConfigClearDecoderProviderOptionsHardwareDeviceId`.
  void configClearDecoderProviderOptionsHardwareDeviceId(
      GenAiPtr handle, String provider);

  /// Wraps `OgaConfigClearDecoderProviderOptionsHardwareVendorId`.
  void configClearDecoderProviderOptionsHardwareVendorId(
      GenAiPtr handle, String provider);

  /// Wraps `OgaConfigOverlay`.
  void configOverlay(GenAiPtr handle, String json);

  /// Wraps `OgaCreateModelFromConfig`.
  GenAiPtr createModelFromConfig(GenAiPtr handle);

  /// Wraps `OgaCreateTokenizerFromConfig`.
  GenAiPtr createTokenizerFromConfig(GenAiPtr handle);

  /// Wraps `OgaDestroyNonGenerativeSession`.
  void destroyNonGenerativeSession(GenAiPtr handle);

  /// Wraps `OgaNonGenerativeSessionRunJson`.
  String nonGenerativeSessionRunJson(
      GenAiPtr handle, String request, int requestLength);

  /// Wraps `OgaDestroyNamedTensors`.
  void destroyNamedTensors(GenAiPtr handle);

  /// Wraps `OgaCreateNamedTensors`.
  GenAiPtr createNamedTensors();

  /// Wraps `OgaNamedTensorsGet`.
  GenAiPtr namedTensorsGet(GenAiPtr handle, String name);

  /// Wraps `OgaNamedTensorsSet`.
  void namedTensorsSet(GenAiPtr handle, String name, GenAiPtr tensor);

  /// Wraps `OgaNamedTensorsDelete`.
  void namedTensorsDelete(GenAiPtr handle, String name);

  /// Wraps `OgaNamedTensorsCount`.
  int namedTensorsCount(GenAiPtr handle);

  /// Wraps `OgaNamedTensorsGetNames`.
  GenAiPtr namedTensorsGetNames(GenAiPtr handle);

  /// Wraps `OgaDestroySequences`.
  void destroySequences(GenAiPtr handle);

  /// Wraps `OgaCreateSequences`.
  GenAiPtr createSequences();

  /// Wraps `OgaSequencesCount`.
  int sequencesCount(GenAiPtr handle);

  /// Wraps `OgaAppendTokenSequence`.
  void appendTokenSequence(GenAiPtr handle, List<int> tokenPtr);

  /// Wraps `OgaAppendTokenToSequence`.
  void appendTokenToSequence(GenAiPtr handle, int token, int sequenceIndex);

  /// Wraps `OgaSequencesGetSequenceCount`.
  int sequencesGetSequenceCount(GenAiPtr handle, int sequenceIndex);

  /// Wraps `OgaSequencesGetSequenceData`.
  List<int> sequencesGetSequenceData(GenAiPtr handle, int sequenceIndex);

  /// Wraps `OgaDestroyImages`.
  void destroyImages(GenAiPtr handle);

  /// Wraps `OgaLoadImage`.
  GenAiPtr loadImage(String imagePath);

  /// Wraps `OgaLoadImagesFromBuffers`.
  GenAiPtr loadImagesFromBuffers(List<Uint8List> imageData);

  /// Wraps `OgaDestroyStringArray`.
  void destroyStringArray(GenAiPtr handle);

  /// Wraps `OgaLoadImages`.
  GenAiPtr loadImages(GenAiPtr handle);

  /// Wraps `OgaLoadAudios`.
  GenAiPtr loadAudios(GenAiPtr handle);

  /// Wraps `OgaCreateStringArray`.
  GenAiPtr createStringArray();

  /// Wraps `OgaCreateStringArrayFromStrings`.
  GenAiPtr createStringArrayFromStrings(List<String> strs);

  /// Wraps `OgaStringArrayAddString`.
  void stringArrayAddString(GenAiPtr handle, String str);

  /// Wraps `OgaStringArrayGetCount`.
  int stringArrayGetCount(GenAiPtr handle);

  /// Wraps `OgaStringArrayGetString`.
  String stringArrayGetString(GenAiPtr handle, int index);

  /// Wraps `OgaDestroyAudios`.
  void destroyAudios(GenAiPtr handle);

  /// Wraps `OgaLoadAudio`.
  GenAiPtr loadAudio(String audioPath);

  /// Wraps `OgaLoadAudiosFromBuffers`.
  GenAiPtr loadAudiosFromBuffers(List<Uint8List> audioData);

  /// Wraps `OgaDestroyRuntimeSettings`.
  void destroyRuntimeSettings(GenAiPtr handle);

  /// Wraps `OgaCreateRuntimeSettings`.
  GenAiPtr createRuntimeSettings();

  /// Wraps `OgaRuntimeSettingsSetHandle`.
  void runtimeSettingsSetHandle(
      GenAiPtr handle, String handleName, GenAiPtr value);

  /// Wraps `OgaCreateModelWithRuntimeSettings`.
  GenAiPtr createModelWithRuntimeSettings(GenAiPtr handle, String configPath);

  /// Wraps `OgaDestroyModel`.
  void destroyModel(GenAiPtr handle);

  /// Wraps `OgaCreateModel`.
  GenAiPtr createModel(String configPath);

  /// Wraps `OgaModelGetType`.
  String modelGetType(GenAiPtr handle);

  /// Wraps `OgaModelGetDeviceType`.
  String modelGetDeviceType(GenAiPtr handle);

  /// Wraps `OgaCreateGeneratorParams`.
  GenAiPtr createGeneratorParams(GenAiPtr handle);

  /// Wraps `OgaCreateGenerator`.
  GenAiPtr createGenerator(GenAiPtr handle, GenAiPtr params);

  /// Wraps `OgaCreateMtpGenerator`.
  GenAiPtr createMtpGenerator(
      GenAiPtr handle, GenAiPtr mtpModel, GenAiPtr params);

  /// Wraps `OgaCreateTokenizer`.
  GenAiPtr createTokenizer(GenAiPtr handle);

  /// Wraps `OgaCreateMultiModalProcessor`.
  GenAiPtr createMultiModalProcessor(GenAiPtr handle);

  /// Wraps `OgaCreateAdapters`.
  GenAiPtr createAdapters(GenAiPtr handle);

  /// Wraps `OgaCreateEngine`.
  GenAiPtr createEngine(GenAiPtr handle);

  /// Wraps `OgaCreateStreamingProcessor`.
  GenAiPtr createStreamingProcessor(GenAiPtr handle);

  /// Wraps `OgaDestroyGeneratorParams`.
  void destroyGeneratorParams(GenAiPtr handle);

  /// Wraps `OgaGeneratorParamsSetSearchNumber`.
  void generatorParamsSetSearchNumber(
      GenAiPtr handle, String name, double value);

  /// Wraps `OgaGeneratorParamsSetSearchBool`.
  void generatorParamsSetSearchBool(GenAiPtr handle, String name, bool value);

  /// Wraps `OgaGeneratorParamsSetGuidance`.
  void generatorParamsSetGuidance(
      GenAiPtr handle, String type, String data, bool enableFfTokens);

  /// Wraps `OgaGeneratorParamsGetSearchNumber`.
  double generatorParamsGetSearchNumber(GenAiPtr handle, String name);

  /// Wraps `OgaGeneratorParamsGetSearchBool`.
  bool generatorParamsGetSearchBool(GenAiPtr handle, String name);

  /// Wraps `OgaGeneratorParamsSetSpeculativeNumber`.
  void generatorParamsSetSpeculativeNumber(
      GenAiPtr handle, String name, double value);

  /// Wraps `OgaGeneratorParamsGetSpeculativeNumber`.
  double generatorParamsGetSpeculativeNumber(GenAiPtr handle, String name);

  /// Wraps `OgaGeneratorParamsSetSpeculativeBool`.
  void generatorParamsSetSpeculativeBool(
      GenAiPtr handle, String name, bool value);

  /// Wraps `OgaGeneratorParamsGetSpeculativeBool`.
  bool generatorParamsGetSpeculativeBool(GenAiPtr handle, String name);

  /// Wraps `OgaDestroyMtpGenerator`.
  void destroyMtpGenerator(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_AppendTokens`.
  void mtpGeneratorAppendTokens(GenAiPtr handle, List<int> inputIds);

  /// Wraps `OgaMtpGenerator_GenerateNextToken`.
  void mtpGeneratorGenerateNextToken(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_Reset`.
  void mtpGeneratorReset(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_IsDone`.
  bool mtpGeneratorIsDone(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_GetSequenceCount`.
  int mtpGeneratorGetSequenceCount(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_GetSequenceData`.
  List<int> mtpGeneratorGetSequenceData(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_GetForwardCount`.
  int mtpGeneratorGetForwardCount(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_GetAcceptCount`.
  int mtpGeneratorGetAcceptCount(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_GetTrialCount`.
  int mtpGeneratorGetTrialCount(GenAiPtr handle);

  /// Wraps `OgaMtpGenerator_GetSpeculativeStats`.
  GenAiPtr mtpGeneratorGetSpeculativeStats(GenAiPtr handle);

  /// Wraps `OgaDestroySpeculativeStats`.
  void destroySpeculativeStats(GenAiPtr handle);

  /// Wraps `OgaSpeculativeStatsGetCount`.
  int speculativeStatsGetCount(GenAiPtr handle, String name);

  /// Wraps `OgaSpeculativeStatsGetAcceptanceLengthCount`.
  int speculativeStatsGetAcceptanceLengthCount(
      GenAiPtr handle, int acceptedLength);

  /// Wraps `OgaSpeculativeStatsGetAcceptanceLengthHistogramSize`.
  int speculativeStatsGetAcceptanceLengthHistogramSize(GenAiPtr handle);

  /// Wraps `OgaSpeculativeStatsGetNumber`.
  double speculativeStatsGetNumber(GenAiPtr handle, String name);

  /// Wraps `OgaSpeculativeStatsGetBool`.
  bool speculativeStatsGetBool(GenAiPtr handle, String name);

  /// Wraps `OgaDestroyTokenizer`.
  void destroyTokenizer(GenAiPtr handle);

  /// Wraps `OgaCreateTokenizerFromPath`.
  GenAiPtr createTokenizerFromPath(String configPath);

  /// Wraps `OgaUpdateTokenizerOptions`.
  ///
  /// Keeps the buffer it is given rather than copying it, so that
  /// memory must outlive the handle. It is the caller's to allocate
  /// and to free, and freeing it first leaves the handle pointing
  /// at nothing.
  void updateTokenizerOptions(GenAiPtr handle, Map<String, String> options);

  /// Wraps `OgaTokenizerGetBosTokenId`.
  int tokenizerGetBosTokenId(GenAiPtr handle);

  /// Wraps `OgaTokenizerGetEosTokenIds`.
  List<int> tokenizerGetEosTokenIds(GenAiPtr handle);

  /// Wraps `OgaTokenizerGetPadTokenId`.
  int tokenizerGetPadTokenId(GenAiPtr handle);

  /// Wraps `OgaTokenizerGetBotTokenId`.
  int tokenizerGetBotTokenId(GenAiPtr handle);

  /// Wraps `OgaTokenizerGetEotTokenId`.
  int tokenizerGetEotTokenId(GenAiPtr handle);

  /// Wraps `OgaTokenizerGetBorTokenId`.
  int tokenizerGetBorTokenId(GenAiPtr handle);

  /// Wraps `OgaTokenizerGetEorTokenId`.
  int tokenizerGetEorTokenId(GenAiPtr handle);

  /// Wraps `OgaTokenizerEncode`.
  void tokenizerEncode(GenAiPtr handle, String str, GenAiPtr sequences);

  /// Wraps `OgaTokenizerEncodeBatch`.
  GenAiPtr tokenizerEncodeBatch(GenAiPtr handle, List<String> strings);

  /// Wraps `OgaTokenizerDecodeBatch`.
  GenAiPtr tokenizerDecodeBatch(GenAiPtr handle, GenAiPtr tensor);

  /// Wraps `OgaTokenizerToTokenId`.
  int tokenizerToTokenId(GenAiPtr handle, String str);

  /// Wraps `OgaTokenizerDecode`.
  String tokenizerDecode(GenAiPtr handle, List<int> tokens);

  /// Wraps `OgaTokenizerApplyChatTemplate`.
  String tokenizerApplyChatTemplate(GenAiPtr handle, String templateStr,
      String messages, String tools, bool addGenerationPrompt);

  /// Wraps `OgaCreateTokenizerStream`.
  GenAiPtr createTokenizerStream(GenAiPtr handle);

  /// Wraps `OgaDestroyMultiModalProcessor`.
  void destroyMultiModalProcessor(GenAiPtr handle);

  /// Wraps `OgaProcessorProcessImages`.
  GenAiPtr processorProcessImages(
      GenAiPtr handle, String prompt, GenAiPtr images);

  /// Wraps `OgaProcessorProcessImagesAndPrompts`.
  GenAiPtr processorProcessImagesAndPrompts(
      GenAiPtr handle, GenAiPtr prompts, GenAiPtr images);

  /// Wraps `OgaProcessorProcessAudios`.
  GenAiPtr processorProcessAudios(
      GenAiPtr handle, String prompt, GenAiPtr audios);

  /// Wraps `OgaProcessorProcessAudiosAndPrompts`.
  GenAiPtr processorProcessAudiosAndPrompts(
      GenAiPtr handle, GenAiPtr prompts, GenAiPtr audios);

  /// Wraps `OgaProcessorProcessImagesAndAudios`.
  GenAiPtr processorProcessImagesAndAudios(
      GenAiPtr handle, String prompt, GenAiPtr images, GenAiPtr audios);

  /// Wraps `OgaProcessorProcessImagesAndAudiosAndPrompts`.
  GenAiPtr processorProcessImagesAndAudiosAndPrompts(
      GenAiPtr handle, GenAiPtr prompts, GenAiPtr images, GenAiPtr audios);

  /// Wraps `OgaProcessorDecode`.
  String processorDecode(GenAiPtr handle, List<int> tokens);

  /// Wraps `OgaCreateTokenizerStreamFromProcessor`.
  GenAiPtr createTokenizerStreamFromProcessor(GenAiPtr handle);

  /// Wraps `OgaDestroyTokenizerStream`.
  void destroyTokenizerStream(GenAiPtr handle);

  /// Wraps `OgaTokenizerStreamDecode`.
  String tokenizerStreamDecode(GenAiPtr handle, int token);

  /// Wraps `OgaTokenizerStreamReset`.
  void tokenizerStreamReset(GenAiPtr handle);

  /// Wraps `OgaDestroyTensor`.
  void destroyTensor(GenAiPtr handle);

  /// Wraps `OgaCreateTensorFromBuffer`.
  ///
  /// Keeps the buffer it is given rather than copying it, so that
  /// memory must outlive the handle. It is the caller's to allocate
  /// and to free, and freeing it first leaves the handle pointing
  /// at nothing.
  GenAiPtr createTensorFromBuffer(
      GenAiPtr data, List<int> shapeDims, int elementType);

  /// Wraps `OgaTensorGetType`.
  int tensorGetType(GenAiPtr handle);

  /// Wraps `OgaTensorGetShapeRank`.
  int tensorGetShapeRank(GenAiPtr handle);

  /// Wraps `OgaTensorGetShape`.
  void tensorGetShape(GenAiPtr handle, List<int> shapeDims);

  /// Wraps `OgaTensorGetData`.
  GenAiPtr tensorGetData(GenAiPtr handle);

  /// Wraps `OgaDestroyAdapters`.
  void destroyAdapters(GenAiPtr handle);

  /// Wraps `OgaLoadAdapter`.
  void loadAdapter(GenAiPtr handle, String adapterFilePath, String adapterName);

  /// Wraps `OgaUnloadAdapter`.
  void unloadAdapter(GenAiPtr handle, String adapterName);

  /// Wraps `OgaDestroyEngine`.
  void destroyEngine(GenAiPtr handle);

  /// Wraps `OgaEngineGetCapabilities`.
  GenAiPtr engineGetCapabilities(GenAiPtr handle);

  /// Wraps `OgaCreateEngineEventBuffer`.
  GenAiPtr createEngineEventBuffer(GenAiPtr handle, int capacity);

  /// Wraps `OgaEngineRun`.
  void engineRun(GenAiPtr handle, GenAiPtr buffer);

  /// Wraps `OgaEngineHasPendingRequests`.
  bool engineHasPendingRequests(GenAiPtr handle);

  /// Wraps `OgaEngineCreateRequest`.
  GenAiPtr engineCreateRequest(GenAiPtr handle, GenAiPtr options);

  /// Wraps `OgaEngineMaxDraftTokensPerProposal`.
  int engineMaxDraftTokensPerProposal(GenAiPtr handle);

  /// Wraps `OgaEngineGetSpeculativeStats`.
  GenAiPtr engineGetSpeculativeStats(GenAiPtr handle);

  /// Wraps `OgaDestroyEngineCapabilities`.
  void destroyEngineCapabilities(GenAiPtr handle);

  /// Wraps `OgaEngineCapabilitiesGetConfiguredMaxBatchSize`.
  int engineCapabilitiesGetConfiguredMaxBatchSize(GenAiPtr handle);

  /// Wraps `OgaEngineCapabilitiesGetMaxScheduledTokens`.
  int engineCapabilitiesGetMaxScheduledTokens(GenAiPtr handle);

  /// Wraps `OgaEngineCapabilitiesGetMaxRequestLength`.
  int engineCapabilitiesGetMaxRequestLength(GenAiPtr handle);

  /// Wraps `OgaDestroyEngineEventBuffer`.
  void destroyEngineEventBuffer(GenAiPtr handle);

  /// Wraps `OgaEngineEventBufferGetCount`.
  int engineEventBufferGetCount(GenAiPtr handle);

  /// Wraps `OgaEngineEventBufferGet`.
  GenAiPtr engineEventBufferGet(GenAiPtr handle, int index);

  /// Wraps `OgaEngineEventGetFlags`.
  int engineEventGetFlags(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetRequest`.
  ///
  /// The address only, to compare with the `handle` of the
  /// Request it is. That one still owns it.
  GenAiPtr engineEventGetRequest(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetTurnId`.
  int engineEventGetTurnId(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetToken`.
  int engineEventGetToken(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetTerminalTokenId`.
  int engineEventGetTerminalTokenId(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetFinishReason`.
  int engineEventGetFinishReason(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetMatchedStopStringIndex`.
  int engineEventGetMatchedStopStringIndex(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetErrorCode`.
  int engineEventGetErrorCode(GenAiPtr handle);

  /// Wraps `OgaEngineEventGetUsage`.
  GenAiPtr engineEventGetUsage(GenAiPtr handle);

  /// Wraps `OgaTurnUsageGetPromptTokens`.
  int turnUsageGetPromptTokens(GenAiPtr handle);

  /// Wraps `OgaTurnUsageGetGeneratedTokens`.
  int turnUsageGetGeneratedTokens(GenAiPtr handle);

  /// Wraps `OgaTurnUsageGetCachedPromptTokens`.
  int turnUsageGetCachedPromptTokens(GenAiPtr handle);

  /// Wraps `OgaDestroyRequestOptions`.
  void destroyRequestOptions(GenAiPtr handle);

  /// Wraps `OgaCreateRequestOptions`.
  GenAiPtr createRequestOptions();

  /// Wraps `OgaRequestOptionsSetMaxSessionTokens`.
  void requestOptionsSetMaxSessionTokens(GenAiPtr handle, int maxSessionTokens);

  /// Wraps `OgaDestroyRequest`.
  void destroyRequest(GenAiPtr handle);

  /// Wraps `OgaRequestCreateTurnOptions`.
  GenAiPtr requestCreateTurnOptions(GenAiPtr handle);

  /// Wraps `OgaRequestBeginTurn`.
  int requestBeginTurn(
      GenAiPtr handle, GenAiPtr turnOptions, List<int> inputIds);

  /// Wraps `OgaRequestBeginTurnWithImages`.
  int requestBeginTurnWithImages(GenAiPtr handle, GenAiPtr turnOptions,
      String formattedPrompt, GenAiPtr images);

  /// Wraps `OgaRequestCancelTurn`.
  bool requestCancelTurn(GenAiPtr handle, int turnId);

  /// Wraps `OgaRequestRewindToStartOfTurn`.
  void requestRewindToStartOfTurn(GenAiPtr handle, int turnId);

  /// Wraps `OgaRequestClose`.
  void requestClose(GenAiPtr handle);

  /// Wraps `OgaRequestSetDraftTokens`.
  void requestSetDraftTokens(GenAiPtr handle, GenAiPtr tokens);

  /// Wraps `OgaDestroyTurnOptions`.
  void destroyTurnOptions(GenAiPtr handle);

  /// Wraps `OgaTurnOptionsSetMaxGeneratedTokens`.
  void turnOptionsSetMaxGeneratedTokens(
      GenAiPtr handle, int maxGeneratedTokens);

  /// Wraps `OgaTurnOptionsSetMinGeneratedTokens`.
  void turnOptionsSetMinGeneratedTokens(
      GenAiPtr handle, int minGeneratedTokens);

  /// Wraps `OgaTurnOptionsSetDoSample`.
  void turnOptionsSetDoSample(GenAiPtr handle, bool doSample);

  /// Wraps `OgaTurnOptionsSetTemperature`.
  void turnOptionsSetTemperature(GenAiPtr handle, double temperature);

  /// Wraps `OgaTurnOptionsSetTopP`.
  void turnOptionsSetTopP(GenAiPtr handle, double topP);

  /// Wraps `OgaTurnOptionsSetTopK`.
  void turnOptionsSetTopK(GenAiPtr handle, int topK);

  /// Wraps `OgaTurnOptionsSetRepetitionPenalty`.
  void turnOptionsSetRepetitionPenalty(
      GenAiPtr handle, double repetitionPenalty);

  /// Wraps `OgaTurnOptionsSetNoRepeatNgramSize`.
  void turnOptionsSetNoRepeatNgramSize(GenAiPtr handle, int noRepeatNgramSize);

  /// Wraps `OgaTurnOptionsSetSeed`.
  void turnOptionsSetSeed(GenAiPtr handle, int seed);

  /// Wraps `OgaTurnOptionsClearSeed`.
  void turnOptionsClearSeed(GenAiPtr handle);

  /// Wraps `OgaTurnOptionsSetStopStrings`.
  void turnOptionsSetStopStrings(GenAiPtr handle, GenAiPtr stopStrings);

  /// Wraps `OgaTurnOptionsSetGuidance`.
  void turnOptionsSetGuidance(
      GenAiPtr handle, String guidanceType, String guidanceData);

  /// Wraps `OgaTurnOptionsClearGuidance`.
  void turnOptionsClearGuidance(GenAiPtr handle);

  /// Wraps `OgaTurnOptionsReset`.
  void turnOptionsReset(GenAiPtr handle);

  /// Wraps `OgaTurnOptionsSetDelimitedGuidance`.
  void turnOptionsSetDelimitedGuidance(
      GenAiPtr handle, int openingToken, int closingToken, String grammar);

  /// Wraps `OgaDestroyStreamingProcessor`.
  void destroyStreamingProcessor(GenAiPtr handle);

  /// Wraps `OgaStreamingProcessorProcess`.
  GenAiPtr streamingProcessorProcess(GenAiPtr handle, List<double> audioData);

  /// Wraps `OgaStreamingProcessorFlush`.
  GenAiPtr streamingProcessorFlush(GenAiPtr handle);

  /// Wraps `OgaStreamingProcessorSetOption`.
  void streamingProcessorSetOption(GenAiPtr handle, String key, String value);

  /// Wraps `OgaStreamingProcessorGetOption`.
  String streamingProcessorGetOption(GenAiPtr handle, String key);
}
