import RFElectionLaw.FZ20GASVybory.Articles1_10
import RFElectionLaw.FZ20GASVybory.Articles11_20
import RFElectionLaw.FZ20GASVybory.Articles21_25

namespace RFElectionLaw.FZ20GASVybory
open RFElectionLaw.LegalNorm

/-!
Act-wide inventory for Federal Law No. 20-FZ of 10 January 2003.
This module joins the three independently generated article packages.
It checks article numbering, coverage completeness and structural validity.
It does not prove legal interpretation or source authenticity.
-/

def gasVyboryActCoverage : List ArticleCoverage := [
  gasArticle1Coverage, gasArticle2Coverage, gasArticle3Coverage, gasArticle4Coverage,
  gasArticle5Coverage, gasArticle6Coverage, gasArticle7Coverage, gasArticle8Coverage,
  gasArticle9Coverage, gasArticle10Coverage, gasArticle11Coverage, gasArticle12Coverage,
  gasArticle13Coverage, gasArticle14Coverage, gasArticle15Coverage, gasArticle16Coverage,
  gasArticle17Coverage, gasArticle18Coverage, gasArticle19Coverage, gasArticle20Coverage,
  gasArticle21Coverage, gasArticle22Coverage, gasArticle23Coverage, gasArticle24Coverage,
  gasArticle25Coverage
]

def gasVyboryActArticleNumbers : List Nat :=
  gasVyboryActCoverage.map ArticleCoverage.articleNumber

theorem gasVyboryAct_article_count : gasVyboryActCoverage.length = 25 := by decide

theorem gasVyboryAct_article_numbers :
    gasVyboryActArticleNumbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25] := by decide

theorem gasVyboryAct_coverage_complete :
    gasVyboryActCoverage.all ArticleCoverage.complete = true := by decide

theorem gasVyboryAct_coverage_valid :
    gasVyboryActCoverage.all ArticleCoverage.valid = true := by decide

end RFElectionLaw.FZ20GASVybory
