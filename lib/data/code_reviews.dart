import '../models/code_review_card.dart';
import 'code_reviews_archaeology.dart';
import 'code_reviews_argument.dart';
import 'code_reviews_chain.dart';
import 'code_reviews_easy.dart';
import 'code_reviews_hard.dart';
import 'code_reviews_interview.dart';
import 'code_reviews_line.dart';
import 'code_reviews_persuasion.dart';
import 'code_reviews_medium.dart';

export 'code_reviews_archaeology.dart';
export 'code_reviews_argument.dart';
export 'code_reviews_chain.dart';
export 'code_reviews_easy.dart';
export 'code_reviews_hard.dart';
export 'code_reviews_interview.dart';
export 'code_reviews_line.dart';
export 'code_reviews_persuasion.dart';
export 'code_reviews_medium.dart';

/// Bütün kod incelemesi soruları, kolaydan zora.
///
/// Zorluk kademeleri ayrı dosyalarda duruyor: her biri kendi içinde
/// okunabilir kalsın ve yeni soru eklemek tek dosyayı açsın diye.
const List<CodeReviewCard> kCodeReviews = [
  ...kCodeReviewsEasy,
  ...kCodeReviewsMedium,
  ...kCodeReviewsHard,
  ...kCodeReviewsChain,
  ...kCodeReviewsArchaeology,
  ...kCodeReviewsArgument,
  ...kCodeReviewsPersuasion,
  ...kCodeReviewsLine,
  ...kCodeReviewsInterview,
];

/// Verilen kimliğe sahip kod incelemesi kartı; yoksa `null`.
CodeReviewCard? codeReviewById(String id) {
  for (final card in kCodeReviews) {
    if (card.id == id) return card;
  }
  return null;
}

/// Verilen zorluktaki sorular.
List<CodeReviewCard> codeReviewsByDifficulty(ReviewDifficulty difficulty) =>
    kCodeReviews.where((card) => card.difficulty == difficulty).toList();
