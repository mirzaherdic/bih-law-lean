import BihLaw.Defeasible

/-!
# BIH-4369, cross-check (MH-3963)

A second formalization, written from the claim and the articles alone.

For the permanent allowance the canton counts all receipts for the protection of war invalids and civilian victims of war,
and leaves out disability benefits only where the damage of the body comes from work. The federal law leaves out every
benefit for damage of the body.
-/

namespace BihLaw.Findings.Bih4369CrossCheck

open BihLaw

def sbkAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
def sbkGazette : String :=
  "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
def fbihAct : String :=
  "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
def fbihGazette : String :=
  "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23"

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := sbkAct, gazette := sbkGazette, article }
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := fbihAct, gazette := fbihGazette, article }

/-- The receipts of a household member that the two articles name. -/
inductive Receipt where
  /-- 'lična invalidnina' of a war invalid or a civilian victim of war: paid by the percentage of damage of the body
  (SBK čl. 105, 107 item 1, 108; FBiH Zakon o zaštiti civilnih žrtava rata 60/23 čl. 18, 19). -/
  | personalBenefitWar
  /-- 'porodična invalidnina': paid to the family of who was killed, not for damage of the recipient's body. -/
  | familyBenefitWar
  /-- Allowance for the care of another person, under the rules on war invalids or civilian victims. -/
  | careAllowanceWar
  /-- Benefit for damage of the body from work (pension and disability insurance). -/
  | bodyDamageWork
  /-- Allowance for care on another basis. -/
  | careAllowanceOther
  | childAllowance
  | scholarship
  /-- Pay, pension, rent and the rest of SBK čl. 31 st. 1. -/
  | other
  deriving Repr, DecidableEq

/-- A receipt looked at when the income of a household is established for a claim. -/
structure Case where
  /-- FBiH čl. 27 st. 1, SBK čl. 30, 31: a claim for the permanent allowance (or for the care allowance, čl. 34). -/
  claimForAllowance : Bool
  /-- SBK čl. 165: claimed in the canton. -/
  inCanton : Bool
  /-- SBK čl. 31 st. 1, FBiH čl. 27 st. 3: the recipient is a member of the household. -/
  ofHouseholdMember : Bool
  receipt : Receipt
  deriving Repr, DecidableEq

inductive Treatment where
  | counted
  | leftOut
  deriving Repr, DecidableEq

/-- SBK čl. 31 st. 3: 'Prihodima u smislu stava 1. ovoga člana ne smatraju se prihodi ostvareni kao novčane naknade, odnosno
invalidnine za tjelesno oštećenje na osnovu rada, novčane naknade za pomoć i njegu drugog lica, dječiji doplatak te
učeničke i studentske stipendije.' 'Na osnovu rada' narrows the benefits for damage of the body to those from work. -/
def notIncome : Exception Case :=
  { source := sbk "čl. 31 st. 3"
    holds := fun s => s.receipt = .bodyDamageWork ∨ s.receipt = .careAllowanceWar ∨ s.receipt = .careAllowanceOther ∨
      s.receipt = .childAllowance ∨ s.receipt = .scholarship }

/-- SBK čl. 31 st. 1: 'Ukupne prihode domaćinstva čine prihodi koje članovi domaćinstva ostvaruju: … 7. na osnovu prihoda
ostvarenih za zaštitu vojnih invalida i porodica poginulih boraca te civilnih žrtava rata'; st. 4: 'uzimaju se ukupni prihodi
po stavu 1. ovoga člana tačaka od 1. do 11.' -/
def warReceiptsCounted : Norm Case Treatment :=
  { source := sbk "čl. 31 st. 1 tač. 7"
    scope := fun s => s.claimForAllowance = true ∧ s.inCanton = true ∧ s.ofHouseholdMember = true ∧
      (s.receipt = .personalBenefitWar ∨ s.receipt = .familyBenefitWar ∨ s.receipt = .careAllowanceWar)
    exceptions := [notIncome]
    deontic := .duty fun _ c => c = .counted }

/-- FBiH čl. 27 st. 3: 'Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir prihodi
ostvareni na ime novčane naknade, odnosno invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od strane
drugog lica, dodatka na djecu i stipendije učenika i studenata.' Damage of the body from any cause.

St. 1 leaves to the canton 'prihodi koji se uzimaju u obzir'; st. 3 speaks of that very determination ('u smislu stava 1.')
and limits it, so the federal norm does not yield. -/
def bodyDamageLeftOut : Norm Case Treatment :=
  { source := fbih "čl. 27 st. 3, 1"
    scope := fun s => s.claimForAllowance = true ∧ s.ofHouseholdMember = true ∧
      (s.receipt = .personalBenefitWar ∨ s.receipt = .bodyDamageWork ∨ s.receipt = .careAllowanceWar ∨
        s.receipt = .careAllowanceOther ∨ s.receipt = .childAllowance ∨ s.receipt = .scholarship)
    deontic := .duty fun _ c => c = .leftOut }

def victimsBenefit : Case :=
  { claimForAllowance := true, inCanton := true, ofHouseholdMember := true, receipt := .personalBenefitWar }

/-- The witness: in a household in Travnik that claims the permanent allowance, one member is a civilian victim of war and
receives the personal disability benefit for 100% damage of the body. The canton counts it (item 7; the benefit is not from
work, so st. 3 does not save it), the federal law forbids counting it. -/
theorem conflict : GenuineConflict warReceiptsCounted bodyDamageLeftOut := by
  refine ⟨victimsBenefit, ⟨⟨?_, ?_⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [warReceiptsCounted, bodyDamageLeftOut, sbk, fbih]) (fun h => h) (fun h => h)⟩
  · simp [warReceiptsCounted, victimsBenefit]
  · intro e he
    simp [warReceiptsCounted] at he
    subst he
    simp [notIncome, victimsBenefit]
  · exact Norm.applies_of_no_exceptions rfl (by simp [bodyDamageLeftOut, victimsBenefit])
  · rintro c ⟨h1, h2⟩
    have h1' : c = .counted := h1
    have h2' : c = .leftOut := h2
    rw [h1'] at h2'
    cases h2'

/-- The collision is exactly the personal benefit for damage of the body: the care allowance is left out by both laws, and
the family benefit is none for damage of the recipient's body. -/
theorem collides_only_on_personal_benefit (s : Case) (h : Collide warReceiptsCounted bodyDamageLeftOut s) :
    s.receipt = .personalBenefitWar := by
  obtain ⟨⟨hs, he⟩, hf, _⟩ := h
  have hx := he notIncome (by simp [warReceiptsCounted])
  have hw := hs.2.2.2
  have hb := hf.1.2.2
  cases hr : s.receipt <;> simp_all [notIncome]

/-- Control, the reading not taken: if 'na osnovu rada' in čl. 31 st. 3 did not narrow the benefits for damage of the body,
the exception would cover the personal benefit and nothing would collide. -/
theorem no_conflict_if_exception_covers_every_benefit :
    ¬ GenuineConflict
      { warReceiptsCounted with
        exceptions := [notIncome, { source := sbk "čl. 31 st. 3", holds := fun s => s.receipt = .personalBenefitWar }] }
      bodyDamageLeftOut := by
  rintro ⟨s, ⟨⟨hs, he⟩, hf, _⟩, _⟩
  have h1 := he notIncome (by simp)
  have h2 := he { source := sbk "čl. 31 st. 3", holds := fun s => s.receipt = .personalBenefitWar } (by simp)
  have hw := hs.2.2.2
  have hb := hf.1.2.2
  cases hr : s.receipt <;> simp_all [notIncome]

end BihLaw.Findings.Bih4369CrossCheck
