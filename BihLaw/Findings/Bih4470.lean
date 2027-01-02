import BihLaw.Findings.Bih4469

/-!
# BIH-4470: a place in a social care institution for an orphan of 16 who has left school, Županija Zapadnohercegovačka

* FZ čl. 41: 'Smještaj u ustanovu socijalne zaštite (u daljem tekstu: ustanova), mogu ostvariti djeca i odrasla lica kojima je potrebna stalna briga i pomoć u
  zadovoljavanju njihovih životnih potreba, a ne mogu ih ostvariti u vlastitoj ili drugoj porodici ili na drugi način.' (acts and gazettes:
  `BihLaw/Findings/Bih4469.lean`)
* KZ čl. 70 st. 1 says the same of 'djeca i odrasle osobe'. St. 2: 'Pravo na smještaj u ustanove imaju osobe koje ispunjavaju uvjete iz članka 23. ovog Zakona.'
  Čl. 23 item 5: 'dijete do navršene 15. godine života, a ako je na redovnom školovanju do navršene 19. godine života'; čl. 6 has the same ages for 'dijete'.

**The reading of FZ čl. 19 st. 2** is the one of BIH-2125, 2126, 2127 and 2132: čl. 41 itself says who can have the place and on which conditions, so the canton
cannot ask for more. On the other reading nothing collides (`no_collision_if_minimum`).

**KZ čl. 70 st. 2 is read as a further condition.** It says who has the right, in the words that čl. 22 uses for its conditions. Read as a second group beside st. 1, it would
give a place to every person over 65 (čl. 23 item 2), also to one who needs no care. Against it: st. 1 speaks of 'djeca i odrasle osobe' without more, and the homes the Law
describes take in persons outside čl. 23 (čl. 104 'drugim odraslim osobama', čl. 108 'osoba s društveno negativnim ponašanjem'), which may speak of who can live
there rather than of who has the right. No clause decides. As a second group nothing collides (`no_collision_if_second_group`).

**The family law** lets the guardianship authority entrust a ward to an institution (Porodični zakon FBiH čl. 187 st. 1 'može povjeriti'). That is a power of the authority and no right of the child
under other regulations (FZ čl. 7 st. 2); FZ čl. 42 st. 1 and KZ čl. 71 take its decisions as a ground on which the centre decides on the same place.

**Priority.** As in BIH-4469.
-/

namespace BihLaw.Findings.Bih4470

open BihLaw
open BihLaw.Findings.Bih4469 (federal cantonal)

/-- A person for whom a place in a social care institution is asked. -/
structure Person where
  /-- Completed years of age. -/
  age : Nat
  /-- In regular schooling. -/
  inSchooling : Bool
  /-- One of the other cases of KZ čl. 23, items 1 to 4, 6 and 7. -/
  otherCase23 : Bool
  /-- Needs constant care and help in meeting the needs of life, by the opinion of the centre's professional team (FZ čl. 41, 42; KZ čl. 70 st. 1, 71). -/
  needsConstantCare : Bool
  /-- Can have that care in the own or another family or in another way (FZ čl. 41, KZ čl. 70 st. 1). -/
  careElsewhere : Bool
  /-- Residence in the area of a centre for social work of the canton (FZ čl. 42 st. 1, KZ čl. 71). -/
  residentInCanton : Bool
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool

inductive Act where
  /-- The right to a place in the institution is exercised. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

/-- The conditions of FZ čl. 41, repeated in KZ čl. 70 st. 1. 'Djeca i odrasla lica' takes in every age. -/
def NeedsPlace (s : Person) : Prop := s.needsConstantCare = true ∧ s.careElsewhere = false

/-- KZ čl. 23. -/
def Case23 (s : Person) : Prop := s.age < 15 ∨ (s.inSchooling = true ∧ s.age < 19) ∨ s.otherCase23 = true

/-- FZ čl. 41 (quoted above). Conditions encoded: the two of the article, residence, and `extra`, what a canton may add on the reading taken. Exceptions: FZ čl. 7 st. 1,
2 and 4. -/
def placeWith (extra : Person → Prop) : Norm Person Act :=
  { source := federal "čl. 41"
    scope := fun s => (s.residentInCanton = true ∧ NeedsPlace s) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 41 regulates the conditions. -/
def place : Norm Person Act := placeWith fun _ => True

/-- KZ čl. 70 with the condition under which a place may be had. Condition encoded: residence in the canton. -/
def cantonalPlace (condition : Person → Prop) : Norm Person Act :=
  { source := cantonal "čl. 70 st. 1, 2, čl. 23 st. 1 tač. 5"
    scope := fun s => s.residentInCanton = true
    deontic := .duty fun s a => a = .exercise → condition s }

/-- The reading adopted: st. 1 and st. 2 must both be met. -/
def cantonalRight : Norm Person Act := cantonalPlace fun s => NeedsPlace s ∧ Case23 s

/-- Witness: a healthy orphan of 16 with residence in Grude who has left school, needs constant care by the opinion of the centre's team, and for whom no foster family
or other care is found. -/
def witness : Person :=
  { age := 16, inSchooling := false, otherCase23 := false, needsConstantCare := true, careElsewhere := false, residentInCanton := true, citizen := true,
    convictedOfListedCrime := false, sameRightElsewhere := false }

/-- The federal law opens the institution to the child; the canton refuses, because the child is over 15, not in school and in no other case of čl. 23. -/
theorem conflict : GenuineConflict place cantonalRight := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, rfl, rfl⟩, trivial⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, .exercise, rfl, fun h => ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [place, placeWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h | h <;> subst h <;> simp [witness]
  · rcases (h rfl).2 with h | h | h
    · exact absurd h (by decide)
    · exact Bool.noConfusion h.1
    · exact Bool.noConfusion h

/-- Control: if KZ čl. 70 st. 2 added a second group to st. 1, nothing would collide. -/
theorem no_collision_if_second_group (s : Person) : ¬ Collide place (cantonalPlace fun s => NeedsPlace s ∨ Case23 s) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl ha.1.1.2

/-- Control: if FZ čl. 41 were only a minimum and the canton could add conditions, nothing would collide. -/
theorem no_collision_if_minimum (s : Person) : ¬ Collide (placeWith Case23) cantonalRight s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.1.2, ha.1.2⟩

/-- Control: a child of 16 in regular schooling, or anyone else in a case of KZ čl. 23, has the right under both laws. -/
theorem no_collision_in_case23 (s : Person) (h : Case23 s) : ¬ Collide place cantonalRight s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.1.2, h⟩

end BihLaw.Findings.Bih4470
