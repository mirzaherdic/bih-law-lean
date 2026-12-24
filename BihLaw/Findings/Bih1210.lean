import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1210: an adult education organiser that does not work according to the programme of čl. 31: fined 1.000–5.000 KM (Zakon o obrazovanju odraslih čl. 64 st. 1 tač. c) vs 2.000–10.000 KM (čl. 64 st. 2 tač. b)

Kanton Sarajevo, Zakon o obrazovanju odraslih (Službene novine Kantona Sarajevo 40/15, 40/20; 40/20 applied in `corpus/`, no
official consolidated text; 40/20 does not touch čl. 64), čl. 64 st. 1: "Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za
prekršaj Organizator obrazovanja odraslih, ako: … c) ne obavlja djelatnost u skladu sa programom obrazovanja odraslih iz
čl. 31., 36., 39., 41.;" st. 2: "Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj Organizator
obrazovanja odraslih koji: … b) ne obavlja djelatnost u skladu sa Programom (član 31.);".

The shape of BIH-0274 (the law of Unsko-sanski kanton) and BIH-0096: two fine ranges for one offence.

Modelling choices.
* Conduct: the fine imposed on the organiser, in KM.
* **The two items describe one offence.** Both say "ne obavlja djelatnost u skladu sa" the programme and both cite čl. 31.
  "Program obrazovanja odraslih (u daljem tekstu: Program obrazovanja)" is one term, defined in čl. 31 st. 1 for formal and
  non-formal programmes alike. The other articles of st. 1 tač. c name no other programme: čl. 36 says how formal programmes
  are delivered, čl. 39 where the practical ones are, and čl. 41, on the validation of prior learning, mentions no
  programme. So whoever departs from a programme "iz čl. 31., 36., 39., 41." departs from the Program of čl. 31, and the
  items have the same cases.
* **The narrow reading**, not taken: st. 2 tač. b as the special rule for čl. 31, st. 1 tač. c reaching also breaches of
  rules written only in čl. 36, 39 or 41 (consultations beyond the 30% of čl. 36 st. 3). Then st. 2 is strictly narrower and
  *lex specialis* settles the collision for it (`settled_on_narrow_reading`). It leaves the citation of čl. 31 in st. 1
  tač. c without a single case, though the legislature wrote it first in the list; and tač. c fines work not in accordance
  with the programme, not a breach of those articles. The finding rests on the first reading.
* A range bounds the court and leaves the amount within it to the court. As in BIH-0096 and BIH-0274, st. 2 is written as
  the permission to fine any amount from 2.000 to 10.000 KM and st. 1 as the duty to stay within 1.000 to 5.000 KM. Read as
  two duties only, the ranges share 2.000–5.000 KM (`ranges_overlap`) and nothing collides.
* FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25): čl. 24 has the court fix a fine for each offence
  when the offender commits several ("više prekršaja") by one act; here one offence is described twice, so it does not order
  the items. Čl. 19 lets a fine go below the minimum in mitigating circumstances, so the floor of st. 2 is not absolute; the
  witness is a fine above the ceiling of st. 1, which no provision read lets the court exceed for a single offence.
* St. 3 (the responsible person, 1.000–3.000 KM) and st. 4 (a ban of one to three years) treat both paragraphs alike.
* Priority: one act, one version of čl. 64, no clause that orders the paragraphs, the same conditions:
  `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih1210

open BihLaw

/-- An offender before the misdemeanour court. -/
structure Case where
  /-- an organiser of adult education ("Organizator obrazovanja odraslih") -/
  organiser : Bool
  /-- it does not run its activity in accordance with its adult education programme (čl. 31) -/
  notPerProgramme : Bool
  /-- what it departs from is a rule written only in čl. 36, 39 or 41 (used only for the narrow reading) -/
  onlyOtherArticles : Bool
  deriving Repr

/-- Conduct: the fine imposed on the organiser, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article }

/-- čl. 64 st. 2 tač. b: "Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj Organizator obrazovanja
odraslih koji: … b) ne obavlja djelatnost u skladu sa Programom (član 31.);"

Conditions encoded: an organiser of adult education that does not run its activity according to the programme.
Allowed: any fine from 2.000 to 10.000 KM. -/
def range2 : Norm Case FineKM :=
  { source := src "čl. 64 st. 2 tač. b"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 10000 }

/-- čl. 64 st. 1 tač. c: "Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj Organizator obrazovanja odraslih,
ako: … c) ne obavlja djelatnost u skladu sa programom obrazovanja odraslih iz čl. 31., 36., 39., 41.;"

Conditions encoded: an organiser of adult education that does not run its activity according to the programme.
Compliant: a fine from 1.000 to 5.000 KM. -/
def range1 : Norm Case FineKM :=
  { source := src "čl. 64 st. 1 tač. c"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 5000 }

/-- Witness: an organiser delivers an approved retraining programme with far fewer hours than the programme prescribes. -/
def witness : Case := { organiser := true, notPerProgramme := true, onlyOtherArticles := false }

theorem collide : Collide range2 range1 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨7000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- An organiser that delivers a retraining programme with far fewer hours than the programme prescribes does not run its
activity in accordance with the programme of čl. 31; čl. 64 st. 1 tač. c and st. 2 tač. b both describe that offence. A fine
of 7.000 KM, which st. 2 lets the court impose, is above the 5.000 KM of st. 1. One act, the same conditions, no clause on
priority: the conflict is genuine. -/
theorem conflict : GenuineConflict range2 range1 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: an organiser that works according to the programme falls under neither item. -/
theorem no_collision_per_programme : ¬ Collide range2 range1 { witness with notPerProgramme := false } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- The ranges overlap: a fine of 3.000 KM lies in both. The collision is between what one paragraph allows and the other
forbids, not between two duties. -/
theorem ranges_overlap : ∃ c : FineKM, (2000 ≤ c ∧ c ≤ 10000) ∧ (1000 ≤ c ∧ c ≤ 5000) := ⟨3000, by decide⟩

/-! ## The narrow reading (not taken) -/

/-- čl. 64 st. 2 tač. b read as confined to what čl. 31 alone governs. -/
def range2Narrow : Norm Case FineKM :=
  { range2 with
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true ∧ s.onlyOtherArticles = false }

/-- On that reading st. 2 tač. b is *lex specialis* and the collision is settled for it. -/
theorem settled_on_narrow_reading : Settled range2Narrow range1 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => ⟨h.1, h.2.1⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨{ witness with onlyOtherArticles := true }, ⟨rfl, rfl⟩, ?_⟩
  intro ⟨_, _, h⟩
  cases h

end BihLaw.Findings.Bih1210
