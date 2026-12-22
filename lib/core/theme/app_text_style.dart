import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle bodyStyle({
  double? size,
  FontWeight w = FontWeight.w500,
  Color? c,
  double? h,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: w, color: c, height: h);

TextStyle titleStyle({
  double? size,
  FontWeight w = FontWeight.w700,
  Color? c,
  double? h,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: w, color: c, height: h);
