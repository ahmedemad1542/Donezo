import 'package:flutter_screenutil/flutter_screenutil.dart';

const double _minScale = 0.85;
const double _maxScale = 1.15;

double _scaleFactor() {
  try {
    return ScreenUtil().scaleWidth.clamp(_minScale, _maxScale).toDouble();
  } on Object {
    return 1;
  }
}

extension ScaledSize on num {
  double get s => this * _scaleFactor();
}
