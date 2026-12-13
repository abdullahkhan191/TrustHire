import 'package:path_provider/path_provider.dart';

Future<String> recordingPath() async =>
    '${(await getTemporaryDirectory()).path}/voice-note.m4a';
