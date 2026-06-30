// import 'package:flutter/services.dart';
// import 'package:local_auth/local_auth.dart';
//
// import '../../logger/talker.dart';
//
// class BiometricManager {
//   final LocalAuthentication _auth = LocalAuthentication();
//
//   Future<bool> isDeviceSupported() async {
//     try {
//       final isSupported = await _auth.isDeviceSupported();
//       MyTalker.instance.info('Device supported: $isSupported');
//       return isSupported;
//     } catch (e, stackTrace) {
//       MyTalker.instance.error('Error checking device support',
//           error: e, stackTrace: stackTrace);
//       return false;
//     }
//   }
//
//   Future<bool> canCheckBiometrics() async {
//     try {
//       final canCheck = await _auth.canCheckBiometrics;
//       MyTalker.instance.info('Can check biometrics: $canCheck');
//       return canCheck;
//     } catch (e, stackTrace) {
//       MyTalker.instance
//           .error('Error checking biometrics', error: e, stackTrace: stackTrace);
//       return false;
//     }
//   }
//
//   Future<List<BiometricType>> getAvailableBiometrics() async {
//     try {
//       final biometrics = await _auth.getAvailableBiometrics();
//       MyTalker.instance.info('Available biometrics: $biometrics');
//       return biometrics;
//     } catch (e, stackTrace) {
//       MyTalker.instance.error('Error fetching available biometrics',
//           error: e, stackTrace: stackTrace);
//       return [];
//     }
//   }
//
//   Future<bool> authenticate({bool biometricOnly = false}) async {
//     try {
//       final method = biometricOnly ? 'Biometric-only' : 'Any method';
//       MyTalker.instance.info('Authentication started: $method');
//       final result = await _auth.authenticate(
//         localizedReason: biometricOnly
//             ? 'Scan your fingerprint or face to authenticate'
//             : 'Authenticate using biometrics or device credentials',
//         options: AuthenticationOptions(
//           stickyAuth: true,
//           biometricOnly: biometricOnly,
//         ),
//       );
//       MyTalker.instance
//           .info('Authentication result: ${result ? "Success" : "Failure"}');
//       return result;
//     } on PlatformException catch (e, stackTrace) {
//       MyTalker.instance
//           .error('Authentication error', error: e, stackTrace: stackTrace);
//       return false;
//     }
//   }
//
//   Future<void> cancelAuthentication() async {
//     try {
//       await _auth.stopAuthentication();
//       MyTalker.instance.info('Authentication canceled');
//     } catch (e, stackTrace) {
//       MyTalker.instance.error('Error canceling authentication',
//           error: e, stackTrace: stackTrace);
//     }
//   }
// }
