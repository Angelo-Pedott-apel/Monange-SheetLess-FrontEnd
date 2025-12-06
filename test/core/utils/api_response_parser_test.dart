import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/core/utils/api_response_parser.dart';

void main() {
  group('ApiResponseParser Tests', () {
    group('parseListResponse', () {
      test('should extract list from response["items"]', () {
        final response = {
          'items': [
            {'id': 1, 'name': 'Item 1'},
            {'id': 2, 'name': 'Item 2'},
          ],
        };

        final result = ApiResponseParser.parseListResponse(response);

        expect(result.length, 2);
        expect(result[0]['id'], 1);
        expect(result[1]['name'], 'Item 2');
      });

      test('should extract list from response["data"]', () {
        final response = {
          'data': [
            {'id': 1, 'name': 'Item 1'},
            {'id': 2, 'name': 'Item 2'},
          ],
        };

        final result = ApiResponseParser.parseListResponse(response);

        expect(result.length, 2);
        expect(result[0]['id'], 1);
      });

      test('should handle direct list response', () {
        final response = [
          {'id': 1, 'name': 'Item 1'},
          {'id': 2, 'name': 'Item 2'},
        ];

        final result = ApiResponseParser.parseListResponse(response);

        expect(result.length, 2);
        expect(result[0]['id'], 1);
      });

      test('should return empty list for invalid response', () {
        final response = {'invalid': 'data'};

        final result = ApiResponseParser.parseListResponse(response);

        expect(result, isEmpty);
      });

      test('should return empty list for null response', () {
        final result = ApiResponseParser.parseListResponse(null);

        expect(result, isEmpty);
      });

      test('should handle empty items array', () {
        final response = {'items': []};

        final result = ApiResponseParser.parseListResponse(response);

        expect(result, isEmpty);
      });
    });
  });
}
