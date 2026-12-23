/// One small model, embedded so the shared tests need no filesystem.
///
/// The corpus lives in the submodule and is read with `dart:io`, which the
/// browser has no equivalent of. Rather than making the portable tests
/// unportable, the smallest model that exercises a real graph is carried here:
/// abs_free_dimensions.onnx, 137 bytes, a single Abs over a float tensor with free
/// dimensions.
///
/// Free dimensions matter: they make the input shape the caller's choice, so
/// one model serves every shape the tests want to try.
library;

import 'dart:convert';
import 'dart:typed_data';

/// The model, ready to hand to `Session.fromBytes`.
Uint8List absModel() => base64.decode(_absModel);

/// Its single input and output names, from the graph itself.
const absInput = 'x';
const absOutput = 'y';

const _absModel =
    'CAMSDGJhY2tlbmQtdGVzdDpzCgsKAXgSAXkiA0FicxIIdGVzdF9hYnNaOQoBeBI0'
    'CjIIARIuChISBERpbTEaCkRBVEFfQkFUQ0gKFBIERGltMhoMREFUQV9DSEFOTkVM'
    'CgIIBWIfCgF5EhoKGAgBEhQKBhIERGltMQoGEgREaW0yCgIIBUICEAk=';

/// A model taking LoRA parameters, and an adapter that supplies them.
///
/// two_params_lora_model from the submodule: `input_x` times a weight, plus
/// `input_x` times the adapter's two matrices.
Uint8List loraModel() => base64.decode(_loraModel);
Uint8List loraAdapter() => base64.decode(_loraAdapter);

const _loraModel =
    'CAo6xQMKKAoHaW5wdXRfeAoId2VpZ2h0X3gSC21tX291dHB1dF94IgZNYXRNdWwK'
    'LAoHaW5wdXRfeAoMbG9yYV9wYXJhbV9hEgttbV9vdXRwdXRfYSIGTWF0TXVsCjAK'
    'C21tX291dHB1dF9hCgxsb3JhX3BhcmFtX2ISC21tX291dHB1dF9iIgZNYXRNdWwK'
    'JwoLbW1fb3V0cHV0X3gKC21tX291dHB1dF9iEgZvdXRwdXQiA0FkZBIVdHdvX3Bh'
    'cmFtc19sb3JhX21vZGVsKlIIBAgEEAEiQAAAgD8AAABAAABAQAAAgEAAAKBAAADA'
    'QAAA4EAAAABBAAAQQQAAIEEAADBBAABAQQAAUEEAAGBBAABwQQAAgEFCCHdlaWdo'
    'dF94KhQIBAgAEAFCDGxvcmFfcGFyYW1fYSoUCAAIBBABQgxsb3JhX3BhcmFtX2Ja'
    'GQoHaW5wdXRfeBIOCgwIARIICgIIBAoCCARaIQoMbG9yYV9wYXJhbV9hEhEKDwgB'
    'EgsKAggECgUSA2RpbVohCgxsb3JhX3BhcmFtX2ISEQoPCAESCwoFEgNkaW0KAggE'
    'YhgKBm91dHB1dBIOCgwIARIICgIIBAoCCARCAhAV';

const _loraAdapter =
    'DAAAAFRPUlQAAAAAjP///wEAAAABAAAAAQAAAAQAAAACAAAAaAAAAAQAAACs////'
    'PAAAACAAAAABAAAABAAAABAAAAAAAOBAAAAAQQAAEEEAACBBAgAAAAEAAAAAAAAA'
    'BAAAAAAAAAAAAAAADAAAAGxvcmFfcGFyYW1fYgAAAAAMABQABAAIAAwAEAAMAAAA'
    'PAAAACAAAAABAAAABAAAABAAAAAAAEBAAACAQAAAoEAAAMBAAgAAAAQAAAAAAAAA'
    'AQAAAAAAAAAAAAAADAAAAGxvcmFfcGFyYW1fYQAAAAA=';
