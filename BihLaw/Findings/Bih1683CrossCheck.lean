import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1683, cross-check (MH-1506)

Second formalization, written without reading `BihLaw.Findings.Bih1683` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1506 and the text in
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The texts.**

* čl. 33 st. 1: "Za vrijeme kretanja vozila u saobraćaju na javnom putu vozač ne smije koristiti mobilni telefon odnosno
  druge uređaje za komuniciranje ako nema odnosno ne koristi opremu koja omogućava komuniciranje bez angažiranja ruku za
  vrijeme vožnje. …" St. 2 counts as movement a stop the driver is bound or forced to make on the carriageway. St. 3
  exempts police, ambulance, taxi and other drivers only for 'druge uređaje za komuniciranje', not for the telephone.
* čl. 235a st. 1: "Novčanom kaznom u iznosu od 200,00 KM do 400,00 KM kaznit će se za prekršaj: 1) vozač koji prilikom
  upravljanja vozilom koristi mobilni telefon ili drugi uređaj protivno odredbama člana 33. ovog zakona;".
* čl. 100: "Vozač bicikla, mopeda, lakog motocikla i motocikla mora upravljati vozilom na način … a naročito ne smije: …
  8) upotrebljavati mobilni telefon."
* čl. 238 st. 1: "Novčanom kaznom u iznosu od 40,00 KM kaznit će se za prekršaj: … 22) vozač bicikla, mopeda ili lahkog
  motocikla ili motocikla koji postupi protivno odredbama člana 100.;".
* St. 2 of both penal articles: other fines where the misdemeanour caused an accident.

**One misdemeanour.** Čl. 33 and čl. 100 tač. 8 both forbid the same driver to use the same telephone while driving: one
prohibition stated twice. Both penal points bound the one fine.

**Which conditions are compared.** The telephone alone (other devices of čl. 33 and the other points of čl. 100 are
different facts). Čl. 33 covers every vehicle, but only a public road, a moving vehicle and use without hands-free
equipment. Čl. 100 covers only the two-wheelers, but any use of the telephone, on any road ('put' includes an
uncategorised road, čl. 9 tač. 10). The conditions cross. If 'upotrebljavati' in čl. 100 meant only use without
hands-free equipment, they would still cross by the road (`conflict_if_hand_held_only`). Only if čl. 100 were confined to
all the conditions of čl. 33 would it be the narrower norm (`settled_if_all_limits_of_33`); its text has none of them.

Mitigating circumstances are left out. Amounts in KM.
-/

namespace BihLaw.Findings.Bih1683CrossCheck

open BihLaw

def zosps (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
    article }

inductive Vehicle where
  | bicycle
  | moped
  | lightMotorcycle
  | motorcycle
  /-- any other vehicle, e.g. a car -/
  | other
  deriving Repr, DecidableEq

/-- A driver on a road (čl. 9 tač. 79) judged for the use of a telephone; no mitigating circumstances. -/
structure Situation where
  vehicle : Vehicle
  /-- the driver uses a mobile telephone while driving -/
  usesPhone : Bool
  /-- with equipment for communicating without engaging the hands (čl. 33 st. 1) -/
  handsFree : Bool
  /-- on a 'javni put', not an uncategorised road (čl. 9 tač. 10, 13 and 33) -/
  publicRoad : Bool
  /-- the vehicle moves, or is stopped as in čl. 33 st. 2 -/
  moving : Bool
  /-- the misdemeanour caused a traffic accident (st. 2 of both articles) -/
  accident : Bool
  deriving Repr, DecidableEq

/-- čl. 238 st. 1: exactly 40 KM. The conduct is the fine imposed, in KM. -/
def allowed238 (fine : Nat) : Prop := fine = 40

/-- čl. 235a st. 1: 200 to 400 KM. -/
def required235a (fine : Nat) : Prop := 200 ≤ fine ∧ fine ≤ 400

/-- čl. 238 st. 1 tač. 22 with čl. 100 tač. 8: the driver of a bicycle, moped, light motorcycle or motorcycle who uses a
mobile telephone, with or without hands-free equipment; no accident (st. 2). -/
def permit238 : Norm Situation Nat :=
  { source := zosps "čl. 238 st. 1 tač. 22, čl. 100 tač. 8"
    scope := fun s => s.vehicle ≠ .other ∧ s.usesPhone = true ∧ s.accident = false
    deontic := .permission fun _ c => allowed238 c }

/-- čl. 235a st. 1 tač. 1 with čl. 33 st. 1 and 2: the driver of any vehicle who, while it moves on a public road, uses a
mobile telephone without hands-free equipment; no accident (st. 2). -/
def require235a : Norm Situation Nat :=
  { source := zosps "čl. 235a st. 1 tač. 1, čl. 33"
    scope := fun s => s.usesPhone = true ∧ s.handsFree = false ∧ s.publicRoad = true ∧ s.moving = true ∧
      s.accident = false
    deontic := .duty fun _ c => required235a c }

/-- A moped rider holding a telephone to the ear while riding on a public road. -/
def witness : Situation :=
  { vehicle := .moped, usesPhone := true, handsFree := false, publicRoad := true, moving := true, accident := false }

theorem no_fine_meets_both (c : Nat) : ¬ (allowed238 c ∧ required235a c) := by
  unfold allowed238 required235a; omega

theorem collide : Collide permit238 require235a witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨(fun h => nomatch h), rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, 40, rfl, ?_⟩
  show ¬ required235a _; unfold required235a; decide

/-- A moped rider telephoning with hands-free equipment falls under čl. 100 only. -/
theorem not_narrower_238 : ¬ MoreSpecific permit238 require235a :=
  not_moreSpecific_of (t := { witness with handsFree := true }) ⟨(fun h => nomatch h), rfl, rfl⟩ (fun h => nomatch h.2.1)

/-- A car driver falls under čl. 33 only. -/
theorem not_narrower_235a : ¬ MoreSpecific require235a permit238 :=
  not_moreSpecific_of (t := { witness with vehicle := .other }) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => h.1 rfl)

/-- The moped rider with a telephone in the hand on a public road breaches čl. 33 (fine of 200 to 400 KM, čl. 235a) and čl. 100
tač. 8 (fine of 40 KM, čl. 238). One act, crossing conditions, no clause on priority. -/
theorem conflict : GenuineConflict permit238 require235a :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl not_narrower_238 not_narrower_235a
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- čl. 100 tač. 8 read as covering only use without hands-free equipment. -/
def permit238HandHeld : Norm Situation Nat :=
  { permit238 with scope := fun s => permit238.scope s ∧ s.handsFree = false }

/-- On that reading the conflict stays: čl. 100 also reaches a road that is not public. -/
theorem conflict_if_hand_held_only : GenuineConflict permit238HandHeld require235a := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨(fun h => nomatch h), rfl, rfl⟩, rfl⟩, collide.2⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := { witness with publicRoad := false }) ⟨⟨(fun h => nomatch h), rfl, rfl⟩, rfl⟩
      (fun h => nomatch h.2.2.1)
  · exact not_moreSpecific_of (t := { witness with vehicle := .other }) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => h.1.1 rfl)

/-- Were čl. 100 tač. 8 confined to every condition of čl. 33, it would be the narrower norm and prevail. -/
theorem settled_if_all_limits_of_33 :
    Settled { permit238 with scope := fun s => permit238.scope s ∧ require235a.scope s } require235a := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with vehicle := .other }, ⟨rfl, rfl, rfl, rfl, rfl⟩, fun h => h.1.1 rfl⟩

/-- Control: if the two points were two misdemeanours (state Zakon o prekršajima čl. 21), a fine would be fixed for
each and both ranges could be kept. The finding rests on there being one. -/
theorem no_collision_if_two : ∃ first second : Nat, first = 40 ∧ (200 ≤ second ∧ second ≤ 400) := ⟨40, 200, by decide⟩

end BihLaw.Findings.Bih1683CrossCheck
