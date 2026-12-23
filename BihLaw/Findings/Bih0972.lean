import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0972: obligations from health insurance work after 31 December 1993 and before the cantonal institute began to work: 'Zavod ne preuzima obaveze' (TK Zakon o Zavodu zdravstvenog osiguranja čl. 23 st. 2) vs the cantonal institutes 'preuzimaju prava, obaveze i sredstva' (FBiH Zakon o zdravstvenom osiguranju čl. 121 st. 2)

Formalized in MH-888.

**Whose obligations the federal rule means (`Reading`).** Čl. 121 has two paragraphs. St. 1: what the Ministry of Health took
over from the Republički fond za zdravstvenu zaštitu. St. 2, 'Pored sredstava iz stava 1.': the 'prava, obaveze i sredstva
ostvarena tokom rada na poslovima zdravstvenog osiguranja do dana početka rada kantonalnog zavoda'. St. 2 is therefore about
the interim, after the old fund, and it names no body whose work it means.
* `.anyBody`: obligations from health insurance work, whoever did it (the words as they stand).
* `.succeeded`: only those of the bodies the institute takes over from ('od institucija koje su obavljale poslove
  zdravstvenog osiguranja na području Kantona', TK čl. 23 st. 1).
The conflict does not depend on the choice: the cantonal st. 2 excludes the interim's obligations without distinguishing whose
they are, so an obligation of a succeeded body collides on both readings (`conflict_on`). `no_collision_other_body` shows what
the narrower reading leaves out.

**The day the institute began to work** is a fact outside `corpus/`. `collide_of` holds for every such day after the
obligation arose; the witness takes one after the cantonal law entered into force (16 November 1999).

Modelling choices.
* Situation: an obligation from the territory of the canton (which institute takes over what is not in question).
* Conduct: whether the institute takes the obligation over. That st. 3 puts part of these obligations on the cantonal budget
  says who bears them instead; it does not make the institute take them over.
* Within the cantonal law st. 2 is the exception to st. 1; only the federal rule collides with it.
* Two legal orders; no clause of čl. 23 yields to the federal law and čl. 121 leaves nothing to cantonal law:
  `unsettled_of_order_ne`. No constitutional priority clause is encoded (as in BIH-0458).
-/

namespace BihLaw.Findings.Bih0972

open BihLaw

/-- An obligation existing when the cantonal institute begins to work. -/
structure Obligation where
  /-- It arose in health insurance work ('tokom rada na poslovima zdravstvenog osiguranja'). -/
  insuranceWork : Bool
  /-- It is an obligation of a body from which the institute takes over (TK čl. 23 st. 1). -/
  ofSucceededBody : Bool
  /-- The day it arose. -/
  arose : Date
  /-- The day the institute begins to work. -/
  start : Date

/-- What the institute does with it. -/
structure Takeover where
  takesOver : Bool
  deriving DecidableEq, Repr

/-- Whose obligations the federal čl. 121 st. 2 means. -/
inductive Reading where
  | anyBody
  | succeeded
  deriving DecidableEq, Repr

/-- "31. 12. 1993. godine, kao dana prestanka rada fondova zdravstvenog osiguranja". -/
def fundsEnd : Date := ⟨1993, 12, 31⟩

def tkSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 14/99, 15/13, 7/15, 14/16", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- TK čl. 23 st. 2: "Zavod ne preuzima obaveze nastale poslije 31. 12. 1993. godine, kao dana prestanka rada fondova
zdravstvenog osiguranja, do početka rada Kantonalnog zavoda."

Conditions encoded: the obligation arose after 31 December 1993 and before the institute began to work. Compliant: the
institute does not take it over. -/
def cantonal : Norm Obligation Takeover :=
  { source := tkSrc "čl. 23 st. 2"
    enacted := 19991116
    scope := fun o => fundsEnd < o.arose ∧ o.arose < o.start
    deontic := .duty fun _ c => c.takesOver = false }

/-- FBiH čl. 121 st. 2: "Pored sredstava iz stava 1. ovog člana kantonalni zavodi osiguranja odnosno Federalni zavod
osiguranja i reosiguranja preuzimaju prava, obaveze i sredstva ostvarena tokom rada na poslovima zdravstvenog osiguranja do
dana početka rada kantonalnog zavoda osiguranja odnosno Federalnog zavoda osiguranja i reosiguranja."

Conditions encoded: the obligation arose in health insurance work, before the day the institute began to work; on
`.succeeded` also that it is one of a body the institute takes over from. Compliant: the institute takes it over. -/
def federal (r : Reading) : Norm Obligation Takeover :=
  { source := fbihSrc "čl. 121 st. 2"
    enacted := 19980102
    scope := fun o => o.insuranceWork = true ∧ o.arose < o.start ∧ (r = .succeeded → o.ofSucceededBody = true)
    deontic := .duty fun _ c => c.takesOver = true }

/-- Every obligation of a succeeded body from health insurance work in the interim is under both norms, on both readings and
whatever the day the institute began to work. -/
theorem collide_of (r : Reading) (o : Obligation) (hw : o.insuranceWork = true) (hb : o.ofSucceededBody = true)
    (h1 : fundsEnd < o.arose) (h2 : o.arose < o.start) : Collide cantonal (federal r) o := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2⟩, Norm.applies_of_no_exceptions rfl ⟨hw, h2, fun _ => hb⟩, ?_⟩
  intro c ⟨ha, hc⟩
  exact Bool.noConfusion ((show c.takesOver = false from ha).symm.trans (show c.takesOver = true from hc))

/-- Witness (hypothetical days): a debt of 1 June 1998, the institute beginning to work on 1 December 1999. -/
def witness : Obligation :=
  { insuranceWork := true, ofSucceededBody := true, arose := ⟨1998, 6, 1⟩, start := ⟨1999, 12, 1⟩ }

theorem conflict_on (r : Reading) : GenuineConflict cantonal (federal r) :=
  ⟨witness, collide_of r witness rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (show Jurisdiction.canton "Tuzlanski" ≠ Jurisdiction.fbih by decide) (fun h => h) (fun h => h)⟩

/-- The witness in words: a body that ran health insurance in the canton owes a hospital for services of June 1998; the
institute, founded by the law of 1999, takes over from that body and begins to work. The federal law has the institute take
the debt over, as an obligation from health insurance work before it began; the cantonal law says that it does not. Two legal
orders, neither norm yields. Stated on the narrower reading; `conflict_on` gives both. -/
theorem conflict : GenuineConflict cantonal (federal .succeeded) := conflict_on .succeeded

/-- Control: an obligation from the time of the old funds is not excluded by the cantonal st. 2. -/
theorem no_collision_before_1994 (r : Reading) (o : Obligation) (h : ¬ fundsEnd < o.arose) :
    ¬ Collide cantonal (federal r) o :=
  fun ⟨⟨⟨h', _⟩, _⟩, _⟩ => h h'

/-- Control: on the narrower reading an obligation of a body the institute does not succeed collides with nothing. -/
theorem no_collision_other_body (o : Obligation) (h : o.ofSucceededBody = false) :
    ¬ Collide cantonal (federal .succeeded) o :=
  fun ⟨_, ⟨⟨_, _, h'⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans (h' rfl))

end BihLaw.Findings.Bih0972
