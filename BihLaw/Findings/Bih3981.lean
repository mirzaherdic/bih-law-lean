import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3981: re-election of a rector or college director 'i može biti ponovo izabran' (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs one re-election only in Unsko-sanski kanton (Zakon o visokom obrazovanju čl. 86 st. 4; Zakon o Univerzitetu u Bihaću čl. 23 st. 3, 6)

Formalized in MH-3214, on the reading of the framework of the certified BIH-0326, BIH-0701 and BIH-0830; the other reading is
proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07 with
59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 18 st. 5: 'Rektor, odnosno direktor bira se na mandat od
četiri godine i može biti ponovo izabran.' St. 1 to 4 (public university, public college): elected by the senate after a
public competition; the conditions for the office.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24, in force
26 September 2024; no amending law), čl. 86 st. 4: 'Rektor univerziteta, odnosno direktor visoke škole bira
se na period od četiri godine sa mogućnošću jednog reizbora.'

Zakon o Univerzitetu u Bihaću (24/17 – prečišćeni tekst, 25/17, 19/25), čl. 23 st. 3: '… na mandat od četiri godine i može biti
ponovo izabran još jedan mandat.' St. 6: 'Ista osoba može biti izabrana za rektora Univerziteta ukupno dva mandata računajući
od osnivanja Univerziteta.'

Modelling choices.
* Situation: a candidate for rector or director at a public institution in the canton (framework čl. 18 st. 1 to 4 speak of
  public ones); the elections to that office already held; the conditions for the office (one flag).
* Conduct: whether the senate elects the candidate.
* 'Jednog reizbora', 'ukupno dva mandata': a ban on a third election. VIS čl. 86 does not say whether elections under the
  earlier law count; the witness has both under 26/24. UNI čl. 23 st. 6 counts from the founding of the University.
* The framework reading (`Reading`), on which the result rests: `.possibility`, a possibility of re-election with no number
  (the act writes its limits where it wants them, čl. 33 st. 1 'bez mogućnosti reizbora'); `.notExcluded`, re-election is
  only not excluded and the number left to the canton (čl. 63 st. 2): then nothing collides. Čl. 22 lets the institutions,
  'u skladu s odredbama ovog zakona', set the mandate of their bodies; that is no power of the canton.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). The cantonal law says that it sets its standards 'u skladu sa relevantnim odredbama i principima Okvirnog
  zakona' (čl. 1 st. 2): a statement of aim, no clause by which a norm of it yields. Two legal orders:
  `unsettled_of_order_ne`. Whether the State could bind the cantons in higher education is a constitutional question this
  module does not decide (as in the certified BIH-0326, BIH-0663 and BIH-0836).
-/

namespace BihLaw.Findings.Bih3981

inductive Office where
  | rector
  | director
  deriving Repr, DecidableEq

/-- A candidate for rector or director at a public institution in Unsko-sanski kanton. -/
structure Candidate where
  office : Office
  /-- The institution is the University of Bihać. -/
  bihac : Bool
  /-- Elections to that office already held. -/
  elections : Nat
  /-- Meets the conditions for the office (framework čl. 18 st. 2, 4; VIS čl. 86 st. 1, 2, 5; UNI čl. 23 st. 2, 5). -/
  eligible : Bool
  /-- The institution is a theological one (framework čl. 65). -/
  theological : Bool
  deriving Repr

/-- How framework čl. 18 st. 5 'i može biti ponovo izabran' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number. -/
  | possibility
  /-- Re-election is not excluded; the number is left to cantonal law. -/
  | notExcluded
  deriving Repr, DecidableEq

/-- The numbers of earlier elections after which the reading guarantees re-election. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

/-- The cantonal law on higher education (in force 26 September 2024, čl. 145). -/
def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- The cantonal law on the University of Bihać. -/
def uniSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o Univerzitetu u Bihaću",
    gazette := "Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.'
The cantonal laws have no such clause. -/
def theologicalInstitution : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 18 st. 5: 'bira se na mandat od četiri godine i može biti ponovo izabran'.

Conditions encoded: a rector or director of a public institution (the situation type), meeting the conditions, elected
before. Exception: čl. 65. Allowed: election again. -/
def framework (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 18 st. 5"
    scope := fun s => s.eligible = true ∧ r.covers s.elections
    exceptions := [theologicalInstitution]
    deontic := .permission fun _ elected => elected = true }

/-- VIS čl. 86 st. 4: 'na period od četiri godine sa mogućnošću jednog reizbora'.

Conditions encoded: already elected twice to the office. Compliant: not elected again. -/
def uskLimit : Norm Candidate Bool :=
  (fixes (uskSource "čl. 86 st. 4") (fun s => 2 ≤ s.elections) false).toNorm

/-- UNI čl. 23 st. 3 and 6: 'može biti ponovo izabran još jedan mandat'; 'ukupno dva mandata računajući od osnivanja
Univerziteta'.

Conditions encoded: rector of the University of Bihać, already elected twice. Compliant: not elected again. -/
def uniLimit : Norm Candidate Bool :=
  (fixes (uniSource "čl. 23 st. 3, 6") (fun s => s.office = .rector ∧ s.bihac = true ∧ 2 ≤ s.elections) false).toNorm

theorem framework_applies {r : Reading} {s : Candidate} (he : s.eligible = true) (hc : r.covers s.elections)
    (ht : s.theological = false) : (framework r).applies s := by
  refine ⟨⟨he, hc⟩, ?_⟩
  intro e h
  cases List.mem_singleton.mp h
  intro (h' : s.theological = true)
  exact Bool.noConfusion (ht.symm.trans h')

/-- Witness: a full professor elected rector of the University of Bihać in 2026 and again in 2030, both under 26/24, stands in
2034 and meets every condition. -/
def witness : Candidate := { office := .rector, bihac := true, elections := 2, eligible := true, theological := false }

/-- The framework makes the rector re-electable without a number; VIS čl. 86 st. 4 allows one re-election and so forbids the
third election. Two legal orders, no deferring clause: genuine, on the `.possibility` reading. -/
theorem conflict : GenuineConflict (framework .possibility) uskLimit :=
  ⟨witness, ⟨framework_applies rfl (show 1 ≤ 2 by decide) rfl,
    Norm.applies_of_no_exceptions rfl (show 2 ≤ 2 by decide), ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same election is forbidden by the law on the University. -/
theorem conflict_university : GenuineConflict (framework .possibility) uniLimit :=
  ⟨witness, ⟨framework_applies rfl (show 1 ≤ 2 by decide) rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, show 2 ≤ 2 by decide⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The director of a public college standing for a third mandate. -/
theorem conflict_director : GenuineConflict (framework .possibility) uskLimit :=
  ⟨{ witness with office := .director, bihac := false }, ⟨framework_applies rfl (show 1 ≤ 2 by decide) rfl,
    Norm.applies_of_no_exceptions rfl (show 2 ≤ 2 by decide), ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading nothing collides in any situation, with either cantonal law. -/
theorem no_collision_notExcluded (s : Candidate) :
    ¬ Collide (framework .notExcluded) uskLimit s ∧ ¬ Collide (framework .notExcluded) uniLimit s := by
  constructor
  · intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
    change s.elections = 1 at h1
    change 2 ≤ s.elections at h2
    omega
  · intro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, h2⟩, _⟩, _⟩
    change s.elections = 1 at h1
    change 2 ≤ s.elections at h2
    omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) uskLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

end BihLaw.Findings.Bih3981
