extension GetMax on Iterable<num> {
  num getMax() {
    assert(isNotEmpty, 'Iterable must not be empty');

    num max = first;
    for (final element in this) {
      if (element > max) {
        max = element;
      }
    }
    return max;
  }
}

extension GetSum on Iterable<num> {
  num getSum() {
    if (isEmpty) {
      return 0;
    }
    num sum = first;
    for (final element in this) {
      sum += element;
    }
    return sum;
  }
}
