import BihLaw.Patterns.Numeric

/-!
# BIH-2692: widow of a war invalid of groups II to IV who had the care allowance and died of an unrelated cause: 43 % of the base (čl. 21 st. 4 with st. 1) vs 50 % of his own benefit (čl. 21a st. 1)

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26, consolidated by the project). Proved in MH-3076.

Conduct: the monthly family benefit the municipal body fixes, in thousandths of the base of čl. 12 st. 2. The situation is a claim by the only member of the family who uses the
benefit, so čl. 21 st. 1 tač. 1 gives the amount (st. 2 gives the same 43 % where there were no children). Left out for both norms alike: the exclusions of čl. 36, the end of the
right by a new marriage (čl. 37), and parents, whom st. 4 covers too (through čl. 20 and 22) and čl. 21a does not, which only makes st. 4 wider.
-/

namespace BihLaw.Findings.Bih2692

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

inductive Kin where
  | widow
  | widower
  | child
  deriving DecidableEq, Repr

structure Claim where
  /-- group of disability of the deceased, 1 to 10 (čl. 10) -/
  group : Nat
  /-- he used the allowance for care and help of another person (čl. 13) -/
  careAllowance : Bool
  /-- his death followed from the wound, injury or illness for which he had the personal benefit -/
  deathFromDisability : Bool
  kin : Kin
  age : Nat
  /-- declared permanently incapable of earning (a spouse), or incapable of earning (a child) -/
  incapable : Bool
  /-- age at which a child became incapable -/
  onset : Nat
  /-- the children's right has ended (čl. 20 st. 1 tač. 1) -/
  childrensRightEnded : Bool
  /-- in regular schooling -/
  schooling : Bool
  /-- a spouse with children by the deceased (čl. 21 st. 6) -/
  commonChildren : Bool
  /-- lived in one household with him until his death (čl. 18) -/
  household : Bool
  /-- years of that household -/
  years : Nat
  employed : Bool
  deriving Repr

/-- Čl. 12 st. 3: the personal benefit by group, in thousandths of the base. -/
def own : Nat → Nat
  | 1 => 1000 | 2 => 730 | 3 => 550 | 4 => 430 | 5 => 320 | 6 => 180 | 7 => 130 | 8 => 70 | 9 => 60 | 10 => 50
  | _ => 0

/-- Čl. 20 st. 1 tač. 1: 'udovica kada navrši 45 godina života ili udovac kada navrši 60 godina života, kao i prije …, ako ih nadležna ljekarska komisija proglasi trajno nesposobnim za
privređivanje, ili ako je djeci prestalo pravo'; tač. 2: children to 15, in schooling to 25, incapable since before 35 while it lasts. -/
def meets20 (s : Claim) : Prop :=
  match s.kin with
  | .widow => 45 ≤ s.age ∨ s.incapable = true ∨ s.childrensRightEnded = true
  | .widower => 60 ≤ s.age ∨ s.incapable = true ∨ s.childrensRightEnded = true
  | .child => s.age < 15 ∨ (s.schooling = true ∧ s.age < 25) ∨ (s.incapable = true ∧ s.onset < 35)

/-- Čl. 21 st. 4: 'Poslije smrti ratnog vojnog invalida od I do IV grupe koji je bio korisnik dodatka za njegu i pomoć od drugog lica, članovi porodice sa kojima je do njegove smrti živio u
zajedničkom domaćinstvu tri godine prije njegove smrti, imaju pravo na porodičnu invalidninu na način i pod uvjetima utvrđenim u čl. 17., 20., 21. i 22. ovog Zakona.' The three years do not
bind children and spouses with common children (st. 6, which still names st. 5 and 6 for what are st. 4 and 5 since 90/17). No condition on the cause of death or on employment.
Amount: st. 1 tač. 1, 'za jednog člana porodice u visini 43 % od osnovice'. -/
def careRule : Norm Claim Nat :=
  { source := law "čl. 21 st. 4"
    scope := fun s => (1 ≤ s.group ∧ s.group ≤ 4) ∧ s.careAllowance = true ∧ meets20 s ∧ s.household = true ∧
      (3 ≤ s.years ∨ s.kin = .child ∨ s.commonChildren = true)
    deontic := .duty fun _ c => c = 430 }

/-- Čl. 21a st. 1: 'Nakon smrti ratnog vojnog invalida II-VII grupe čija smrt nije posljedica ranjavanja, povrede ili oboljenja, po kom osnovu je ostvario pravo na ličnu invalidninu, kao i nakon
smrti ratnog vojnog invalida VIII-X grupe članovi njegove porodice iz člana 20. stav (1) tač. 1. i 2. ovog zakona koji nisu u radnom odnosu, a koji su živjeli u zajedničkom domaćinstvu, imaju
pravo na porodičnu invalidninu u visini od 50% iznosa njegove ratne vojne invalidnine.' Čl. 21b: a wife after at least one year of the household, children whatever its length.
Nothing is said about the care allowance. -/
def halfRule : Norm Claim Nat :=
  { source := law "čl. 21a st. 1"
    scope := fun s => ((2 ≤ s.group ∧ s.group ≤ 7 ∧ s.deathFromDisability = false) ∨ (8 ≤ s.group ∧ s.group ≤ 10)) ∧
      meets20 s ∧ s.employed = false ∧ s.household = true ∧ (s.kin = .widow → 1 ≤ s.years)
    deontic := .duty fun s c => 2 * c = own s.group }

/-- An invalid of group II who used the care allowance dies in a traffic accident. His widow is 50, has no job and lived with him for thirty years. -/
def widow : Claim :=
  { group := 2, careAllowance := true, deathFromDisability := false, kin := .widow, age := 50, incapable := false, onset := 0, childrensRightEnded := false
    schooling := false, commonChildren := false, household := true, years := 30, employed := false }

theorem widow_care : careRule.scope widow := by simp [careRule, widow, meets20]

theorem widow_half : halfRule.scope widow := by simp [halfRule, widow, meets20]

/-- In every claim both norms govern (groups II to IV) the amounts differ: 43 % against 36,5 %, 27,5 % or 21,5 % of the base. -/
theorem always_collide (s : Claim) (ha : careRule.scope s) (hb : halfRule.scope s) : Collide careRule halfRule s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  intro (c : Nat) ⟨h1, h2⟩
  have h1 : c = 430 := h1
  have h2 : 2 * c = own s.group := h2
  have hg : s.group = 2 ∨ s.group = 3 ∨ s.group = 4 := by
    have h3 := ha.1
    have h4 := hb.1
    omega
  rcases hg with h | h | h <;> rw [h] at h2 <;> simp only [own] at h2 <;> omega

/-- **BIH-2692.** Witness: `widow`. She is over 45, so she is a person of čl. 20 st. 1 tač. 1 for both rules. Her husband was of group II and used the care allowance, which is all čl. 21 st. 4
asks of him: 43 % of the base. His death was not due to his disability and she has no job, which is what čl. 21a st. 1 asks: half of his 73 %, so 36,5 %. The conditions cross: the widow of an
invalid of group I is only under the first, the widow of one without the allowance only under the second. One act, no clause on priority. -/
theorem conflict : GenuineConflict careRule halfRule :=
  genuine_of_one_act (always_collide widow widow_care widow_half) rfl
    (t₁ := { widow with group := 1 }) (t₂ := { widow with careAllowance := false })
    (by simp [careRule, widow, meets20]) (by simp [halfRule, widow]) (by simp [halfRule, widow, meets20]) (by simp [careRule, widow])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the readings the text does not state -/

/-- Čl. 21a st. 1 read as leaving out the families čl. 21 st. 4 already provides for. -/
def halfRuleForTheRest : Norm Claim Nat :=
  { halfRule with exceptions := [⟨law "čl. 21 st. 4", careRule.scope⟩] }

/-- On that reading nothing collides. -/
theorem no_conflict_if_care_rule_is_exception : ¬ GenuineConflict careRule halfRuleForTheRest :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h.1.1.1⟩) h

/-- Without the exception čl. 21 st. 4 still has a use for groups II to IV after an unrelated death: a widow who works. She would get 43 %, and the one without a job 36,5 %. -/
theorem care_rule_keeps_a_use :
    careRule.scope { widow with employed := true } ∧ ¬ halfRule.scope { widow with employed := true } := by
  constructor <;> simp [careRule, halfRule, widow, meets20]

/-- If each paragraph only offers its amount and the family may choose, nothing collides. -/
theorem no_conflict_if_choice :
    ¬ GenuineConflict { careRule with deontic := .permission fun _ c => c = 430 } { halfRule with deontic := .permission fun s c => 2 * c = own s.group } :=
  not_genuine_of_no_clash fun _ h => h

end BihLaw.Findings.Bih2692
