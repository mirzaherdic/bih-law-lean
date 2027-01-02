import BihLaw.Defeasible

/-!
# BIH-4382: how the amount of the permanent allowance is found, Tuzlanski kanton

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ) čl. 25: 'Stalna novčana pomoć utvrđuje se u
  mjesečnom iznosu u visini razlike svih prihoda članova domaćinstva i iznosa najnižeg primanja domaćinstva koji se smatra dovoljnim za izdržavanje, u
  smislu člana 27. ovog zakona.' Čl. 27 st. 1: 'Propisom kantona utvrđuju se iznosi stalne novčane pomoći …, kao i prihodi koji se uzimaju u obzir'.
* Tuzlanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 14 st. 1: 'Stalna novčana pomoć
  utvrđuje se u mjesečnom iznosu u visini od 16% od prosječne plaće.' Čl. 13 st. 1: income is not enough 'ako ukupna primanja po jednom članu
  domaćinstva mjesečno ne prelaze 7% prosječne plaće'. Čl. 7: the average net pay of the canton in the year before.

**The reading of FZ čl. 25 and 27.** Čl. 25 gives the method (a difference), čl. 27 st. 1 leaves the canton the figures that go into it. Grounds: čl. 25
would order nothing if the canton could fix any amount; its words 'u smislu člana 27.' tie the sufficient income, not the method, to the canton's rule; the
canton first read it so itself: the law of 2000 (Službene novine Tuzlanskog kantona 12/00) čl. 16 set the allowance 'u visini razlike između najnižeg
primanja dovoljnog za izdržavanje u smislu člana 15. ovog Zakona i ukupnog prihoda domaćinstva', its čl. 15 being today's čl. 13 (then 15 %). On the other reading
('iznosi stalne novčane pomoći' takes in a fixed amount) nothing collides: `no_collision_if_canton_fixes_amount`.

**The sufficient income.** Taken from KZ čl. 13 in `conflict`. The result does not depend on it: whatever sum is regarded as enough, the federal amount
falls as income rises and the cantonal one does not (`conflict_whatever_is_enough`).

FZ čl. 27 st. 2 (more favourable amounts for persons with disabilities) takes their households out. KZ čl. 14 st. 2 (a supplement for a member unfit for
work or a child at school) is left out by taking a household without one.

**Priority.** Two legal orders; no clause of either article yields.
-/

namespace BihLaw.Findings.Bih4382

open BihLaw

/-- A household that meets every other condition of the permanent allowance. Money in fening a month. -/
structure Household where
  members : Nat
  /-- The average net pay of KZ čl. 7. -/
  averagePay : Nat
  /-- The income that counts (FZ čl. 27, KZ čl. 15). -/
  income : Nat
  /-- It has a person with a disability or lasting impairment (FZ čl. 27 st. 2, KZ čl. 13 st. 2). -/
  disability : Bool
  /-- It has a member unfit for work, other than the applicant, or a child at school (KZ čl. 14 st. 2). -/
  supplementMember : Bool
  deriving Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

/-- 7 % of the average pay for each member (KZ čl. 13 st. 1). -/
def enoughInCanton (h : Household) : Nat := 7 * h.averagePay * h.members / 100

/-- FZ čl. 25 (quoted above), for a given measure of the sufficient income. Conditions: the household's income is below it (čl. 22 st. 1 item 2; the other
conditions of čl. 22 are met by every `Household`). Exception: čl. 27 st. 2. Compliant: the amount is what the income lacks to the sufficient sum. -/
def difference (enough : Household → Nat) : Norm Household Nat :=
  { source := federal "čl. 25"
    scope := fun h => h.income < enough h
    exceptions := [{ source := federal "čl. 27 st. 2", holds := fun h => h.disability = true }]
    deontic := .duty fun h amount => amount + h.income = enough h }

/-- KZ čl. 14 st. 1 with čl. 13 st. 1 (quoted above). Conditions: an income of at most 7 % of the average pay for each member; no one for whom čl. 14 st. 2
adds a supplement. A household with a disability has the limit of čl. 13 st. 2 and is left out. Compliant: 16 % of the average pay. -/
def fixedShare : Norm Household Nat :=
  { source := cantonal "čl. 14 st. 1"
    scope := fun h => h.disability = false ∧ h.supplementMember = false ∧ h.income * 100 ≤ 7 * h.averagePay * h.members
    deontic := .duty fun h amount => amount * 100 = 16 * h.averagePay }

/-- A person of 70 living alone, without relatives able to maintain them; the average pay is taken as 1.300 KM and the income as 65 KM (5 %). -/
def witness : Household := { members := 1, averagePay := 130000, income := 6500, disability := false, supplementMember := false }

theorem difference_applies {enough : Household → Nat} {h : Household} (hi : h.income < enough h) (hd : h.disability = false) :
    (difference enough).applies h := by
  refine ⟨hi, ?_⟩
  intro e he
  simp only [difference, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [hd]

/-- Every person living alone under both limits is a case of the collision: the difference is at most 7 % of the average pay, the fixed amount 16 %. -/
theorem collide_alone (h : Household) (hm : h.members = 1) (hd : h.disability = false) (hs : h.supplementMember = false)
    (hi : h.income < enoughInCanton h) : Collide (difference enoughInCanton) fixedShare h := by
  have hi' : h.income < 7 * h.averagePay * 1 / 100 := by
    have := hi
    unfold enoughInCanton at this
    rwa [hm] at this
  refine ⟨difference_applies hi hd, Norm.applies_of_no_exceptions rfl ⟨hd, hs, ?_⟩, ?_⟩
  · rw [hm]
    omega
  · intro c ⟨h1, h2⟩
    have h1' : c + h.income = 7 * h.averagePay * h.members / 100 := h1
    have h2' : c * 100 = 16 * h.averagePay := h2
    rw [hm] at h1'
    omega

/-- The person's income is under the limit of 91 KM, so both articles fix the amount: 26 KM as the difference, 208 KM as 16 % of the average pay. -/
theorem conflict : GenuineConflict (difference enoughInCanton) fixedShare :=
  ⟨witness, collide_alone witness rfl rfl rfl (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The result does not rest on KZ čl. 13 as the measure: for any sum above nothing regarded as enough for a person alone, the two articles collide for that
person without income or for the same person with 65 KM. -/
theorem conflict_whatever_is_enough (e : Nat) (he : 0 < e) : GenuineConflict (difference fun _ => e) fixedShare := by
  have hu := unsettled_of_order_ne (a := difference fun _ => e) (b := fixedShare)
    (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)
  by_cases h : e = 20800
  · refine ⟨witness, ⟨difference_applies (by show 6500 < e; omega) rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩, hu⟩
    intro c ⟨h1, h2⟩
    have h1' : c + 6500 = e := h1
    have h2' : c * 100 = 16 * 130000 := h2
    omega
  · refine ⟨{ witness with income := 0 },
      ⟨difference_applies (by show 0 < e; exact he) rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩, hu⟩
    intro c ⟨h1, h2⟩
    have h1' : c + 0 = e := h1
    have h2' : c * 100 = 16 * 130000 := h2
    omega

/-- The reading not taken: FZ čl. 27 st. 1 lets the canton fix the amount itself, and čl. 25 asks only for the amount so fixed. -/
def amountLeftToCanton : Norm Household Nat :=
  { difference enoughInCanton with deontic := .duty fun h amount => amount * 100 = 16 * h.averagePay }

/-- Control: on that reading nothing collides, wherever 16 % is a whole number of fening. -/
theorem no_collision_if_canton_fixes_amount (h : Household) (hw : ∃ c, c * 100 = 16 * h.averagePay) :
    ¬ Collide amountLeftToCanton fixedShare h :=
  fun ⟨_, _, hc⟩ => hw.elim fun c h => hc c ⟨h, h⟩

/-- Control: if čl. 25 were only a floor, the higher cantonal amount would honour both for a person living alone. -/
theorem floor_met_when_alone (h : Household) (hm : h.members = 1) (c : Nat) (hc : c * 100 = 16 * h.averagePay) :
    enoughInCanton h ≤ c + h.income := by
  unfold enoughInCanton
  rw [hm]
  omega

end BihLaw.Findings.Bih4382
