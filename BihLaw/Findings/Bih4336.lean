import BihLaw.Findings.Bih1792
import BihLaw.Findings.Bih4335

/-!
# BIH-4336: a person once sentenced for an offence against the constitutional order of the Federation has no right under the law on social protection of Zeničko-dobojski kanton, without a limit of time (čl. 6 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-3748, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon ("KZ") čl. 117 to 121 and 125, quoted there; the common questions; the readings not taken), for a benefit, as BIH-4399.

**The cantonal law** (4/25, official consolidated text). Čl. 6 st. 1: 'Pravo utvrđeno ovim Zakonom ne mogu ostvarivati lica koja su osuđena pravosnažnom sudskom presudom za krivična djela protiv ustavnog poretka Bosne i Hercegovine, ustavnog poretka
Federacije Bosne i Hercegovine i krivična djela protiv čovječnosti i međunarodnog prava.' No time, no sentence, no rehabilitation.

**The federal law on social protection must be passed first.** 36/99 čl. 7 st. 1 has the same bar for 'Prava utvrđena ovim zakonom': the permanent aid, the care allowance above 65, a place in an institution. Whether KZ, later and general, displaces it is the
question of BIH-3584 and 2217 and is not decided here. So for those rights the cantonal bar may decide nothing (`no_collision_for_federal_rights`). The cantonal law also has rights that 36/99 does not lay down. The witness claims one of them, čl. 18 st. 4:
'Izuzetno, pravo iz stava (3) ovog člana [zdravstveno osiguranje i osnovnu zdravstvenu zaštitu] može se priznati i licima koji nisu korisnici prava iz člana 19. i člana 97. ovog Zakona, pod uslovom da su stariji od 60 godina (žene), odnosno 65 godina
(muškarci) i da nisu osigurani po drugom osnovu.' (36/99 čl. 20 speaks of health care only for those who have a right of its čl. 19.)

**Is the bar a legal consequence of the conviction?** Yes, as for BIH-1792 and 4399: a law closes a right recognised by a decision of an authority (KZ čl. 118 st. 2 tač. c) because of a conviction. After prison the result does not need it
(`conflict_on_either_reading`), since čl. 121 st. 1 leaves only security measures and legal consequences as limits; after a suspended sentence it does.

**The offence.** Espionage (KZ čl. 157 st. 1, one to ten years) stands in the chapter 'Krivična djela protiv ustavnog poretka Federacije'. Convictions under the code of BiH are not claimed.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4336

open BihLaw Bih1792

/-- Where the right claimed comes from. -/
inductive Right where
  /-- laid down only by the cantonal law, as čl. 18 st. 4 -/
  | cantonalOnly
  /-- a right of 36/99, which its čl. 7 st. 1 closes to the same persons -/
  | ofFederalLaw
  deriving Repr, DecidableEq

/-- A convicted person who claims a right of the cantonal law. `person.eligible`: every condition of the right outside the bars is met. `person.post` plays no part. -/
structure Claimant where
  person : Case
  /-- the offence is on the list of čl. 6 st. 1 -/
  listedOffence : Bool
  right : Right
  deriving Repr

/-- No other bar closes the right: for a right of 36/99 and a listed offence its čl. 7 st. 1 does. -/
def NotBarredElsewhere (c : Claimant) : Prop := c.listedOffence = true → c.right = .cantonalOnly

/-- A federal norm of `Bih1792` read on claimants whose right no other bar closes. -/
def onClaimant (n : Norm Case Decision) : Norm Claimant Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun c => n.scope c.person ∧ NotBarredElsewhere c
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun c => e.holds c.person }
    deontic := .permission fun _ d => d = .accept }

/-- Cantonal čl. 6 st. 1 (quoted above). Conditions: a final conviction, not deleted (KZ čl. 125 st. 7), for an offence of the list. Compliant: the right is not granted. -/
def cl6 : Norm Claimant Decision :=
  { source := Bih4335.cantonalSource "čl. 6 st. 1"
    scope := fun c => Convicted c.person.sanction ∧ ¬ c.person.Deleted ∧ c.listedOffence = true
    deontic := .duty fun _ d => d = .shutOut }

/-- Six years for espionage, served eleven years ago; a man of 68 without health insurance. -/
def witness : Claimant := ⟨afterPrison .veteransRights, true, .cantonalOnly⟩

/-- Whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) : GenuineConflict (onClaimant (rehabilitationUnder ⟨isConsequence, true⟩)) cl6 := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, fun _ => rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨by simp [Convicted, witness, afterPrison], afterPrison_not_deleted .veteransRights, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro e he
  simp only [onClaimant, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- The witness in words: a man of 68 was sentenced to six years of prison for espionage and served the sentence eleven years ago, with no later conviction. He has no health insurance and claims it under čl. 18 st. 4. The conviction is deleted only after 15
years, so čl. 6 st. 1 bars him; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets him acquire every right. -/
theorem conflict : GenuineConflict (onClaimant rehabilitation) cl6 := conflict_on_either_reading true

/-- The same man after a suspended sentence, the probation still running. -/
def suspendedWitness : Claimant :=
  { person := { post := .veteransRights, sanction := .suspended, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                consequenceEndedByCourt := false, securityMeasure := false, eligible := true }
    listedOffence := true
    right := .cantonalOnly }

/-- KZ čl. 117 st. 2 lets no legal consequence follow a suspended sentence; čl. 6 st. 1 bars him. Rests on the reading that the bar is a legal consequence. -/
theorem conflict_after_suspended : GenuineConflict (onClaimant noConsequence) cl6 := by
  refine ⟨suspendedWitness, ⟨⟨⟨⟨rfl, rfl, trivial, rfl⟩, fun _ => rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨by simp [Convicted, suspendedWitness], fun ⟨_, _, ht, _⟩ => Option.noConfusion ht, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro e he
  simp only [onClaimant, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-! ## Controls -/

/-- For a right of 36/99 that law's own čl. 7 st. 1, as long as it stands, already closes the right: nothing is claimed. -/
theorem no_collision_for_federal_rights (n : Norm Case Decision) (c : Claimant) (h : c.right = .ofFederalLaw) : ¬ Collide (onClaimant n) cl6 c :=
  fun hc => Right.noConfusion (h.symm.trans (hc.1.1.2 hc.2.1.1.2.2))

/-- Within ten years after prison the bar is a legal consequence KZ allows, unless a court ended it. -/
theorem no_collision_within_ten_years (c : Claimant) (ht : ∀ t, c.person.monthsSince = some t → t ≤ 120)
    (hcourt : c.person.consequenceEndedByCourt = false) : ¬ Collide (onClaimant rehabilitation) cl6 c :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun c => (byConsequence taken).holds c.person }
    (by simp [onClaimant, rehabilitation, rehabilitationUnder]) ⟨rfl, hf.1.1.2.1, ht, hb.1.2.1, hcourt⟩

/-- If KZ did not speak to conditions set by cantonal laws, nothing would collide. -/
theorem no_collision_if_not_addressed (b : Bool) (c : Claimant) : ¬ Collide (onClaimant (rehabilitationUnder ⟨b, false⟩)) cl6 c :=
  fun hc => Bool.false_ne_true hc.1.1.1.1

/-- If the bar were a mere condition of the benefit, čl. 117 st. 2 would not reach it. -/
theorem no_collision_after_suspended_if_not_consequence (b : Bool) (c : Claimant) : ¬ Collide (onClaimant (noConsequenceUnder ⟨false, b⟩)) cl6 c :=
  fun hc => Bool.false_ne_true hc.1.1.1.2.1

end BihLaw.Findings.Bih4336
