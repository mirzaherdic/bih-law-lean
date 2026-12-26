import BihLaw.Defeasible

/-!
# BIH-3125, second formalization (MH-2390)

Written from the claim and the articles alone. A child born in the Federation of one parent who is a citizen of Republika
Srpska and one who is a foreigner. RS čl. 7 st. 1 gives the citizenship of Republika Srpska only if the child is reported
before the age of 23; BiH čl. 28 st. 1 gives the child, a citizen of BiH by descent under čl. 6 tač. b, the citizenship of
that parent's entity, and čl. 6 asks for a report only from a child born abroad (tač. d).
-/

namespace BihLaw.Findings.Bih3125CrossCheck

/-- A parent's citizenship at the child's birth. Whoever has an entity's citizenship is a citizen of BiH (BiH čl. 2 st. 1,
RS čl. 2 st. 1); `bihOnly` has the citizenship of BiH without a declared entity (BiH čl. 30 st. 2). -/
inductive Parent where
  | rs
  | fbih
  | bihOnly
  | notBih
  deriving Repr, DecidableEq

def Parent.isBih (p : Parent) : Prop := p ≠ .notBih

inductive Birthplace where
  | rs
  | fbih
  | brcko
  | abroad
  deriving Repr, DecidableEq

structure Situation where
  mother : Parent
  father : Parent
  birthplace : Birthplace
  /-- "nakon stupanja na snagu Ustava" (BiH čl. 6); RS čl. 41 applies čl. 7 from the same day. -/
  bornUnderConstitution : Bool
  /-- "ako bi ono inače bilo bez državljanstva". -/
  otherwiseStateless : Bool
  /-- Reported to the competent authority, or the mission abroad, before the age of 23. -/
  reportedBefore23 : Bool
  deriving Repr, DecidableEq

/-- Whether the authority that keeps the registers (RS čl. 36, BiH čl. 39) treats the child as a citizen of Republika
Srpska by descent, from birth. Another, later ground (naturalisation, a change of entity citizenship) is not meant. -/
structure Conduct where
  rsByDescent : Bool
  deriving Repr, DecidableEq

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def bihSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

/-- "čiji jedan roditelj … ima državljanstvo Republike Srpske, a čiji drugi roditelj nema državljanstvo Republike Srpske,
odnosno Federacije Bosne i Hercegovine". -/
def OnlyOneRs (s : Situation) : Prop :=
  (s.mother = .rs ∧ s.father ≠ .rs ∧ s.father ≠ .fbih) ∨ (s.father = .rs ∧ s.mother ≠ .rs ∧ s.mother ≠ .fbih)

/-- RS čl. 6 tač. v: a child born abroad with one parent a citizen of RS acquires without a report "ako bi ono inače bilo
bez državljanstva". -/
def statelessAbroad : Exception Situation :=
  { source := rsSource "čl. 6 st. 1 tač. v"
    holds := fun s => s.birthplace = .abroad ∧ s.otherwiseStateless = true }

/-- RS čl. 7 st. 1: "Dijete rođeno u Federaciji Bosne i Hercegovine ili inostranstvu čiji jedan roditelj u trenutku rođenja
djeteta ima državljanstvo Republike Srpske, a čiji drugi roditelj nema državljanstvo Republike Srpske, odnosno Federacije
Bosne i Hercegovine, stiče državljanstvo Republike Srpske ako do navršene 23 godine života bude prijavljeno radi upisa kao
državljanin Republike Srpske nadležnom organu Republike Srpske, odnosno diplomatsko-konzularnom predstavništvu".
The report is a condition of acquiring: čl. 6 tač. b gives the citizenship without one only to a child born in RS, and no
other ground of čl. 5 by descent covers this child. So without the report it is not acquired. -/
def report : Norm Situation Conduct :=
  { source := rsSource "čl. 7 st. 1"
    scope := fun s => OnlyOneRs s ∧ (s.birthplace = .fbih ∨ s.birthplace = .abroad) ∧ s.bornUnderConstitution = true
    exceptions := [statelessAbroad]
    deontic := .duty fun s c => (c.rsByDescent = true ↔ s.reportedBefore23 = true) }

/-- BiH čl. 6: citizenship of BiH by descent, tač. a (both parents), b (one parent, born in BiH), c (one parent, born
abroad, otherwise stateless), d (one parent, born abroad, reported by 23). -/
def ByDescent (s : Situation) : Prop :=
  s.bornUnderConstitution = true ∧
    ((s.mother.isBih ∧ s.father.isBih) ∨
      ((s.mother.isBih ∨ s.father.isBih) ∧
        (s.birthplace ≠ .abroad ∨ s.otherwiseStateless = true ∨ s.reportedBefore23 = true)))

/-- BiH čl. 28 st. 2: "Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta". -/
def differentEntities : Exception Situation :=
  { source := bihSource "čl. 28 st. 2"
    holds := fun s => (s.mother = .rs ∧ s.father = .fbih) ∨ (s.mother = .fbih ∧ s.father = .rs) }

/-- BiH čl. 28 st. 1: "Dijete koje državljanstvo BiH stiče porijeklom ili potpunim usvojenjem, u skladu sa članom 8.,
stiče državljanstvo entiteta roditelja ili usvojitelja koji posjeduje državljanstvo BiH." (here by descent). Čl. 1 st. 2
binds the entity laws on citizenship to this law. -/
def descent : Norm Situation Conduct :=
  { source := bihSource "čl. 28 st. 1; čl. 6 tač. b"
    scope := ByDescent
    exceptions := [differentEntities]
    deontic := .duty fun s c => (s.mother = .rs ∨ s.father = .rs) → c.rsByDescent = true }

/-- Born in the Federation after 1995, mother a citizen of RS, father a foreigner; now over 23 and never reported to an
authority of RS or a mission. -/
def witness : Situation :=
  { mother := .rs, father := .notBih, birthplace := .fbih, bornUnderConstitution := true
    otherwiseStateless := false, reportedBefore23 := false }

theorem unsettled : ¬ Settled report descent ∧ ¬ Settled descent report :=
  unsettled_of_order_ne (by simp [report, descent, rsSource, bihSource]) (fun h => h) (fun h => h)

/-- The witness: RS čl. 7 st. 1 governs (born in the Federation, one RS parent, the other without either entity's
citizenship) and gives nothing without the report; BiH čl. 6 tač. b makes the child a citizen of BiH by birth on the
territory of BiH, and čl. 28 st. 1 a citizen of RS. The registrar cannot do both. -/
theorem conflict : GenuineConflict report descent := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [report, OnlyOneRs, witness]
  · simp [report, statelessAbroad, witness]
  · simp [descent, ByDescent, Parent.isBih, witness]
  · simp [descent, differentEntities, witness]
  · rintro ⟨b⟩ ⟨h1, h2⟩
    cases b <;> simp [witness] at h1 h2

/-- Control: the two laws collide only for a child not reported in time who was not born abroad to a foreigner. For the
child born abroad with a foreign parent BiH čl. 6 tač. d asks for the same report. -/
theorem collides_only_unreported (s : Situation) (h : Collide report descent s) :
    s.reportedBefore23 = false ∧ (s.birthplace = .abroad → s.mother.isBih ∧ s.father.isBih) := by
  obtain ⟨⟨hs, he⟩, ⟨hd, _⟩, hc⟩ := h
  have hr : s.reportedBefore23 = false := by
    cases hq : s.reportedBefore23 with
    | false => rfl
    | true => exact absurd ⟨by simp [hq], fun _ => rfl⟩ (hc ⟨true⟩)
  refine ⟨hr, fun hb => ?_⟩
  have hn : ¬ (s.birthplace = .abroad ∧ s.otherwiseStateless = true) := he statelessAbroad (by simp [report])
  rcases hd.2 with h | ⟨_, h | h | h⟩
  · exact h
  · exact absurd hb h
  · exact absurd ⟨hb, h⟩ hn
  · rw [hr] at h; cases h

end BihLaw.Findings.Bih3125CrossCheck
