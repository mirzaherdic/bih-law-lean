import BihLaw.Defeasible

/-!
# BIH-4469: a student of 22 and the permanent cash support in Županija Zapadnohercegovačka

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ; Službene novine Federacije BiH 36/99 to
  16/23) čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni za rad,
  odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po zakonu
  obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja.' Čl. 23: 'Nesposobnim za rad, odnosno
  spriječenim u ostvarivanju prava na rad, u smislu ovog zakona, smatra se lice: … 5) dijete do navršene 15 godine života, a ako je na redovnom
  školovanju do navršene 27 godine života, …'
* Županija Zapadnohercegovačka Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (KZ; Narodne novine Županije
  Zapadnohercegovačke 16/01 to 8/26) čl. 22 st. 1: the same three conditions ('Pravo … imaju osobe i obitelji, pod slijedećim uvjetima'). Čl. 23 item
  5: 'dijete do navršene 15. godine života, a ako je na redovnom školovanju do navršene 19. godine života'.

Items 1 to 4, 6 and 7 of the two lists say the same.

**The reading of FZ čl. 19 st. 2** ('Propisom kantona utvrđuju se … uvjeti i postupak za sticanje tih prava …, ukoliko to nije uređeno ovim zakonom') is
the one taken for BIH-2125, 2126, 2127 and 2132 (MH-1570; grounds in `BihLaw/Findings/Bih2125.lean`): where a federal article itself says under which
conditions a right belongs to a person, the canton cannot narrow them. It is stronger here than there: the canton adds no condition of its own but
redefines one the federal law has defined ('u smislu ovog zakona, smatra se'). On the other reading nothing collides (`no_collision_if_minimum`).

**'Dijete' in item 5.** FZ čl. 6 st. 1 calls a child a person under 18, and st. 2 one of 18 to 27 only for the child allowance and for scholarships. Put into
item 5, that would end it at 18 and leave the words 'do navršene 27 godine života' without a case over that age, so the item's own age is taken as the special
rule. An inference; on the other reading nothing collides (`no_collision_if_child_under_18`).

**Priority.** Two legal orders; no clause by which the federal law yields once the matter is regulated. The dates do not matter.
-/

namespace BihLaw.Findings.Bih4469

open BihLaw

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article := article }

/-- A person who claims the permanent cash support ('stalna novčana pomoć', 'stalna novčana potpora'). -/
structure Applicant where
  /-- Completed years of age. -/
  age : Nat
  /-- In regular schooling ('na redovnom školovanju'), studies included. -/
  inSchooling : Bool
  /-- One of the other cases of čl. 23, items 1 to 4, 6 and 7, which both laws word alike (unfit for any work, over 65, pregnancy, care of a baby, lasting
  impairment, nursing a family member). -/
  otherCase23 : Bool
  /-- In a state of social need and in one of the groups of čl. 12 of both laws. -/
  socialNeed : Bool
  /-- Residence ('prebivalište') in a municipality of the canton (čl. 22 st. 2 of both laws). -/
  residentInCanton : Bool
  /-- The household's income per month that counts, in fening. -/
  income : Nat
  /-- The amount regarded as enough for maintenance (FZ čl. 25, KZ čl. 26), in fening. -/
  enough : Nat
  /-- There is a family member obliged by law to maintain the person and able to do so (čl. 22 st. 1 item 3 of both laws). -/
  maintainedByFamily : Bool
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool

inductive Act where
  /-- The right to the permanent cash support is exercised. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

/-- Čl. 23 with the age at which item 5 ends for a person in regular schooling. -/
def Prevented (schoolingEnds : Nat) (s : Applicant) : Prop :=
  s.age < 15 ∨ (s.inSchooling = true ∧ s.age < schoolingEnds) ∨ s.otherCase23 = true

/-- The three conditions of čl. 22 st. 1, the same in both laws but for the end of item 5. -/
def Conditions22 (schoolingEnds : Nat) (s : Applicant) : Prop :=
  Prevented schoolingEnds s ∧ s.income < s.enough ∧ s.maintainedByFamily = false

/-- FZ čl. 22 with čl. 23 (quoted above). Conditions encoded: social need (čl. 12, 20), residence (čl. 22 st. 2), the three of čl. 22 st. 1, and `extra`, what a
canton may add on the reading taken. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def supportWith (schoolingEnds : Nat) (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 22 st. 1, čl. 23 tač. 5"
    scope := fun s => (s.socialNeed = true ∧ s.residentInCanton = true ∧ Conditions22 schoolingEnds s) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 22 and 23 regulate the conditions, and item 5 runs to 27 as it says. -/
def support : Norm Applicant Act := supportWith 27 fun _ => True

/-- KZ čl. 22 st. 1 with čl. 23 (quoted above). Condition encoded: residence in the canton. Compliant: the right is exercised only under the three conditions,
item 5 ending at 19. -/
def cantonalSupport : Norm Applicant Act :=
  { source := cantonal "čl. 22 st. 1, čl. 23 st. 1 tač. 5"
    scope := fun s => s.residentInCanton = true
    deontic := .duty fun s a => a = .exercise → Conditions22 19 s }

/-- Witness: a healthy full-time student of 22, a citizen with residence in Široki Brijeg, whose parents have died (social need under čl. 18 of both laws), without
income, where 250 KM a month are regarded as enough, and without relatives able to maintain them. -/
def witness : Applicant :=
  { age := 22, inSchooling := true, otherCase23 := false, socialNeed := true, residentInCanton := true, income := 0, enough := 25000,
    maintainedByFamily := false, citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false }

/-- The federal law counts the student as prevented from working until 27 and gives the support; the canton stops at 19 and refuses it. -/
theorem conflict : GenuineConflict support cantonalSupport := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, rfl, Or.inr (Or.inl ⟨rfl, by decide⟩), by decide, rfl⟩, trivial⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl,
      .exercise, rfl, fun h => ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [support, supportWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h | h <;> subst h <;> simp [witness]
  · rcases (h rfl).1 with h | h | h
    · exact absurd h (by decide)
    · exact absurd h.2 (by decide)
    · exact Bool.noConfusion h

/-- Control: if FZ čl. 22 and 23 were only a minimum, so that the right belonged to those who also meet the canton's conditions, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) : ¬ Collide (supportWith 27 (Conditions22 19)) cantonalSupport s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Control: if 'dijete' in item 5 meant only a person under 18 (FZ čl. 6 st. 1), nothing would collide. -/
theorem no_collision_if_child_under_18 (s : Applicant) : ¬ Collide (supportWith 18 fun _ => True) cantonalSupport s := by
  rintro ⟨ha, _, _, _, hn⟩
  refine hn fun _ => ?_
  obtain ⟨⟨⟨_, _, hp, hr⟩, _⟩, _⟩ := ha
  refine ⟨?_, hr⟩
  rcases hp with h | h | h
  · exact Or.inl h
  · exact Or.inr (Or.inl ⟨h.1, Nat.lt_trans h.2 (by decide)⟩)
  · exact Or.inr (Or.inr h)

/-- Control: outside regular schooling between 19 and 27 both laws count the same persons, and nothing collides. -/
theorem no_collision_outside_the_gap (s : Applicant) (h : s.inSchooling = false ∨ s.age < 19) : ¬ Collide support cantonalSupport s := by
  rintro ⟨ha, _, _, _, hn⟩
  refine hn fun _ => ?_
  obtain ⟨⟨⟨_, _, hp, hr⟩, _⟩, _⟩ := ha
  refine ⟨?_, hr⟩
  rcases hp with h1 | h1 | h1
  · exact Or.inl h1
  · rcases h with h | h
    · exact absurd (h1.1.symm.trans h) (by decide)
    · exact Or.inr (Or.inl ⟨h1.1, h⟩)
  · exact Or.inr (Or.inr h1)

end BihLaw.Findings.Bih4469
