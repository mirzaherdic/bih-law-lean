import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1559: dismissal of the judges of the cantonal and municipal courts in Zapadnohercegovački kanton: by consensus of the judges of the higher court (Ustav ŽZH čl. 53 st. 1) vs by the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2, VI.7 tač. 3; also Ustav ŽZH čl. 74)

Formalized in MH-1083.

Ustav Županije Zapadnohercegovačke:
* čl. 53 st. 1: 'Suci Županijskog i općinskih sudova bit će u službi do dobi od 70 godina, ukoliko ne daju ostavku ili budu
  razriješeni, i to: a) suci Županijskog suda konsenzusom sudaca Vrhovnog suda Federacije, b) suci općinskih sudova konsenzusom
  sudaca Županijskog suda,'
* čl. 74 (Amendment XXXVII, 1/03): 'Suce Županijskog i općinskih sudova, uključujući i predsjednike sudova, odabire, imenuje, provodi
  stegovni postupak protiv i smjenjuje Visoko sudbeno i tužiteljsko vijeće Federacije, sukladno zakonu.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'
* čl. VI.7 tač. 3: the same words for 'Sudije općinskih sudova'.

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a judge of a cantonal or municipal court of the canton is to be dismissed (presidents are judges too). Conduct: the body
  whose decision dismisses the judge. Each article names one, so another body's decision does not honour it. The verbs of the
  federal articles and of čl. 74 (select, appoint, discipline, dismiss) are separate duties; only 'smjenjuje' is used.
* **Does čl. 74 displace čl. 53 as the later rule?** Not in this framework: both are provisions of one consolidated act, never ordered
  by *posterior* (`docs/method/formalizing.md`), and their conditions are the same, so neither is settled over the other
  (`conflict_within_canton`). Nor by the text: the same round of amendments (1/03) deleted čl. 52 and 75 in words and left čl. 53.
  Whether amendments of different years should be ordered is the question open since BIH-0029, so the finding's theorem is the
  collision with the federal Constitution, which no order inside the cantonal one settles.
* Read as a check beside the Council's decision (both must agree), čl. 53 st. 1 can be honoured together with the federal articles
  and nothing collides. The text does not say so: the dismissal is 'konsenzusom sudaca', with no word of another body.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`); that the federal Constitution is higher names the
  norm to apply. Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter here: it is in no case the judges of the
  higher court.
-/

namespace BihLaw.Findings.Bih1559

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A judge of a court in the canton who is to be dismissed. -/
structure Judge where
  court : Court
  deriving Repr, DecidableEq

/-- The body whose decision dismisses the judge. -/
inductive Body where
  /-- The judges of the Supreme Court of the Federation, by consensus. -/
  | supremeCourtJudges
  /-- The judges of the cantonal court, by consensus. -/
  | cantonalCourtJudges
  /-- The High Judicial and Prosecutorial Council. -/
  | council
  deriving Repr, DecidableEq

/-- The judges čl. 53 st. 1 a) and b) names for each court. -/
def higherCourt : Court → Body
  | .cantonal => .supremeCourtJudges
  | .municipal => .cantonalCourtJudges

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav ŽZH čl. 53 st. 1 (quoted above). Conditions encoded: a judge of the cantonal or of a municipal court (the situation type).
Compliant: dismissed by the consensus of the judges a) or b) names. -/
def byConsensus : Norm Judge Body :=
  { source := cantonal "čl. 53 st. 1"
    scope := fun _ => True
    deontic := .duty fun j b => b = higherCourt j.court }

/-- Ustav FBiH čl. V.11 tač. 2 (quoted above). Condition encoded: a judge of a cantonal court. Compliant: dismissed by the
Council. -/
def byCouncilCantonal : Norm Judge Body :=
  { source := federal "čl. V.11 tač. 2"
    scope := fun j => j.court = .cantonal
    deontic := .duty fun _ b => b = .council }

/-- Ustav FBiH čl. VI.7 tač. 3 (quoted above). Condition encoded: a judge of a municipal court. Compliant: dismissed by the
Council. -/
def byCouncilMunicipal : Norm Judge Body :=
  { source := federal "čl. VI.7 tač. 3"
    scope := fun j => j.court = .municipal
    deontic := .duty fun _ b => b = .council }

/-- Ustav ŽZH čl. 74 (quoted above), 'smjenjuje'. Conditions encoded: a judge of the cantonal or of a municipal court (the situation
type). Compliant: dismissed by the Council. -/
def byCouncilOwn : Norm Judge Body :=
  { source := cantonal "čl. 74"
    scope := fun _ => True
    deontic := .duty fun _ b => b = .council }

theorem higher_ne_council (c : Court) : higherCourt c ≠ .council := by
  cases c <;> decide

/-- A judge of the cantonal court is to be dismissed: čl. 53 st. 1 a) has the judges of the Supreme Court do it, čl. V.11 tač. 2 the
Council. -/
theorem conflict : GenuineConflict byConsensus byCouncilCantonal :=
  ⟨{ court := .cantonal }, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => higher_ne_council _ (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A judge of a municipal court is to be dismissed: čl. 53 st. 1 b) has the judges of the cantonal court do it, čl. VI.7 tač. 3 the
Council. -/
theorem conflict_municipal : GenuineConflict byConsensus byCouncilMunicipal :=
  ⟨{ court := .municipal }, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => higher_ne_council _ (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision inside the canton's Constitution, for every judge: one act, the same conditions, no clause on priority. -/
theorem conflict_within_canton (j : Judge) : GenuineConflictAt byConsensus byCouncilOwn j :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨ha, hb⟩ => higher_ne_council _ (ha.symm.trans hb)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1559
