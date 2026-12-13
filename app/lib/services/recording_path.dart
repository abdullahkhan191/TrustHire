/// Where a voice note is written while it is being recorded.
///
/// A conditional export, as with `browser_location.dart`: a phone needs a real
/// file path, and a browser ignores it.
library;

export 'recording_path_device.dart'
    if (dart.library.js_interop) 'recording_path_web.dart';
