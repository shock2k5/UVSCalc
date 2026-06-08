import 'package:code_name_maverick/constants/colors.dart';
import 'package:flutter/material.dart';
import 'dart:math';

import '../model/model.dart';
import 'calc_face_1.dart';

class SettingsMenu extends StatefulWidget {
  final Model model;

  const SettingsMenu({super.key, required this.model});

  @override
  State<SettingsMenu> createState() => _SettingsMenuState();
}

class _SettingsMenuState extends State<SettingsMenu> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: ListView(children: [
      Column(
        children: [
          TextField(
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                helperText: widget.model.playerOneName,
                hintText: widget.model.playerOneName,
              ),
              onChanged: (text) {
                widget.model.playerOneName = text;
              }),
          Text(widget.model.playerOneMaxLife.toString()),
          Slider(
            value: widget.model.playerOneMaxLife.toDouble(),
            max: max(widget.model.playerOneSliderMax.roundToDouble(), 40),
            min: min(widget.model.playerOneSliderMin.roundToDouble(), 17),
            divisions: widget.model.playerOneSliderMax - widget.model.playerOneSliderMin,
            onChanged: (double value) {
              setState(() {
                widget.model.playerOneMaxLife = value.round();
              });
            },
          ),
          TextField(
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                helperText: widget.model.playerTwoName,
                hintText: widget.model.playerTwoName,
              ),
              onChanged: (text) {
                widget.model.playerTwoName = text;
              }),
          Text(widget.model.playerTwoMaxLife.toString()),
          Slider(
            value: widget.model.playerTwoMaxLife.toDouble(),
            max: max(widget.model.playerTwoSliderMax.toDouble(), 40),
            min: min(widget.model.playerTwoSliderMin.toDouble(), 17),
            divisions: widget.model.playerTwoSliderMax - widget.model.playerTwoSliderMin,
            onChanged: (double value) {
              setState(() {
                widget.model.playerTwoMaxLife = value.round();
              });
            },
          ),
          TextButton(
            onPressed: () {
              if(widget.model.playerOneCurrentLife > widget.model.playerOneMaxLife) widget.model.playerOneCurrentLife = widget.model.playerOneMaxLife;
              widget.model.playerTwoCurrentLife = min(widget.model.playerTwoCurrentLife, widget.model.playerTwoMaxLife);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(backgroundColor: myHeroDarkGrey),
            child: const Text("Back"),
          ),
          //TODO Add List
          //TODO - Colors of choice
          //TODO - Patreon
          //TODO - Choose Die (D20, etc)
          //TODO - Choose default Speed / Damage
          //TODO - Change direction zones change up/down
        ],
      )
    ]));
  }
}
