import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../data/address.dart';

/// How a label looks on the screen: `address.label.text`.
extension AddressLabelView on AddressLabel {
  String get text => switch (this) {
        AddressLabel.home => AppStrings.addressHome,
        AddressLabel.work => AppStrings.addressWork,
        AddressLabel.other => AppStrings.addressOther,
      };

  IconData get icon => switch (this) {
        AddressLabel.home => Icons.home_outlined,
        AddressLabel.work => Icons.work_outline_rounded,
        AddressLabel.other => Icons.location_on_outlined,
      };
}
