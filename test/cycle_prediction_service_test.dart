import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/service/cycle_prediction_service.dart';
import 'package:period_tracker/service/statistics_service.dart';

void main() {
  test('predicts no period when there is not enough data', () {
    final statistics = StatisticsService(const [], const []);
    final prediction = CyclePredictionService(const [], statistics);

    expect(prediction.predictNextPeriod(), isNull);
  });
}
