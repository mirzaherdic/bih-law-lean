import BihLaw.Defeasible

/-!
# BIH-4346: the supplement for a war honour and the subsistence allowance in Hercegovačko-neretvanski kanton

Formalized in MH-3750.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (HL; 70/05 to 6/26; paragraphs by position):
* čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti, … kao ni na ostala prava koja lica iz
  člana 2. ovog Zakona ostvaruju po drugim propisima.'

Hercegovačko-neretvanski kanton, Zakon o dopunskim pravima branilaca i članova njihovih porodica (Z; 6/18 to 11/23):
* čl. 39c st. 1 b): the allowance ends 'ostvarivanjem prava na mjesečnu naknadu po federalnim, kantonalnim i općinskim propisima, …, ukoliko po navedenom demobilisani branilac ostvaruje mjesečne
  prihode u iznosu većem od 50% minimalne penzije isplaćene u Federaciji BiH za mjesec decembar prethodne kalendarske godine';
* čl. 39a st. 1: it is given to a demobilised veteran of 53 to 57, 12 months in the forces, unemployed for 12 months, resident, 'd. da ostvaruje mjesečne prihode u iznosu manjem od 50% minimalne
  mirovine …'. No receipt is left out of the income.

**Readings taken.**
* 'Ne utječe': the other right is had or not had as it would be without the supplement, as in BIH-4406. If the supplement were only no bar as such, which an income test may count, nothing
  collides (`no_collision_if_only_no_bar`). No words decide.
* The supplement ('dodatak') is a 'mjesečna naknada' of čl. 39c. HL keeps the two words apart (čl. 5 st. 1); if the cantonal law did too, the end of the allowance would not collide
  (`no_collision_if_supplement_is_no_naknada`). The entry does not turn on this, since čl. 39a d counts every monthly income (`conflict_on_entry`).
* The federal law on demobilised veterans (54/19) čl. 20 has the cantons lay down 'uslove, način i postupak' of this allowance for those its čl. 19 leaves out. It does not name the supplement. If it let the
  canton count it whatever HL says, the pair would be settled for the canton (`settled_if_conditions_are_cantonal`).

BIH-2819, the same words against the federal law on demobilised veterans, was settled for the later law; that is a rule within one legal order and does not reach this pair.

**Amount.** The lowest pension is not in the corpus; the collision is proved for every limit (`collides_whatever_the_limit`).
-/

namespace BihLaw.Findings.Bih4346

open BihLaw

/-- A demobilised veteran who has the allowance or claims it. Amounts per month, in fening. -/
structure Case where
  /-- a holder of a war honour (HL čl. 2) who has been granted the supplement -/
  holder : Bool
  /-- every condition of Z čl. 39a st. 1 but item d, and no other ground of čl. 39c st. 1 (death, work, a pension) -/
  otherConditions : Bool
  /-- the allowance has been granted; otherwise it is claimed -/
  hasAllowance : Bool
  supplement : Nat
  /-- all other monthly income, of the kinds čl. 39c st. 1 b names -/
  otherIncome : Nat
  /-- half of the lowest pension -/
  limit : Nat
  deriving Repr

inductive Decision where
  /-- the allowance is granted, or goes on -/
  | allowance
  /-- it is refused, or ended -/
  | noAllowance
  deriving DecidableEq, Repr

def fedSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article }

/-- What an income calls for: the allowance goes on up to the limit (čl. 39c, 'većem od') and is granted only under it (čl. 39a d, 'manjem od'). -/
def byIncome (s : Case) (income : Nat) : Decision :=
  if income < s.limit ∨ (s.hasAllowance = true ∧ income = s.limit) then .allowance else .noAllowance

inductive Effect where
  /-- the other right is as it would be without the supplement -/
  | none
  /-- the supplement is no bar as such; an income test may count it -/
  | noBar
  deriving DecidableEq, Repr

/-- HL čl. 11 st. 2 (quoted above), for this allowance. Conditions encoded: a holder with the supplement who meets the other conditions. Compliant: the decision is the one without it. -/
def noEffect (e : Effect) : Norm Case Decision :=
  { source := fedSrc
    scope := fun s => s.holder = true ∧ s.otherConditions = true
    deontic := .duty fun s d =>
      match e with
      | .none => d = byIncome s s.otherIncome
      | .noBar => d = byIncome s s.otherIncome ∨ d = byIncome s (s.otherIncome + s.supplement) }

/-- Z čl. 39c st. 1 b (quoted above). Conditions encoded: the allowance has been granted, and the income with the supplement is over the limit. Compliant: the allowance is ended (st. 3). -/
def allowanceEnds : Norm Case Decision :=
  { source := cantonSrc "čl. 39c st. 1 tač. b"
    scope := fun s => s.hasAllowance = true ∧ s.otherConditions = true ∧ s.limit < s.otherIncome + s.supplement
    deontic := .duty fun _ d => d = .noAllowance }

/-- Z čl. 39a st. 1 d (quoted above). Conditions encoded: the allowance is claimed and the other conditions are met. Compliant: granted only if the whole income is under the limit. -/
def entryTest : Norm Case Decision :=
  { source := cantonSrc "čl. 39a st. 1"
    scope := fun s => s.hasAllowance = false ∧ s.otherConditions = true
    deontic := .duty fun s d => d = byIncome s (s.otherIncome + s.supplement) }

/-- A holder of 54 who has the allowance, 365 KM of supplement (50 % of 730 KM, HL čl. 5) and another income equal to the limit. -/
def atLimit (l : Nat) : Case :=
  { holder := true, otherConditions := true, hasAllowance := true, supplement := 36500, otherIncome := l, limit := l }

/-- The end of the allowance collides for every holder whom only the supplement takes over the limit. -/
theorem collide_of (s : Case) (h₁ : s.holder = true) (h₂ : s.otherConditions = true) (h₃ : s.hasAllowance = true)
    (h₄ : s.otherIncome ≤ s.limit) (h₅ : s.limit < s.otherIncome + s.supplement) : Collide (noEffect .none) allowanceEnds s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h₁, h₂⟩, Norm.applies_of_no_exceptions rfl ⟨h₃, h₂, h₅⟩, ?_⟩
  intro d ⟨a, b⟩
  have a' : d = byIncome s s.otherIncome := a
  have b' : d = .noAllowance := b
  have hk : s.otherIncome < s.limit ∨ (s.hasAllowance = true ∧ s.otherIncome = s.limit) := by
    rcases Nat.lt_or_eq_of_le h₄ with h | h
    · exact Or.inl h
    · exact Or.inr ⟨h₃, h⟩
  rw [a'] at b'
  simp [byIncome, hk] at b'

theorem collides_whatever_the_limit (l : Nat) : Collide (noEffect .none) allowanceEnds (atLimit l) :=
  collide_of _ rfl rfl rfl (Nat.le_refl l) (by show l < l + 36500; omega)

/-- An unemployed holder of 54 with the allowance, 100 KM of other income and a limit of 300 KM (figures for the example), who is then granted the supplement of 365 KM. -/
def witness : Case :=
  { holder := true, otherConditions := true, hasAllowance := true, supplement := 36500, otherIncome := 10000, limit := 30000 }

/-- The witness in words: the supplement takes the income from 100 KM to 465 KM, over the limit, so the cantonal law ends the allowance; without the supplement it would go on, and the federal law says that the
supplement does not affect it. -/
theorem conflict : GenuineConflict (noEffect .none) allowanceEnds :=
  ⟨witness, collide_of _ rfl rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same person claiming the allowance with the supplement already granted: čl. 39a st. 1 d refuses it. -/
theorem conflict_on_entry : GenuineConflict (noEffect .none) entryTest := by
  refine ⟨{ witness with hasAllowance := false }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro d ⟨a, b⟩
  have a' : d = .allowance := a
  have b' : d = .noAllowance := b
  rw [a'] at b'
  cases b'

/-! ## Controls -/

/-- The reading not taken: the supplement is only no bar as such. -/
theorem no_collision_if_only_no_bar (s : Case) : ¬ Collide (noEffect .noBar) allowanceEnds s := by
  intro h
  have hs := h.2.1.1.2.2
  have hn : ¬ (s.otherIncome + s.supplement < s.limit ∨ (s.hasAllowance = true ∧ s.otherIncome + s.supplement = s.limit)) := by omega
  exact h.2.2 .noAllowance ⟨Or.inr (by simp [byIncome, hn]), rfl⟩

theorem no_collision_on_entry_if_only_no_bar (s : Case) : ¬ Collide (noEffect .noBar) entryTest s :=
  fun h => h.2.2 _ ⟨Or.inr rfl, rfl⟩

/-- The reading not taken: a 'dodatak' is no 'naknada', so čl. 39c st. 1 b leaves the supplement out. -/
def endsWithoutSupplement : Norm Case Decision :=
  { allowanceEnds with scope := fun s => s.hasAllowance = true ∧ s.otherConditions = true ∧ s.limit < s.otherIncome }

theorem no_collision_if_supplement_is_no_naknada (s : Case) : ¬ Collide (noEffect .none) endsWithoutSupplement s := by
  intro h
  have hs := h.2.1.1.2.2
  have hn : ¬ (s.otherIncome < s.limit ∨ (s.hasAllowance = true ∧ s.otherIncome = s.limit)) := by omega
  exact h.2.2 .noAllowance ⟨by simp [noEffect, byIncome, hn], rfl⟩

/-- The reading not taken: HL gives way to the conditions the canton lays down under 54/19 čl. 20. -/
theorem settled_if_conditions_are_cantonal :
    Settled allowanceEnds { noEffect .none with yields := fun src => src = cantonSrc "čl. 39c st. 1 tač. b" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4346
