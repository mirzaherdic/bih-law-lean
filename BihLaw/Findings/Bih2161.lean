import BihLaw.Defeasible

/-!
# BIH-2161: disciplinary withdrawal of a juvenile's extended right to visits: allowed (FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 156 st. 1, čl. 153 st. 1 tač. a) vs disciplinary measures that restrict communication with family members are forbidden (čl. 155)

Službene novine Federacije BiH 7/14, 74/20. Formalized in MH-1607.

* Čl. 156 st. 1: "Zbog povrede odredaba ovog zakona koje se odnose na pravila boravka u ustanovi odgojno-popravnog doma, pravila kućnog reda i radne
  discipline, obaveza i programa postupanja i naloga ovlaštenih osoba maloljetniku se mogu izreći disciplinske mjere opomene i oduzimanja
  dodijeljenih pogodnosti."
* Čl. 153 st. 1, the benefits: "a) prošireno pravo na prijem posjeta, b) slobodne izlaske iz doma u grad, c) posjete sportskim, kulturnim i drugim
  prikladnim događajima …, d) posjete porodici, srodnicima ili drugim bliskim osobama za vrijeme vikenda i praznika i e) dodatna odsustva …".
* Čl. 155: "Zabranjene su disciplinske mjere koje uključuju uskraćivanje rada, smanjenje hrane, ograničenje komunikacije maloljetnika sa članovima
  porodice, zatvaranje u mračne prostorije i samice, …"
* Čl. 156 st. 2: "Pogodnosti predviđene članom 153. stav (1) tačka d) ovog zakona mogu se ograničiti samo ako bi posjeta porodici, srodnicima ili
  drugim bliskim osobama ugrozila fizičko i mentalno zdravlje maloljetnika ili na drugi način ometala izvršenje odgojne mjere …"

**The visits home (tač. d) are not claimed.** Čl. 156 st. 2 is a rule of its own on restricting them, strictly narrower than čl. 155, and prevails
(`home_visits_settled`). For the extended right to receive visits (tač. a) there is no such rule.

**The readings the result turns on.**
* *What the ban is compared with.* Both articles speak of kinds of disciplinary measures: čl. 156 st. 1 lists two, čl. 155 bans those with certain
  effects. Compared so, the conditions cross: a withdrawn outing falls only under čl. 156 st. 1, a ban on letters only under čl. 155 (`conflict`).
  If čl. 155 is read as a limit on every disciplinary decision, čl. 156 st. 1 is strictly narrower and prevails (`settled_if_general_limit`). For
  that: the visits home show that the legislator counted on withdrawing contact given as a benefit. Against it: a ban that yields to the only article listing
  the permitted measures would forbid nothing that čl. 156 st. 1 did not already leave out; and st. 2 is a rule for tač. d alone.
* *Whether visits are 'komunikacija'.* Čl. 152 st. 1 has 'da komunicira u pisanoj formi ili telefonom' in tač. i and the family's weekly visits apart, in
  tač. k; and a benefit goes beyond that weekly visit. If only letters and calls count, or only the ordinary right, nothing collides
  (`not_genuine_if_letters_only`). Taken here: contact with the family in any form, since čl. 155 names no form and protects the tie to the family.
The act does not decide either point, so `conflict` holds on the readings taken only.

Modelling choices.
* Situation: a breach by a juvenile and the measure considered for it. Conduct: whether it is imposed.
* Čl. 179 st. 1 applies both articles to the juvenile prison too; the witness is in the home.
* The hearing and the reasons (čl. 154 st. 2) concern the procedure for every measure and are taken as met.
-/

namespace BihLaw.Findings.Bih2161

open BihLaw

/-- Čl. 153 st. 1 tač. a to e. -/
inductive Benefit where
  | extendedVisits
  | outings
  | events
  | homeVisits
  | extraLeave
  deriving DecidableEq, Repr

/-- The disciplinary measure considered. -/
inductive Measure where
  /-- 'opomena' -/
  | warning
  /-- 'oduzimanje dodijeljenih pogodnosti' -/
  | withdraw (b : Benefit)
  /-- a ban on the letters and calls of čl. 152 st. 1 tač. i with the family -/
  | noLetters
  /-- any other -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- the juvenile is in the correctional home -/
  inHome : Bool
  /-- broke the rules named in čl. 156 st. 1 -/
  breach : Bool
  /-- the benefits granted to the juvenile -/
  granted : Benefit → Bool
  measure : Measure
  /-- a visit home would endanger the juvenile's health or disturb the measure (čl. 156 st. 2) -/
  homeVisitHarms : Bool

inductive Decision where
  | impose
  | refrain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- The measures of čl. 156 st. 1: a warning, or the withdrawal of a benefit that was granted. -/
def Listed (c : Case) : Prop := c.measure = .warning ∨ ∃ b, c.measure = .withdraw b ∧ c.granted b = true

/-- The measures that restrict contact with the family. -/
def RestrictsFamily (c : Case) : Prop :=
  c.measure = .withdraw .extendedVisits ∨ c.measure = .withdraw .homeVisits ∨ c.measure = .noLetters

/-- Čl. 156 st. 1 (quoted above). Conditions encoded: the correctional home; a breach; a listed measure. Exception: visits home, unless the condition of
st. 2 is met. Allowed: imposing the measure. -/
def withdrawal : Norm Case Decision :=
  { source := src "čl. 156 st. 1"
    scope := fun c => c.inHome = true ∧ c.breach = true ∧ Listed c
    exceptions := [{ source := src "čl. 156 st. 2", holds := fun c => c.measure = .withdraw .homeVisits ∧ c.homeVisitHarms = false }]
    deontic := .permission fun _ d => d = .impose }

/-- Čl. 155 (quoted above), the restriction of communication with the family. Condition encoded: the measure restricts it. Compliant: not imposing
it. -/
def ban : Norm Case Decision :=
  { source := src "čl. 155"
    scope := RestrictsFamily
    deontic := .duty fun _ d => d = .refrain }

/-- The extended right to visits was granted, the juvenile broke the house rules, and its withdrawal is considered. -/
def witness : Case :=
  { inHome := true, breach := true, granted := fun b => b = .extendedVisits, measure := .withdraw .extendedVisits, homeVisitHarms := false }

theorem withdrawal_applies : withdrawal.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inr ⟨.extendedVisits, rfl, rfl⟩⟩, ?_⟩
  intro e he
  simp only [withdrawal, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact absurd h.1 (by decide)

/-- Under čl. 156 st. 1 only: the outings to town are withdrawn. -/
def outingsWithdrawn : Case := { witness with granted := fun _ => true, measure := .withdraw .outings }

/-- Under čl. 155 only: a ban on letters to the family. -/
def lettersBanned : Case := { witness with measure := .noLetters }

theorem outings_free : ¬ RestrictsFamily outingsWithdrawn := by
  intro h
  rcases h with h | h | h <;> exact absurd h (by decide)

theorem letters_not_listed : ¬ Listed lettersBanned := by
  intro h
  rcases h with h | ⟨_, h, _⟩ <;> exact Measure.noConfusion h

/-- The witness in words: a juvenile in the correctional home behaved well and was granted visits beyond the weekly one, which the parents use. The
juvenile then breaks the house rules. Čl. 156 st. 1 allows the home to withdraw the benefit as a disciplinary measure; the parents can then come less
often, so the measure restricts contact with the family and čl. 155 forbids it. One act, conditions that cross, no clause on priority. Holds on the
readings of the module header. -/
theorem conflict : GenuineConflict withdrawal ban :=
  ⟨witness, ⟨withdrawal_applies, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .impose, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := outingsWithdrawn) ⟨rfl, rfl, Or.inr ⟨.outings, rfl, rfl⟩⟩ outings_free)
      (not_moreSpecific_of (t := lettersBanned) (Or.inr (Or.inr rfl)) (fun h => letters_not_listed h.2.2))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-! ## The other readings -/

/-- Čl. 155 as a limit on every disciplinary decision: the effect of the measure is part of what is forbidden, not of the conditions. -/
def banGeneral : Norm Case Decision :=
  { source := src "čl. 155"
    scope := fun _ => True
    deontic := .duty fun c d => d = .impose → ¬ RestrictsFamily c }

/-- Then čl. 156 st. 1 is strictly narrower and prevails. -/
theorem settled_if_general_limit : Settled withdrawal banGeneral :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, lettersBanned, trivial, fun h => letters_not_listed h.2.2⟩ (fun _ => id) (fun _ => id) (fun _ => id)

/-- Čl. 155 if only letters and calls are 'komunikacija'. -/
def banLetters : Norm Case Decision := { ban with scope := fun c => c.measure = .noLetters }

/-- Then no listed measure is a banned one. -/
theorem not_genuine_if_letters_only : ¬ GenuineConflict withdrawal banLetters := by
  intro ⟨c, ⟨hw, hb, _⟩, _⟩
  have hm : c.measure = .noLetters := hb.1
  rcases hw.1.2.2 with h | ⟨_, h, _⟩ <;> exact Measure.noConfusion (hm.symm.trans h)

/-- Čl. 156 st. 2 as a rule of its own: a granted benefit of visits home may be restricted when the visit would do harm. -/
def homeVisitRule : Norm Case Decision :=
  { source := src "čl. 156 st. 2"
    scope := fun c => c.inHome = true ∧ c.breach = true ∧ c.measure = .withdraw .homeVisits ∧ c.granted .homeVisits = true ∧
      c.homeVisitHarms = true
    deontic := .permission fun _ d => d = .impose }

/-- For the visits home the act has decided: the narrower st. 2 prevails over čl. 155. -/
theorem home_visits_settled : Settled homeVisitRule ban :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr (Or.inl h.2.2.1), lettersBanned, Or.inr (Or.inr rfl), fun h => Measure.noConfusion h.2.2.1⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

end BihLaw.Findings.Bih2161
