import BihLaw.Defeasible

/-!
# BIH-2123: kindergarten subsidy only for a child who has obtained the child allowance (Kanton Sarajevo Decree čl. 6 vs social protection law čl. 163)

Formalized in MH-1562.

Uredba o subvencioniranju boravka djece u predškolskim ustanovama (9/20, 16/21, 22/22, 46/22, 46/23):
* čl. 6 st. 1: 50 % of the price 'pod uslovom iz stava (2) ovog člana' for 'djeca zaposlenih roditelja' and 'djeca čiji je jedan od roditelja zaposlen, a
  drugi redovan student'.
* čl. 6 st. 2: 'Uslov … je da prihod po članu domaćinstva ne prelazi 35% prosječne plaće definisane u Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava
  rata i zaštiti porodice sa djecom, te da je ostvareno pravo na dodatak na djecu ili pravo na dječiji dodatak'.
* čl. 1: the Decree fixes the beneficiaries and the conditions of the right. Outside čl. 6 a child has the subsidy only as one of the groups of čl. 5 (100 %)
  or under čl. 7 (30 %: both parents employed, two or more children of the family in a kindergarten, any income).

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, to 13/25):
* čl. 163: 'Pravo na subvencioniranje dijela troškova smještaja boravka djece u predškolskim ustanovama ostvaruju djeca zaposlenih roditelja ili čiji je
  jedan roditelj zaposlen, a drugi redovan student, čiji prihod po članu domaćinstva ne prelazi 35% prosječne plaće, pod uvjetom da ispunjavaju ostale
  kriterije za ostvarivanje prava na dječiji dodataka.'
* čl. 6, 7, 8: only citizens of BiH, with a year of residence in the canton, who do not have 'isto pravo' by other regulations.
* čl. 12: income is the average of six months, divided by the members of the household. čl. 13 st. 1: the 'prosječna plaća'.
* čl. 132 st. 1: the 'dječiji dodatak' is the one of the federal law 52/22; čl. 136: the canton's own 'dodatak na djecu', on other grounds.
* čl. 164: 'Visinu subvencije …, te prava porodica koje smještaju više od jednog djetata kao i druge kriterije utvrdit će Vlada Kantona svojim propisom'.

Zakon o materijalnoj podršci porodicama s djecom u Federaciji BiH (52/22, 58/24), the criteria of the 'dječiji dodatak':
* čl. 9 st. 1: citizens of BiH. čl. 13 st. 1: a) monthly income per family member (three months, čl. 5) not over 40 % of the lowest pay; b) no family member
  with a registered activity that earned income in the last year; c) not in a foster family or institution at public cost for more than 30 days.
* čl. 12 st. 2: whatever the income, a child with the supplement for care by another person (groups 1 and 2) or with a malignant disease.
The conditions on age (čl. 12 st. 1, 13 st. 2) hold for every child in a kindergarten and are not modelled.

**The readings the result rests on.**
* 'Ostale kriterije' (`Other`): the criteria of the allowance other than income, for which čl. 163 has just set its own limit, or all of them. 'Ostale' says
  'the remaining', and with the federal limit taken in too the 35 % would do nothing wherever that limit is the lower. On the wider reading the first
  witness falls away (`no_collision_income_if_all`), the second does not (`conflict_never_applied` holds on both).
* 'Druge kriterije' in čl. 164 (`Delegation`): the same question as in BIH-2106 and BIH-2124. If the Government may add grounds on which a child of čl. 163
  gets nothing, the condition is authorised and nothing collides (`no_collision_if_authorised`). The text does not decide it.
-/

namespace BihLaw.Findings.Bih2123

inductive Parents where
  | bothEmployed
  | employedAndStudent
  | other
  deriving Repr, DecidableEq

/-- A child in a kindergarten in Kanton Sarajevo for whom the subsidy is asked. Amounts in KM. -/
structure Child where
  parents : Parents
  /-- another child of the family is in a kindergarten too (Decree čl. 7) -/
  siblingInKindergarten : Bool
  /-- one of the groups of Decree čl. 5 -/
  fullSubsidyGroup : Bool
  /-- monthly income per member of the household, six months (Law čl. 12) -/
  householdIncome : Nat
  /-- monthly income per member of the family, three months (federal law čl. 5) -/
  familyIncome : Nat
  /-- 'prosječna plaća' of Law čl. 13 st. 1 -/
  averagePay : Nat
  /-- 'najniža plata u Federaciji' -/
  lowestPay : Nat
  /-- a family member has a registered activity that earned income in the last year (federal law čl. 13 st. 1 tač. b) -/
  activityIncome : Bool
  /-- in a foster family or institution at public cost for more than 30 days (tač. c) -/
  publicCare : Bool
  /-- supplement for care by another person, or a malignant disease (federal law čl. 12 st. 2) -/
  anyIncomeGround : Bool
  /-- 'ostvareno pravo na dječiji dodatak' -/
  childAllowanceObtained : Bool
  /-- 'ostvareno pravo na dodatak na djecu' (Law čl. 136) -/
  cantonalAllowanceObtained : Bool
  citizen : Bool
  /-- a year of residence in the canton (or a returnee, Law čl. 7 st. 2) -/
  resident : Bool
  sameRightElsewhere : Bool
  deriving Repr

/-- What čl. 163 means by 'ostale kriterije' of the child allowance. -/
inductive Other where
  /-- those other than income -/
  | besidesIncome
  /-- all, the allowance's own income limit included -/
  | all
  deriving Repr, DecidableEq

/-- What čl. 164 leaves to the Government by 'druge kriterije' (as `Reading` in BIH-2106). -/
inductive Delegation where
  | mannerAndAmount
  | exclusion
  deriving Repr, DecidableEq

def decree (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 9/20, 16/21, 22/22, 46/22, 46/23", article }

def socialLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- The parents both articles name, in the same words. -/
def working (c : Child) : Prop := c.parents = .bothEmployed ∨ c.parents = .employedAndStudent

/-- 'prihod po članu domaćinstva ne prelazi 35% prosječne plaće', in both articles. -/
def under35 (c : Child) : Prop := 100 * c.householdIncome ≤ 35 * c.averagePay

/-- The federal limit: 'ne prelaze 40% najniže plate u Federaciji'. -/
def under40 (c : Child) : Prop := 100 * c.familyIncome ≤ 40 * c.lowestPay

/-- The criteria of the child allowance (federal law čl. 9, 12 and 13), with or without its income limit. -/
def criteria (o : Other) (c : Child) : Prop :=
  c.citizen = true ∧
    (c.anyIncomeGround = true ∨ (c.activityIncome = false ∧ c.publicCare = false ∧ (o = .all → under40 c)))

/-- The condition of Decree čl. 6 st. 2. -/
def decreeCondition (c : Child) : Prop :=
  under35 c ∧ (c.childAllowanceObtained = true ∨ c.cantonalAllowanceObtained = true)

/-- Decree čl. 6 (quoted above). Conditions: a child of such parents who does not meet the condition of st. 2. Exceptions: the groups of čl. 5; čl. 7.
Compliant: no part of the price (in %) is subsidised. -/
def refuse : Norm Child Nat :=
  { source := decree "čl. 6 st. 2"
    scope := fun c => working c ∧ ¬ decreeCondition c
    exceptions :=
      [{ source := decree "čl. 5", holds := fun c => c.fullSubsidyGroup = true },
       { source := decree "čl. 7", holds := fun c => c.parents = .bothEmployed ∧ c.siblingInKindergarten = true }]
    deontic := .duty fun _ percent => percent = 0 }

/-- Law čl. 164, on the reading that the Government may add grounds of exclusion: the condition of Decree čl. 6 st. 2 is then one. -/
def authorised (d : Delegation) : Exception Child :=
  { source := socialLaw "čl. 164", holds := fun c => d = .exclusion ∧ ¬ decreeCondition c }

/-- Law čl. 163 (quoted above). Conditions: such parents, income to 35 %, the 'other' criteria of the allowance. Exceptions: čl. 6, 7, 8 and, on
`.exclusion`, čl. 164. Compliant: some part of the costs is subsidised. -/
def grant (o : Other) (d : Delegation) : Norm Child Nat :=
  { source := socialLaw "čl. 163"
    scope := fun c => working c ∧ under35 c ∧ criteria o c
    exceptions :=
      [authorised d,
       { source := socialLaw "čl. 6", holds := fun c => c.citizen = false },
       { source := socialLaw "čl. 7", holds := fun c => c.resident = false },
       { source := socialLaw "čl. 8", holds := fun c => c.sameRightElsewhere = true }]
    deontic := .duty fun _ percent => 0 < percent }

/-- An only child of two employed parents, a citizen living in Sarajevo, with no ground for any allowance regardless of income and none obtained.
`income` per member is the same by the household's and the family's count. -/
def onlyChild (income averagePay lowestPay : Nat) : Child :=
  { parents := .bothEmployed, siblingInKindergarten := false, fullSubsidyGroup := false
    householdIncome := income, familyIncome := income, averagePay, lowestPay
    activityIncome := false, publicCare := false, anyIncomeGround := false
    childAllowanceObtained := false, cantonalAllowanceObtained := false
    citizen := true, resident := true, sameRightElsewhere := false }

theorem refuse_applies (i a l : Nat) : refuse.applies (onlyChild i a l) := by
  refine ⟨⟨Or.inl rfl, ?_⟩, ?_⟩
  · rintro ⟨_, h | h⟩ <;> exact Bool.noConfusion h
  · intro e he hh
    simp only [refuse, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact Bool.noConfusion hh
    · exact Bool.noConfusion hh.2

theorem grant_applies (o : Other) (i a l : Nat) (h35 : 100 * i ≤ 35 * a) (h40 : o = .all → 100 * i ≤ 40 * l) :
    (grant o .mannerAndAmount).applies (onlyChild i a l) := by
  refine ⟨⟨Or.inl rfl, h35, rfl, Or.inr ⟨rfl, rfl, h40⟩⟩, ?_⟩
  intro e he hh
  simp only [grant, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact Delegation.noConfusion hh.1
  · exact Bool.noConfusion hh
  · exact Bool.noConfusion hh
  · exact Bool.noConfusion hh

/-- Where the articles meet on such a child, they collide, and bylaw against law is not settled. -/
theorem collide_at (o : Other) (i a l : Nat) (h35 : 100 * i ≤ 35 * a) (h40 : o = .all → 100 * i ≤ 40 * l) :
    GenuineConflictAt refuse (grant o .mannerAndAmount) (onlyChild i a l) :=
  ⟨⟨refuse_applies i a l, grant_applies o i a l h35 h40,
      fun p h => by have h1 : p = 0 := h.1; have h2 : 0 < p := h.2; omega⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- For all amounts of pay and an income between the two limits: the articles collide, and the child cannot have the federal allowance at all, so the
parents cannot cure it by applying. The amounts in force are not in the corpus; such an income exists when 40 % of the lowest pay is under 35 % of the
average pay. -/
theorem conflict_between_limits (i a l : Nat) (h35 : 100 * i ≤ 35 * a) (h40 : 40 * l < 100 * i) :
    GenuineConflictAt refuse (grant .besidesIncome .mannerAndAmount) (onlyChild i a l) ∧ ¬ criteria .all (onlyChild i a l) := by
  refine ⟨collide_at .besidesIncome i a l h35 (fun h => Other.noConfusion h), ?_⟩
  rintro ⟨_, h | ⟨_, _, h⟩⟩
  · exact Bool.noConfusion h
  · have h' : 100 * i ≤ 40 * l := h rfl
    omega

/-- The witness in words: both parents of an only child are employed; income per member is 500 KM, the average pay 1500 KM (35 %: 525 KM), the lowest pay
1000 KM (40 %: 400 KM); illustrative amounts. The Law gives the child a subsidy: income under 35 % and every other criterion of the allowance met. The
Decree gives none, because the allowance was not obtained, and it cannot be: the income is over the allowance's own limit. -/
theorem conflict : GenuineConflict refuse (grant .besidesIncome .mannerAndAmount) :=
  ⟨onlyChild 500 1500 1000, (conflict_between_limits 500 1500 1000 (by decide) (by decide)).1⟩

/-- The second case, on either reading of 'ostale kriterije': income per member 300 KM, under both limits. The child meets every criterion of the
allowance, but nobody applied for it. The Law asks that the criteria be met, the Decree that the right be obtained. -/
theorem conflict_never_applied (o : Other) : GenuineConflict refuse (grant o .mannerAndAmount) :=
  ⟨onlyChild 300 1500 1000, collide_at o 300 1500 1000 (by decide) (fun _ => by decide)⟩

/-- Control: if 'ostale kriterije' are all criteria, the first witness has no right under the Law either. -/
theorem no_collision_income_if_all (d : Delegation) : ¬ Collide refuse (grant .all d) (onlyChild 500 1500 1000) := by
  rintro ⟨_, ⟨⟨_, _, _, h | ⟨_, _, h⟩⟩, _⟩, _⟩
  · exact Bool.noConfusion h
  · have h' : 100 * 500 ≤ 40 * 1000 := h rfl
    omega

/-- The other reading of čl. 164: the condition is a criterion the Law allows. Nothing collides, whoever the child is. -/
theorem no_collision_if_authorised (o : Other) (c : Child) : ¬ Collide refuse (grant o .exclusion) c :=
  fun h => not_collide_of_defeated_right ⟨authorised .exclusion, List.mem_cons_self _ _, rfl, h.1.1.2⟩ h

/-- Control: once the allowance is obtained, the Decree refuses nothing the Law gives. -/
theorem no_collision_if_obtained (o : Other) (d : Delegation) (c : Child) (h : c.childAllowanceObtained = true) :
    ¬ Collide refuse (grant o d) c :=
  fun hc => hc.1.1.2 ⟨hc.2.1.1.2.1, Or.inl h⟩

end BihLaw.Findings.Bih2123
