import BihLaw.Defeasible

/-!
# BIH-2161, cross-check (MH-1945)

Second formalization, written without reading `BihLaw.Findings.Bih2161` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1945 and the text in `corpus/`.

**The power.** FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 156 st. 1: for a
breach of the rules of stay in the correctional home "maloljetniku se mogu izreći disciplinske mjere opomene i oduzimanja
dodijeljenih pogodnosti". The benefits are those of čl. 153 st. 1, first "a) prošireno pravo na prijem posjeta". Čl. 153
st. 2: this "podrazumijeva i češće posjete osoba iz člana 152. stav (1) tačka m)", so more visits by other persons
**too**, beside those by the family (čl. 152 st. 1 tač. k: once a week).

**The prohibition.** Čl. 155: "Zabranjene su disciplinske mjere koje uključuju … ograničenje komunikacije maloljetnika
sa članovima porodice, …".

**Čl. 156 st. 2** limits the withdrawal of benefit d) (visits to the family) to two grounds. It says nothing of benefit
a). It calls taking a benefit back 'ograničiti', which supports reading the withdrawal of family visits as a 'ograničenje'.

**The reading.** A measure after which the family may visit less often than before restricts communication with it.
The other reading, that čl. 155 protects only the contact čl. 152 gives everyone, is `no_conflict_on_floor_reading`.

**Specialis.** Čl. 155 speaks of measures by their content, so the measure under consideration is part of the
situation. The conditions then cross: čl. 156 st. 1 covers withdrawals that do not touch the family, čl. 155 covers
restrictions that are no withdrawal of a benefit. Čl. 155 limits the power to punish; the power is not an exception to it.
-/

namespace BihLaw.Findings.Bih2161CrossCheck

open BihLaw

/-- Where the juvenile is held. Čl. 155 covers all institutional measures, čl. 156 st. 1 the correctional home. -/
inductive Place where
  | odgojnoPopravniDom
  | odgojnaUstanova
  deriving DecidableEq, Repr

/-- The benefits of čl. 153 st. 1. -/
inductive Benefit where
  /-- a) prošireno pravo na prijem posjeta -/
  | extendedVisits
  /-- b) slobodni izlasci u grad -/
  | townLeave
  /-- c) posjete događajima van doma -/
  | events
  /-- d) posjete porodici, srodnicima ili drugim bliskim osobama -/
  | visitsToFamily
  /-- e) dodatna odsustva do 15 dana -/
  | extraLeave
  deriving DecidableEq, Repr

/-- The disciplinary measure under consideration. -/
inductive Measure where
  | opomena
  | withdrawal (b : Benefit)
  /-- a limit on the letters, calls or weekly visits of čl. 152 -/
  | cutBasicFamilyContact
  | other
  deriving DecidableEq, Repr

structure Situation where
  place : Place
  measure : Measure
  /-- a breach of the rules named in čl. 156 st. 1 -/
  breach : Bool
  /-- established in the procedure of čl. 154 st. 2: inquiry, notice, defence, appeal -/
  procedureFollowed : Bool
  /-- the benefit to be withdrawn has been granted ('dodijeljenih') -/
  granted : Bool
  /-- the extended right to visits includes more visits by family members -/
  extendedToFamily : Bool
  /-- a ground of čl. 156 st. 2 for limiting benefit d) -/
  groundSt2 : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | impose
  | refrain
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službene novine Federacije BiH 7/14, 74/20"
    article }

/-- The measure leaves the juvenile with less communication with family members than before. Leaves and visits outside
the home (b, c, e) are not counted. -/
def RestrictsFamilyContact (s : Situation) : Prop :=
  (s.measure = .withdrawal .extendedVisits ∧ s.extendedToFamily = true) ∨
    s.measure = .withdrawal .visitsToFamily ∨ s.measure = .cutBasicFamilyContact

/-- Čl. 156 st. 2: benefit d) may be limited only on the grounds it names. -/
def st2 : Exception Situation where
  source := law "čl. 156 st. 2"
  holds s := s.measure = .withdrawal .visitsToFamily ∧ s.groundSt2 = false

/-- Čl. 156 st. 1 with čl. 153 st. 1: in the correctional home, for a breach duly established, a warning or the
withdrawal of a granted benefit may be imposed. -/
def withdrawalAllowed : Norm Situation Conduct where
  source := law "čl. 156 st. 1"
  scope s := s.place = .odgojnoPopravniDom ∧ s.breach = true ∧ s.procedureFollowed = true ∧
    (s.measure = .opomena ∨ ∃ b, s.measure = .withdrawal b ∧ s.granted = true)
  exceptions := [st2]
  deontic := .permission fun _ c => c = .impose

/-- Čl. 155: a disciplinary measure that includes a restriction of communication with family members is forbidden. -/
def restrictionForbidden : Norm Situation Conduct where
  source := law "čl. 155"
  scope := RestrictsFamilyContact
  deontic := .duty fun _ c => c = .refrain

/-- A juvenile in the correctional home was granted extended visits, used by the parents; for a breach of the house
rules, duly established, the withdrawal of that benefit is considered. -/
def witness : Situation :=
  ⟨.odgojnoPopravniDom, .withdrawal .extendedVisits, true, true, true, true, false⟩

/-- Withdrawal of leave to go to town: under čl. 156 st. 1, not under čl. 155. -/
def townCase : Situation := { witness with measure := .withdrawal .townLeave }

/-- A cut in the weekly family visits: under čl. 155, not under čl. 156 st. 1. -/
def basicCase : Situation := { witness with measure := .cutBasicFamilyContact }

/-- Čl. 156 st. 1 lets the withdrawal in `witness` be imposed; čl. 155 forbids it, since the parents may then visit less
often. The exception of st. 2 is for benefit d) only; the conditions cross and no clause orders the two articles. -/
theorem conflict : GenuineConflict withdrawalAllowed restrictionForbidden := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, Or.inr ⟨_, rfl, rfl⟩⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, rfl⟩), .impose, rfl, Conduct.noConfusion⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := townCase) ⟨rfl, rfl, rfl, Or.inr ⟨_, rfl, rfl⟩⟩ ?_)
      (not_moreSpecific_of (t := basicCase) (Or.inr (Or.inr rfl)) ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp only [withdrawalAllowed, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    intro h
    exact absurd h.1 (by decide)
  · intro h
    simp [restrictionForbidden, RestrictsFamilyContact, townCase] at h
  · intro h
    simp [withdrawalAllowed, basicCase] at h

/-- Where the extended right covers only visits by other persons (čl. 152 st. 1 tač. m), its withdrawal collides with
nothing. -/
theorem no_collision_without_family {s : Situation} (hm : s.measure = .withdrawal .extendedVisits)
    (h : s.extendedToFamily = false) : ¬ Collide withdrawalAllowed restrictionForbidden s := by
  intro hc
  have hb : RestrictsFamilyContact s := hc.2.1.1
  simp [RestrictsFamilyContact, hm, h] at hb

/-- Čl. 155 read as protecting only the contact čl. 152 gives every juvenile. -/
def floorOnly : Norm Situation Conduct :=
  { restrictionForbidden with scope := fun s => s.measure = .cutBasicFamilyContact }

/-- On that reading nothing collides: taking back a benefit never goes below čl. 152. -/
theorem no_conflict_on_floor_reading : ¬ GenuineConflict withdrawalAllowed floorOnly := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have hm : s.measure = .cutBasicFamilyContact := hb.1
  have h := ha.1.2.2.2
  simp [hm] at h

end BihLaw.Findings.Bih2161CrossCheck
