import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:code_name_maverick/screens/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:code_name_maverick/constants/colors.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:stroke_text/stroke_text.dart';
import 'package:logger/logger.dart';

import '../constants/strings.dart';
import '../model/model.dart';

class CalcFace1 extends StatefulWidget {
  const CalcFace1({super.key});

  @override
  State<CalcFace1> createState() => _CalcFace1State();
}

enum ModifiedStat { speed, damage }

class _CalcFace1State extends State<CalcFace1> {
  double turns = 0.0;
  bool editingMaxLife = true,
      isPlayerOneDefending = true,
      showMaxLife = false,
      rolling = false,
      showCounters = false,
      editingPlayerOneCounters = false,
      editingPlayerTwoCounters = false;
  Color playerOneBackgroundColor = Colors.transparent;
  Color playerTwoBackgroundColor = Colors.transparent;
  AssetImage currentDieFace = const AssetImage(dieIconPath),
      imgDeathSymbol = const AssetImage(deathIconPath);
  String strCurrAtkZoneImgPath = highAttackPath,
      strCurrAtkZone = highAttackZone;
  Random random = Random(DateTime.now().millisecond);
  Model model = Model();
  Logger log = Logger();
  int counter = 0;
  ModifiedStat statToModify = ModifiedStat.speed;
  Color damageColor = myHeroDarkBlue;
  final player = AudioPlayer();
  late Size screenSize;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.landscapeRight, DeviceOrientation.landscapeLeft]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    screenSize = MediaQuery.sizeOf(context);
    log.d(screenSize.height);
    log.d(screenSize.width);
    return Scaffold(
      backgroundColor: myHeroDarkGrey,
      body: lifeSpeedDamageCounterLayout(context),
    );
  }

  Widget lifeSpeedDamageCounterLayout(BuildContext context) {
    return Column(children: [
      Expanded(
          flex: 14,
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                getLifeColumn(context),
                if (showCounters) getCounters(model),
                getVerticalSettingsIcons(context),
                getSpeedDamageCounters(context),
              ])),
      Expanded(flex: 4, child: getBlockButtonsHorizontal()),
    ]);
  }

  Widget getSpeedDamageCounters(BuildContext context) {
    return Expanded(
        //Speed Damage Counters
        flex: 6,
        child: AnimatedRotation(
          turns: turns,
          duration: const Duration(milliseconds: 500),
          child: Column(
            children: [
              getSpeedTracker(context),
              getSwapSpeedDamageButton(context),
              getDamageTracker(context),
            ],
          ),
        ));
  }

  Widget getLifeColumn(BuildContext context) {
    return Expanded(
        //Life Counters
        flex: 7,
        child: Center(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center, //Life Counters
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
              getPlayerOneLifeBar(),
              getLifeBarButtons(),
              getPlayerTwoLifeBar()
            ])));
  }

  openSettingsMenu() {
    model.playerOneSliderMax = model.playerOneMaxLife + 20;
    model.playerOneSliderMin = model.playerOneMaxLife - 20;
    model.playerTwoSliderMax = model.playerTwoMaxLife + 20;
    model.playerTwoSliderMin = model.playerTwoMaxLife - 20;
    Navigator.push(context,
        MaterialPageRoute(builder: (context) => SettingsMenu(model: model)));
  }

  Widget getVerticalSettingsIcons(BuildContext context) {
    return Expanded(
        flex: (showCounters) ? 2 : 2,
        child:
            Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          GestureDetector(
              onHorizontalDragEnd: (details) {
                openSettingsMenu();
              },
              child: InkWell(
                //Settings
                child: Icon(Icons.settings,
                    color: myHeroOffWhite, size: screenSize.width / 17),
                onTap: () {
                  openSettingsMenu();
                },
              )),
          InkWell(
            child: Icon(Icons.receipt_long,
                color: myHeroOffWhite, size: screenSize.width / 17),
            onTap: () {
              openReceiptDialog();
            },
          ),
          (!model.isTimerRunning)
              ? InkWell(
                  child: Icon(Icons.access_time_rounded,
                      color: myHeroOffWhite, size: screenSize.width / 17),
                  onTap: () {
                    setState(() {
                     startTimer();
                    });
                  },
                )
              : Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: myHeroOffWhite),
                      borderRadius: BorderRadius.all(
                          Radius.circular(screenSize.width / 0))),
                  child: Text(
                    showTimeLeftInRound(model),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: myHeroOffWhite, fontSize: screenSize.width / 26),
                  )),
          InkWell(
            //Die Roll
            child: Ink.image(
              image: currentDieFace,
              height: screenSize.width / 17,
              width: screenSize.width / 17,
            ),
            onTap: () async {
              if (rolling) return;
              rolling = true;
              player.play(AssetSource(soundPathDieRoll));
              Timer.periodic(const Duration(milliseconds: 100), (timer) {
                counter++;
                setState(() {
                  currentDieFace = AssetImage(getRandomDieFace());
                });
                if (counter > 10) {
                  timer.cancel();
                  setState(() {
                    counter = 0;
                  });
                  Future.delayed(const Duration(seconds: 3), () {
                    setState(() {
                      currentDieFace = const AssetImage(dieIconPath);
                      rolling = false;
                    });
                  });
                }
              });
            },
          ),
          InkWell(
            //Reset Life
            child: Icon(Icons.settings_backup_restore_rounded,
                color: myHeroOffWhite, size: screenSize.width / 17),
            onTap: () {
              Fluttertoast.showToast(
                  msg:
                      "Double Tap for Game Reset.\nLong Press for Match Reset\n^(w/ Timer Reset)^",
                  toastLength: Toast.LENGTH_LONG,
                  gravity: ToastGravity.CENTER,
                  timeInSecForIosWeb: 1,
                  backgroundColor: Colors.black,
                  textColor: Colors.white,
                  fontSize: screenSize.width / 50);
            },
            onDoubleTap: () {
              setState(() {
                model.resetGame();
              });
            },
            onLongPress: () {
              setState(() {
                model.resetMatch();
              });
            },
          ),
        ]));
  }

  Widget returnDieIcon() {
    return InkWell(
      child: Ink.image(
        image: currentDieFace,
        height: screenSize.width / 17,
        width: screenSize.width / 17,
      ),
      onTap: () {
        setState(() {});
      },
    );
  }

  Widget getSpeedTracker(BuildContext context) {
    return Expanded(
        flex: 6,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
                flex: 2,
                child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(width: 0),
                        borderRadius:
                            BorderRadius.circular(screenSize.width / 16),
                        gradient:
                            getGradientDiagonal(defaultGradientColorsListP1)),
                    child: TextButton(
                        style: ButtonStyle(
                            side: WidgetStatePropertyAll(BorderSide(
                          width: screenSize.width / 160,
                          color: Colors.black,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ))),
                        onPressed: () {
                          setState(() {
                            model.speed--;
                          });
                        },
                        child: getMinusIcon()))),
            Expanded(
                flex: 4,
                child: InkWell(
                  child: Stack(
                    children: [
                      Center(
                        child: Image(
                          image: AssetImage(strCurrAtkZoneImgPath),
                        ),
                      ),
                      Center(
                          child: StrokeText(
                        text: (model.speed.toString()),
                        textAlign: TextAlign.center,
                        textStyle: TextStyle(
                            fontSize: screenSize.width / 16,
                            fontFamily: 'Calistoga',
                            color: myHeroOffWhite),
                        strokeColor: Colors.black,
                        strokeWidth: screenSize.width / 160,
                      )),
                    ],
                  ),
                  onTap: () {
                    setState(() {
                      if (strCurrAtkZoneImgPath.compareTo(highAttackPath) ==
                          0) {
                        strCurrAtkZoneImgPath = midAttackPath;
                        strCurrAtkZone = midAttackZone;
                      } else if (strCurrAtkZoneImgPath
                              .compareTo(midAttackPath) ==
                          0) {
                        strCurrAtkZoneImgPath = lowAttackPath;
                        strCurrAtkZone = lowAttackZone;
                      } else {
                        strCurrAtkZoneImgPath = highAttackPath;
                        strCurrAtkZone = highAttackZone;
                      }
                    });
                  },
                  onLongPress: () {
                    setState(() {
                      strCurrAtkZoneImgPath = highAttackPath;
                      strCurrAtkZone = highAttackZone;
                    });
                  },
                )),
            Expanded(
                flex: 2,
                child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(width: 0),
                        borderRadius:
                            BorderRadius.circular(screenSize.width / 16),
                        gradient:
                            getGradientDiagonal(defaultGradientColorsListP1)),
                    child: TextButton(
                        style: ButtonStyle(
                            side: WidgetStatePropertyAll(BorderSide(
                          width: screenSize.width / 160,
                          color: Colors.black,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ))),
                        onPressed: () => {
                              setState(() {
                                model.speed++;
                              })
                            },
                        child: getPlusIcon()))),
          ],
        ));
  }

  Widget getDamageTracker(BuildContext context) {
    return Expanded(
        flex: 6,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
                flex: 2,
                child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(width: 0),
                        borderRadius:
                            BorderRadius.circular(screenSize.width / 16),
                        gradient:
                            getGradientDiagonal(defaultGradientColorsListP2)),
                    child: TextButton(
                        style: ButtonStyle(
                            side: WidgetStatePropertyAll(BorderSide(
                          width: screenSize.width / 160,
                          color: Colors.black,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ))),
                        onPressed: () {
                          setState(() {
                            model.damage--;
                          });
                        },
                        child: getMinusIcon()))),
            Expanded(
                flex: 4,
                child: InkWell(
                    child: Stack(
                  children: [
                    const Center(
                      child: Image(image: AssetImage(damageIconPath)),
                    ),
                    Center(
                        child: StrokeText(
                      text: model.damage.toString(),
                      textAlign: TextAlign.center,
                      textStyle: TextStyle(
                          fontSize: screenSize.width / 16,
                          fontFamily: 'Calistoga',
                          color: myHeroOffWhite),
                      strokeColor: Colors.black,
                      strokeWidth: screenSize.width / 160,
                    )),
                  ],
                ))),
            Expanded(
                flex: 2,
                child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(width: 0),
                        borderRadius:
                            BorderRadius.circular(screenSize.width / 16),
                        gradient:
                            getGradientDiagonal(defaultGradientColorsListP2)),
                    child: TextButton(
                        style: ButtonStyle(
                            side: WidgetStatePropertyAll(BorderSide(
                          width: screenSize.width / 160,
                          color: Colors.black,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ))),
                        onPressed: () {
                          setState(() {
                            model.damage++;
                          });
                        },
                        child: getPlusIcon()))),
          ],
        ));
  }

  String getRandomDieFace() {
    int face = random.nextInt(6);
    switch (face) {
      case 0:
        return dieOnePath;
      case 1:
        return dieTwoPath;
      case 2:
        return dieThreePath;
      case 3:
        return dieFourPath;
      case 4:
        return dieFivePath;
      case 5:
        return dieSixPath;
    }
    log.d(
        "The getRandomDieFace() method has failed to return a value from the switch. Returning default face.");
    return dieIconPath;
  }

  Future openReceiptDialog() => showDialog(
      context: context,
      builder: (context) => AlertDialog(
          title: const Text('Life Changes'),
          content: SingleChildScrollView(child: Text(model.lifeChanges))));

  String showTimeLeftInRound(Model model) {
    String sec = (model.timeLeftInRound % 60).toString().padLeft(2, '0');
    return "${model.timeLeftInRound ~/ 60}:$sec";
  }

  Widget getBlockButtonsHorizontal() {
    return AnimatedRotation(
        turns: turns,
        duration: const Duration(milliseconds: 500),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: getFullBlockButton()),
            Expanded(child: getHalfBlockButton()),
            Expanded(child: getHitButton()),
          ],
        ));
  }

  toggleMax() {
    setState(() {
      editingMaxLife = !editingMaxLife;
    });
  }

  toggleCounters() {
    setState(() {
      showCounters = !showCounters;
      if (!showCounters) {
        editingPlayerOneCounters = editingPlayerTwoCounters = false;
      }
    });
  }

  Widget getMinusIcon() {
    return StrokeText(
      text: strMinus,
      textStyle: TextStyle(
          fontSize: screenSize.width / 16,
          fontFamily: "Calistoga",
          color: myHeroOffWhite),
      strokeColor: Colors.black,
      strokeWidth: screenSize.width / 140,
      textAlign: TextAlign.center,
    );
  }

  Widget getPlusIcon() {
    return Align(
        alignment: Alignment.center,
        child: StrokeText(
          text: strPlus,
          textAlign: TextAlign.center,
          textStyle: TextStyle(
              fontSize: screenSize.width / 16,
              fontFamily: "Calistoga",
              color: myHeroOffWhite),
          strokeColor: Colors.black,
          strokeWidth: screenSize.width / 140,
        ));
  }

  getPlayerOneLifeBar() {
    return Expanded(
        child: AnimatedRotation(
      //Player 1
      turns: turns,
      duration: const Duration(milliseconds: 500),
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(width: screenSize.width / 160),
            borderRadius: BorderRadius.circular(screenSize.width / 26),
            gradient: (isPlayerOneDefending)
                ? ((!editingPlayerOneCounters)
                    ? getGradientHorizontal(defaultGradientColorsListP1)
                    : getGradientHorizontal(
                        defaultGradientColorsListP1CountersActive))
                : getGradientHorizontal(defaultGradientColorsOff)),
        child: Row(
          //Minus
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
                flex: 2,
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      if (editingPlayerOneCounters) {
                        if (model.playerOneCounter != 0) {
                          model.playerOneCounter--;
                        }
                      } else if (editingMaxLife) {
                        model.playerOneMaxLife--;
                        if (model.playerOneCurrentLife >
                            model.playerOneMaxLife) {
                          model.playerOneCurrentLife = model.playerOneMaxLife;
                        }
                      } else {
                        model.playerOneCurrentLife--;
                        //log.d(details.localPosition.dx.toString());
                      }
                    });
                  },
                  child: getMinusIcon(),
                )),
            Expanded(
                //P1 Life
                flex: 4,
                child: getPlayerOneLifeTotal(model)),
            Expanded(
                flex: 2,
                child: TextButton(
                  //increment p1 Life Bar
                  onPressed: () {
                    setState(() {
                      if (editingPlayerOneCounters) {
                        model.playerOneCounter++;
                      } else if (editingMaxLife) {
                        model.playerOneMaxLife++;
                      } else if (model.playerOneCurrentLife <
                          model.playerOneMaxLife) {
                        model.playerOneCurrentLife++;
                        //log.d(details.localPosition.dx.toString());
                      }
                    });
                  },
                  child: getPlusIcon(),
                )),
          ],
          //Life
          //Plus
        ),
      ),
    ));
  }

  getPlayerTwoLifeBar() {
    return Expanded(
        child: AnimatedRotation(
            //Player 1
            turns: turns,
            duration: const Duration(milliseconds: 500),
            child: Container(
                decoration: BoxDecoration(
                    border: Border.all(width: screenSize.width / 160),
                    borderRadius: BorderRadius.circular(screenSize.width / 26),
                    gradient: (!isPlayerOneDefending)
                        ? LinearGradient(
                            colors: (!editingPlayerTwoCounters)
                                ? defaultGradientColorsListP2
                                : defaultGradientColorsListP2CountersActive,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight)
                        : LinearGradient(
                            colors: (!editingPlayerTwoCounters)
                                ? defaultGradientColorsOff
                                : defaultGradientColorsOff,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight)),
                child: Row(
                  //Minus
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                        flex: 2,
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              if (editingPlayerTwoCounters) {
                                if (model.playerTwoCounter != 0) {
                                  model.playerTwoCounter--;
                                }
                              } else if (editingMaxLife) {
                                model.playerTwoMaxLife--;
                                if (model.playerTwoCurrentLife >
                                    model.playerTwoMaxLife) {
                                  model.playerTwoCurrentLife =
                                      model.playerTwoMaxLife;
                                }
                              } else {
                                model.playerTwoCurrentLife--;
                              }
                              //log.d(details.localPosition.dx.toString());
                            });
                          },
                          child: getMinusIcon(),
                        )),
                    Expanded(flex: 4, child: getPlayerTwoLifeTotal(model)),
                    Expanded(
                        flex: 2,
                        child: TextButton(
                          //Max Life ON
                          onPressed: () {
                            setState(() {
                              if (editingPlayerTwoCounters) {
                                model.playerTwoCounter++;
                              } else if (editingMaxLife) {
                                model.playerTwoMaxLife++;
                              } else if (model.playerTwoCurrentLife <
                                  model.playerTwoMaxLife) {
                                model.playerTwoCurrentLife++;
                                //log.d(details.localPosition.dx.toString());
                              }
                            });
                          },
                          child: getPlusIcon(),
                        ))
                  ],
                  //Life
                  //Plus
                ))));
  }

  getLifeBarButtons() {
    return Expanded(
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          Expanded(
              //Toggle Life Button
              child: AnimatedRotation(
                  turns: turns,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                      decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(screenSize.width / 8),
                          gradient: LinearGradient(
                              colors: (editingMaxLife)
                                  ? defaultGradientColorsListP1
                                  : defaultGradientColorsOff,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight)),
                      child: TextButton(
                        style: ButtonStyle(
                            side: WidgetStatePropertyAll(BorderSide(
                          width: screenSize.width / 160,
                          color: Colors.black,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ))),
                        onPressed: toggleMax,
                        onLongPress: startGame,
                        child: StrokeText(
                          text: (editingMaxLife)
                              ? strMaxLifeTwoLine
                              : strCurrLife,
                          strokeColor: Colors.black,
                          strokeWidth: screenSize.width / 160,
                          textAlign: TextAlign.center,
                          textStyle: TextStyle(
                            fontSize: screenSize.width / 28,
                            fontFamily: 'Calistoga',
                            color: myHeroOffWhite,
                          ),
                        ),
                      )))),
          Expanded(
              //Counters Button
              child: AnimatedRotation(
                  turns: turns,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                      decoration: BoxDecoration(
                          border: Border.all(width: 0),
                          borderRadius: BorderRadius.circular(screenSize.width),
                          gradient: (showCounters)
                              ? getGradientDiagonal(defaultGradientCounters)
                              : getGradientDiagonal(defaultGradientColorsOff)),
                      child: TextButton(
                          style: ButtonStyle(
                              side: WidgetStatePropertyAll(BorderSide(
                            width: screenSize.width / 160,
                            color: Colors.black,
                            strokeAlign: BorderSide.strokeAlignCenter,
                          ))),
                          onPressed: toggleCounters,
                          child: StrokeText(
                            textStyle: TextStyle(
                                fontSize: screenSize.width / 50,
                                fontFamily: 'Calistoga',
                                color: myHeroOffWhite),
                            strokeColor: Colors.black,
                            strokeWidth: screenSize.width / 160,
                            textAlign: TextAlign.center,
                            text: strCounters,
                          ))))),
          Expanded(
              //Flip Button
              child: AnimatedRotation(
                  turns: turns,
                  duration: const Duration(milliseconds: 500),
                  child: TextButton(
                      style: ButtonStyle(
                          backgroundColor: const WidgetStatePropertyAll<Color>(
                              Colors.transparent),
                          side: WidgetStatePropertyAll(BorderSide(
                            width: screenSize.width / 160,
                            color: Colors.black,
                            strokeAlign: BorderSide.strokeAlignCenter,
                          ))),
                      onPressed: () {
                        setState(() {
                          turns += 0.5;
                          if (turns % 1.0 == 0.0) {
                            isPlayerOneDefending = true;
                          } else {
                            isPlayerOneDefending = false;
                          }
                        });
                      },
                      child: StrokeText(
                        textStyle: TextStyle(
                            fontSize: screenSize.width / 28,
                            fontFamily: 'Calistoga',
                            color: myHeroOffWhite),
                        strokeColor: Colors.black,
                        strokeWidth: screenSize.width / 160,
                        textAlign: TextAlign.center,
                        text: strFlip,
                      )))),
        ]));
  }

  Widget getCounters(model) {
    return Expanded(
        flex: 2,
        child: Center(
            child: Column(
          children: [
            playerOneCountersCounter(model),
            emptySpaceCountersColumn(),
            playerTwoCountersCounter(model)
          ],
        )));
  }

  Widget playerOneCountersCounter(Model model) {
    return Expanded(
        flex: 1,
        child: AnimatedRotation(
            turns: turns,
            duration: const Duration(milliseconds: 500),
            child: Container(
                decoration: BoxDecoration(
                    border: Border.all(width: screenSize.width / 160),
                    borderRadius: BorderRadius.circular(screenSize.width / 16),
                    gradient: (editingPlayerOneCounters)
                        ? getGradientDiagonal(
                            defaultGradientColorsListP1CountersActive)
                        : getGradientDiagonal(defaultGradientColorsOff)),
                child: TextButton(
                    style: ButtonStyle(
                        side: WidgetStatePropertyAll(BorderSide(
                      width: screenSize.width / 160,
                      color: Colors.black,
                      strokeAlign: BorderSide.strokeAlignCenter,
                    ))),
                    onPressed: () {
                      setState(() {
                        editingPlayerOneCounters = true;
                      });
                    },
                    child: StrokeText(
                      textStyle: TextStyle(
                          fontSize: screenSize.width / 16,
                          fontFamily: 'Calistoga',
                          color: myHeroOffWhite),
                      strokeColor: Colors.black,
                      strokeWidth: screenSize.width / 160,
                      textAlign: TextAlign.center,
                      text: model.playerOneCounter.toString(),
                    )))));
  }

  Widget emptySpaceCountersColumn() {
    return const Spacer(flex: 1);
  }

  Widget playerTwoCountersCounter(Model model) {
    return Expanded(
        flex: 1,
        child: AnimatedRotation(
            turns: turns,
            duration: const Duration(milliseconds: 500),
            child: Container(
                decoration: BoxDecoration(
                    border: Border.all(width: screenSize.width / 160),
                    borderRadius: BorderRadius.circular(screenSize.width / 16),
                    gradient: (editingPlayerTwoCounters)
                        ? getGradientDiagonal(
                            defaultGradientColorsListP2CountersActive)
                        : getGradientDiagonal(defaultGradientColorsOff)),
                child: TextButton(
                    style: ButtonStyle(
                        side: WidgetStatePropertyAll(BorderSide(
                      width: screenSize.width / 160,
                      color: Colors.black,
                      strokeAlign: BorderSide.strokeAlignCenter,
                    ))),
                    onPressed: () {
                      setState(() {
                        editingPlayerTwoCounters = true;
                      });
                    },
                    child: StrokeText(
                      textStyle: TextStyle(
                          fontSize: screenSize.width / 16,
                          fontFamily: 'Calistoga',
                          color: myHeroOffWhite),
                      strokeColor: Colors.black,
                      strokeWidth: screenSize.width / 160,
                      textAlign: TextAlign.center,
                      text: model.playerTwoCounter.toString(),
                    )))));
  }

  Widget getPlayerTwoLifeTotal(Model model) {
    return TextButton(
        onPressed: () {
          setState(() {
            isPlayerOneDefending = false;
            editingPlayerTwoCounters = false;
          });
        },
        style: TextButton.styleFrom(
          foregroundColor: myHeroPurple,
          backgroundColor: playerTwoBackgroundColor,
          textStyle: TextStyle(
            fontSize: screenSize.width / 10,
            fontFamily: 'Calistoga',
          ),
        ),
        child: (model.playerTwoCurrentLife <= 0)
            ? Image(image: imgDeathSymbol)
            : StrokeText(
          text: (editingMaxLife)
              ? (model.playerTwoMaxLife.toString())
              : (model.playerTwoCurrentLife.toString()),
          textAlign: TextAlign.center,
          textStyle: TextStyle(
              fontSize: screenSize.width / 10,
              fontFamily: 'Calistoga',
              color: myHeroOffWhite),
          strokeColor: Colors.black,
          strokeWidth: screenSize.width / 140,
        ));
  }

  Widget getPlayerOneLifeTotal(Model model) {
    return TextButton(
      onPressed: () {
        setState(() {
          isPlayerOneDefending = true;
          editingPlayerOneCounters = false;
        });
      },
      style: TextButton.styleFrom(
        foregroundColor: myHeroOffWhite,
        backgroundColor: playerOneBackgroundColor,
        textStyle: TextStyle(
          fontSize: screenSize.width / 10,
          fontFamily: 'Calistoga',
        ),
      ),
      child: Center(
          child: (model.playerOneCurrentLife <= 0)
              ? Image(image: imgDeathSymbol)
              : StrokeText(
                  text: ((editingMaxLife)
                      ? model.playerOneMaxLife.toString()
                      : model.playerOneCurrentLife.toString()),
                  textAlign: TextAlign.center,
                  textStyle: TextStyle(
                      fontSize: screenSize.width / 10.6,
                      fontFamily: 'Calistoga',
                      color: myHeroOffWhite),
                  strokeColor: Colors.black,
                  strokeWidth: screenSize.width / 160,
                )),
    );
  }

  getSwapSpeedDamageButton(BuildContext context) {
    return Expanded(
        //Flip Button
        flex: 2,
        child: TextButton(
            style: ButtonStyle(
                backgroundColor:
                    const WidgetStatePropertyAll<Color>(Colors.transparent),
                side: WidgetStatePropertyAll(BorderSide(
                  width: screenSize.width / 160,
                  color: Colors.black,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ))),
            onLongPress: () {
              setState(() {
                player.play(AssetSource(soundPathGentleGust));
                int temp = model.speed;
                model.speed = model.damage;
                model.damage = temp;
              });
            },
            onPressed: () {
              Fluttertoast.showToast(
                  msg: "Long Press to swap Speed & Damage",
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.CENTER,
                  timeInSecForIosWeb: 1,
                  backgroundColor: Colors.black,
                  textColor: Colors.white,
                  fontSize: screenSize.width / 50);
            },
            child: StrokeText(
              textStyle: TextStyle(
                  fontSize: screenSize.width / 28,
                  fontFamily: 'Calistoga',
                  color: myHeroOffWhite),
              strokeColor: Colors.black,
              strokeWidth: screenSize.width / 160,
              textAlign: TextAlign.center,
              text: strSwapStats,
            )));
  }

  LinearGradient getGradientHorizontal(List<Color> colorList) {
    return LinearGradient(
        colors: colorList,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight);
  }

  LinearGradient getGradientVertical(List<Color> colorList) {
    return LinearGradient(
        colors: colorList,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter);
  }

  BoxDecoration getBoxDeco(List<Color> colorList) {
    return BoxDecoration(
        border: Border.all(width: screenSize.width / 160),
        borderRadius: BorderRadius.circular(screenSize.width / 26),
        gradient: (isPlayerOneDefending)
            ? ((!editingPlayerOneCounters)
                ? getGradientHorizontal(defaultGradientColorsListP1)
                : getGradientHorizontal(
                    defaultGradientColorsListP1CountersActive))
            : getGradientHorizontal(defaultGradientColorsOff));
  }

  getGradientDiagonal(List<Color> colorList) {
    return LinearGradient(
        colors: colorList,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight);
  }

  onAttackBlocked() {
    player.play(AssetSource(soundPathFullBlock));
    setState(() {
      model.speed = 4;
      model.damage = 4;
      if (isPlayerOneDefending) {
        model.appendLifeChanges(
            "${model.playerOneName} - Full Blocked $strCurrAtkZone ${model.damage} attack\n");
      } else {
        model.appendLifeChanges(
            "${model.playerTwoName} - Full Blocked $strCurrAtkZone ${model.damage} attack\n");
      }
    });
  }

  getFullBlockButton() {
    return Container(
        decoration: BoxDecoration(
            border: Border.all(width: 0),
            borderRadius: BorderRadius.circular(screenSize.width / 16),
            gradient: getGradientVertical(defaultGradientBlockButton)),
        child: GestureDetector(
            onHorizontalDragEnd: (details) {
              onAttackBlocked();
            },
            onVerticalDragEnd: (details) {
              onAttackBlocked();
            },
            child: TextButton(
              style: ButtonStyle(
                  side: WidgetStatePropertyAll(BorderSide(
                width: screenSize.width / 160,
                color: Colors.black,
                strokeAlign: BorderSide.strokeAlignCenter,
              ))),
              onPressed: () {
                onAttackBlocked();
              },
              child: StrokeText(
                strokeWidth: screenSize.width / 130,
                strokeColor: Colors.black,
                text: "BLOCK",
                textAlign: TextAlign.center,
                textStyle: TextStyle(
                    fontFamily: "Calistoga",
                    fontSize: screenSize.width / 26,
                    color: myHeroOffWhite),
              ),
            )));
  }

  onHalfBlock() {
    player.play(AssetSource(soundPathHalfBlock));
    setState(() {
      if (editingMaxLife) toggleMax();
      if (model.damage < 0) model.damage = 0;
      if (isPlayerOneDefending) {
        model.playerOneCurrentLife -= (model.damage / 2).round();
        if (model.damage > 0) {
          model.appendLifeChanges(
              "${model.playerOneName} - Half-blocked $strCurrAtkZone Attack deals ${(model.damage / 2).round()}\n");
        }
      } else {
        model.playerTwoCurrentLife -= (model.damage / 2).round();
        if (model.damage > 0) {
          model.appendLifeChanges(
              "${model.playerTwoName} - Half-blocked $strCurrAtkZone Attack deals ${(model.damage / 2).round()}\n");
        }
      }
      model.speed = 4;
      model.damage = 4;
    });
  }

  getHalfBlockButton() {
    return Container(
        decoration: BoxDecoration(
            border: Border.all(width: 0),
            borderRadius: BorderRadius.circular(screenSize.width / 16),
            gradient: getGradientVertical(defaultGradientHalfBlockButton)),
        child: GestureDetector(
            onHorizontalDragEnd: (details) {
              onHalfBlock();
            },
            onVerticalDragEnd: (details) {
              onHalfBlock();
            },
            child: TextButton(
              style: ButtonStyle(
                  side: WidgetStatePropertyAll(BorderSide(
                width: screenSize.width / 160,
                color: Colors.black,
                strokeAlign: BorderSide.strokeAlignCenter,
              ))),
              onPressed: () {
                onHalfBlock();
              },
              child: StrokeText(
                strokeWidth: screenSize.width / 140,
                strokeColor: Colors.black,
                text: "HALF",
                textAlign: TextAlign.center,
                textStyle: TextStyle(
                    fontFamily: "Calistoga",
                    fontSize: screenSize.width / 26,
                    color: myHeroOffWhite),
              ),
            )));
  }

  onHit() {
    player.play(AssetSource(soundPathHit));
    setState(() {
      if (editingMaxLife) toggleMax();
      if (model.damage < 0) model.damage = 0;
      if (isPlayerOneDefending) {
        model.playerOneCurrentLife -= model.damage;
        if (model.damage > 0) {
          model.appendLifeChanges(
              "${model.playerOneName} - Unblocked $strCurrAtkZone Attack deals ${model.damage}\n");
        }
      } else {
        model.playerTwoCurrentLife -= model.damage;
        if (model.damage > 0) {
          model.lifeChanges +=
              "${model.playerTwoName} - Unblocked $strCurrAtkZone Attack deals ${model.damage}\n";
        }
      }
      model.speed = 4;
      model.damage = 4;
    });
  }

  getHitButton() {
    return Container(
        decoration: BoxDecoration(
            border: Border.all(width: 0),
            borderRadius: BorderRadius.circular(screenSize.width / 16),
            gradient: getGradientVertical(defaultGradientHitButton)),
        child: GestureDetector(
            onHorizontalDragEnd: (details) {
              onHit();
            },
            onVerticalDragEnd: (details) {
              onHit();
            },
            child: TextButton(
              style: ButtonStyle(
                  side: WidgetStatePropertyAll(BorderSide(
                width: screenSize.width / 160,
                color: Colors.black,
                strokeAlign: BorderSide.strokeAlignCenter,
              ))),
              onPressed: () {
                onHit();
              },
              child: StrokeText(
                strokeWidth: screenSize.width / 140,
                strokeColor: Colors.black,
                text: strHit,
                textAlign: TextAlign.center,
                textStyle: TextStyle(
                    fontFamily: "Calistoga",
                    fontSize: screenSize.width / 26,
                    color: myHeroOffWhite),
              ),
            )));
  }

  startGame() {
    setState(() {
      editingMaxLife = false;
      model.resetGame();
      startTimer();
    });
  }

  void startTimer() {
    model.isTimerRunning = true;
    model.timeLeftInRound = model.maxTimeLeftInRound;
    Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (!model.isTimerRunning) {
          timer.cancel();
        } else {
          model.timeLeftInRound--;
        }
      });
    });
  }
}
