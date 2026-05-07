import 'dart:io';
import 'dart:math';

import 'package:intl/intl.dart';

String numberToKnMConverter(double number) {
  if (number < 1000) {
    return number.toString();
  } else if (number < 1000000) {
    return '${(number / 1000).toStringAsFixed(1)}k';
  } else if (number < 1000000000) {
    return '${(number / 1000000).toStringAsFixed(2)}m';
  } else {
    return '${(number / 1000000000).toStringAsFixed(2)}b';
  }
}

String numberToKnMConverterWithPoints(double number, int points) {
  if (number < 1000) {
    return number.toString();
  } else if (number < 1000000) {
    return '${(number / 1000).toStringAsFixed(points)}k';
  } else if (number < 1000000000) {
    return '${(number / 1000000).toStringAsFixed(points)}m';
  } else {
    return '${(number / 1000000000).toStringAsFixed(points)}b';
  }
}

String numberToKnMConverterINT(num number) {
  if (number < 1000) {
    return number.toString();
  } else if (number < 1000000) {
    return '${(number / 1000).toStringAsFixed(1)}k';
  } else if (number < 1000000000) {
    return '${(number / 1000000).toStringAsFixed(1)}m';
  } else {
    return '${(number / 1000000000).toStringAsFixed(1)}b';
  }
}

String formatNumberWithComma(double number) {
  String formattedNumber = number.toStringAsFixed(
    0,
  ); // Convert to string and remove decimal places
  String result = '';

  int length = formattedNumber.length;
  int commaPosition = length % 3;

  // Add digits before the first comma (if any)
  if (commaPosition != 0) {
    result += formattedNumber.substring(0, commaPosition);
    if (length > 3) result += ',';
  }

  // Add remaining digits with commas
  for (int i = commaPosition; i < length; i += 3) {
    result += formattedNumber.substring(i, i + 3);
    if (i + 3 < length) result += ',';
  }

  return result;
}

double reverseNumberFormatWithComma(String formattedNumber) {
  String numberWithoutCommas = formattedNumber.replaceAll(',', '');
  try {
    // Parse back to double
    return double.parse(numberWithoutCommas);
  } catch (e) {
    return 0;
  }
}

String extractHourAndMinute(String dateString) {
  try {
    // Split the date string by space to separate date and time
    List<String> dateTimeParts = dateString.split(' ');

    // Check if there are two parts (date and time)
    if (dateTimeParts.length == 2) {
      // Extract the time part
      String time = dateTimeParts[1];

      // Split the time string by ':' to separate hour, minute, and second
      List<String> timeParts = time.split(':');

      // Check if there are three parts (hour, minute, and second)
      if (timeParts.length == 3) {
        // Extract hour and minute
        String hour = timeParts[0];
        String minute = timeParts[1];

        // Return hour and minute
        return '$hour:$minute';
      }
    }

    return "";
  } catch (e) {
    return "";
  }
}

String formatSecondsToZero(String dateString) {
  try {
    // Split the date string by space to separate date and time
    List<String> dateTimeParts = dateString.split(' ');

    // Check if there are two parts (date and time)
    if (dateTimeParts.length == 2) {
      // Extract the time part
      String time = dateTimeParts[1];

      // Split the time string by ':' to separate hour, minute, and second
      List<String> timeParts = time.split(':');

      // Check if there are three parts (hour, minute, and second)
      if (timeParts.length == 3) {
        // Set the seconds part to '00'
        timeParts[2] = '00';

        // Join the time parts back together with ':'
        String formattedTime = timeParts.join(':');

        // Replace the old time with the formatted time
        return '${dateTimeParts[0]} $formattedTime';
      }
    }

    // If the date string doesn't have a valid format, return null
    return "";
  } catch (e) {
    return "";
  }
}

String removeLeadingFromTimeZero(String timeString) {
  try {
    // Split the time string by ':' to separate hour, minute, and second
    List<String> timeParts = timeString.split(':');

    // Check if there are three parts (hour, minute, and second)
    if (timeParts.length == 3) {
      // Remove leading zero from the hour if present
      String hour = int.parse(timeParts[0]).toString();

      // Extract minute and second
      String minute = int.parse(timeParts[1]).toString();
      String second = timeParts[2];

      // Return the formatted time string
      return '${hour != "0" ? "$hour:" : ""}$minute:$second';
    }

    // If the time string doesn't have a valid format, return null
    return "-:-";
  } catch (e) {
    return ":-";
  }
}

bool textSearch(String sentence, String keyword) {
  // Convert the sentence to lowercase for case-insensitive matching
  String lowerCaseSentence = sentence.toLowerCase();

  // Check if the keyword is found as a substring in the lowercase sentence
  if (lowerCaseSentence.contains(keyword.toLowerCase())) {
    return true; // Return true if any keyword is found
  }

  return false; // Return false if none of the keywords are found
}

String extractOnlyDateFromDateTime(String dateTimeString) {
  // Split the date and time string by space
  List<String> dateTimeParts = dateTimeString.split(' ');

  // Check if there are two parts (date and time)
  if (dateTimeParts.length == 2) {
    // Extract the date part (first part)
    String datePart = dateTimeParts[0];
    return datePart;
  } else {
    // If the input string doesn't have a valid format, return null or handle accordingly
    return ''; // You can modify this to return null or throw an error based on your needs
  }
}

String getTodaysDate() {
  // Get the current date and time
  DateTime now = DateTime.now();

  // Format the date in the desired format "YYYY-MM-DD"
  String formattedDate =
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  return formattedDate;
}

bool isMp4FilePath(String path) {
  const filePathPattern = r'^(\/?[\w\.-]+\/?)*\.mp4$';
  final regExp = RegExp(filePathPattern);
  return regExp.hasMatch(path);
}

bool isMp4Link(String url) {
  const urlPattern =
      r'^(https?:\/\/)?([\w-]+(\.[\w-]+)+)(\/[\w-./?%&=]*)?.mp4$';
  final regExp = RegExp(urlPattern, caseSensitive: false);
  return regExp.hasMatch(url);
}

bool isValidUrl(String url) {
  const urlPattern =
      r'^(https?:\/\/)?' // protocol (optional)
      r'((([a-z\d]([a-z\d-]*[a-z\d])*)\.)+[a-z]{2,}|' // domain name
      r'((\d{1,3}\.){3}\d{1,3}))' // OR ip (v4) address
      r'(\:\d+)?(\/[-a-z\d%_.~+]*)*' // port and path (optional)
      r'(\?[;&a-z\d%_.~+=-]*)?' // query string (optional)
      r'(\#[-a-z\d_]*)?$'; // fragment locator (optional)
  final regExp = RegExp(urlPattern, caseSensitive: false);
  return regExp.hasMatch(url);
}

bool isValidPhoneNumber(String phoneNumber) {
  // Regular expression to match phone
  //numbers starting with 07 or 06 and having a total length of 10 digits

  try {
    final RegExp phoneRegExp = RegExp(r'^(07|06)\d{8}$');

    // Check if the phone number matches the regular expression
    return phoneRegExp.hasMatch(phoneNumber);
  } catch (e) {
    return false;
  }
}

bool isValidEmail(String email) {
  // Regular expression to match a valid email address
  final RegExp emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  // Check if the email matches the regular expression
  return emailRegExp.hasMatch(email);
}

bool isValidDateTZStyle(String date) {
  try {
    DateFormat format = DateFormat("dd-MM-yyyy");
    format.parseStrict(date);
    return true;
  } catch (e) {
    return false;
  }
}

String capitalizeForNullableText({required String text}) {
  if (text.isEmpty) {
    return "";
  }

  return text.capitalize();
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}

const _chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
Random _rnd = Random();

String getRandomString(int length) => String.fromCharCodes(
  Iterable.generate(
    length,
    (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length)),
  ),
);

const _numbs = '0987654321123456789056473829100192837465';
String getRandomNumber({int length = 16}) => String.fromCharCodes(
  Iterable.generate(
    length,
    (_) => _numbs.codeUnitAt(_rnd.nextInt(_numbs.length)),
  ),
);

String formatBytes(int bytes) {
  const int kb = 1024;
  const int mb = kb * 1024;
  const int gb = mb * 1024;
  const int tb = gb * 1024;

  if (bytes >= tb) {
    return '${(bytes / tb).toStringAsFixed(1)} TB';
  } else if (bytes >= gb) {
    return '${(bytes / gb).toStringAsFixed(1)} GB';
  } else if (bytes >= mb) {
    return '${(bytes / mb).toStringAsFixed(1)} MB';
  } else if (bytes >= kb) {
    return '${(bytes / kb).toStringAsFixed(1)} KB';
  } else {
    return '$bytes bytes';
  }
}

String formatBytesWithDecimal({required int bytes, int decimal = 1}) {
  const int kb = 1024;
  const int mb = kb * 1024;
  const int gb = mb * 1024;
  const int tb = gb * 1024;

  if (bytes >= tb) {
    return '${(bytes / tb).toStringAsFixed(decimal)}TB';
  } else if (bytes >= gb) {
    return '${(bytes / gb).toStringAsFixed(decimal)}GB';
  } else if (bytes >= mb) {
    return '${(bytes / mb).toStringAsFixed(decimal)}MB';
  } else if (bytes >= kb) {
    return '${(bytes / kb).toStringAsFixed(decimal)}KB';
  } else {
    return '$bytes bytes';
  }
}

getFileSize(String filepath, int decimals) async {
  var file = File(filepath);
  int bytes = await file.length();
  if (bytes <= 0) return "0 B";
  const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
  var i = (log(bytes) / log(1024)).floor();
  return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) + suffixes[i];
}

String convertDateFormat(String dateStr) {
  try {
    // Parse the input date string
    DateTime parsedDate = DateTime.parse(dateStr);

    // Format the date to the desired format
    String formattedDate = DateFormat("d MMMM, yyyy").format(parsedDate);

    return formattedDate;
  } catch (e) {
    return "00-00-000";
  }
}

bool isValidDate(String dateString) {
  // Define a regular expression for the date format YYYY-MM-DD.
  const String dateRegex = r'^\d{4}-\d{2}-\d{2}$';

  // Create a RegExp instance.
  final RegExp regex = RegExp(dateRegex);

  // Check if the date string matches the regex.
  if (!regex.hasMatch(dateString)) {
    return false;
  }

  // Split the date string into components.
  final List<String> parts = dateString.split('-');
  int year = int.parse(parts[0]);
  int month = int.parse(parts[1]);
  int day = int.parse(parts[2]);

  // Try to create a DateTime object and check if it is valid.
  try {
    final DateTime date = DateTime(year, month, day);
    // Check if the day and month are correct after creating the DateTime object.
    if (date.year == year && date.month == month && date.day == day) {
      return true;
    }
  } catch (e) {
    return false;
  }

  return false;
}

int parseStringToInt({required String numberString}) {
  if (numberString.isEmpty) {
    return 0;
  }

  try {
    return int.parse(numberString);
  } catch (e) {
    return 0;
  }
}

double parseStringToDouble({required String doubleString}) {
  if (doubleString.isEmpty) {
    return 0.0;
  }
  try {
    return double.parse(doubleString);
  } catch (e) {
    return 0.0;
  }
}

String getCurrentDateTime() {
  // Get the current date and time
  DateTime now = DateTime.now();

  // Format the date and time using intl package
  String formattedDateTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

  return formattedDateTime;
}

class CustomException implements Exception {
  final String message;

  CustomException(this.message);

  @override
  String toString() => message;
}

String convertSecondsToYearMonthsAndDays(int seconds) {
  const int secondsInADay = 86400;
  const int secondsInAMonth = 30 * secondsInADay;
  const int secondsInAYear = 12 * secondsInAMonth;

  if (seconds >= secondsInAYear) {
    int years = seconds ~/ secondsInAYear;
    int remainingSeconds = seconds % secondsInAYear;
    int months = remainingSeconds ~/ secondsInAMonth;
    return "$years yr${years > 1 ? 's' : ''} ${months > 0 ? '$months mon' : ''}"
        .trim();
  } else if (seconds >= secondsInAMonth) {
    int months = seconds ~/ secondsInAMonth;
    return "$months mon";
  } else {
    int days = seconds ~/ secondsInADay;
    return "$days day${days > 1 ? 's' : ''}";
  }
}

int stringToInt(String str) {
  try {
    return int.parse(str);
  } catch (e) {
    return 0;
  }
}

String formatTimeSince(DateTime givenDate) {
  final now = DateTime.now();
  final difference = now.difference(givenDate);

  if (difference.inSeconds < 60) {
    return "${difference.inSeconds} seconds ago";
  } else if (difference.inMinutes < 60) {
    return "${difference.inMinutes} minutes ago";
  } else if (difference.inHours < 24) {
    return "${difference.inHours} hours ago";
  } else if (difference.inDays < 7) {
    return "${difference.inDays} days ago";
  } else if (difference.inDays < 30) {
    final weeks = (difference.inDays / 7).floor();
    return "$weeks week${weeks > 1 ? 's' : ''} ago";
  } else {
    return DateFormat('EEE, dd MMM yyyy').format(givenDate);
  }
}
