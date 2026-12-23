/// What the two backends have in common, and what only one of them can do.
///
/// Both binding layers are generated from pinned headers, but nothing in
/// either header says that `CreateSessionFromArray` and `OrtCreateSession` are
/// the same operation. That correspondence is the one thing a parser cannot
/// recover, so it is declared here and everything else is derived from it:
/// which operations are portable, which belong to one platform, and what each
/// backend forwards to.
///
/// The table is small on purpose. Names that already agree are matched by rule
/// in [autoMatched]; this holds only the ones that genuinely differ, plus the
/// operations that exist on one side alone.
///
/// ## When the generator gets it wrong
///
/// An ONNX Runtime update can rename a function, split one into two, or add a
/// capability to one platform and not the other. [verify] fails the build with
/// the offending name rather than letting a backend drift, and the fix is one
/// of four edits, in order of preference:
///
///   1. A pure rename upstream: change the name in this table.
///   2. A new operation on both sides: add an entry. Nothing else to do.
///   3. A new operation on one side: add an entry naming only that side. It
///      lands on that platform's type and is invisible to portable code.
///   4. A shape change a table cannot express, such as one call becoming two:
///      write the method by hand in `ffi_calls.dart` or `wasm_calls.dart` and
///      list it in
///      [handWritten] so the coverage check knows it is deliberate.
library;

/// One operation the seam exposes.
final class Operation {
  const Operation(
    this.name, {
    this.native,
    this.wasm,
    this.nativeAlso = const [],
    this.webDerived = false,
    this.note,
  });

  /// The Dart name, which is what an application sees.
  final String name;

  /// The C API function it forwards to, or null when native cannot do it.
  final String? native;

  /// The WebAssembly function it forwards to, or null when the web cannot.
  final String? wasm;

  /// Further C calls the operation needs, where one wasm call covers several.
  final List<String> nativeAlso;

  /// Whether the web supports this without calling the runtime.
  ///
  /// Not the same as having no wasm function. The version is the example: the
  /// WebAssembly build exports none, but the loader knows which build it
  /// fetched, so the operation works and simply gets its answer elsewhere.
  final bool webDerived;

  /// Why the mapping is not obvious, when it is not.
  final String? note;

  /// Portable when both sides have it. This is the whole availability rule:
  /// nothing is annotated, placement decides.
  /// Whether the web has it at all, however it is answered.
  bool get onWeb => wasm != null || webDerived;

  bool get isPortable => native != null && onWeb;

  bool get isNativeOnly => native != null && !onWeb;

  bool get isWebOnly => onWeb && native == null;
}

/// Operations whose names differ between the two APIs, or that exist on one
/// side only. Everything else is matched by [autoMatched].
const correspondence = <Operation>[
  // The runtime itself. Native creates an OrtEnv and reads a version string;
  // the wasm build has one global init and exports neither.
  Operation('initialize',
      native: 'CreateEnv',
      wasm: 'OrtInit',
      note: 'wasm takes the thread count and log level here, native on the '
          'session options'),
  Operation('runtimeVersion',
      native: 'GetVersionString',
      // On OrtApiBase rather than OrtApi, which is why it is reached directly
      // rather than through a generated wrapper.
      webDerived: true,
      note: 'the wasm build exports no version, so the web answers from the '
          'pinned submodule the asset packages are built from'),

  // Errors. Native returns an OrtStatus to read and release; wasm returns a
  // code and keeps the detail in one global.
  Operation('lastError', wasm: 'OrtGetLastError'),

  // Sessions.
  Operation('createSession',
      native: 'CreateSessionFromArray', wasm: 'OrtCreateSession'),
  Operation('inputOutputCount',
      native: 'SessionGetInputCount',
      nativeAlso: ['SessionGetOutputCount'],
      wasm: 'OrtGetInputOutputCount',
      note: 'one wasm call answers both counts'),
  Operation('inputOutputMetadata',
      native: 'SessionGetInputName',
      nativeAlso: [
        'SessionGetOutputName',
        'SessionGetInputTypeInfo',
        'SessionGetOutputTypeInfo',
      ],
      wasm: 'OrtGetInputOutputMetadata',
      note: 'one wasm call answers name, type and shape'),
  Operation('endProfiling',
      native: 'SessionEndProfiling', wasm: 'OrtEndProfiling'),

  // Tensors.
  Operation('createTensor',
      native: 'CreateTensorWithDataAsOrtValue', wasm: 'OrtCreateTensor'),
  Operation('tensorData',
      native: 'GetTensorMutableData',
      nativeAlso: ['GetTensorTypeAndShape'],
      wasm: 'OrtGetTensorData'),
  Operation('releaseTensor', native: 'ReleaseValue', wasm: 'OrtReleaseTensor'),
  // Both platforms, through the same two calls the numeric tensors use. A
  // string tensor is an array of pointers to NUL terminated UTF-8 rather than
  // a buffer, which is a difference in what is written, not in what is
  // callable: OrtCreateTensor documents the array as its data, and
  // OrtGetTensorData documents handing one back for the caller to free.
  Operation('createStringTensor',
      native: 'FillStringTensor', wasm: 'OrtCreateTensor'),
  Operation('stringTensorData',
      native: 'GetStringTensorContent', wasm: 'OrtGetTensorData'),

  // Allocation.
  Operation('free', native: 'AllocatorFree', wasm: 'OrtFree'),

  // Bindings.
  Operation('createBinding',
      native: 'CreateIoBinding', wasm: 'OrtCreateBinding'),
  Operation('releaseBinding',
      native: 'ReleaseIoBinding', wasm: 'OrtReleaseBinding'),
  Operation('clearBoundInputs',
      native: 'ClearBoundInputs', note: 'the wasm build clears outputs only'),

  // Providers and custom operators both mean opening a shared library, which
  // WebAssembly has no equivalent of: there they are compiled into the build.
  Operation('registerProviderLibrary',
      native: 'RegisterExecutionProviderLibrary'),
  Operation('unregisterProviderLibrary',
      native: 'UnregisterExecutionProviderLibrary'),
  Operation('addCustomOpsLibrary', native: 'RegisterCustomOpsLibrary_V2'),
  Operation('availableProviders',
      native: 'GetAvailableProviders',
      webDerived: true,
      note: 'the wasm build exports no such call, so the web answers from what '
          'every web build compiles in'),

  // Training. Present in both, under different names: the wasm build prefixes
  // everything with OrtTraining and collapses the per-model input and output
  // calls the way it does for inference sessions.
  Operation('loadCheckpoint',
      native: 'LoadCheckpoint', wasm: 'OrtTrainingLoadCheckpoint'),
  Operation('releaseCheckpoint',
      native: 'ReleaseCheckpointState', wasm: 'OrtTrainingReleaseCheckpoint'),
  Operation('trainStep', native: 'TrainStep', wasm: 'OrtTrainingRunTrainStep'),
  Operation('copyParametersFromBuffer',
      native: 'CopyBufferToParameters',
      wasm: 'OrtTrainingCopyParametersFromBuffer'),
  Operation('trainingModelInputCount',
      native: 'TrainingSessionGetTrainingModelInputCount',
      nativeAlso: ['TrainingSessionGetEvalModelInputCount'],
      wasm: 'OrtTrainingGetModelInputOutputCount',
      note: 'one wasm call answers for both the train and eval models'),
  Operation('trainingModelInputName',
      native: 'TrainingSessionGetTrainingModelInputName',
      nativeAlso: ['TrainingSessionGetEvalModelInputName'],
      wasm: 'OrtTrainingGetModelInputOutputName'),

  // Web only.
  Operation('webGpuDevice',
      wasm: 'OrtGetWebGpuDevice',
      note: 'hands back the WebGPU device the runtime is using'),
  // The rest of the seam. These were absent until the support table was made
  // to cover every operation, which left two thirds of it unchecked: a
  // refusal nobody checks is how several of them came to claim limits that
  // were not there.

  // Module and session lifecycle.
  Operation('init', native: 'CreateEnv', wasm: 'OrtInit'),
  Operation('createSessionOptions',
      native: 'CreateSessionOptions', wasm: 'OrtCreateSessionOptions'),
  Operation('releaseSessionOptions',
      native: 'ReleaseSessionOptions', wasm: 'OrtReleaseSessionOptions'),
  Operation('releaseSession',
      native: 'ReleaseSession', wasm: 'OrtReleaseSession'),
  Operation('createSessionAsync',
      native: 'CreateSessionFromArray', wasm: 'OrtCreateSession'),

  // Options the wasm build takes as parameters of OrtCreateSessionOptions
  // rather than as setters, which is why they are all named after it.
  Operation('setOptimizationLevel',
      native: 'SetSessionGraphOptimizationLevel',
      wasm: 'OrtCreateSessionOptions'),
  Operation('setExecutionMode',
      native: 'SetSessionExecutionMode', wasm: 'OrtCreateSessionOptions'),
  Operation('setCpuMemoryArena',
      native: 'EnableCpuMemArena',
      nativeAlso: ['DisableCpuMemArena'],
      wasm: 'OrtCreateSessionOptions'),
  Operation('setMemoryPattern',
      native: 'EnableMemPattern',
      nativeAlso: ['DisableMemPattern'],
      wasm: 'OrtCreateSessionOptions'),
  Operation('setLogId',
      native: 'SetSessionLogId', wasm: 'OrtCreateSessionOptions'),
  Operation('setLogLevel',
      native: 'SetSessionLogSeverityLevel', wasm: 'OrtCreateSessionOptions'),

  // Set through a config entry on the web. ONNX Runtime documents
  // session.use_deterministic_compute as "Equivalent to
  // OrtApi::SetDeterministicCompute", and config entries are supported.
  Operation('setDeterministicCompute',
      native: 'SetDeterministicCompute', wasm: 'OrtAddSessionConfigEntry'),
  Operation('addSessionConfigEntry',
      native: 'AddSessionConfigEntry', wasm: 'OrtAddSessionConfigEntry'),
  Operation('addFreeDimensionOverride',
      native: 'AddFreeDimensionOverrideByName',
      wasm: 'OrtAddFreeDimensionOverride'),
  Operation('appendExecutionProvider',
      native: 'SessionOptionsAppendExecutionProvider',
      wasm: 'OrtAppendExecutionProvider'),

  // Threads are fixed when the module is instantiated, by OrtInit, so there is
  // no per session count to set. Measured rather than assumed:
  // OrtCreateSessionOptions takes no thread parameters.
  Operation('setIntraOpNumThreads',
      native: 'SetIntraOpNumThreads',
      note: 'the wasm build fixes its thread count at OrtInit'),
  Operation('setInterOpNumThreads',
      native: 'SetInterOpNumThreads',
      note: 'the wasm build fixes its thread count at OrtInit'),

  // Both write a file, and the build is linked with FILESYSTEM=0. Profiling
  // was measured: enabling it succeeds and OrtEndProfiling hands back a file
  // name for a file that cannot exist, so nothing can be read back.
  Operation('setOptimizedModelPath',
      native: 'SetOptimizedModelFilePath',
      note: 'the wasm build is linked with FILESYSTEM=0'),
  Operation('enableProfiling',
      native: 'EnableProfiling',
      note: 'the wasm build writes the profile to a file it has no filesystem '
          'for'),

  // Running.
  Operation('run', native: 'Run', wasm: 'OrtRun'),
  Operation('runAsync', native: 'RunAsync', wasm: 'OrtRun'),
  Operation('createRunOptions',
      native: 'CreateRunOptions', wasm: 'OrtCreateRunOptions'),
  Operation('releaseRunOptions',
      native: 'ReleaseRunOptions', wasm: 'OrtReleaseRunOptions'),
  Operation('addRunConfigEntry',
      native: 'AddRunConfigEntry', wasm: 'OrtAddRunConfigEntry'),

  // IO binding.
  Operation('bindInput', native: 'BindInput', wasm: 'OrtBindInput'),
  Operation('bindOutput', native: 'BindOutput', wasm: 'OrtBindOutput'),
  Operation('clearBoundOutputs',
      native: 'ClearBoundOutputs', wasm: 'OrtClearBoundOutputs'),
  Operation('runWithBinding',
      native: 'RunWithBinding', wasm: 'OrtRunWithBinding'),

  // Added to the WebAssembly build in 1.31, under names of their own.
  Operation('executionDevices',
      native: 'GetEpDevices', wasm: 'OrtGetEpDevices'),
  Operation('executionDeviceProvider',
      native: 'EpDevice_EpName', wasm: 'OrtEpDevice_EpName'),
  Operation('appendExecutionDevices',
      native: 'SessionOptionsAppendExecutionProvider_V2',
      wasm: 'OrtAppendExecutionProviderV2'),
  Operation('createLoraAdapter',
      native: 'CreateLoraAdapterFromArray', wasm: 'OrtCreateLoraAdapter'),
  Operation('releaseLoraAdapter',
      native: 'ReleaseLoraAdapter', wasm: 'OrtReleaseLoraAdapter'),
  Operation('addActiveLoraAdapter',
      native: 'RunOptionsAddActiveLoraAdapter',
      wasm: 'OrtRunOptionsAddActiveLoraAdapter'),
  Operation('createWebGpuInstance',
      wasm: 'OrtCreateWebGpuInstance',
      note: 'for JavaScript that sets up WebGPU itself'),

  // Wrapped by hand on native, and exported by no WebAssembly build.
  Operation('boundOutputNames', native: 'GetBoundOutputNames'),
  Operation('boundOutputValues', native: 'GetBoundOutputValues'),
  Operation('stringTensorElement',
      native: 'GetStringTensorElement',
      webDerived: true,
      note: 'read out of the whole tensor, which OrtGetTensorData returns'),
  Operation('resizedStringTensorElementBuffer',
      native: 'GetResizedStringTensorElementBuffer'),
  Operation('useCooIndices', native: 'UseCooIndices'),
  Operation('useCsrIndices', native: 'UseCsrIndices'),
  Operation('useBlockSparseIndices', native: 'UseBlockSparseIndices'),
  Operation('allocatorShrink',
      native: 'Shrink', note: 'a member of OrtAllocator rather than OrtApi'),
];

/// Operations written by hand because their shape defeats the table.
///
/// Listed so the coverage check treats them as deliberate rather than missing.
/// What the Asyncify backend refuses on top of what the plain one does.
///
/// There are two WebAssembly backends, not one. The plain build cannot
/// suspend, so every call returns a result. The Asyncify build can, and hands
/// back a promise instead, which a synchronous signature has nowhere to put.
///
/// Binding is the accelerator path by definition: it exists to keep tensors on
/// the device between runs, so a bound run is exactly the case that suspends,
/// and the interface has no asynchronous form of it to fall back to.
///
/// Listed because the support table has one flag for "web" and this is the
/// difference it cannot express. Without it, the table says these work on the
/// web, `WasmCalls` agrees, and the Asyncify backend that the WebGPU and WebNN
/// builds actually use refuses them with nothing checking the contradiction.
const asyncifyRefuses = <String>[
  'bindInput',
  'runWithBinding',
];

const handWritten = <String>[
  // Native mutates a session-options object through a setter per field; the
  // wasm build takes every field as a parameter of OrtCreateSessionOptions.
  // No table expresses that, so each backend applies the options its own way.
  'applySessionOptions',
];

/// Prefixes the wasm API drops that the C API spells out.
///
/// Enough to match 25 of the 40 exported functions by rule, which is what
/// keeps [correspondence] to the ones that genuinely differ.
const _prefixes = ['Ort', 'OrtTraining'];
const _scopes = ['', 'Session', 'SessionOptions'];

/// The native name a wasm function matches by rule, or null.
String? autoMatched(String wasmName, Set<String> nativeNames) {
  for (final prefix in _prefixes) {
    if (!wasmName.startsWith(prefix)) continue;
    final bare = wasmName.substring(prefix.length);
    for (final scope in _scopes) {
      final candidate = '$scope$bare';
      if (nativeNames.contains(candidate)) return candidate;
    }
  }
  return nativeNames.contains(wasmName) ? wasmName : null;
}

/// Everything wrong with the table, as messages. Empty means it is correct.
///
/// Checks both directions. A name that no longer exists is a rename upstream;
/// a function in neither the table nor [autoMatched] is a new capability that
/// nobody has decided about yet.
List<String> verify({
  required Set<String> nativeNames,
  required Set<String> wasmNames,
}) {
  final problems = <String>[];

  for (final operation in correspondence) {
    for (final name in [
      if (operation.native != null) operation.native!,
      ...operation.nativeAlso,
    ]) {
      if (!nativeNames.contains(name)) {
        problems.add(
          '${operation.name}: the C API has no $name. It was renamed or '
          'removed upstream; fix the name in tool/src/seam.dart.',
        );
      }
    }
    final wasm = operation.wasm;
    if (wasm != null && !wasmNames.contains(wasm)) {
      problems.add(
        '${operation.name}: the WebAssembly build exports no $wasm. It was '
        'renamed or removed upstream; fix the name in tool/src/seam.dart.',
      );
    }
  }

  final claimed = {
    for (final operation in correspondence)
      if (operation.wasm != null) operation.wasm!,
  };
  for (final name in wasmNames) {
    if (claimed.contains(name)) continue;
    if (autoMatched(name, nativeNames) != null) continue;
    problems.add(
      '$name is exported by the WebAssembly build, matches no C API name by '
      'rule, and is not in tool/src/seam.dart. Add an entry saying what it '
      'corresponds to, or that it is web only.',
    );
  }

  return problems;
}
