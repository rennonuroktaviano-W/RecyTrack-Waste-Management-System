import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum Illustration {
  truck('truck'),
  binYellow('bin_yellow'),
  binGreen('bin_green'),
  binPink('bin_pink'),
  binBlue('bin_blue'),
  pickupProof('pickup_proof');

  const Illustration(this.fileName);

  final String fileName;

  Widget image({double? width, double? height, String? label, BoxFit? fit}) =>
      SvgPicture.asset(
        'assets/illustrations/$fileName.svg',
        width: width,
        height: height,
        fit: fit ?? BoxFit.contain,
        semanticsLabel: label,
        excludeFromSemantics: label == null,
      );
}
