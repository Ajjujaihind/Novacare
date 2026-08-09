import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'talker.g.dart';

final Talker appTalker = TalkerFlutter.init(
  logger: TalkerLogger(),
);

@riverpod
Talker talker(Ref ref) => appTalker;