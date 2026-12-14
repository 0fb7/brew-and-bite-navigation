import 'package:flutter_test/flutter_test.dart';

import '../bin/dart_problems.dart';

void main() {
  test('sumOfEvens adds only even numbers', () {
    expect(sumOfEvens([3, 8, 15, 22, 7, 10, -4]), 36);
    expect(sumOfEvens([]), 0);
    expect(sumOfEvens([1, 3, 5]), 0);
  });

  test('countWordFrequency counts repeated words', () {
    expect(countWordFrequency(['a', 'b', 'a', 'a']), {'a': 3, 'b': 1});
    expect(countWordFrequency([]), isEmpty);
  });

  test('isHonors uses GPA >= 3.5', () {
    expect(const Student(name: 'A', gpa: 3.5).isHonors(), isTrue);
    expect(const Student(name: 'B', gpa: 3.49).isHonors(), isFalse);
  });

  test('honors students are filtered and sorted by GPA descending', () {
    const students = [
      Student(name: 'Omar', gpa: 3.62),
      Student(name: 'Layla', gpa: 3.10),
      Student(name: 'Yousef', gpa: 3.95),
      Student(name: 'Sara', gpa: 3.49),
      Student(name: 'Huda', gpa: 3.78),
    ];
    final names = honorsByGpaDescending(students).map((s) => s.name);
    expect(names, ['Yousef', 'Huda', 'Omar']);
  });
}
