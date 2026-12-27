import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-3833: the Brčko Finance Directorate to harmonise the bylaws "u roku od 60 dana od dana stupanja na snagu ovog zakona", a period that ended in February 2011, eleven years before 21/22 wrote the duty

Brčko Zakon o porezu na dohodak, Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25. Formalized in MH-78.

* čl. 45 st. 2: "Direkcija je dužna u roku od 60 dana od dana stupanja na snagu ovog zakona izvršiti usklađivanje podzakonskih akata s odredbama ovog
  zakona."
* 21/22 čl. 3 st. 1 (the Assembly's print, read in MH-78): "U članu 45 iza stava 1 dodaje se novi stav 2 koji glasi: …". 21/22 was adopted on 22 June
  2022. Its čl. 4, the only final article, says: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u Službenom glasniku Brčko distrikta Bosne
  i Hercegovine, a primjenjivat će se od 1. augusta 2022. godine." It sets no period of its own for bylaws.
* čl. 50: "Ovaj zakon stupio je na snagu 28. decembra 2010. godine, …"

**The reading.** Words an amending law writes into an act speak of that act, so "ovog zakona" in čl. 45 st. 2 is the Zakon o porezu na dohodak, whose
entry into force čl. 50 dates 28 December 2010, apart from those of its amendments (`Reading.act`, as in BIH-0409, 0514 and 0595). The 60 days ended on 26
February 2011. The other reading (`Reading.amendingLaw`) counts from 21/22, which the Assembly evidently meant; the duty can then be met
(`amendingLaw_meetable`). The publication day of 21/22 is not on record, so its entry into force is a parameter.
-/

namespace BihLaw.Findings.Bih3833

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- Čl. 50. -/
def inForceAct : Date := ⟨2010, 12, 28⟩

/-- The day the Assembly adopted 21/22. -/
def adopted21 : Date := ⟨2022, 6, 22⟩

/-- The last of the 60 days, the day of entry into force not counted; `e` is the day 21/22 entered into force. -/
def deadline (e : Date) : Reading → Date
  | .act => inForceAct.addDays 60
  | .amendingLaw => e.addDays 60

theorem deadline_act (e : Date) : deadline e .act = ⟨2011, 2, 26⟩ := by
  show inForceAct.addDays 60 = _
  decide +kernel

/-- The Directorate on a day. -/
structure Situation where
  /-- the addressee is the Finance Directorate ("Direkcija") -/
  directorate : Bool
  /-- a bylaw departs from a provision as 21/22 wrote it (čl. 11 st. 2 al. 6, čl. 25 st. 1 and 8) -/
  bylawDeparts : Bool
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25", article }

/-- Čl. 45 st. 2 (quoted above). Conditions: the addressee is the Directorate, on a day the paragraph is in force (from 21/22's entry into force `e`).
Complying (conduct: the day the bylaw is harmonised): nothing is left to do where no bylaw departs from what 21/22 wrote; otherwise the bylaw is harmonised
on a calendar day within the 60 days, and not before the Assembly adopted the provisions it is brought into line with. A later bound (publication, entry
into force) only makes compliance harder. -/
def harmoniseAt (e : Date) (r : Reading) : Norm Situation Date :=
  { source := src "čl. 45 st. 2",
    scope := fun s => s.directorate = true ∧ e ≤ s.day,
    deontic := .duty fun s d => s.bylawDeparts = false ∨ (d.Valid ∧ d ≤ deadline e r ∧ adopted21 ≤ d) }

/-- The witness in words: the Finance Directorate on the day 21/22 enters into force, with a rulebook that still has the meal allowance or the personal
deduction as they stood before 21/22. Čl. 45 st. 2 governs it. Complying would need the rulebook harmonised by 26 February 2011 and not before 22
June 2022, and no day is both. This holds whatever the day `e` of 21/22's entry into force. -/
theorem defect (e : Date) : ImpossibleDuty (harmoniseAt e .act) := by
  refine (impossibleDuty_iff (n := harmoniseAt e .act) rfl).2 ⟨⟨true, true, e⟩, ⟨⟨rfl, Nat.le_refl _⟩, by simp [harmoniseAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact Bool.noConfusion h
  · rw [deadline_act] at h1
    exact not_between (a := ⟨2011, 2, 26⟩) (b := adopted21) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 21/22's entry into force, on any valid day after its adoption, the duty can be met in every situation (on that very day, for
instance). -/
theorem amendingLaw_meetable (e : Date) (hv : e.Valid) (ha : adopted21 ≤ e) : ¬ ImpossibleDuty (harmoniseAt e .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := harmoniseAt e .amendingLaw) rfl
    fun _ _ => ⟨e, Or.inr ⟨hv, Date.le_addDays hv 60, ha⟩⟩

end BihLaw.Findings.Bih3833
