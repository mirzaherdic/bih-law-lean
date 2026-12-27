import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-3834: the Brčko Director to harmonise the bylaws "u roku od 60 dana od dana stupanja na snagu ovog zakona", a period that ended in February 2011, eleven years before 38/22 wrote the duty

Brčko Zakon o porezu na dobit, Službeni glasnik Brčko distrikta BiH 17/22 (official consolidated text of 60/10, 57/11, 33/12, 30/20), 38/22.
Formalized in MH-2580.

* čl. 43 st. 2: "Direktor je dužan u roku od 60 dana od dana stupanja na snagu ovog zakona izvršiti usklađivanje podzakonskih akata s odredbama ovog
  zakona."
* 38/22 čl. 3 (the Assembly's print, read in MH-2580): "U članu 43 iza stava 1 dodaje se novi stav 2 koji glasi: …". 38/22 was adopted on 2 November
  2022. Its čl. 4, the only final article, says: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u Službenom glasniku Brčko distrikta Bosne
  i Hercegovine, a primjenjivat će se od 01. januara 2023. godine." It sets no period of its own for bylaws.
* čl. 45: "Zakon o porezu na dobit je stupio na snagu 28. decembra 2010. godine, a njegove izmjene i dopune 31. decembra 2011. godine, …"

**The reading.** Words an amending law writes into an act speak of that act, so "ovog zakona" in čl. 43 st. 2 is the Zakon o porezu na dobit. Čl. 45 dates
its entry into force 28 December 2010, apart from those of its amendments, and čl. 43 st. 1, one paragraph above, uses the same words for that day
(`Reading.act`, as in BIH-0409, 0514, 0595 and 3833). The 60 days ended on 26 February 2011. The other reading (`Reading.amendingLaw`) counts from 38/22,
which the Assembly evidently meant; the duty can then be met (`amendingLaw_meetable`). The publication day of 38/22 is not on record, so its entry into
force is a parameter.
-/

namespace BihLaw.Findings.Bih3834

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- Čl. 45. -/
def inForceAct : Date := ⟨2010, 12, 28⟩

/-- The day the Assembly adopted 38/22. -/
def adopted38 : Date := ⟨2022, 11, 2⟩

/-- The last of the 60 days, the day of entry into force not counted; `e` is the day 38/22 entered into force. -/
def deadline (e : Date) : Reading → Date
  | .act => inForceAct.addDays 60
  | .amendingLaw => e.addDays 60

theorem deadline_act (e : Date) : deadline e .act = ⟨2011, 2, 26⟩ := by
  show inForceAct.addDays 60 = _
  decide +kernel

/-- The Director on a day. -/
structure Situation where
  /-- the addressee is the Director ("Direktor") -/
  director : Bool
  /-- a bylaw departs from a provision as 38/22 wrote it (čl. 8 st. 2 f and g, čl. 39a st. 2) -/
  bylawDeparts : Bool
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/22 (prečišćeni tekst: 60/10, 57/11, 33/12, 30/20), 38/22", article }

/-- Čl. 43 st. 2 (quoted above). Conditions: the addressee is the Director, on a day the paragraph is in force (from 38/22's entry into force `e`).
Complying (conduct: the day the bylaw is harmonised): nothing is left to do where no bylaw departs from what 38/22 wrote; otherwise the bylaw is harmonised
on a calendar day within the 60 days, and not before the Assembly adopted the provisions it is brought into line with. A later bound (publication, entry
into force) only makes compliance harder. -/
def harmoniseAt (e : Date) (r : Reading) : Norm Situation Date :=
  { source := src "čl. 43 st. 2",
    scope := fun s => s.director = true ∧ e ≤ s.day,
    deontic := .duty fun s d => s.bylawDeparts = false ∨ (d.Valid ∧ d ≤ deadline e r ∧ adopted38 ≤ d) }

/-- The witness in words: the Director on the day 38/22 enters into force, with a rulebook that still has sports donations under the limit of 3 %.
Čl. 43 st. 2 governs it. Complying would need the rulebook harmonised by 26 February 2011 and not before 2 November 2022, and no day is both. This
holds whatever the day `e` of 38/22's entry into force. -/
theorem defect (e : Date) : ImpossibleDuty (harmoniseAt e .act) := by
  refine (impossibleDuty_iff (n := harmoniseAt e .act) rfl).2 ⟨⟨true, true, e⟩, ⟨⟨rfl, Nat.le_refl _⟩, by simp [harmoniseAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact Bool.noConfusion h
  · rw [deadline_act] at h1
    exact not_between (a := ⟨2011, 2, 26⟩) (b := adopted38) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 38/22's entry into force, on any valid day after its adoption, the duty can be met in every situation (on that very day, for
instance). -/
theorem amendingLaw_meetable (e : Date) (hv : e.Valid) (ha : adopted38 ≤ e) : ¬ ImpossibleDuty (harmoniseAt e .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := harmoniseAt e .amendingLaw) rfl
    fun _ _ => ⟨e, Or.inr ⟨hv, Date.le_addDays hv 60, ha⟩⟩

end BihLaw.Findings.Bih3834
