import 'dart:math';
import 'dart:ui';
import 'base_game_strategy.dart';
import 'score_display_strategy.dart';

class FukiyaStrategy implements BaseGameStrategy {
  @override
  String get id => 'fukiya';

  @override
  String get name => 'Fukiya';

  @override
  String get targetImageAssets => 'assets/images/fukiya_target.png'; // Placeholder, will use custom painter

  @override
  ScoreDisplayStrategy get scoreDisplayStrategy => NumericScoreDisplayStrategy();

  @override
  ScoreInputType get inputType => ScoreInputType.tap;

  @override
  int calculateScore(Offset tapPosition, Size imageSize) {
    // Center of the image
    final center = Offset(imageSize.width / 2, imageSize.height / 2);
    
    // Distance from center
    final distance = (tapPosition - center).distance;
    
    // Max radius (assuming the target fills the smaller dimension)
    // The visual target is scaled to 85% of the available space.
    // The diameter is 24cm.
    // 7 pts: 6cm diameter -> radius 3cm (0.25 of max radius)
    // 5 pts: 12cm diameter -> radius 6cm (0.50 of max radius)
    // 3 pts: 18cm diameter -> radius 9cm (0.75 of max radius)
    // 1 pt: 24cm diameter -> radius 12cm (1.00 of max radius)
    
    final maxRadius = (min(imageSize.width, imageSize.height) / 2) * 0.85;
    
    // Normalize distance (0.0 to 1.0 relative to maxRadius)
    final normalizedDist = distance / maxRadius;

    if (normalizedDist <= 0.25) return 7;
    if (normalizedDist <= 0.50) return 5;
    if (normalizedDist <= 0.75) return 3;
    if (normalizedDist <= 1.00) return 1;

    return 0;
  }
}
