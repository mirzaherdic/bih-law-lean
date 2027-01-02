import BihLaw.Defeasible

/-!
# BIH-4388: a civilian victim of war who was abroad for more than three months, rights other than the allowances, Tuzlanski kanton

Formalized in MH-3752.

* "KZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Tuzlanskog kantona 18/23, 7/24) čl. 93 st. 2: 'Korisniku prava
  po ovom zakonu prestaju ta prava napuštanjem Bosne i Hercegovine duže od tri mjeseca, računajući od dana napuštanja Bosne i Hercegovine.' St. 3: on return the
  person 'može podnijeti zahtjev za ponovno uspostavljanje tog prava'.
* KZ čl. 73 st. 1: the rights of civilian victims, item 6 health protection; st. 2: 'Права из става 1. тачке од 1. до 5. овог члана остварују се под условима, на
  начин и по поступку утврђеним Законом о заштити цивилних жртава рата'.
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23) čl. 12 st. 1: 'Prava utvrđena ovim zakonom ostvaruju i koriste državljani Bosne i
  Hercegovine, sa prebivalištem na području Federacije.' Čl. 11 st. 1 f): health protection is one of these rights; st. 3: the rights of f) to m) 'regulišu se propisima kantona i
  finansiraju iz kantonalnih budžeta'. Čl. 4: cantons 'utvrđuju, osiguravaju i proširuju obim prava'. Bars: čl. 6 st. 1, 13, 14.

**The five allowances do not collide.** KZ čl. 73 st. 2 has them exercised under the conditions and by the procedure of FZ. Residence is one of those conditions (FZ čl. 12, in
chapter IV, 'Vrste prava i osnovni uslovi za njihovo ostvarivanje'), and KZ itself puts čl. 93 in its chapter on the procedure for exercising rights. So čl. 93 st. 2 gives way: an
exception (`allowances_do_not_collide`). An inference; without the reference they collide (`conflict_for_allowance_without_reference`).

**What is left.** The reference does not name items 6 to 13. For health protection čl. 93 st. 2 stands beside FZ čl. 12 st. 1.

**Readings that would remove the collision**, none decided by a clause:
* FZ čl. 11 st. 3 may let the canton also say when these rights end (`no_collision_if_canton_may_end`). Taken here: it says who carries them out and pays, not who has
  them, since čl. 12 st. 1 speaks of all rights of the law and čl. 4 of widening them;
* 'napuštanje' may mean moving away for good, which ends the residence too (`no_collision_if_moving_away`). Against it: the count 'duže od tri mjeseca' and the return of st. 3;
* FZ čl. 12 st. 1 may only name who can be a beneficiary and leave other grounds of ending open: the same control as the first.

**Priority.** Two legal orders and no clause by which one yields.
-/

namespace BihLaw.Findings.Bih4388

open BihLaw

/-- A recognised civilian victim of war in Tuzlanski kanton who wants to use a right. -/
structure Beneficiary where
  /-- the right is one of the five allowances (KZ čl. 73 st. 1 items 1 to 5); otherwise one of items 6 to 13 -/
  allowance : Bool
  citizen : Bool
  /-- residence ('prebivalište') in the Federation, never given up -/
  residentInFederation : Bool
  /-- days outside BiH without a break, counted from the day of leaving -/
  daysAbroad : Nat
  /-- re-established since on a new request (KZ čl. 93 st. 3) -/
  reestablished : Bool
  /-- a bar of FZ čl. 6 st. 1, 13 or 14 -/
  barred : Bool

inductive Act where
  | use
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 12 st. 1 with čl. 11 st. 1 (quoted above). Conditions: a citizen with residence in the Federation. Exception: the bars. Allowed: to use the right. -/
def haveAndUse : Norm Beneficiary Act :=
  { source := federal "čl. 12 st. 1"
    enacted := 20230817
    scope := fun b => b.citizen = true ∧ b.residentInFederation = true
    exceptions := [⟨federal "čl. 6 st. 1, čl. 13, čl. 14", fun b => b.barred = true⟩]
    deontic := .permission fun _ a => a = .use }

/-- KZ čl. 93 st. 2 (quoted above) without the reference of čl. 73. Conditions: more than three months outside BiH (written as more than 92 days, the longest
three months) and no re-establishment since. Compliant: the right is not used. -/
def endsAbroadAlone : Norm Beneficiary Act :=
  { source := cantonal "čl. 93 st. 2"
    scope := fun b => 92 < b.daysAbroad ∧ b.reestablished = false
    deontic := .duty fun _ a => a = .goWithout }

/-- The same with KZ čl. 73 st. 2 (quoted above) as its exception. -/
def endsAbroad : Norm Beneficiary Act :=
  { endsAbroadAlone with exceptions := [⟨cantonal "čl. 73 st. 2", fun b => b.allowance = true⟩] }

/-- A resident of Tuzla, a recognised victim with 30 % of damage, back after four months with a daughter in Austria, who wants to use the health protection of a civilian
victim before a new request is decided. -/
def witness : Beneficiary := ⟨false, true, true, 122, false, false⟩

theorem federal_applies : haveAndUse.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

/-- A citizen with residence in the Federation has and uses the right; the canton ended it when the three months were over. -/
theorem conflict : GenuineConflict haveAndUse endsAbroad := by
  refine ⟨witness, ⟨federal_applies, ⟨⟨(by decide : 92 < 122), rfl⟩, ?_⟩, .use, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

/-- The five allowances never collide: KZ čl. 73 st. 2 leaves their conditions to the federal law. -/
theorem allowances_do_not_collide (b : Beneficiary) (h : b.allowance = true) : ¬ Collide haveAndUse endsAbroad b :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Control: without that reference the personal disability allowance would collide. -/
theorem conflict_for_allowance_without_reference : GenuineConflict haveAndUse endsAbroadAlone := by
  refine ⟨{ witness with allowance := true }, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨(by decide : 92 < 122), rfl⟩, .use, rfl,
      fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

/-- Control, a reading not taken: the canton, which regulates items 6 to 13, may also say when they end. -/
theorem no_collision_if_canton_may_end (b : Beneficiary) :
    ¬ Collide
      { haveAndUse with exceptions := [⟨federal "čl. 11 st. 3", fun b => b.allowance = false ∧ 92 < b.daysAbroad ∧ b.reestablished = false⟩] }
      endsAbroad b := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_singleton.2 rfl) ⟨Bool.eq_false_iff.2 (hb.2 _ (List.mem_singleton.2 rfl)), hb.1⟩

/-- Control, a reading not taken: 'napuštanje' as moving away for good, with the end of the residence. -/
theorem no_collision_if_moving_away (b : Beneficiary) :
    ¬ Collide haveAndUse { endsAbroad with scope := fun b => endsAbroad.scope b ∧ b.residentInFederation = false } b :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.symm.trans hb.1.2)

end BihLaw.Findings.Bih4388
