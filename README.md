# Cramer Windows

A Flutter package for Windows camera functionality, specifically designed for member card photo capture.

## Features

- Camera integration for Windows platforms
- Photo capture and base64 encoding
- Integration with member card data upload

## Getting Started

### Prerequisites

Add the following dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  camera_platform_interface: ^2.0.0
  cramer_windows:
    path: path/to/cramer_windows
```

### Usage

```dart
import 'package:flutter/material.dart';
import 'package:cramer_windows/cramer_windows.dart';
import 'package:your_app/common/pub/widget_functions.dart';
import 'package:your_app/common/pub/widget_talent.dart';
import 'package:your_app/common/pub/util_toast.dart';

// Example function to open camera
void openCamera(BuildContext context, MemberCardSaleLogsData data) {
  openCameraWindows(
    context: context,
    memberCardSaleLogsData: data,
    dialogWidth: setWidth(820),
    dialogHeight: setHeight(620),
    uploadFunction: uploadGuestInfo2Third,
    textBuilder: (text, {key, maxLines, w}) => TextTNL(text, w: w, maxLines: maxLines, key: key),
    buttonBuilder: (text, {onPressed}) => TextButtonTN(text, onPressed: onPressed),
    verticalSpaceBuilder: (height) => addVerticalSpace(height),
    horizontalSpaceBuilder: (width) => addHorizontalSpace(width),
  );
}

// Example upload function
Future<void> uploadGuestInfo2Third(MemberCardSaleLogsData data) async {
  // Your implementation for uploading data
  print('Uploading data: ${data.firstName} ${data.lastName}');
  // ...
}
```

## API Reference

### openCameraWindows

Opens a camera dialog for taking pictures.

Parameters:
- `context`: BuildContext for showing the dialog
- `memberCardSaleLogsData`: Data object to store the captured photo
- `dialogWidth`: Width of the dialog
- `dialogHeight`: Height of the dialog
- `uploadFunction`: Function to call after capturing photo
- `textBuilder`: Function to build text widgets
- `buttonBuilder`: Function to build button widgets
- `verticalSpaceBuilder`: Function to create vertical spacing
- `horizontalSpaceBuilder`: Function to create horizontal spacing
- `title`: Dialog title (optional, defaults to '拍照')

### MemberCardSaleLogsData

Data model for member card information.

Properties:
- `address`: Member address
- `beginDate`: Card begin date
- `birthday`: Member birthday
- `cardNo`: Card number
- `cardSn`: Card serial number
- `certNo`: Certificate number
- `certType`: Certificate type
- `endDate`: Card end date
- `ethnicGroup`: Ethnic group
- `firstName`: First name
- `gender`: Gender
- `lastName`: Last name
- `listId`: List ID
- `memberNo`: Member number
- `nationality`: Nationality
- `phone`: Phone number
- `photo`: Photo in base64 format
- `remark`: Additional remarks

## License

This project is licensed under the MIT License.