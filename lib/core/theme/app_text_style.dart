import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle bodyStyle({double? size, FontWeight w = FontWeight.w600, Color? c, double? h}) =>
    GoogleFonts.manrope(fontSize: size, fontWeight: w, color: c, height: h);

TextStyle titleStyle({double? size, FontWeight w = FontWeight.w800, Color? c, double? h}) =>
    GoogleFonts.fraunces(fontSize: size, fontWeight: w, color: c, height: h);