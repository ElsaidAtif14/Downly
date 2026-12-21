import 'package:material_ui/material_ui.dart';

/// Elevation shadows matching the registered Stitch Light/Dark surfaces.
abstract final class AppShadows {
  static List<BoxShadow> sm(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .05), blurRadius: 2)]
      : const [
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .06),
            offset: Offset(0, 2),
            blurRadius: 6,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .04),
            offset: Offset(0, 1),
            blurRadius: 2,
            spreadRadius: -1,
          ),
        ];

  static List<BoxShadow> standard(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 1),
            blurRadius: 2,
            spreadRadius: -1,
          ),
        ]
      : const [
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .07),
            offset: Offset(0, 4),
            blurRadius: 10,
            spreadRadius: -2,
          ),
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .05),
            offset: Offset(0, 1),
            blurRadius: 3,
            spreadRadius: -1,
          ),
        ];

  static List<BoxShadow> md(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 2),
            blurRadius: 4,
            spreadRadius: -2,
          ),
        ]
      : const [
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .08),
            offset: Offset(0, 6),
            blurRadius: 14,
            spreadRadius: -3,
          ),
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .04),
            offset: Offset(0, 2),
            blurRadius: 5,
            spreadRadius: -2,
          ),
        ];

  static List<BoxShadow> lg(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 10),
            blurRadius: 15,
            spreadRadius: -3,
          ),
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -4,
          ),
        ]
      : const [
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .10),
            offset: Offset(0, 12),
            blurRadius: 24,
            spreadRadius: -8,
          ),
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .05),
            offset: Offset(0, 4),
            blurRadius: 8,
            spreadRadius: -4,
          ),
        ];

  static List<BoxShadow> xl(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 20),
            blurRadius: 25,
            spreadRadius: -5,
          ),
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .1),
            offset: Offset(0, 8),
            blurRadius: 10,
            spreadRadius: -6,
          ),
        ]
      : const [
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .12),
            offset: Offset(0, 18),
            blurRadius: 34,
            spreadRadius: -12,
          ),
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .06),
            offset: Offset(0, 6),
            blurRadius: 12,
            spreadRadius: -6,
          ),
        ];

  static List<BoxShadow> xxl(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, .25),
            offset: Offset(0, 25),
            blurRadius: 50,
            spreadRadius: -12,
          ),
        ]
      : const [
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .14),
            offset: Offset(0, 26),
            blurRadius: 48,
            spreadRadius: -16,
          ),
          BoxShadow(
            color: Color.fromRGBO(32, 33, 39, .06),
            offset: Offset(0, 10),
            blurRadius: 18,
            spreadRadius: -10,
          ),
        ];
}
