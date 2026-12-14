// Part One — Dart Programming
// Student: Fares Salem Basaleh | Mobile Application Development | Section 250
//
// Run with:  dart run bin/dart_problems.dart

// This is a console program whose purpose is printing results.
// ignore_for_file: avoid_print

// ---------------------------------------------------------------------------
// Problem 1 — Sum of Even Numbers
// ---------------------------------------------------------------------------

/// Returns the sum of all even integers in [numbers].
/// An empty list (or a list with no even numbers) returns 0.
int sumOfEvens(List<int> numbers) {
  var sum = 0;
  for (final number in numbers) {
    if (number.isEven) {
      sum += number;
    }
  }
  return sum;
}

// ---------------------------------------------------------------------------
// Problem 2 — Word Frequency Counter
// ---------------------------------------------------------------------------

/// Counts how many times each word appears in [words].
/// Words are compared exactly as given (case-sensitive).
Map<String, int> countWordFrequency(List<String> words) {
  final frequencies = <String, int>{};
  for (final word in words) {
    frequencies[word] = (frequencies[word] ?? 0) + 1;
  }
  return frequencies;
}

// ---------------------------------------------------------------------------
// Problem 3 — Student Class
// ---------------------------------------------------------------------------

class Student {
  /// Minimum GPA required for honors.
  static const double honorsThreshold = 3.5;

  final String name;
  final double gpa;

  const Student({required this.name, required this.gpa});

  /// A student qualifies for honors when their GPA is at least 3.5.
  bool isHonors() => gpa >= honorsThreshold;

  @override
  String toString() =>
      'Student(name: $name, gpa: ${gpa.toStringAsFixed(2)}, '
      'honors: ${isHonors()})';
}

// ---------------------------------------------------------------------------
// Problem 4 — Honors Student Sorting
// ---------------------------------------------------------------------------

/// Keeps only honors students and sorts them by GPA, highest first.
/// The original list is not modified.
List<Student> honorsByGpaDescending(List<Student> students) {
  final honors = students.where((student) => student.isHonors()).toList();
  honors.sort((a, b) => b.gpa.compareTo(a.gpa));
  return honors;
}

// ---------------------------------------------------------------------------
// Demonstration
// ---------------------------------------------------------------------------

void printHeading(String title) {
  print('');
  print('=== $title ===');
}

void main() {
  // Problem 1
  printHeading('Problem 1: Sum of Even Numbers');
  const numbers = [3, 8, 15, 22, 7, 10, -4];
  print('Numbers:      $numbers');
  print('Sum of evens: ${sumOfEvens(numbers)}');
  print('Empty list:   ${sumOfEvens(<int>[])}');
  print('No evens:     ${sumOfEvens(const [1, 3, 5])}');

  // Problem 2
  printHeading('Problem 2: Word Frequency Counter');
  const words = [
    'flutter',
    'dart',
    'widget',
    'flutter',
    'layout',
    'dart',
    'flutter',
  ];
  print('Words:       $words');
  print('Frequencies: ${countWordFrequency(words)}');

  // Problem 3
  printHeading('Problem 3: Student Class');
  // Boundary cases: exactly 3.5 qualifies, just below does not.
  const boundary = Student(name: 'Ahmed', gpa: 3.5);
  const belowBoundary = Student(name: 'Mona', gpa: 3.49);
  print('$boundary -> isHonors(): ${boundary.isHonors()}');
  print('$belowBoundary -> isHonors(): ${belowBoundary.isHonors()}');

  // Problem 4 — exactly five students, both honors and non-honors.
  printHeading('Problem 4: Honors Students (GPA descending)');
  const students = [
    Student(name: 'Omar', gpa: 3.62),
    Student(name: 'Layla', gpa: 3.10),
    Student(name: 'Yousef', gpa: 3.95),
    Student(name: 'Sara', gpa: 3.49),
    Student(name: 'Huda', gpa: 3.78),
  ];
  print('All students:');
  for (final student in students) {
    print('  $student');
  }

  final honors = honorsByGpaDescending(students);
  print('Honors students (${honors.length} of ${students.length}):');
  for (var i = 0; i < honors.length; i++) {
    final student = honors[i];
    print(
      '  ${i + 1}. ${student.name.padRight(8)} '
      'GPA ${student.gpa.toStringAsFixed(2)}',
    );
  }
}
