import 'dart:core';

extension DurationHelper on int {
  Duration get ms => Duration(milliseconds: this);
  Duration get s => Duration(seconds: this);
}
