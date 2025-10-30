import 'package:sentiment_dart/sentiment_dart.dart';

class SentimentService {
  
  String analyzeSentiment(String text) {
    // This is the simplest and most current way to use the package.
    final sentiment = Sentiment.analysis(text);

    // The score is a double value from -1.0 to 1.0
    final double score = sentiment.score;

    // We adjust the thresholds slightly for the new score range
    if (score > 0.33) {
      return 'Positive';
    } else if (score < -0.33) {
      return 'Negative';
    } else {
      return 'Natural';
    }
  }
}