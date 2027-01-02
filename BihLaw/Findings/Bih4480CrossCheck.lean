import BihLaw.Defeasible

/-!
# BIH-4480, cross-check (MH-3974)

Second formalization, from the claim and the corpus text (`docs/method/cross-check.md`). Seen before it was written: the method module
`docs/method/conflicts--lists-of-documents.md`, which says that the first session proved the finding once and names two readings to prove as controls.
Read: the law čl. 1 to 55; the whole Naputak.

**Readings.**

* *The law*, čl. 20 st. 1 tač. c: the right ends 'ako dijete ili netko od članova obitelji napusti zajedničko kućanstvo, osim iznimke iz članka 17.
  stavak (2) ili (3)'. St. 2 excepts 'prvo ili drugo dijete', st. 3 the parent who does not live with the child after a divorce. On the words a third
  child who leaves is a member of the family outside both exceptions.
* *The Naputak*, čl. 8 st. 1 tač. c: the same ground, 'osim iznimki iz … članka 6. stavak (3) ili (4)'; čl. 6 st. 3 speaks of 'dijete koje je
  napustilo zajedničko kućanstvo uslijed stjecanja punoljetstva, zaključenja braka ili drugih opravdanih okolnosti', any child.
* *Two readings without a collision*, which no clause excludes: čl. 6 st. 3 cut down to the first and second child, as in the law and in čl. 5 st. 4 of
  the Naputak itself; and čl. 20 st. 1 tač. c reaching only those whom the condition of čl. 17 st. 1 tač. a names (the first, the second and the
  supplement's child, and the parents), so that a third child's leaving ends nothing. Both are proved below.
-/

namespace BihLaw.Findings.Bih4480CrossCheck

/-- Who left the common household. -/
inductive Member where
  | first
  | second
  /-- a later child for whom the supplement is not (or no longer) paid -/
  | later
  /-- the child for whom the supplement is paid -/
  | supplementChild
  /-- the parent without care of the child after a divorce -/
  | divorcedParent
  | other
  deriving DecidableEq

inductive Reason where
  | majority
  | marriage
  | otherJustified
  | none
  deriving DecidableEq

/-- A family that receives the supplement for a child, in the month after someone left the household. -/
structure Situation where
  /-- the right was granted and has run until now -/
  hasRight : Bool
  left : Member
  reason : Reason
  /-- the supplement's child is under seven -/
  underSeven : Bool
  alive : Bool
  /-- the child is in foster care or an institution at public cost -/
  inCare : Bool
  /-- proofs delivered in September (law čl. 18, Naputak čl. 6 st. 1), with proof of why the child left (čl. 6 st. 3) -/
  proofs : Bool
  /-- schooling and health insurance as the law asks (čl. 17 st. 1 tač. c, d) -/
  schoolAndInsurance : Bool
  deriving DecidableEq

def Justified (r : Reason) : Prop := r ≠ .none

def IsChild : Member → Prop
  | .first | .second | .later | .supplementChild => True
  | _ => False

def FirstOrSecond (m : Member) : Prop := m = .first ∨ m = .second

def law (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o zaštiti obitelji s djecom"
  gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25"
  article := article

def naputak : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .bylaw
  act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom"
  gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23"
  article := "čl. 8 st. 1 tač. c, čl. 6 st. 3"

/-- Čl. 20 st. 1 tač. c, with the exceptions of čl. 17 st. 2 ('ukoliko je prvo ili drugo dijete napustilo zajedničko kućanstvo uslijed stjecanja
punoljetstva, zaključenja braka ili drugih opravdanih okolnosti') and st. 3 (divorce). The conduct is whether the supplement is paid after the
last day of the month of leaving (čl. 20 st. 2). -/
def ends : Norm Situation Bool where
  source := law "čl. 20 st. 1 tač. c"
  enacted := 20220810
  scope := fun s => s.hasRight = true
  exceptions :=
    [{ source := law "čl. 17 st. 2", holds := fun s => FirstOrSecond s.left ∧ Justified s.reason },
     { source := law "čl. 17 st. 3", holds := fun s => s.left = .divorcedParent }]
  deontic := .duty fun _ paid => paid = false

/-- Naputak čl. 8 st. 1 tač. c with čl. 6 st. 3: the right does not end because a child left for one of the named reasons; no other ground of čl. 8
st. 1 (a, b, d, e) holds and the other conditions of čl. 17 of the law are kept, so the supplement is paid on. -/
def goesOn : Norm Situation Bool where
  source := naputak
  enacted := 20220825
  scope := fun s => s.hasRight = true ∧ IsChild s.left ∧ Justified s.reason ∧ s.underSeven = true ∧ s.alive = true ∧ s.inCare = false ∧
    s.proofs = true ∧ s.schoolAndInsurance = true
  deontic := .duty fun _ paid => paid = true

theorem unsettled : ¬ Settled ends goesOn ∧ ¬ Settled goesOn ends :=
  unsettled_of_rank_ne (fun h => by cases h) id id

/-- Five children; the supplement is paid for the youngest, who is four. The third came of age and moved out. -/
def witness : Situation where
  hasRight := true
  left := .later
  reason := .majority
  underSeven := true
  alive := true
  inCare := false
  proofs := true
  schoolAndInsurance := true

theorem ends_applies : ends.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [ends] at he
  rcases he with rfl | rfl
  · rintro ⟨h | h, _⟩ <;> cases h
  · intro h; cases h

theorem goesOn_applies : goesOn.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, (fun h => by cases h), rfl, rfl, rfl, rfl, rfl⟩

/-- On the words of the law the right ends, since only the first and second child are excepted; on the words of the Naputak it goes on. -/
theorem conflict : GenuineConflict ends goesOn := by
  refine ⟨witness, ⟨ends_applies, goesOn_applies, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have h3 : c = false := h1
  have h4 : c = true := h2
  rw [h3] at h4
  cases h4

/-- The law is the norm to apply there. -/
theorem law_prevails : Prevails ends goesOn witness := by
  refine ⟨ends_applies, goesOn_applies, ⟨.superior, Or.inl ⟨rfl, by decide⟩, id⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun h => by cases h)
  | posterior => exact absurd hp.2.1 (fun h => by cases h)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (fun h => by cases h)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-! ## Controls -/

/-- Čl. 6 st. 3 of the Naputak cut down to the first and second child. -/
def goesOnNarrow : Norm Situation Bool := { goesOn with scope := fun s => goesOn.scope s ∧ FirstOrSecond s.left }

/-- Then nothing collides: each of its cases is an exception of the law too. -/
theorem no_collision_if_first_or_second (s : Situation) : ¬ Collide ends goesOnNarrow s := by
  intro h
  have hs := h.2.1.1
  exact h.1.2 _ (List.mem_cons_self _ _) ⟨hs.2, hs.1.2.2.1⟩

/-- The law's ground cut down to those whom čl. 17 st. 1 tač. a names. -/
def endsNarrow : Norm Situation Bool :=
  { ends with scope := fun s => s.hasRight = true ∧ s.left ≠ .later ∧ s.left ≠ .other }

/-- Then the leaving of a third or later child without the supplement ends nothing, and nothing collides in the claim's case. -/
theorem no_collision_if_named_persons {s : Situation} (h : s.left = .later) : ¬ Collide endsNarrow goesOn s :=
  fun hc => hc.1.1.2.1 h

end BihLaw.Findings.Bih4480CrossCheck
