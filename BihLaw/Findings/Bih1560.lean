import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1560: president of the cantonal court of Zapadnohercegovački kanton: elected by the court itself (Ustav ŽZH čl. 54) vs selected and appointed by the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2; also Ustav ŽZH čl. 74)

Formalized in MH-1083.

Ustav Županije Zapadnohercegovačke:
* čl. 54: 'Županijski sud bira svog predsjednika sukladno zakonu.'
* čl. 74 (Amendment XXXVII, 1/03): 'Suce Županijskog i općinskih sudova, uključujući i predsjednike sudova, odabire, imenuje, provodi
  stegovni postupak protiv i smjenjuje Visoko sudbeno i tužiteljsko vijeće Federacije, sukladno zakonu.'

Ustav Federacije Bosne i Hercegovine, čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje,
provodi disciplinski postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a post in a court of the canton is vacant (which court; a judge's post or the president's). Conduct: the body that chooses
  who fills it ('bira'; 'odabira, imenuje').
* **'Sukladno zakonu' in čl. 54** governs how the court elects, not who elects: the subject is 'Županijski sud'. It is no clause by which
  čl. 54 gives way to a law that names another elector ('ako zakonom nije drukčije određeno'), so no `yields`. The state law on
  the Council, read in MH-1430, gives the court no vote (čl. 17 tač. 1, 18 tač. f, 27 st. 2, 36).
* **Čl. 54 against čl. 74, inside the canton's Constitution.** One consolidated act, so *posterior* does not order them
  (`docs/method/formalizing.md`; the question open since BIH-0029). Čl. 74 speaks of every judge and president of both kinds of
  court, čl. 54 of one post, so the framework settles the pair for čl. 54 as the special rule (`settled_within_canton`). That formal
  result is doubtful (čl. 74 names the presidents in words and is the later text), and the finding does not use the pair.
* **Against the federal Constitution** no such rule applies: two legal orders, neither text yields (`unsettled_of_order_ne`). That the
  federal Constitution is higher names the norm to apply; it does not remove the defect. If čl. 74 did displace čl. 54, čl. 54
  would have no application left; its text was left standing when the same round (1/03) deleted its twin for municipal courts,
  čl. 75.
* Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is not the cantonal court.
-/

namespace BihLaw.Findings.Bih1560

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
  | cantonalCourt
  /-- The High Judicial and Prosecutorial Council. -/
  | council
  deriving Repr, DecidableEq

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

/-- Ustav ŽZH čl. 54 (quoted above). Conditions encoded: the president's post, in the cantonal court. Compliant: the court
chooses. -/
def ownElection : Norm Vacancy Body :=
  { source := cantonal "čl. 54"
    scope := fun v => v.court = .cantonal ∧ v.president = true
    deontic := .duty fun _ b => b = .cantonalCourt }

/-- Ustav FBiH čl. V.11 tač. 2 (quoted above). Condition encoded: a post in a cantonal court, a judge's or, 'uključujući i predsjednike
sudova', the president's. Compliant: the Council chooses. -/
def councilFederal : Norm Vacancy Body :=
  { source := federal "čl. V.11 tač. 2"
    scope := fun v => v.court = .cantonal
    deontic := .duty fun _ b => b = .council }

/-- Ustav ŽZH čl. 74 (quoted above). Conditions encoded: a post in the cantonal or a municipal court (the situation type), the
presidents' included. Compliant: the Council chooses. -/
def councilOwn : Norm Vacancy Body :=
  { source := cantonal "čl. 74"
    scope := fun _ => True
    deontic := .duty fun _ b => b = .council }

/-- Witness: the term of the president of the cantonal court has ended. -/
def witness : Vacancy := { court := .cantonal, president := true }

/-- The office of president is vacant: čl. 54 has the court choose the next one, čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict ownElection councilFederal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Inside the canton's Constitution čl. 54 collides with čl. 74 too … -/
theorem collide_within_canton : Collide ownElection councilOwn witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩

/-- … but as provisions of one act the framework settles that pair by *lex specialis*, for čl. 54. -/
theorem settled_within_canton : Settled ownElection councilOwn :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { court := .municipal, president := true }, trivial, fun h => Court.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1560
