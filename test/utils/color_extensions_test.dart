import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/utils/color_extensions.dart';

void main() {
  double lightnessOf(Color color) => HSLColor.fromColor(color).lightness;

  group('darken', () {
    test('reduces the lightness by the given amount', () {
      const color = Color(0xFF808080);

      final darkened = color.darken(0.2);

      expect(lightnessOf(darkened), closeTo(lightnessOf(color) - 0.2, 0.01));
    });

    test('defaults to a 10% reduction', () {
      const color = Color(0xFF808080);

      expect(
        lightnessOf(color.darken()),
        closeTo(lightnessOf(color) - 0.1, 0.01),
      );
    });

    test('clamps to black instead of underflowing', () {
      expect(const Color(0xFF202020).darken(1.0), const Color(0xFF000000));
    });

    test('keeps the hue and the saturation', () {
      const color = Color(0xFF3366CC);
      final original = HSLColor.fromColor(color);
      final darkened = HSLColor.fromColor(color.darken(0.1));

      expect(darkened.hue, closeTo(original.hue, 0.5));
      expect(darkened.saturation, closeTo(original.saturation, 0.01));
    });

    test('asserts on an out of range amount', () {
      expect(() => const Color(0xFF808080).darken(1.5), throwsAssertionError);
      expect(() => const Color(0xFF808080).darken(-0.1), throwsAssertionError);
    });
  });

  group('lighten', () {
    test('increases the lightness by the given amount', () {
      const color = Color(0xFF808080);

      expect(
        lightnessOf(color.lighten(0.2)),
        closeTo(lightnessOf(color) + 0.2, 0.01),
      );
    });

    test('defaults to a 10% increase', () {
      const color = Color(0xFF808080);

      expect(
        lightnessOf(color.lighten()),
        closeTo(lightnessOf(color) + 0.1, 0.01),
      );
    });

    test('clamps to white instead of overflowing', () {
      expect(const Color(0xFFDDDDDD).lighten(1.0), const Color(0xFFFFFFFF));
    });

    test('is the inverse of darken for the same amount', () {
      const color = Color(0xFF3366CC);

      expect(
        lightnessOf(color.darken(0.1).lighten(0.1)),
        closeTo(lightnessOf(color), 0.01),
      );
    });

    test('asserts on an out of range amount', () {
      expect(() => const Color(0xFF808080).lighten(1.5), throwsAssertionError);
      expect(() => const Color(0xFF808080).lighten(-0.1), throwsAssertionError);
    });
  });
}
