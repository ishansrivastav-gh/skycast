import 'dart:convert';
import 'dart:io';

/// Loads a JSON fixture from test/fixtures (tests run from the project root).
Map<String, dynamic> readJsonFixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync())
        as Map<String, dynamic>;
