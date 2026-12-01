import '../models/player.dart';

enum AppStartupStatus {
  initializing,
  databaseInitializing,
  playerLoading,
  loadingData,
  ready,
  error,
}

class AppStartupState {
  const AppStartupState.initializing()
    : status = AppStartupStatus.initializing,
      player = null,
      errorMessage = null;

  const AppStartupState.databaseInitializing()
    : status = AppStartupStatus.databaseInitializing,
      player = null,
      errorMessage = null;

  const AppStartupState.playerLoading()
    : status = AppStartupStatus.playerLoading,
      player = null,
      errorMessage = null;

  const AppStartupState.loadingData()
    : status = AppStartupStatus.loadingData,
      player = null,
      errorMessage = null;

  const AppStartupState.ready(Player this.player)
    : status = AppStartupStatus.ready,
      errorMessage = null;

  const AppStartupState.error(String this.errorMessage)
    : status = AppStartupStatus.error,
      player = null;

  final AppStartupStatus status;
  final Player? player;
  final String? errorMessage;

  bool get isReady => status == AppStartupStatus.ready;
}
