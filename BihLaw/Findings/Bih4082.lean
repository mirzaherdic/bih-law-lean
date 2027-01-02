import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4082: an adult education organiser in Brčko that does not run its activity according to the programme: fined 2.000–10.000 KM (Zakon o obrazovanju odraslih čl. 61 st. 1 tač. b) and 1.000–5.000 KM (čl. 62 st. 1 tač. c)

Formalized in MH-3553, in the shape of the certified BIH-0274.

Zakon o obrazovanju odraslih u Brčko distriktu BiH (Službeni glasnik Brčko distrikta BiH 50/18).
* čl. 61 st. 1: 'Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj organizator obrazovanja odraslih koji: …
  b) ne obavlja djelatnost u skladu s programom obrazovanja (član 31 ovog zakona);'
* čl. 62 st. 1: 'Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj organizator obrazovanja odraslih ako: … c) ne obavlja
  djelatnost u skladu s programom obrazovanja iz članova 31, 35, 39, 40 i 41 ovog zakona;'
* čl. 31 defines the term: 'Program obrazovanja odraslih (u daljnjem tekstu: Program obrazovanja) je dokument koji donosi Odjeljenje …,
  ako je riječ o formalnom obrazovanju' (st. 1); the non-formal programme is adopted by the organiser (st. 2).

**One misdemeanour.** Zakon o prekršajima Brčko distrikta čl. 14 st. 1 has a fine fixed for each of several misdemeanours ('više
prekršaja'). Both points punish one departure of one organiser from one programme, in the same words, so this is one misdemeanour
described twice, and both ranges bound the one fine. An inference: `no_collision_if_two` is the other reading.

**The same cases.** Every programme, formal or non-formal, is adopted under čl. 31. The other articles of čl. 62 tač. c only list the
formal programmes (35) or regulate practical work (39), training at employers (40) and validation (41). So a breach of the programme is
always a breach of a programme of čl. 31. This too is an inference. If čl. 62 tač. c also had cases of its own, known only to čl. 35 and
39 to 41, and were compared whole, čl. 61 would be the narrower rule and prevail (`settled_if_compared_whole`); its citation of čl. 31
would then have no effect. No words of the act choose between the two.

**The fine.** As in BIH-0274, čl. 61 is the permission to fine any amount in its range and čl. 62 the duty to stay in its own. The ranges
overlap at 2.000–5.000 KM, so as two duties they can both be met (`both_ranges_met`). The witness fine is above a ceiling, so the
mitigation of Zakon o prekršajima čl. 12 st. 3 does not reach it. The responsible person's fine and the optional ban are the same in both.
-/

namespace BihLaw.Findings.Bih4082

structure Case where
  /-- 'organizator obrazovanja odraslih' -/
  organiser : Bool
  /-- 'ne obavlja djelatnost u skladu s programom obrazovanja' -/
  notPerProgramme : Bool
  /-- The breach is one only čl. 35, 39, 40 or 41 knows, not čl. 31. Used only for the reading not taken. -/
  onlyOtherArticles : Bool
  deriving Repr

/-- The fine imposed on the organiser, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 50/18", article }

/-- čl. 61 st. 1 tač. b (quoted above). Conditions: an organiser that does not run its activity according to the programme.
Allowed: any fine from 2.000 to 10.000 KM. -/
def range61 : Norm Case FineKM :=
  { source := src "čl. 61 st. 1 tač. b"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 10000 }

/-- čl. 62 st. 1 tač. c (quoted above). The same conditions. Compliant: a fine from 1.000 to 5.000 KM. -/
def range62 : Norm Case FineKM :=
  { source := src "čl. 62 st. 1 tač. c"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 5000 }

/-- An organiser delivers an approved retraining programme with far fewer lessons than the programme prescribes. -/
def witness : Case := { organiser := true, notPerProgramme := true, onlyOtherArticles := false }

/-- The witness departs from its programme, a programme of čl. 31, so both points describe it. A fine of 7.000 KM is within čl. 61
and above the ceiling of čl. 62. One act, the same conditions, no clause on priority. -/
theorem conflict : GenuineConflict range61 range62 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨7000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: some fines are within both ranges. -/
theorem both_ranges_met : ∃ c : FineKM, (2000 ≤ c ∧ c ≤ 10000) ∧ (1000 ≤ c ∧ c ≤ 5000) :=
  ⟨3000, by decide, by decide⟩

/-- Control: an organiser that keeps to the programme falls under neither point. -/
theorem no_collision_per_programme : ¬ Collide range61 range62 { witness with notPerProgramme := false } :=
  fun ⟨h, _⟩ => Bool.noConfusion h.1.2

/-! ## The other readings -/

/-- čl. 61 tač. b confined to breaches of čl. 31, beside a čl. 62 tač. c with cases of its own. -/
def range61Narrow : Norm Case FineKM :=
  { range61 with
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true ∧ s.onlyOtherArticles = false }

/-- Compared whole on that reading, čl. 61 is the special rule and prevails. -/
theorem settled_if_compared_whole : Settled range61Narrow range62 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => ⟨h.1, h.2.1⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with onlyOtherArticles := true }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩

/-- Which article a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | under61
  | under62
  deriving DecidableEq, Repr

structure Fixing where
  offence : Offence
  amount : FineKM
  deriving Repr

def range61IfTwo : Norm Case Fixing :=
  { source := range61.source
    scope := range61.scope
    deontic := .permission fun _ f => f.offence = .under61 ∧ 2000 ≤ f.amount ∧ f.amount ≤ 10000 }

def range62IfTwo : Norm Case Fixing :=
  { source := range62.source
    scope := range62.scope
    deontic := .duty fun _ f => f.offence = .under62 → 1000 ≤ f.amount ∧ f.amount ≤ 5000 }

/-- As two misdemeanours, each with its own fine, nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range61IfTwo range62IfTwo s :=
  fun ⟨_, _, _, ⟨h, _⟩, hn⟩ => hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih4082
