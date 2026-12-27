import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:memora/infrastructure/time/ntp_synchronized_app_clock.dart';

final appDisplayNameProvider = Provider<String>((ref) => 'memora');

final appClockProvider = Provider<AppClock>((ref) => NtpSynchronizedAppClock());
