# Local evaluation

Download the repository and open [report.html](report.html) locally. Change the threshold selector to compare suggestion coverage and error counts. Regenerate the self-contained report with `dart ml/evaluate.dart` from the repository root. Run `dart mobile/tool/check_insights.dart` to verify the fixtures.

## Category model

The on-device classifier builds a multinomial naive Bayes model from 80 manually labelled merchant strings spanning five expense classes. Each example contributes its distinct character trigrams. The classifier uses Laplace smoothing and equal class priors. A matching merchant with consistent prior manual labels takes precedence. No transaction text leaves the journal for this feature.

On 40 additional hand-labelled names, balanced across five categories, the app returned 22 suggestions with 21 correct. Coverage was 55% and macro F1 was 0.665, counting abstentions as missed labels. Relaxing the threshold yielded 33 correct among 39 suggestions, macro F1 0.839. The default prioritizes fewer incorrect suggestions. Income is explicit. Unknown and ambiguous merchants can be corrected.

This small developer-authored test has shared vocabulary and no independent validation cohort. The labels are illustrative. Results cannot predict accuracy on bank statements, especially abbreviations, non-Latin scripts or multi-category merchants.

## Spending estimates and unusual transactions

The report generates 12 synthetic 168-day histories with seed 41017. Each week the prior four weeks give a mean weekly estimate if the history passes a coverage check. Evaluation compares the next observed week against this estimate and the previous-week baseline. Over 240 windows, mean absolute errors were ₹820.23 and ₹1,073.88 respectively. Missing dates count as zero. The estimate is sensitive to incomplete logging.

A category-specific quartile rule compares purchases with at least five earlier observations. The same synthetic test detected 40 of 50 injected spikes with zero false positives among 1,407 ordinary examples. This is a deterministic heuristic on a simple generator. It does not establish fraud detection capability.

The report and the app import the same Dart implementation in [insights.dart](../mobile/lib/insights.dart). No user data enters the report.
