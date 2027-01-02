import BihLaw.Patterns.Numeric

/-!
# BIH-2693: childless wife under 45 of a deceased war invalid who had the care allowance: 43 % of the base, or 20 % with a pension (čl. 21 st. 7) vs 50 % of his own benefit (čl. 21a st. 2)

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26, consolidated by the project). St. 7 is from 70/07, čl. 21a st. 2 from 29/22. Proved in MH-3076.

Conduct: the monthly family benefit the municipal body fixes, in thousandths of the base of čl. 12 st. 2. The situation is a claim by a spouse as the only user. Left out for both norms
alike: the exclusions of čl. 36 and the end of the right by a new marriage (čl. 37).
-/

namespace BihLaw.Findings.Bih2693

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

inductive Deceased where
  /-- poginuli branilac -/
  | killedVeteran
  /-- umrli ratni vojni invalid -/
  | warInvalid
  deriving DecidableEq, Repr

structure Claim where
  deceased : Deceased
  /-- group of the invalid, 1 to 10 (čl. 10) -/
  group : Nat
  /-- the invalid used the allowance for care and help of another person (čl. 13: groups I to IV) -/
  careAllowance : Bool
  /-- the claimant is a wife (supruga), not a husband -/
  wife : Bool
  age : Nat
  /-- able to earn (sposoban za privređivanje) -/
  capable : Bool
  children : Bool
  employed : Bool
  pension : Bool
  selfEmployed : Bool
  /-- years in one household with the invalid -/
  years : Nat
  deriving Repr

/-- Čl. 12 st. 3: the personal benefit by group, in thousandths of the base. -/
def own : Nat → Nat
  | 1 => 1000 | 2 => 730 | 3 => 550 | 4 => 430 | 5 => 320 | 6 => 180 | 7 => 130 | 8 => 70 | 9 => 60 | 10 => 50
  | _ => 0

/-- 'prihode na osnovu radnog odnosa, penzije ili vršenja samostalne djelatnosti' -/
def income (s : Claim) : Bool := s.employed || s.pension || s.selfEmployed

/-- Čl. 21 st. 7: 'Bračni drugovi poginulih branilaca i bračni drugovi umrlih ratnih vojnih invalida, bez obzira na uzrok smrti, koji su bili korisnici prava na dodatak za njegu i pomoć drugog lica
prema članu 13. ovog Zakona mlađi od 45 godina i sposobni za privređivanje a nemaju djece, ako ne ostvaruju prihode …, imaju pravo na porodičnu invalidninu u visini od 43% od osnovice …, a ukoliko
ostvaruju bilo koji od navedenih prihoda, … u iznosu od 20% od osnovice'. 'Koji su bili korisnici' is the invalids: čl. 13 gives the allowance to them alone. -/
def childlessRule : Norm Claim Nat :=
  { source := law "čl. 21 st. 7"
    scope := fun s => (s.deceased = .killedVeteran ∨ (s.deceased = .warInvalid ∧ s.careAllowance = true ∧ 1 ≤ s.group ∧ s.group ≤ 4)) ∧
      s.age < 45 ∧ s.capable = true ∧ s.children = false
    deontic := .duty fun s c => c = if income s then 200 else 430 }

/-- Čl. 21a st. 2: 'Supruga umrlog ratnog vojnog invalida bez obzira na uzrok smrti, mlađa od 45 godina, ako nije u radnom odnosu može ostvariti pravo na porodičnu invalidninu u visini od 50% iznosa
invalidnine umrlog ratnog vojnog invalida.' Čl. 21b: at least one year in one household. 'Može ostvariti' is read as the right she claims, with one amount. -/
def wifeRule : Norm Claim Nat :=
  { source := law "čl. 21a st. 2"
    scope := fun s => s.deceased = .warInvalid ∧ (1 ≤ s.group ∧ s.group ≤ 10) ∧ s.wife = true ∧ s.age < 45 ∧ s.employed = false ∧ 1 ≤ s.years
    deontic := .duty fun s c => 2 * c = own s.group }

/-- The wife, 40, of an invalid of group II who used the care allowance: no children, able to work, no income, ten years in one household. -/
def wife : Claim :=
  { deceased := .warInvalid, group := 2, careAllowance := true, wife := true, age := 40, capable := true, children := false, employed := false, pension := false
    selfEmployed := false, years := 10 }

/-- In every claim both norms govern the amounts differ: 43 or 20 % against 50, 36,5, 27,5 or 21,5 % of the base. -/
theorem always_collide (s : Claim) (ha : childlessRule.scope s) (hb : wifeRule.scope s) : Collide childlessRule wifeRule s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  intro (c : Nat) ⟨h1, h2⟩
  have h1 : c = if income s then 200 else 430 := h1
  have h2 : 2 * c = own s.group := h2
  have hg : s.group = 1 ∨ s.group = 2 ∨ s.group = 3 ∨ s.group = 4 := by
    rcases ha.1 with h | h
    · exact Deceased.noConfusion (h.symm.trans hb.1)
    · have := h.2.2; omega
  rcases hg with h | h | h | h <;> rw [h] at h2 <;> simp only [own] at h2 <;> split at h1 <;> omega

/-- **BIH-2693.** Witness: `wife`. Čl. 21 st. 7 gives her 43 % of the base, čl. 21a st. 2 half of her husband's 73 %, so 36,5 %, both whatever the cause of death. The conditions cross: a husband, or
the wife of a killed veteran, is only under the first; the wife of an invalid without the care allowance only under the second. One act, no clause on priority. -/
theorem conflict : GenuineConflict childlessRule wifeRule :=
  genuine_of_one_act (s := wife) (always_collide wife (by simp [childlessRule, wife]) (by simp [wifeRule, wife])) rfl
    (t₁ := { wife with wife := false }) (t₂ := { wife with careAllowance := false })
    (by simp [childlessRule, wife]) (by simp [wifeRule, wife]) (by simp [wifeRule, wife]) (by simp [childlessRule, wife])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same with a pension of her own: 20 % against 36,5 %. -/
theorem collide_with_pension : Collide childlessRule wifeRule { wife with pension := true } :=
  always_collide _ (by simp [childlessRule, wife]) (by simp [wifeRule, wife])

/-! ## Controls -/

/-- St. 7 cut down to its words on deceased invalids, without the spouses of killed veterans. -/
def invalidsPart : Norm Claim Nat :=
  { childlessRule with scope := fun s => childlessRule.scope s ∧ s.deceased = .warInvalid }

/-- That part alone still crosses with čl. 21a st. 2, by husbands (and by wives who work), so the conflict does not depend on the killed veterans. -/
theorem conflict_invalids_part : GenuineConflict invalidsPart wifeRule :=
  genuine_of_one_act (s := wife)
    ⟨Norm.applies_of_no_exceptions rfl (by simp [invalidsPart, childlessRule, wife]), Norm.applies_of_no_exceptions rfl (by simp [wifeRule, wife]),
      (always_collide wife (by simp [childlessRule, wife]) (by simp [wifeRule, wife])).2.2⟩ rfl
    (t₁ := { wife with wife := false }) (t₂ := { wife with careAllowance := false })
    (by simp [invalidsPart, childlessRule, wife]) (by simp [wifeRule, wife]) (by simp [wifeRule, wife]) (by simp [invalidsPart, childlessRule, wife])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 7 compared only for the wives čl. 21a st. 2 speaks of. -/
def wivesPart : Norm Claim Nat :=
  { childlessRule with scope := fun s => childlessRule.scope s ∧ wifeRule.scope s }

/-- On that comparison st. 7 is the narrower rule and prevails: care allowance, no children, able to work. -/
theorem settled_if_compared_for_wives : Settled wivesPart wifeRule :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { wife with careAllowance := false }, by simp [wifeRule, wife], by simp [wivesPart, childlessRule, wife]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If 'može ostvariti' offers her a second benefit to choose beside that of čl. 21, which is then only owed if she does not choose it, nothing collides. -/
theorem no_conflict_if_choice :
    ¬ GenuineConflict { childlessRule with deontic := .duty fun s c => (c = if income s then 200 else 430) ∨ 2 * c = own s.group }
      { wifeRule with deontic := .permission fun s c => 2 * c = own s.group } :=
  not_genuine_of_no_clash fun _ ⟨_, h, hn⟩ => hn (Or.inr h)

end BihLaw.Findings.Bih2693
