import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final connectivityProvider = StreamProvider<ConnectivityResult>((ref) async* {
  final connectivity = Connectivity();

  final initialList = await connectivity.checkConnectivity();

  final initial = initialList.isNotEmpty
      ? initialList.first
      : ConnectivityResult.none;

  yield initial;

  yield* connectivity.onConnectivityChanged.map((list) {

    return list.isNotEmpty ? list.first : ConnectivityResult.none;
  });
});
