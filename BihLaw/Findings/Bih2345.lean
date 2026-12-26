import BihLaw.Defeasible

/-!
# BIH-2345: recordings of the register offices: kept for at least six months (FBiH Pravilnik o tehničkoj zaštiti čl. 7 st. 1 tač. 3) vs kept no longer than the purpose needs (state Zakon o zaštiti ličnih podataka čl. 7 st. 1 tač. e)

Formalized in MH-1769.

* Rulebook čl. 7 st. 1 tač. 3: 'da se videozapis čuva minimalno šest mjeseci u objektima, odnosno prostorijama same lokacije ukoliko ne postoji centralni sistem'. The last
  words are read with the place (the reading where they condition the six months too is met by the witness, which has no central system). St. 2: the measures are
  provided only when not already provided on another ground.
* Data law čl. 7 st. 1 tač. e: 'podaci moraju biti čuvani u formi koja omogućava identifikaciju nosioca podataka i to ne duže nego što je potrebno u svrhe u koje se lični
  podaci obrađuju.' Longer keeping only for archiving in the public interest, research or statistics.

**Open term.** How long is 'potrebno' the law does not say. The theorem assumes that it was determined to be less than six months for the recordings in question.

**The rulebook's period is not itself the answer.** Čl. 25 st. 1 lets a special law, not a rulebook, restrict čl. 7, and the register law has no period for recordings. The 12
months of čl. 57 st. 6 are for the record of who used the system, not for the recording.

**Conduct** is the number of months the recording is kept as recorded, with recognisable persons. Blurring it earlier would meet the state law, but what is kept would
no longer be the recording that the rulebook wants, on which the entrance and the workplace 'jasno' can be seen (tač. 2).

**Dates.** The state law applies after 210 days from 8. 3. 2025 (čl. 120: 'primjenjuje se nakon isteka 210 dana od dana stupanja na snagu'), so from 5. 10. 2025.
Čl. 116 st. 2: 'Kontrolori podataka i obrađivači koji su započeli obrade ličnih podataka dužni su te obrade uskladiti s ovim zakonom u roku od dvije godine od
njegovog stupanja na snagu.' Read widely, in favour of the controller: processing begun before that day is not measured by the law until 8. 3. 2027 (`alignment`, an
exception). Čl. 116 st. 1 gives the same time for aligning 'odredbe drugih zakona'; a rulebook is no law, and an order to align suspends nothing.

**Priority.** A bylaw of one legal order against a law of another: nothing reconciles them.
-/

namespace BihLaw.Findings.Bih2345

open BihLaw

/-- A recording of the cameras in a register office. -/
structure Recording where
  /-- the day it was made, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- persons can be recognised on it -/
  personal : Bool
  /-- the measure is already provided on another ground (rulebook čl. 7 st. 2) -/
  providedOtherwise : Bool
  /-- there is a central system -/
  centralSystem : Bool
  /-- kept only for archiving in the public interest, research or statistics -/
  archiveOnly : Bool
  /-- the months after which the purpose is said to be met -/
  neededMonths : Nat
  deriving Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra",
    gazette := "Službene novine Federacije BiH 68/12, 59/13", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Met in `r`: the purposes of the recording need it no longer than `r.neededMonths`. -/
def needed : OpenTerm Recording :=
  { term := "ne duže nego što je potrebno u svrhe u koje se lični podaci obrađuju"
    source := dataLaw "čl. 7 st. 1 tač. e"
    decidedBy := "the controller, and on supervision the Agency for the protection of personal data, under review by the Court of BiH (čl. 103)"
    why := "the law gives no period and no measure for recordings of video surveillance" }

/-- Rulebook čl. 7 st. 1 tač. 3 (quoted above). -/
def sixMonths : Norm Recording Nat :=
  { source := rulebook "čl. 7 st. 1 tač. 3"
    enacted := 20120823
    scope := fun r => r.centralSystem = false
    exceptions := [{ source := rulebook "čl. 7 st. 2", holds := fun r => r.providedOtherwise = true }]
    deontic := .duty fun _ months => 6 ≤ months }

/-- Data law čl. 7 st. 1 tač. e (quoted above). -/
def noLonger : Norm Recording Nat :=
  { source := dataLaw "čl. 7 st. 1 tač. e"
    enacted := 20250308
    scope := fun r => 20251005 ≤ r.day ∧ r.personal = true ∧ needed.Holds r
    exceptions := [{ source := dataLaw "čl. 116 st. 2", holds := fun r => r.begunBefore = true ∧ r.day < 20270308 },
      { source := dataLaw "čl. 7 st. 1 tač. e", holds := fun r => r.archiveOnly = true }]
    deontic := .duty fun r months => months ≤ r.neededMonths }

def witness : Recording :=
  { day := 20260601, begunBefore := false, personal := true, providedOtherwise := false, centralSystem := false, archiveOnly := false, neededMonths := 1 }

/-- The witness in words: a municipality installs cameras in its register office in June 2026. On a recording of an ordinary day parties and staff can be recognised, and
nothing happened. If the purpose, protection of persons and property, needs it no longer than a month, the state law has it erased then and the rulebook has it kept for
five months more. -/
theorem conflict (h : Determined [needed] witness) : GenuineConflict sixMonths noLonger := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨⟨by simp [witness], rfl, h _ (List.mem_cons_self ..)⟩, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [sixMonths, noLonger, rulebook, dataLaw]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [sixMonths, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]
  · intro e he
    simp only [noLonger, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]
  · intro c hc
    have h1 : 6 ≤ c := hc.1
    have h2 : c ≤ 1 := hc.2
    omega

/-! ## Control -/

/-- If the purpose needs the recording for six months or more, nothing collides. -/
theorem no_collision_if_six_months_needed (r : Recording) (h : 6 ≤ r.neededMonths) : ¬ Collide sixMonths noLonger r :=
  fun hc => hc.2.2 6 ⟨Nat.le_refl 6, h⟩

end BihLaw.Findings.Bih2345
