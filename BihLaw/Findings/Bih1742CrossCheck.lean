import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1742, cross-check (MH-1538)

Second formalization, written without reading `BihLaw.Findings.Bih1742` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/fbih/zakon-o-placama-i-naknadama-policijskih-sluzbenika-federacije-bosne-i-hercegovine/`.

**The law.** Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (45/10):

* čl. 31 st. 1: the pay of the police officers of the cantonal ministries "utvrdit će se kantonalnim propisom koji
  će … biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona."
* čl. 6 st. 3: "Osnovna plaća ne može biti manja od 70 % od prosječne netoplaće isplaćene u Federaciji Bosne i
  Hercegovine … prema posljednjem objavljenom statističkom podatku."
* čl. 6 st. 4: "U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od
  70 % od prosječne plaće, policijskom službeniku će se isplatiti plaća u navedenom postotku."
* čl. 6 st. 5: part-time work is paid in proportion to the time worked: an exception to the floor.
* čl. 33 st. 1: "… osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva
  radna mjesta na federalnom nivou."

**The collision.** Let `A` be the average net salary and `F` the federal salary for the post. The canton's basic
salary must be at least 70 % of `A` and at most 90 % of `F`; nothing is both when `F < 7/9 A`. The federal
salary has the same floor of 70 % of `A` (čl. 6 st. 3), so `F` between 70 % and 77,8 % of `A` is lawful.

**Readings.**

* "usklađen sa … čl. 6." takes over the floor of st. 3 and 4 for the cantons: čl. 6 is named without a limit.
* "plaće za takva radna mjesta na federalnom nivou" (čl. 33) is taken as whatever salary the comparison uses. If it
  includes supplements, `F` is higher and the case rarer, but still possible: a supplement is not due for every post.
* All amounts are net monthly amounts for full working time, as in čl. 6 st. 2 and 3.

**Priority.** One act: no *posterior*; no clause orders the articles. *Specialis*: čl. 33 st. 1 speaks of posts with
a same or similar federal post, čl. 6 st. 4 of posts whose base times coefficient is under the floor. Each has a
condition the other lacks. Čl. 6 st. 3 alone has no such condition; but čl. 33's condition leaves no cantonal post
out: cantonal grades follow the ranks of čl. 9 (čl. 31 st. 1 and 2), the ranks of the federal police, so it narrows
nothing. `conflict_floor` states it for both norms alike. Were čl. 33 read as displacing the floor, the reference of
čl. 31 to čl. 6 would lose its effect just where the floor matters.

**Added after the comparison (no definition or proof changed).** The first reading above is not the only one: the
first module keeps 'usklađen' as an open term, since alignment may ask for the same elements only, with the amount
left to the canton (čl. 31 st. 1 'visina') and the cap of čl. 33 honoured. The theorems here hold on the stricter
reading only; the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih1742CrossCheck

open BihLaw

/-- A post whose basic salary is set. Amounts are net, monthly, in fening. -/
structure Situation where
  /-- a police officer's post in a cantonal ministry of the interior (čl. 31 st. 1) -/
  cantonalPolicePost : Bool
  /-- there is a same or similar post at federal level (čl. 33 st. 1) -/
  sameOrSimilarFederalPost : Bool
  /-- the officer works part-time (čl. 6 st. 5) -/
  partTime : Bool
  /-- the last published average net salary paid in the Federation (čl. 6 st. 3) -/
  averageNetSalary : Nat
  /-- the salary for such a post at federal level (čl. 33 st. 1) -/
  federalSalary : Nat
  /-- the canton's base times the coefficient of the post (čl. 6 st. 4) -/
  baseTimesCoefficient : Nat
  deriving Repr, DecidableEq

/-! The conduct is the basic salary set for the post, in fening (`Nat`). -/

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10",
    article }

/-- At least 70 % of the average net salary. -/
def AtLeastFloor (s : Situation) (x : Nat) : Prop := 70 * s.averageNetSalary ≤ 100 * x

/-- At most 90 % of the federal salary for the post. -/
def AtMostCap (s : Situation) (x : Nat) : Prop := 100 * x ≤ 90 * s.federalSalary

/-- čl. 6 st. 5: "Ukoliko policijski službenik radi sa nepunim radnim vremenom … odredit će se srazmjerno vremenu
provedenom na radu." -/
def partTimeException : Exception Situation :=
  { source := src "čl. 6 st. 5", holds := fun s => s.partTime = true }

/-- čl. 31 st. 1 with čl. 6 st. 3 and 4: the canton's rule is aligned with čl. 6, so where the base times the
coefficient is under 70 % of the average ("U slučaju da množenjem …"), the officer still gets that percentage. The
duty is the weaker "at least" of st. 3. Exception: part-time work (st. 5). -/
def floorTopUp : Norm Situation Nat :=
  { source := src "čl. 31 st. 1; čl. 6 st. 3–4",
    scope := fun s => s.cantonalPolicePost = true ∧
      100 * s.baseTimesCoefficient < 70 * s.averageNetSalary,
    exceptions := [partTimeException],
    deontic := .duty AtLeastFloor }

/-- čl. 33 st. 1: "osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva
radna mjesta na federalnom nivou." Conditions: a cantonal police post; a same or similar federal post. -/
def cap : Norm Situation Nat :=
  { source := src "čl. 33 st. 1",
    scope := fun s => s.cantonalPolicePost = true ∧ s.sameOrSimilarFederalPost = true,
    deontic := .duty AtMostCap }

/-- čl. 31 st. 1 with čl. 6 st. 3 alone: the floor whatever the coefficient. The federal counterpart is written in
its scope too, because every cantonal post has one (čl. 31 st. 1 and 2 with čl. 9; see "Priority" above). -/
def floor : Norm Situation Nat :=
  { source := src "čl. 31 st. 1; čl. 6 st. 3",
    scope := fun s => s.cantonalPolicePost = true ∧ s.sameOrSimilarFederalPost = true,
    exceptions := [partTimeException],
    deontic := .duty AtLeastFloor }

/-- No salary meets the floor and the cap when the federal salary is under 7/9 of the average. -/
theorem no_salary (s : Situation) (h : 9 * s.federalSalary < 7 * s.averageNetSalary) (x : Nat) :
    ¬ (AtLeastFloor s x ∧ AtMostCap s x) := by
  unfold AtLeastFloor AtMostCap
  omega

/-- A cantonal policajac, full time. Average net salary 1.500,00 KM; federal salary 1.080,00 KM (base 400,00 KM by
the coefficient 2.70 of čl. 9); the canton's base 360,00 KM by 2.70 is 972,00 KM. Illustrative amounts. -/
def witness : Situation :=
  { cantonalPolicePost := true, sameOrSimilarFederalPost := true, partTime := false,
    averageNetSalary := 150000, federalSalary := 108000, baseTimesCoefficient := 97200 }

/-- The federal salary of the witness itself meets the floor of čl. 6 st. 3, so the case is a lawful one. -/
theorem witness_federal_lawful : AtLeastFloor witness witness.federalSalary := by
  unfold AtLeastFloor; decide

theorem witness_not_part_time : ∀ e ∈ [partTimeException], ¬ e.holds witness := by
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h => cases h

theorem cap_applies : cap.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem collide : Collide floorTopUp cap witness :=
  ⟨⟨⟨rfl, by decide⟩, witness_not_part_time⟩, cap_applies, no_salary witness (by decide)⟩

/-- The conditions cross: a post without a federal counterpart is under the floor only, a post whose base times
coefficient reaches the floor under the cap only. -/
theorem unsettled : ¬ Settled floorTopUp cap ∧ ¬ Settled cap floorTopUp := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · refine not_moreSpecific_of (t := { witness with sameOrSimilarFederalPost := false }) ⟨rfl, by decide⟩ ?_
    intro h; cases h.2
  · refine not_moreSpecific_of (t := { witness with baseTimesCoefficient := 105000 }) ⟨rfl, rfl⟩ ?_
    intro h; exact absurd h.2 (by decide)

/-- A canton sets the basic salary of its policajac (full time) when the average net salary is 1.500,00 KM and the
federal salary for the post 1.080,00 KM. Čl. 31 st. 1 with čl. 6 st. 3–4 demands at least 1.050,00 KM; čl. 33 st. 1
allows at most 972,00 KM. Both speak of this post's basic salary, and nothing orders the two. -/
theorem conflict : GenuineConflict floorTopUp cap := ⟨witness, collide, unsettled⟩

/-- The same with čl. 6 st. 3 alone: a higher coefficient is no way out. -/
theorem conflict_floor : GenuineConflict floor cap :=
  ⟨witness, ⟨⟨⟨rfl, rfl⟩, witness_not_part_time⟩, cap_applies, no_salary witness (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with a federal salary of 1.170,00 KM (over 7/9 of the average) the salary of 1.050,00 KM meets both. -/
theorem no_collision_above_threshold :
    ¬ Collide floorTopUp cap { witness with federalSalary := 117000 } :=
  fun h => h.2.2 105000 ⟨by unfold AtLeastFloor; decide, by unfold AtMostCap; decide⟩

end BihLaw.Findings.Bih1742CrossCheck
