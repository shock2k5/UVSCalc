
import 'dart:async';

class Model {
  String playerOneName = "P1", playerTwoName = "P2", lifeChanges = "";
  int playerOneCurrentLife = 25,
      playerTwoCurrentLife = 25,
      playerOneMaxLife = 25,
      playerOneSliderMax = 40,
      playerOneSliderMin = 10,
      playerOneCounter = 0,
      playerTwoMaxLife = 25,
      playerTwoSliderMax = 40,
      playerTwoSliderMin = 10,
      playerTwoCounter = 0,
      speed = 4,
      damage = 5,
      timeLeftInRound = 0,
      p1Counter = 0, p2Counter = 0,
      maxTimeLeftInRound = 3600;
  bool isTimerRunning = false;
  late Timer timer;


  void updatePlayerLife() {}

  void fullBlock() {}

  void halfBlock() {}

  void unblocked() {}

  getModel() {
    return this;
  }

  void startTimer() {
    timeLeftInRound = maxTimeLeftInRound;
  }

  void resetMatch() {
    timeLeftInRound = maxTimeLeftInRound;
    isTimerRunning = false;
    resetGame();
  }

  void resetGame() {
    playerOneCurrentLife = playerOneMaxLife;
    playerTwoCurrentLife = playerTwoMaxLife;
    speed = 4;
    damage = 5;
    lifeChanges = "";
    playerOneCounter = 0;
    playerTwoCounter = 0;
  }

  void appendLifeChanges(String append) {
    lifeChanges += append;
  }
}
