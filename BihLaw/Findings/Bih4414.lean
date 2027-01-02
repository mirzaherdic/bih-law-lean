import BihLaw.Findings.Bih4411

/-!
# BIH-4414: the care allowance of an elderly person as income for the maintenance aid in Kanton 10

* FZ čl. 27 st. 3: 'Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir prihodi ostvareni na ime novčane naknade, odnosno
  invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od strane drugog lica, dodatka na djecu i stipendije učenika i studenata.' St. 1 speaks of the
  income taken into account for the permanent allowance and the care allowance. FZ čl. 21 item 2 and čl. 26 st. 1 give the name 'novčana naknada za pomoć i njegu' to the
  allowance of infirm persons over 65; čl. 26 st. 2 and the law on persons with disabilities (13/25) call theirs 'dodatak za njegu i pomoć od drugog lica'.
* KZ čl. 24 st. 1: 'Prihodima … smatraju se sva financijska i materijalna sredstva koja samac ili obitelj ostvari po osnovu rada, mirovine, … ili na drugi način.'
  St. 2: 'U prihode iz stavka 1. ovog članka ne uračunava se novčana naknada za tjelesno oštećenje, dječji dodatak, nagrade, otpremnine, alimentacije, stipendije,
  jednokratne pomoći te osobna invalidnina, dodatak za njegu i pomoć druge osobe i ortopedski dodatak osobe s invaliditetom i osobe ometene u tjelesnom i duševnom
  razvoju sukladno važećem federalnom zakonu iz oblasti socijalne skrbi'.
* KZ čl. 50, 55: the canton's own 'doplatak za pomoć i njegu', also for who needs care because of old age.

**The reading taken.** The last three items of KZ čl. 24 st. 2 are, under their federal names and in the federal order, the three rights of persons with disabilities
in the federal law, so the words on those persons and that law belong to all three. The canton's 'doplatak' for an old person is then in no item and falls under 'sva …
sredstva … na drugi način'. The list as adopted in 5/98 named 'doplatak za pomoć i njegu' without more; 6/23 put the present words in its place. This is an inference. If those words belong to the orthopaedic supplement alone, 'dodatak za njegu i pomoć druge osobe' covers every care
allowance (KZ čl. 52 calls the canton's own one 'Dodatak' too) and nothing collides (`no_collision_if_every_care_allowance`). No clause decides between the two.

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4414

open BihLaw
open BihLaw.Findings.Bih2125 (federal)
open BihLaw.Findings.Bih4411 (cantonal)

/-- On what ground a member of the household receives money for care by another person. -/
inductive Ground where
  /-- FZ čl. 26 st. 1 with KZ čl. 50, 55: infirm and over 65, paid by the canton. -/
  | elderly
  /-- The supplement of a person with a disability under the federal law. -/
  | federalDisability
  deriving DecidableEq, Repr

/-- An amount received by a household whose income the centre for social care establishes. -/
structure Receipt where
  /-- The income is established for the maintenance aid (the federal permanent allowance). -/
  forMaintenanceAid : Bool
  /-- A member of the household received the amount as money for care by another person. -/
  careMoney : Bool
  ground : Ground

inductive Act where
  /-- The centre counts the amount in the household's income. -/
  | count
  | leaveOut
  deriving DecidableEq, Repr

/-- To what the words 'osobe s invaliditetom … sukladno važećem federalnom zakonu' in KZ čl. 24 st. 2 belong. -/
inductive Attribute where
  /-- To all three rights before them. -/
  | allThree
  /-- To the orthopaedic supplement alone. -/
  | orthopaedicOnly

/-- The care money that KZ čl. 24 st. 2 leaves out. -/
def LeftOut : Attribute → Receipt → Prop
  | .allThree, s => s.careMoney = true ∧ s.ground = .federalDisability
  | .orthopaedicOnly, s => s.careMoney = true

/-- KZ čl. 24 st. 1 (quoted above), for an amount the household received. Conditions encoded: the income is established for the aid. Exception: st. 2; its other items
(child benefit, scholarships …) are no money for care and do not reach the situations modelled. Compliant: the amount is counted. -/
def countAll (r : Attribute) : Norm Receipt Act :=
  { source := cantonal "čl. 24 st. 1"
    scope := fun s => s.forMaintenanceAid = true
    exceptions := [{ source := cantonal "čl. 24 st. 2", holds := LeftOut r }]
    deontic := .duty fun _ a => a = .count }

/-- FZ čl. 27 st. 3 (quoted above). Conditions encoded: the income is established for the permanent allowance and the amount is the 'novčana naknada za pomoć i njegu'
of FZ čl. 26 st. 1. Whether the supplement under other names is covered too is the question of BIH-2130 and is left out. Compliant: the amount is not counted. -/
def doNotCount : Norm Receipt Act :=
  { source := federal "čl. 27 st. 3"
    scope := fun s => s.forMaintenanceAid = true ∧ s.careMoney = true ∧ s.ground = .elderly
    deontic := .duty fun _ a => a = .leaveOut }

/-- Witness: a family in Glamoč applies for the maintenance aid; the grandmother of 78 receives the canton's allowance for help and care because of old age, 160 KM,
and nothing under the federal law on persons with disabilities. -/
def witness : Receipt := { forMaintenanceAid := true, careMoney := true, ground := .elderly }

/-- The centre must count the grandmother's allowance under the cantonal law and may not under the federal law. -/
theorem conflict : GenuineConflict (countAll .allThree) doNotCount := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [countAll, List.mem_cons, List.not_mem_nil, or_false] at h
    subst h
    simp [LeftOut, witness]
  · intro a ⟨h1, h2⟩
    cases h1.symm.trans h2

/-- Control: if KZ čl. 24 st. 2 leaves out every care allowance, nothing collides. -/
theorem no_collision_if_every_care_allowance (s : Receipt) : ¬ Collide (countAll .orthopaedicOnly) doNotCount s :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (.head _) hb.1.2.1

end BihLaw.Findings.Bih4414
