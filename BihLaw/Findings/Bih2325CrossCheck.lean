import BihLaw.Defeasible

/-!
# BIH-2325, cross-check (MH-2155)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A foreigner applies for citizenship under a treaty on dual citizenship. The rulebook of the Federal Ministry of the Interior has
that ministry rule on it (čl. 59 st. 2; for the end of citizenship čl. 68 st. 1). The BiH citizenship law gives every decision on
acquiring or losing the citizenship of BiH that it does not list to the Ministry of Civil Affairs (čl. 31 st. 1), and the list has
no treaty case.

**Readings**

* The conduct is which authority decides. The two decisions are one: a foreigner made a citizen of the Federation is 'samim tim' a
  citizen of BiH (BiH law čl. 2 st. 1), and who loses the entity's citizenship without the other entity's loses that of BiH
  (čl. 27). Čl. 26 binds decisions of the entities on the citizenship of BiH to čl. 31.
* **Open**: FBiH law čl. 33 tač. a) gives the Federal Ministry the persons of čl. 15 and 24 (treaties) only 'ako propisom Bosne i
  Hercegovine nije drugačije određeno'. The rulebook repeats no such words in čl. 59 or 68, but čl. 57 tač. a) gives the ministry
  the 'pitanja iz člana 33. Zakona', and čl. 2 and 3 st. 2 send it to the BiH law. If the condition is read into the rulebook, it
  gives way to čl. 31 and the pair is settled (`settled_if_proviso`, `not_genuine_if_proviso`). Against that: čl. 59 st. 5 has a
  special rule for rulings under čl. 15, which would then never be made, and čl. 68 st. 1 rests on tač. d), which has no condition.

**After the comparison** (the first module was opened once this one was committed): nothing changed here. The first module adds čl. 80
st. 1 tač. b) and st. 2 tač. b) of the rulebook, by which the Federal Ministry records people who got or lost both citizenships by its
ruling. That speaks for the conflict. It does not close the question: čl. 33 of the law gives the same power on a condition, so the
procedure of the rulebook can be meant for the case that the condition is met. The finding stays a candidate.
-/

namespace BihLaw.Findings.Bih2325CrossCheck

inductive Change where
  | acquisition
  | termination
  deriving DecidableEq

/-- The ground of a decision, by the articles of the BiH law. -/
inductive Ground where
  /-- Čl. 6 to 14, 21, 22 and 42: left to the entities (čl. 31 st. 2). -/
  | entityList
  /-- Čl. 15: the Council of Ministers (čl. 31 st. 3). -/
  | specialBenefit
  /-- Čl. 5 e) and 18 d); FBiH law čl. 15 and 24: an international agreement. -/
  | treaty
  /-- Čl. 19 and 23: renunciation and deprivation. -/
  | renunciationOrDeprivation
  deriving DecidableEq

/-- An application for the citizenship of the Federation, or for its end. -/
structure Application where
  change : Change
  ground : Ground
  /-- The agreement was concluded by BiH and approved by the Parliamentary Assembly (FBiH law čl. 15 and 24). -/
  approvedTreaty : Bool
  /-- 'Stranac' (FBiH law čl. 15): not yet a citizen of BiH. -/
  foreigner : Bool
  /-- For an end: the person becomes a citizen of Republika Srpska instead (BiH law čl. 27). -/
  becomesRsCitizen : Bool

/-- Who decides. -/
inductive Authority where
  | federalInterior
  | civilAffairs
  | councilOfMinisters
  | other
  deriving DecidableEq

/-- The decision also gives or ends the citizenship of BiH (BiH law čl. 2 st. 1 and čl. 27). -/
def ChangesBiH (a : Application) : Prop :=
  (a.change = .acquisition ∧ a.foreigner = true) ∨ (a.change = .termination ∧ a.becomesRsCitizen = false)

def rulebookSrc : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
  gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
  article := "čl. 59 st. 1 i 2, čl. 68 st. 1"

def stateSrc : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o državljanstvu Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
  article := "čl. 31 st. 1"

/-- Rulebook čl. 59 st. 1 and 2: on an application under čl. 58 st. 1, which names čl. 15 of the law, 'Federalno ministarstvo donosi
odgovarajuće rješenje kojim zahtjev može biti uvažen ili odbijen'. Čl. 68 st. 1: 'Federalno ministarstvo je nadležno za rješavanje
zahtjeva za prestanak državljanstva Federacije po osnovu otpusta i međunarodnog sporazuma'. Only the treaty case is modelled; the
situation type keeps the other grounds. `gives`: the norms it is read to give way to. -/
def federalDecides (gives : Source → Prop) : Norm Application Authority where
  source := rulebookSrc
  scope a := a.ground = .treaty ∧ a.approvedTreaty = true ∧ (a.change = .acquisition → a.foreigner = true)
  yields := gives
  deontic := .duty fun _ c => c = .federalInterior

/-- BiH law čl. 31 st. 1: 'Odluke o sticanju ili prestanku državljanstva BiH donosi Ministarstvo civilnih poslova Bosne i
Hercegovine …, osim odluka iz čl. 6., 7., 8., 9., 10., 11., 12., 13., 14., 15., 21., 22. i 42.' -/
def civilAffairsDecides : Norm Application Authority where
  source := stateSrc
  scope := ChangesBiH
  exceptions := [{ source := stateSrc, holds := fun a => a.ground = .entityList ∨ a.ground = .specialBenefit }]
  deontic := .duty fun _ c => c = .civilAffairs

/-- A foreigner who applies under a treaty the Parliamentary Assembly approved. -/
def acquiring : Application where
  change := .acquisition
  ground := .treaty
  approvedTreaty := true
  foreigner := true
  becomesRsCitizen := false

/-- A citizen of the Federation whose citizenship is to end under such a treaty. -/
def losing : Application := { acquiring with change := .termination, foreigner := false }

theorem collides (a : Application) (h : a = acquiring ∨ a = losing) :
    Collide (federalDecides fun _ => False) civilAffairsDecides a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨?_, ?_⟩, ?_⟩
  · rcases h with rfl | rfl
    · exact ⟨rfl, rfl, fun _ => rfl⟩
    · exact ⟨rfl, rfl, fun h => absurd h (by decide)⟩
  · rcases h with rfl | rfl
    · exact Or.inl ⟨rfl, rfl⟩
    · exact Or.inr ⟨rfl, rfl⟩
  · intro e he
    simp [civilAffairsDecides] at he
    subst he
    rcases h with rfl | rfl <;> simp [acquiring, losing]
  · rintro c ⟨h₁, h₂⟩
    have h₁' : c = .federalInterior := h₁
    have h₂' : c = .civilAffairs := h₂
    rw [h₁'] at h₂'
    cases h₂'

theorem unsettled : ¬ Settled (federalDecides fun _ => False) civilAffairsDecides ∧
    ¬ Settled civilAffairsDecides (federalDecides fun _ => False) :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A foreigner applies for citizenship under an approved treaty. The rulebook has the Federal Ministry of the Interior rule on it.
Its ruling would also make the person a citizen of BiH, and a decision on that, on a ground outside the list of čl. 31, belongs to
the Ministry of Civil Affairs. This is the rulebook as worded, without the condition of FBiH law čl. 33 tač. a). -/
theorem conflict : GenuineConflict (federalDecides fun _ => False) civilAffairsDecides :=
  ⟨acquiring, collides acquiring (Or.inl rfl), unsettled⟩

/-- The same for the end of citizenship under a treaty (rulebook čl. 68 st. 1). -/
theorem conflict_termination : GenuineConflict (federalDecides fun _ => False) civilAffairsDecides :=
  ⟨losing, collides losing (Or.inr rfl), unsettled⟩

/-- 'Ako propisom Bosne i Hercegovine nije drugačije određeno' (FBiH law čl. 33 tač. a): gives way to norms of the state. -/
def toStateRules : Source → Prop := fun src => src.jurisdiction = .state

/-- The other reading: with the condition of čl. 33 tač. a) in the rulebook, the BiH law prevails by the express clause. -/
theorem settled_if_proviso : Settled civilAffairsDecides (federalDecides toStateRules) := by
  have hne : Jurisdiction.fbih ≠ .state := by decide
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hne h.1
  | posterior => exact hne h.1
  | express => exact h.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact hne h.1
    · exact hne h.1
    · exact h

/-- On that reading there is no genuine conflict. -/
theorem not_genuine_if_proviso : ¬ GenuineConflict (federalDecides toStateRules) civilAffairsDecides :=
  fun ⟨_, h⟩ => h.2.2 settled_if_proviso

end BihLaw.Findings.Bih2325CrossCheck
