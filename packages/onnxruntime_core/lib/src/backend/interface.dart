/// The boundary between the shared code and a backend.
///
/// One interface, taking Dart types. Each backend marshals in whatever way
/// suits it: the FFI backend with `Arena` and `toNativeUtf8`, the WebAssembly
/// backend by writing into the emscripten heap. Nothing above this line touches
/// bytes, pointer widths or byte order.
///
/// Only genuine runtime handles cross as [OrtPtr]. Everything else, model
/// bytes, tensor data, shapes and names, crosses as Dart values.
///
/// The shape follows the WebAssembly export set, because that is the smaller of
/// the two and an interface either side cannot implement is no use. It is not
/// the ceiling of the public API: calls only native can make live on the FFI
/// backend and are exposed with `@NativeOnly`.
library;

import 'dart:typed_data';

import '../annotations.dart';
import 'raw_interface.g.dart';
import 'types.dart';

/// The calls both backends can make.
///
/// Failures throw `OrtException`. The C API returns a status that has to be
/// read and released, and the backend does that; nothing above this line sees
/// a status code.
abstract interface class OrtCalls implements OrtRawCalls {
  /// Prepares the runtime. Safe to call more than once.
  void init({int loggingLevel});

  /// The version of ONNX Runtime that is loaded, such as `1.29.0`.
  String runtimeVersion();

  /// The execution providers this build was compiled with.
  List<String> availableProviders();

  /// Loads an execution provider plugin from [path], under [name].
  ///
  /// No ordering constraint: a provider registered now is available to every
  /// session created afterwards, which is what lets one be downloaded at run
  /// time. It does mutate the environment, so do not race it against session
  /// creation on another isolate.
  void registerProviderLibrary({required String name, required String path});

  /// Unloads the plugin registered under [name].
  void unregisterProviderLibrary(String name);

  OrtPtr createSessionOptions();

  void appendExecutionProvider(
    OrtPtr options,
    String name,
    Map<String, String> configuration,
  );

  /// The devices the execution providers offer, one or more per provider.
  ///
  /// They belong to the environment and are not released. On the web this needs
  /// ONNX Runtime 1.31.
  List<OrtPtr> executionDevices();

  /// The name of the execution provider that offers [device].
  ///
  /// On the web this needs ONNX Runtime 1.31.
  String executionDeviceProvider(OrtPtr device);

  /// Appends the provider that offers [devices], choosing it by them.
  ///
  /// They all have to belong to one provider. On the web this needs ONNX
  /// Runtime 1.31.
  void appendExecutionDevices(
    OrtPtr options,
    List<OrtPtr> devices,
    Map<String, String> configuration,
  );

  void addSessionConfigEntry(OrtPtr options, String key, String value);

  /// Loads a library of custom operators into these options.
  ///
  /// A model can name operators ONNX Runtime does not have, and this is how
  /// they arrive. The library is opened by path, so a package shipping one as
  /// a code asset finds its path with `libraryPathOf`.
  void addCustomOpsLibrary(OrtPtr options, String path);

  void addFreeDimensionOverride(OrtPtr options, String name, int dimension);

  /// Threads ONNX Runtime may use within a single operator.
  void setIntraOpNumThreads(OrtPtr options, int threads);

  /// Threads ONNX Runtime may use across independent branches of the graph.
  void setInterOpNumThreads(OrtPtr options, int threads);

  void setOptimizationLevel(OrtPtr options, OrtOptimizationLevel level);

  void setExecutionMode(OrtPtr options, OrtExecutionMode mode);

  void setLogLevel(OrtPtr options, OrtLogLevel level);

  void setLogId(OrtPtr options, String id);

  /// Writes the optimised graph to [path], for inspection or to load instead.
  void setOptimizedModelPath(OrtPtr options, String path);

  /// Turns on profiling, writing to files starting with [pathPrefix].
  void enableProfiling(OrtPtr options, String pathPrefix);

  void setDeterministicCompute(OrtPtr options, {required bool deterministic});

  void setMemoryPattern(OrtPtr options, {required bool enabled});

  void setCpuMemoryArena(OrtPtr options, {required bool enabled});

  void releaseSessionOptions(OrtPtr options);

  /// Creates a session from a model already in memory.
  ///
  /// Only from bytes. Loading by path would mean `ORTCHAR_T`, which is UTF-16
  /// on Windows, for no gain over reading the file first.
  OrtPtr createSession(Uint8List model, OrtPtr options);

  void releaseSession(OrtPtr session);

  (int inputs, int outputs) inputOutputCount(OrtPtr session);

  OrtTensorMeta inputOutputMetadata(
    OrtPtr session,
    int index, {
    required bool input,
  });

  /// Creates a tensor holding a copy of [data].
  ///
  /// The C call borrows its buffer rather than copying, so the backend owns a
  /// copy for as long as the tensor lives. Keeping that inside the backend is
  /// what stops the most dangerous rule in the C API from reaching the API.
  OrtPtr createTensor(OrtElementType type, TypedData data, List<int> shape);

  /// Creates a string tensor holding [values] in row-major order.
  ///
  /// Strings are stored out of line rather than in `raw_data`, so they cannot
  /// go through [createTensor].
  OrtPtr createStringTensor(List<String> values, List<int> shape);

  /// Reads a tensor's type, shape and contents.
  OrtTensorView tensorData(OrtPtr tensor);

  /// Reads a string tensor's contents in row-major order.
  List<String> stringTensorData(OrtPtr tensor);

  void releaseTensor(OrtPtr tensor);

  OrtPtr createRunOptions();

  void addRunConfigEntry(OrtPtr runOptions, String key, String value);

  void releaseRunOptions(OrtPtr runOptions);

  /// A LoRA adapter from the contents of an `.onnx_adapter` file, which are
  /// copied.
  ///
  /// On the web this needs ONNX Runtime 1.31.
  OrtPtr createLoraAdapter(Uint8List adapter);

  void releaseLoraAdapter(OrtPtr adapter);

  /// Applies [adapter] to runs made with [runOptions].
  ///
  /// It has to stay alive for as long as they are used.
  void addActiveLoraAdapter(OrtPtr runOptions, OrtPtr adapter);

  /// Runs [session], returning one tensor per name in [outputNames].
  ///
  /// The returned tensors are owned by the caller.
  List<OrtPtr> run(
    OrtPtr session,
    Map<String, OrtPtr> inputs,
    List<String> outputNames,
    OrtPtr runOptions,
  );

  OrtPtr createBinding(OrtPtr session);

  void bindInput(OrtPtr binding, String name, OrtPtr tensor);

  void bindOutput(OrtPtr binding, String name, OrtPtr tensor);

  void clearBoundInputs(OrtPtr binding);

  void clearBoundOutputs(OrtPtr binding);

  void runWithBinding(OrtPtr session, OrtPtr binding, OrtPtr runOptions);

  void releaseBinding(OrtPtr binding);

  /// Stops profiling and returns the file it was written to.
  String? endProfiling(OrtPtr session);

  // Wrapped by hand in manual.dart, so the generator cannot declare them.

  /// `GetBoundOutputNames`
  ///
  /// The names bound to [binding] as outputs, in the order they were bound.
  @NativeOnly('the WebAssembly build exports no such call')
  List<String> boundOutputNames(OrtPtr binding);

  /// `GetBoundOutputValues`
  ///
  /// The values bound to [binding] as outputs. Each is the caller's to release.
  @NativeOnly('the WebAssembly build exports no such call')
  List<OrtPtr> boundOutputValues(OrtPtr binding);

  /// `GetStringTensorElement`
  ///
  /// One string out of a string tensor.
  String stringTensorElement(OrtPtr tensor, int index);

  /// `GetResizedStringTensorElementBuffer`
  ///
  /// Resizes one element of a string tensor and returns where to write it.
  ///
  /// Valid until the tensor is released or the element is resized again.
  @NativeOnly('the WebAssembly build exports no such call')
  OrtPtr resizedStringTensorElementBuffer(
      OrtPtr tensor, int index, int lengthInBytes);

  /// `UseCooIndices`
  ///
  /// Gives a sparse tensor its COO indices without copying them.
  ///
  /// [indices] has to outlive the tensor.
  @NativeOnly('the WebAssembly build exports no such call')
  void useCooIndices(OrtPtr tensor, OrtPtr indices, int count);

  /// `UseCsrIndices`
  ///
  /// Gives a sparse tensor its CSR indices without copying them.
  ///
  /// [inner] and [outer] have to outlive the tensor.
  @NativeOnly('the WebAssembly build exports no such call')
  void useCsrIndices(OrtPtr tensor, OrtPtr inner, int innerCount, OrtPtr outer,
      int outerCount);

  /// `UseBlockSparseIndices`
  ///
  /// Gives a sparse tensor its block-sparse indices without copying them.
  ///
  /// [indices] has to outlive the tensor.
  @NativeOnly('the WebAssembly build exports no such call')
  void useBlockSparseIndices(
      OrtPtr tensor, List<int> indicesShape, OrtPtr indices);

  /// `Shrink`
  ///
  /// Gives unused arena memory back to the system.
  ///
  /// False for an allocator that has no way to.
  @NativeOnly('the WebAssembly build exports no such call')
  bool allocatorShrink(OrtPtr allocator);
}

/// Creating a session on a backend where that can suspend.
///
/// Only the Asyncify builds of the WebAssembly runtime, where setting up the
/// GPU happens during session creation and the synchronous entry point has no
/// way to wait for it. Separate from [OrtCalls] so a backend that cannot
/// suspend does not have to pretend it might.
abstract interface class OrtAsyncSessionCalls {
  /// Creates a session, awaiting the runtime if it suspends.
  Future<OrtPtr> createSessionAsync(Uint8List model, OrtPtr options);
}

/// Running a model without blocking the isolate.
///
/// Separate from [OrtCalls] deliberately. The WebAssembly build exports no
/// asynchronous run, and folding this into the seam would either make it
/// unimplementable on the web or force the native side to fake it.
abstract interface class OrtAsyncCalls {
  /// Runs [session], completing with one tensor per name in [outputNames].
  ///
  /// The returned tensors are owned by the caller.
  Future<List<OrtPtr>> runAsync(
    OrtPtr session,
    Map<String, OrtPtr> inputs,
    List<String> outputNames,
    OrtPtr runOptions,
  );
}
