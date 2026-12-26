import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2387: cut-off of a customer without a supply or network contract: without prior warning (FBiH Opšti uslovi čl. 71 st. 2 with st. 1 tač. e) vs only between 8:00 and 15:00 on the date stated in the notice (čl. 74 st. 1)

Opšti uslovi za isporuku i snabdijevanje električnom energijom (Službene novine Federacije BiH 59/24, 43/25; 43/25 applied in `corpus/`).
Formalized in MH-1801.

* Čl. 71 st. 1 tač. e: 'ako korisnik sistema nema zaključen ugovor o korištenju distributivne mreže, odnosno ugovor o snabdijevanju električnom
  energijom'.
* Čl. 71 st. 2: 'U slučajevima iz stava (1) tačke od a) do e) ovog člana, ODS može izvršiti obustavu isporuke električne energije bez prethodnog
  upozorenja.' St. 3: in the cases of tač. f to k a written warning with a time limit comes first.
* Čl. 72 st. 1: 'U slučaju da krajnji kupac električne energije ne postupi u skladu sa upozorenjem iz člana 71. stav (3) … ODS krajnjem kupcu
  najmanje osam dana prije obustave šalje obavještenje o isključenju …', with the date of the cut-off (tač. d).
* Čl. 74 st. 1: 'Obustavljanje isporuke električne energije - isključenja zbog razloga propisanih u članu 71. stav (1) od tačke e) do tačke j) može
  se izvršiti samo između 8:00 i 15:00 sati na datum naveden u obavještenju.'

**The cause.** 43/25 čl. 5 moved the items of čl. 71 st. 1 by one and changed the references in st. 2 and 3, not the one in čl. 74.
FERK adopted a correction on 22. 12. 2026 ('od tačke f) do tačke k)'). It was not published up to the gazette of 23. 12. 2026 and is not in
force (MH-1799 will apply it); the module reads the text in force. Under the corrected reference nothing collides (`no_collision_corrected`).

Modelling choices.
* Conduct: one cut-off, by whether a warning preceded it, whether a notice stating a date was given and it takes place on that date, and
  its time of day in minutes.
* **The notice.** Under čl. 72 st. 1 it goes to a customer who did not act on the warning of čl. 71 st. 3, and tač. e has no such warning. So
  a cut-off for tač. e, as st. 2 allows it, has no notice and no date in it, and čl. 74 forbids it at every hour (`clash_at_any_hour`). A
  voluntary notice would keep both rules; the permission is to do without.
* Priority: one bylaw, amendment included. The conditions cross: tač. a to d fall under st. 2 only, tač. f to j under čl. 74 only
  (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih2387

open BihLaw

/-- The grounds of čl. 71 st. 1, as lettered since 43/25. -/
inductive Ground where
  | a | b | c | d | e | f | g | h | i | j | k
  deriving Repr, DecidableEq

/-- A cut-off made by the operator. -/
structure CutOff where
  /-- a prior written warning was given -/
  warned : Bool
  /-- a notice stating a date was given and the cut-off takes place on that date -/
  onNoticeDate : Bool
  /-- minutes since midnight -/
  time : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article }

/-- Čl. 71 st. 2 (quoted above). Conditions encoded: a ground of tač. a to e. Allowed: a cut-off without a prior warning. -/
def withoutWarning : Norm Ground CutOff :=
  { source := src "čl. 71 st. 2"
    scope := fun x => x ∈ [.a, .b, .c, .d, .e]
    deontic := .permission fun _ c => c.warned = false }

/-- Čl. 74 st. 1 (quoted above). Conditions encoded: a ground of tač. e to j. Compliant: a cut-off between 8:00 and 15:00 on the date in the notice. -/
def onDate : Norm Ground CutOff :=
  { source := src "čl. 74 st. 1"
    scope := fun x => x ∈ [.e, .f, .g, .h, .i, .j]
    deontic := .duty fun _ c => c.onNoticeDate = true ∧ 8 * 60 ≤ c.time ∧ c.time ≤ 15 * 60 }

theorem collide : Collide withoutWarning onDate .e :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [withoutWarning, onDate]), Norm.applies_of_no_exceptions rfl (by simp [withoutWarning, onDate]),
    ⟨⟨false, false, 17 * 60⟩, rfl, fun h => Bool.noConfusion h.1⟩⟩

/-- A customer takes electricity without a supply contract (tač. e); the operator finds it at 17:00 and cuts the supply off at once. Čl. 71 st. 2
allows that without a warning; čl. 74 st. 1 allows a cut-off on this ground only between 8:00 and 15:00 on the date in a notice. One act, crossing
conditions, no clause on priority: genuine. -/
theorem conflict : GenuineConflict withoutWarning onDate :=
  ⟨.e, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := .a) (by simp [withoutWarning]) (by simp [onDate])) (not_moreSpecific_of (t := .f) (by simp [onDate]) (by simp [withoutWarning]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The hour does not matter: a cut-off without a warning and without a notice breaks čl. 74 at every time of day. -/
theorem clash_at_any_hour (t : Nat) :
    ∃ c : CutOff, c.time = t ∧ c.warned = false ∧ ¬ (c.onNoticeDate = true ∧ 8 * 60 ≤ c.time ∧ c.time ≤ 15 * 60) :=
  ⟨⟨false, false, t⟩, rfl, rfl, fun h => Bool.noConfusion h.1⟩

/-- Čl. 74 st. 1 with the reference FERK adopted on 22. 12. 2026 (not in force): tač. f to k. -/
def onDateCorrected : Norm Ground CutOff := { onDate with scope := fun x => x ∈ [.f, .g, .h, .i, .j, .k] }

/-- With it the two rules have no ground in common. -/
theorem no_collision_corrected (x : Ground) : ¬ Collide withoutWarning onDateCorrected x := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  revert h1 h2
  cases x <;> simp [withoutWarning, onDateCorrected]

end BihLaw.Findings.Bih2387
