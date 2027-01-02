import BihLaw.Defects

/-!
# BIH-2930 (rejected): approval only to hold for an heir without a justified reason, Kanton Sarajevo (čl. 29 st. 4): no dead rule

Formalized in MH-2047. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26.

**The text.**
* čl. 29 st. 4: 'Fizičkom licu, koje je naslijedilo oružje na osnovu pravosnažnog rješenja o nasljeđivanju i kome je izdato odobrenje za nabavljanje oružja, a koje ne ispunjava uslove iz člana
  11. stav (4) tačka a) i člana 12. st. (3) i (6) ovog zakona, prilikom registracije izdaje se odobrenje za držanje oružja.' St. 3: otherwise a weapon licence to hold and carry.
* čl. 11 st. 4 tač. a: 'da ima opravdani razlog za nabavljanje oružja'. Čl. 19 st. 1: the approval to acquire is given to whoever meets čl. 11.
* čl. 12 st. 1: personal safety, hunting, sport, collecting. St. 3: hunting, for a member of a hunting organization who passed the exam. St. 6: sport, for an active member of a shooting organization.
* čl. 12 st. 5: 'Izuzetno od st. (2) i (3) ovog člana fizičko lice ima opravdani razlog za nabavljanje oružja ukoliko je: … b) oružje stečeno na osnovu naslijeđa.'

**The reading taken** (`not_dead`): 'ne ispunjava uslove iz člana 11. stav (4) tačka a)' means a reason other than the inheritance itself. The sentence is about an heir to whom the approval to acquire
was issued, so it supposes that the inheritance served as the reason for acquiring (čl. 12 st. 5 tač. b, 19 st. 1), and asks beside it whether the heir also has a reason to carry and use the weapon: it
names st. 3 and 6 of čl. 12 and leaves st. 5 out. The act gives the same approval only to hold to those who left a hunting or shooting organization (čl. 12 st. 4, 7). So the heir who neither hunts nor shoots
has the weapon at home and no licence to carry it. An inference: no clause says it. As in BIH-2749, a general condition taken over is read beside the special one of the same sentence.

**The reading not taken** (`dead_if_inheritance_counts`): the inheritance counts here too. Then every heir meets čl. 11 st. 4 tač. a and the rule has no case.

**Also not dead** if it is enough that one of the conditions is missing (`not_dead_if_one_missing`).
-/

namespace BihLaw.Findings.Bih2930

/-- A natural person who registers a weapon. -/
structure Person where
  /-- inherited by a final decision on inheritance -/
  inherited : Bool
  /-- an approval to acquire the weapon was issued -/
  approval : Bool
  /-- čl. 12 st. 2: a shown need for personal safety -/
  personalSafety : Bool
  /-- čl. 12 st. 3: member of a hunting organization, exam passed -/
  hunter : Bool
  /-- čl. 12 st. 5 tač. a: needed to protect property -/
  property : Bool
  /-- čl. 12 st. 6: active member of a sports shooting organization -/
  sportsShooter : Bool
  /-- čl. 12 st. 8: has a collector's permit -/
  collector : Bool
  deriving DecidableEq, Repr

/-- A justified reason of čl. 12 other than the inheritance. -/
def OtherReason (p : Person) : Prop :=
  p.personalSafety = true ∨ p.hunter = true ∨ p.property = true ∨ p.sportsShooter = true ∨ p.collector = true

/-- čl. 11 st. 4 tač. a with the whole of čl. 12, st. 5 tač. b included. -/
def JustifiedReason (p : Person) : Prop := p.inherited = true ∨ OtherReason p

/-- How 'ne ispunjava uslove iz člana 11. stav (4) tačka a) i člana 12. st. (3) i (6)' is read. -/
inductive Reading where
  /-- taken: no reason beside the inheritance, neither hunter nor sports shooter -/
  | besideInheritance
  /-- no reason at all, the inheritance counted, neither hunter nor sports shooter -/
  | inheritanceCounts
  /-- not all of the three conditions are met, the inheritance counted -/
  | oneMissing

def Fails : Reading → Person → Prop
  | .besideInheritance, p => ¬ OtherReason p ∧ p.hunter = false ∧ p.sportsShooter = false
  | .inheritanceCounts, p => ¬ JustifiedReason p ∧ p.hunter = false ∧ p.sportsShooter = false
  | .oneMissing, p => ¬ (JustifiedReason p ∧ p.hunter = true ∧ p.sportsShooter = true)

/-- čl. 29 st. 4 (quoted above). Conditions: inherited; an approval to acquire was issued, which čl. 19 st. 1 and 11 st. 3, 4 give only for a justified reason; the conditions named are not met. The conduct
is whether the police department issues the approval only to hold. -/
def holdOnly (r : Reading) : Norm Person Bool :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
                gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 29 st. 4" }
    scope := fun p => p.inherited = true ∧ (p.approval = true ∧ JustifiedReason p) ∧ Fails r p
    deontic := .duty fun _ issued => issued = true }

/-- A daughter who inherited her father's hunting rifle, does not hunt or shoot, and has the approval to acquire it. -/
def daughter : Person :=
  { inherited := true, approval := true, personalSafety := false, hunter := false, property := false, sportsShooter := false, collector := false }

/-- The rule has a case: the heir whose only reason is the inheritance. -/
theorem not_dead : ¬ DeadRule (holdOnly .besideInheritance) :=
  not_deadRule_of_scope (s := daughter) ⟨rfl, ⟨rfl, Or.inl rfl⟩, by simp [OtherReason, daughter], rfl, rfl⟩

/-! ## Controls -/

/-- The claim of the finding, on the reading not taken: if the inheritance counts as the reason here too, no heir falls under the rule. -/
theorem dead_if_inheritance_counts : DeadRule (holdOnly .inheritanceCounts) :=
  fun _ ⟨h, _, hf⟩ => hf.1 (Or.inl h)

/-- If one missing condition is enough, the same heir falls under the rule even when the inheritance counts. -/
theorem not_dead_if_one_missing : ¬ DeadRule (holdOnly .oneMissing) :=
  not_deadRule_of_scope (s := daughter) ⟨rfl, ⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩

end BihLaw.Findings.Bih2930
