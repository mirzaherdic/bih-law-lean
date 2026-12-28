import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2793: fines for a legal person from 100 KM (ZDK Zakon o javnom redu i miru čl. 8 st. 2, čl. 9) vs no fine for a legal person below 500 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-2003, decided as BIH-1776 (MH-1285). This module also holds what BIH-2794 (TK) shares: the situation type, the federal floor
and the general theorem.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left these articles alone).
* čl. 22 st. 4: 'Novčana kazna … ne može se propisati u iznosu nižem od … za pravno lice u iznosu nižem od 500,00 KM …'
* čl. 19: with mitigating circumstances the penalty may go under the least one laid down for the offence, 'ali ne ispod najmanje zakonske mjere te
  vrste kazne'.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' St. 4: provisions on the
  amount of fines are to be aligned within six months.

Čl. 22 st. 4 is worded for the legislator but meets the power to fine: čl. 113 st. 2 tells whoever applies the laws to apply the ZP, and čl. 19
keeps even a mitigated fine at the least statutory amount (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
The reading not taken: `conflict_with_mitigation_floor`, `no_conflict_if_no_floor_for_court`.

**The cantonal law**: Zakon o javnom redu i miru, Službene novine Zeničko-dobojskog kantona 12/16 (consolidated text), 6/17, 10/21.
* čl. 8 st. 1: a company or another legal person (and others) are 'dužni … preduzimati mjere za održavanje javnog reda i mira u njihovim poslovnim
  prostorijama kada je to moguće bez opasnosti za sebe ili drugog i slučajeve narušavanja javnog reda i mira odmah prijaviti policijskoj upravi ili
  službeniku policije.'
* čl. 8 st. 2: 'Privredno društvo ili drugo pravno lice koje ne postupi po odredbama prethodnog stava kaznit će se za prekršaj novčanom kaznom od
  100 do 4.000 KM.'
* čl. 9: 'Za prekršaj iz člana 3. tačka 23. ovog zakona pravno lice kaznit će se novčanom kaznom od 100 do 3.000 KM …' Item 23: 'ko priredi
  vatromet ili sličnu priredbu bez propisane najave ili mimo zabrane nadležnog organa ili ko ne preduzme mjere obezbjeđenja …'

Modelling choices.
* Conduct: the amount of the fine, where one is imposed by the court or by a misdemeanour order. An order may impose only the minimum of a range
  (ZP čl. 54 st. 2): 100 KM for these offences.
* Čl. 8 st. 1 has two duties; the words 'kada je to moguće bez opasnosti' are read with the first. The witness breaks the second only, so it does not
  depend on whether measures were possible.
* The day the cantonal amounts were written is not given (`enacted` 0): the base text is a consolidated one, and dates play no part across legal orders.

**Priority.** Two legal orders: neither the later nor the special law prevails, and no cantonal clause yields. ZP čl. 113 st. 2 is written as
`overrides`, which has effect only within one order; a cantonal law outside the limits stays a finding.
-/

namespace BihLaw.Findings.Bih2793

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- An offender on whom a fine is imposed. -/
structure Case where
  /-- 'pravno lice'. -/
  legalPerson : Bool
  /-- Public order was disturbed in the offender's own business premises. -/
  disturbedOnPremises : Bool
  /-- Measures to keep order were possible without danger to oneself or another. -/
  measuresPossible : Bool
  measuresTaken : Bool
  /-- The disturbance was reported to the police at once. -/
  reported : Bool
  /-- The item of čl. 3 (st. 1) of the canton's law the offender committed; 0 for none. -/
  item : Nat
  /-- No graver consequences and mitigating circumstances (ZP čl. 19). -/
  mitigated : Bool
  deriving Repr

/-- The duty to keep order on the premises and report disturbances is broken (ZDK čl. 8 st. 1; TK čl. 9 st. 1 in the same words). -/
def PremisesBreach (c : Case) : Prop :=
  c.disturbedOnPremises = true ∧ ((c.measuresPossible = true ∧ c.measuresTaken = false) ∨ c.reported = false)

/-! ## The federal floor -/

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 22 st. 4 with čl. 19 and čl. 113 st. 2 (quoted above). Condition: a legal person. Compliant: a fine of at least 500 KM. -/
def floor : Norm Case Fine :=
  { source := federalSource "čl. 22 st. 4"
    enacted := 20140814
    scope := fun c => c.legalPerson = true
    overrides := clause
    deontic := .duty fun _ f => km 500 ≤ f }

/-- ZP čl. 19 alone, which addresses the court: a mitigated fine is not under the least statutory one, for a legal person 500 KM. -/
def mitigationFloor : Norm Case Fine :=
  { floor with
    source := federalSource "čl. 19"
    scope := fun c => c.legalPerson = true ∧ c.mitigated = true }

/-- The floor if neither čl. 22 st. 4 nor čl. 19 with it bound whoever imposes the fine (`reaches` false). -/
def floorIf (reaches : Bool) : Norm Case Fine :=
  { floor with scope := fun c => c.legalPerson = true ∧ reaches = true }

theorem no_conflict_if_no_floor_for_court (n : Norm Case Fine) : ¬ GenuineConflict n (floorIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-! ## The shape of a cantonal range -/

/-- 'pravno lice kaznit će se novčanom kaznom od `lo` do `hi` KM' for the offence `offence`. Conditions: a legal person, that offence. Allowed: any
amount of the range (ZP čl. 22 st. 3 leaves the choice in a range to the court). -/
def fineRange (src : Source) (offence : Case → Prop) (lo hi : Nat) : Norm Case Fine :=
  { source := src
    scope := fun c => c.legalPerson = true ∧ offence c
    deontic := .permission fun _ f => km lo ≤ f ∧ f ≤ km hi }

theorem km_le {a b : Nat} (h : a ≤ b) : km a ≤ km b := by
  show a * 100 + 0 ≤ b * 100 + 0
  omega

theorem km_not_le {a b : Nat} (h : b < a) : ¬ km a ≤ km b := by
  show ¬ (a * 100 + 0 ≤ b * 100 + 0)
  omega

/-- A cantonal range that begins under 500 KM is in genuine conflict with a federal floor of 500 KM that applies to the case. -/
theorem genuine_of_minimum {src : Source} {offence : Case → Prop} {lo hi : Nat} (canton : String)
    (hj : src.jurisdiction = .canton canton) (c : Case) (hl : c.legalPerson = true) (ho : offence c) (hr : lo ≤ hi) (hlo : lo < 500) :
    GenuineConflict (fineRange src offence lo hi) floor :=
  ⟨c, ⟨Norm.applies_of_no_exceptions rfl ⟨hl, ho⟩, Norm.applies_of_no_exceptions rfl hl, km lo,
      ⟨km_le (Nat.le_refl lo), km_le hr⟩, km_not_le hlo⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-- The same against čl. 19 alone, for a mitigated case. -/
theorem genuine_of_minimum_mitigated {src : Source} {offence : Case → Prop} {lo hi : Nat} (canton : String)
    (hj : src.jurisdiction = .canton canton) (c : Case) (hl : c.legalPerson = true) (hm : c.mitigated = true) (ho : offence c)
    (hr : lo ≤ hi) (hlo : lo < 500) :
    GenuineConflict (fineRange src offence lo hi) mitigationFloor :=
  ⟨c, ⟨Norm.applies_of_no_exceptions rfl ⟨hl, ho⟩, Norm.applies_of_no_exceptions rfl ⟨hl, hm⟩, km lo,
      ⟨km_le (Nat.le_refl lo), km_le hr⟩, km_not_le hlo⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-- A company, a legal person, does not report a fight in its café to the police. -/
def cafeCompany : Case :=
  { legalPerson := true, disturbedOnPremises := true, measuresPossible := false, measuresTaken := false, reported := false,
    item := 0, mitigated := false }

/-- A legal person that committed an item of čl. 3. -/
def itemCompany (n : Nat) : Case :=
  { legalPerson := true, disturbedOnPremises := false, measuresPossible := false, measuresTaken := false, reported := false,
    item := n, mitigated := false }

/-! ## Zeničko-dobojski kanton -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/16 – prečišćeni tekst, 6/17, 10/21", article := article }

/-- ZDK čl. 8 st. 2 (quoted above). Conditions: a legal person that broke a duty of st. 1. Allowed: 100 to 4.000 KM. -/
def cl8 : Norm Case Fine := fineRange (cantonalSource "čl. 8 st. 2") PremisesBreach 100 4000

/-- ZDK čl. 9 (quoted above). Conditions: a legal person, the offence of čl. 3 item 23. Allowed: 100 to 3.000 KM. -/
def cl9 : Norm Case Fine := fineRange (cantonalSource "čl. 9") (fun c => c.item = 23) 100 3000

/-- The witness in words: a company does not report a fight in its café and is fined 100 KM. ZDK čl. 8 st. 2 allows that amount; under ZP čl. 22
st. 4 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl8 floor :=
  genuine_of_minimum "Zeničko-dobojski" rfl cafeCompany rfl ⟨rfl, Or.inr rfl⟩ (by decide) (by decide)

/-- The same for čl. 9: a company stages fireworks without reporting them and is fined 100 KM. -/
theorem conflict_9 : GenuineConflict cl9 floor :=
  genuine_of_minimum "Zeničko-dobojski" rfl (itemCompany 23) rfl rfl (by decide) (by decide)

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict cl8 mitigationFloor :=
  genuine_of_minimum_mitigated "Zeničko-dobojski" rfl { cafeCompany with mitigated := true } rfl rfl ⟨rfl, Or.inr rfl⟩ (by decide) (by decide)

/-- A fine of 500 KM honours both laws: the conflict is about the amounts below. -/
theorem shared_amount : (km 100 ≤ km 500 ∧ km 500 ≤ km 4000) ∧ km 500 ≤ km 500 :=
  ⟨⟨km_le (by decide), km_le (by decide)⟩, km_le (by decide)⟩

end BihLaw.Findings.Bih2793
