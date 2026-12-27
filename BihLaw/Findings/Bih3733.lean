import BihLaw.Defeasible

/-!
# BIH-3733: RS workers' representative for safety (povjerenik) found unfit for a post of increased risk: must be moved to another post (Zakon o zaštiti na radu čl. 43 st. 3) vs may not be moved while in office (čl. 47 st. 1)

Formalized in MH-2471. Zakon o zaštiti na radu, Službeni glasnik Republike Srpske 1/08, 13/10 (no official consolidation).

* Čl. 43 st. 3: 'Ako se u postupku periodičnog ljekarskog pregleda utvrdi da zaposleni ne ispunjava posebne zdravstvene uslove za obavljanje poslova na radnom mjestu sa povećanim rizikom,
  poslodavac je dužan da ga premjesti na drugo radno mjesto koje odgovara njegovim zdravstvenim sposobnostima.' (fined by čl. 64 st. 1 tač. u)
* Čl. 47 st. 1: 'Poslodavac je dužan … da ga tokom obavljanja dužnosti ne može rasporediti na drugo radno mjesto ili drugom poslodavcu, otkazati mu ugovor o radu, smanjiti mu platu ili ga na
  drugi način dovesti u nepovoljniji položaj, ukoliko je povjerenik postupao u skladu sa svojim ovlašćenjima.'

Readings of čl. 47.
* **Every transfer (`conflict`).** The words name the transfer and make one condition, that the representative acted within their powers; no exception for health or consent.
* **Only a transfer for the worse (`conflict_if_only_detriment`).** 'Ili ga na drugi način dovesti u nepovoljniji položaj' may make the acts before it ways of doing that. The witness meets this
  reading too: the only post that suits the representative's health is a worse one, and čl. 43 orders the move without asking whether it is.
* **Only a reprisal.** If čl. 47 forbids only a move because of the office, nothing collides (`no_collision_if_reprisal`). The words name no such reason; the one condition they do name
  (acting within the powers) points that way, and a court may take it.

Priority: one act; the conditions cross (all workers found unfit; all representatives), no clause. The ban limits a duty here, not a power, so the rule of docs/method/conflicts.md on 'A ban on using a
power the same act gives' does not decide it.
-/

namespace BihLaw.Findings.Bih3733

/-- A worker of an employer in Republika Srpska. -/
structure Worker where
  /-- Holds the office of povjerenik (čl. 45). -/
  representative : Bool
  /-- 'Ukoliko je povjerenik postupao u skladu sa svojim ovlašćenjima.' -/
  withinPowers : Bool
  /-- Works on a post of increased risk (čl. 2 tač. lj). -/
  increasedRisk : Bool
  /-- The periodic examination found that the special health conditions are not met. -/
  foundUnfit : Bool
  /-- Every other post that suits the worker's health is worse for the worker. -/
  suitablePostWorse : Bool
  deriving Repr, DecidableEq

/-- What the employer does. -/
structure Move where
  /-- The worker is moved to another post that suits their health. -/
  moved : Bool
  /-- The move is made because of the office. -/
  becauseOfOffice : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službeni glasnik Republike Srpske 1/08, 13/10", article }

/-- Čl. 43 st. 3 (quoted above). Conditions: a post of increased risk; found unfit at the periodic examination. Compliant: the worker is moved. -/
def mustMove : Norm Worker Move :=
  { source := src "čl. 43 st. 3"
    scope := fun w => w.increasedRisk = true ∧ w.foundUnfit = true
    deontic := .duty fun _ c => c.moved = true }

/-- Čl. 47 st. 1 (quoted above). Conditions: a representative in office who acted within their powers. Compliant: no move to another post. -/
def mayNotMove : Norm Worker Move :=
  { source := src "čl. 47 st. 1"
    scope := fun w => w.representative = true ∧ w.withinPowers = true
    deontic := .duty fun _ c => c.moved = false }

/-- A representative on a post of increased risk fails the periodic examination. -/
def witness : Worker :=
  { representative := true, withinPowers := true, increasedRisk := true, foundUnfit := true, suitablePostWorse := true }

theorem collide : Collide mustMove mayNotMove witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
   fun _ h => Bool.noConfusion ((h.1 : _ = true).symm.trans h.2)⟩

/-- The witness in words: a representative who has always acted within their powers works on a post of increased risk; the periodic examination finds them unfit for it. Čl. 43 st. 3 obliges the
employer to move them, čl. 47 st. 1 forbids it. The conditions cross, so nothing in the act orders the two. -/
theorem conflict : GenuineConflict mustMove mayNotMove :=
  ⟨witness, collide,
   unsettled_within_act_of_incomparable rfl
     (not_moreSpecific_of (t := { witness with representative := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
     (not_moreSpecific_of (t := { witness with foundUnfit := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
     (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 47 read as forbidding only a move for the worse. -/
def mayNotWorsen : Norm Worker Move :=
  { mayNotMove with deontic := .duty fun w c => w.suitablePostWorse = true → c.moved = false }

theorem conflict_if_only_detriment : GenuineConflict mustMove mayNotWorsen :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => Bool.noConfusion ((h.1 : _ = true).symm.trans (h.2 rfl))⟩,
   unsettled_within_act_of_incomparable rfl
     (not_moreSpecific_of (t := { witness with representative := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
     (not_moreSpecific_of (t := { witness with foundUnfit := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
     (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On that reading an equal or better post keeps both. -/
theorem no_collision_if_equal_post (w : Worker) (h : w.suitablePostWorse = false) : ¬ Collide mustMove mayNotWorsen w :=
  fun ⟨_, _, hc⟩ => hc { moved := true, becauseOfOffice := false } ⟨rfl, fun h' => Bool.noConfusion (h.symm.trans h')⟩

/-- The reading not taken: čl. 47 forbids only a move because of the office. -/
def noReprisal : Norm Worker Move :=
  { mayNotMove with deontic := .duty fun _ c => c.moved = true → c.becauseOfOffice = false }

theorem no_collision_if_reprisal (w : Worker) : ¬ Collide mustMove noReprisal w :=
  fun ⟨_, _, hc⟩ => hc { moved := true, becauseOfOffice := false } ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3733
