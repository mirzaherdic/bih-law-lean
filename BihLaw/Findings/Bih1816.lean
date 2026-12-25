import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1816: president of the cantonal court of Hercegovačko-neretvanski kanton: elected by the court's judges (Ustav HNK čl. 64) vs selected and appointed by the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2)

Formalized in MH-1333.

Ustav Hercegovačko-neretvanskog kantona, čl. 64: 'Suci kantonalnih sudova biraju predsjednika suda iz reda sudaca tog suda sukladno
zakonu.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette pages; the issue
of Amendments XIII to XVIII (2. 8. 2021) is not confirmed.

Modelling choices.
* Situation: a post in a court of the canton is vacant (which court; a judge's post or the president's). Conduct: the body that chooses
  who fills it ('biraju'; 'odabira, imenuje').
* **'Iz reda sudaca tog suda'** limits whom the judges may choose, not who chooses; leaving it out makes the cantonal duty weaker, not the
  clash. The state law asks the same of the president (Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, Službeni glasnik BiH
  25/04 to 50/24, čl. 27 st. 2: 'jedan je od sudija imenovanih u taj sud').
* **'Sukladno zakonu'** governs how the judges elect, not who elects: the subject is 'Suci kantonalnih sudova'. It is no clause by which
  čl. 64 gives way to a law that names another elector ('ako zakonom nije drukčije određeno'), so no `yields`. The state law gives the
  judges no vote: the Council 'imenuje sudije, uključujući predsjednike sudova' (čl. 17 tač. 1), in cantonal courts too (čl. 18 tač. f). If
  the words are read as letting that law name the Council, nothing of 'biraju' is left and the pair does not collide.
* **An election confirmed by the Council** would not honour čl. V.11 tač. 2, which gives the Council the selection too ('odabira').
* Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is not the judges of the cantonal court.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih1816

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A vacant post in a court of the canton. -/
structure Vacancy where
  court : Court
  /-- The post is the president's. -/
  president : Bool
  deriving Repr, DecidableEq

/-- The body that chooses who fills the post. -/
inductive Body where
  /-- The judges of the cantonal court. -/
  | cantonalCourtJudges
  /-- The High Judicial and Prosecutorial Council. -/
  | council
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav HNK čl. 64 (quoted above). Conditions encoded: the president's post, in a cantonal court. Compliant: the court's judges
choose. -/
def electedByJudges : Norm Vacancy Body :=
  { source := cantonal "čl. 64"
    scope := fun v => v.court = .cantonal ∧ v.president = true
    deontic := .duty fun _ b => b = .cantonalCourtJudges }

/-- Ustav FBiH čl. V.11 tač. 2 (quoted above). Condition encoded: a post in a cantonal court, a judge's or, 'uključujući i predsjednike
sudova', the president's. Compliant: the Council chooses. -/
def byCouncil : Norm Vacancy Body :=
  { source := federal "čl. V.11 tač. 2"
    scope := fun v => v.court = .cantonal
    deontic := .duty fun _ b => b = .council }

/-- The term of the president of the cantonal court has ended: čl. 64 has the court's judges choose the next one, čl. V.11 tač. 2 the
Council. -/
theorem conflict : GenuineConflict electedByJudges byCouncil :=
  ⟨{ court := .cantonal, president := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1816
