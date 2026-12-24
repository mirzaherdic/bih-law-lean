import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1776: fines for a kindergarten, a legal person, from 200 and 100 KM (HNK Zakon o predškolskom odgoju čl. 72–77, st. 1) vs no fine for a legal person below 500 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-1285. This module also holds what its twin BIH-1777 (BPK) shares: the situation type, the federal floor, the shape of the
cantonal range and the general theorems.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed čl. 18, 56,
75 and 97 only).
* čl. 22 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovornu osobu u pravnom licu u iznosu nižem od
  50,00 KM, za pravno lice u iznosu nižem od 500,00 KM, a za osobu koja obavlja samostalnu poslovnu djelatnost - obrt u iznosu nižem od 100,00 KM.'
* čl. 22 st. 3: 'Kada zakon određuje raspon u visini novčane kazne za određeni prekršaj sud će odrediti visinu kazne uzimajući u obzir sve
  olakšavajuće i otežavajuće okolnosti …'
* čl. 19: with no graver consequences and mitigating circumstances the penalty 'može se ublažiti tako što će se izreći kazna ispod najmanje mjere
  kazne propisane za taj prekršaj, ali ne ispod najmanje zakonske mjere te vrste kazne.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' St. 4: provisions on the
  amount of fines are to be aligned within six months of its entry into force (until February 2015).

**Does čl. 22 st. 4, worded for the legislator ('ne može se propisati'), meet the court's power to fine? Yes.**
* Čl. 113 st. 2 tells whoever applies the laws to apply the ZP where another law is contrary to it. A range that begins under 500 KM is contrary
  to čl. 22 st. 4, so its part under 500 KM is not to be applied.
* Čl. 19 speaks to the court itself: even with mitigating circumstances it may not go under 'najmanje zakonske mjere te vrste kazne'. The least
  measure the law sets for a fine is that of čl. 22 st. 4. It would make no sense if the court could go lower without mitigating
  circumstances than with them.
If čl. 22 st. 4 is taken to bind the legislator only, the court is still bound by čl. 19 in the mitigated case, and the cantonal range collides
with that (`conflict_with_mitigation_floor`). Only if čl. 19 is also read without čl. 22 st. 4 is there no collision (`no_conflict_if_no_floor_for_court`).

**The cantonal law.** Zakon o predškolskom odgoju, Narodne novine Hercegovačko-neretvanske županije 5/00, in force 15. 8. 2000; read as in force, no
later act being found (`corpus/`, MH-780; the gazette's issues of 2025 and 2026 were not checked). St. 1 of each article fines the
'dječji vrtić':
* čl. 72 (begins work before the approval): 'od 200 do 2.000 KM'; čl. 73 (works against the principles and conditions): 'od 200 do 1.000 KM'; čl. 74
  (unlawful employment): 'od 200 do 800 KM'; čl. 75 (Statute not submitted for consent), čl. 76 ('ne učini dostupnim javnosti Statut i Pravilnik'),
  čl. 77 (no timely and true information of the public): 'od 100 do 500 KM'.
* čl. 11 st. 3: 'Upisom u registre iz stavka 1. ovog članka dječji vrtić stječe pravnu i poslovnu sposobnost.' St. 1 names the register of
  institutions kept by the court. Čl. 72 is also met before that entry; the witness is a registered kindergarten.

Modelling choices.
* Conduct: the amount of the fine, where one is imposed (by the court, or by an authorised body's order, čl. 16 st. 2). A reprimand or a
  suspended sentence is no fine and outside the question.
* The cantonal norm is a permission: within its range the court fixes the amount (čl. 22 st. 3), so it may choose any of it. A fine of 500 KM
  honours both laws (`shared_amount`); the finding is about the amounts below.

**Priority.** Two legal orders: neither the later nor the special law prevails, and no cantonal clause yields. ZP čl. 113 st. 2 is written as
`overrides`, which has effect only within one order; `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law") keeps a cantonal law
outside the limits as a finding.
-/

namespace BihLaw.Findings.Bih1776

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- An offender on whom a fine is imposed. -/
structure Case where
  /-- 'pravno lice' (ZP čl. 22 st. 4). -/
  legalPerson : Bool
  /-- The preschool institution ('dječji vrtić', 'predškolska ustanova'), not the responsible person in it. -/
  preschool : Bool
  /-- The article of the canton's law whose st. 1 lays the offence down. -/
  article : Nat
  /-- No graver consequences and mitigating circumstances (ZP čl. 19). -/
  mitigated : Bool
  deriving Repr

/-! ## The federal floor -/

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 4" }

/-- ZP čl. 22 st. 4 with čl. 113 st. 2 and čl. 19 (quoted above). Condition: the offender is a legal person. Compliant: a fine of at least 500 KM.
It overrides contrary laws in the Federation (čl. 113 st. 2). -/
def floor : Norm Case Fine :=
  { source := federalSource
    enacted := 20140814
    scope := fun c => c.legalPerson = true
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧
      src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => km 500 ≤ f }

/-! ## The shape of the cantonal range -/

/-- 'kaznit će se za prekršaj novčanom kaznom od `lo` do `hi` KM'. Conditions: an offender of the class `who`, the offence of st. 1 of article `art`.
Allowed: any amount of the range. -/
def fineRange (src : Source) (inForce : Nat) (who : Case → Prop) (art lo hi : Nat) : Norm Case Fine :=
  { source := src
    enacted := inForce
    scope := fun c => who c ∧ c.article = art
    deontic := .permission fun _ f => km lo ≤ f ∧ f ≤ km hi }

theorem km_le {a b : Nat} (h : a ≤ b) : km a ≤ km b := by
  show a * 100 + 0 ≤ b * 100 + 0
  omega

theorem km_not_le {a b : Nat} (h : b < a) : ¬ km a ≤ km b := by
  show ¬ (a * 100 + 0 ≤ b * 100 + 0)
  omega

/-- A cantonal range that allows an amount `x` under 500 KM for a legal person is in genuine conflict with the federal floor. -/
theorem genuine_of_canton {src : Source} {inForce : Nat} {who : Case → Prop} {art lo hi : Nat} (canton : String)
    (hj : src.jurisdiction = .canton canton) (c : Case) (hw : who c) (ha : c.article = art) (hl : c.legalPerson = true)
    (x : Nat) (hlo : lo ≤ x) (hhi : x ≤ hi) (hx : x < 500) :
    GenuineConflict (fineRange src inForce who art lo hi) floor :=
  ⟨c, ⟨Norm.applies_of_no_exceptions rfl ⟨hw, ha⟩, Norm.applies_of_no_exceptions rfl hl, km x, ⟨km_le hlo, km_le hhi⟩, km_not_le hx⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-! ## The other reading of the addressee -/

/-- ZP čl. 19 alone, which addresses the court: a mitigated fine is not under the least statutory one, for a legal person 500 KM. -/
def mitigationFloor : Norm Case Fine :=
  { floor with
    source := { federalSource with article := "čl. 19" }
    scope := fun c => c.legalPerson = true ∧ c.mitigated = true }

/-- The federal floor if neither čl. 22 st. 4 nor čl. 19 with it bound the court (`reaches` false). -/
def floorIf (reaches : Bool) : Norm Case Fine :=
  { floor with scope := fun c => c.legalPerson = true ∧ reaches = true }

theorem no_conflict_if_no_floor_for_court (n : Norm Case Fine) : ¬ GenuineConflict n (floorIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-! ## Hercegovačko-neretvanski kanton -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article := article }

/-- St. 1 of an article of the HNK law (quoted above). Conditions: a kindergarten, the offence of that article. -/
def hnk (article : String) (art lo hi : Nat) : Norm Case Fine :=
  fineRange (cantonalSource article) 20000815 (fun c => c.preschool = true) art lo hi

def cl72 := hnk "čl. 72 st. 1" 72 200 2000
def cl73 := hnk "čl. 73 st. 1" 73 200 1000
def cl74 := hnk "čl. 74 st. 1" 74 200 800
def cl75 := hnk "čl. 75 st. 1" 75 100 500
def cl76 := hnk "čl. 76 st. 1" 76 100 500
def cl77 := hnk "čl. 77 st. 1" 77 100 500

/-- A registered kindergarten that committed the offence of an article, without mitigating circumstances. -/
def kindergarten (art : Nat) : Case :=
  { legalPerson := true, preschool := true, article := art, mitigated := false }

/-- The witness in words: a kindergarten, a legal person, does not make its Statute available to the public and is fined 200 KM. HNK čl. 76 st. 1
allows that amount (100 to 500 KM); under ZP čl. 22 st. 4 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl76 floor :=
  genuine_of_canton "Hercegovačko-neretvanski" rfl (kindergarten 76) rfl rfl rfl 200 (by decide) (by decide) (by decide)

/-- The same for the other five articles, with a fine of 200 KM. -/
theorem conflict_others : GenuineConflict cl72 floor ∧ GenuineConflict cl73 floor ∧ GenuineConflict cl74 floor ∧
    GenuineConflict cl75 floor ∧ GenuineConflict cl77 floor :=
  ⟨genuine_of_canton "Hercegovačko-neretvanski" rfl (kindergarten 72) rfl rfl rfl 200 (by decide) (by decide) (by decide),
    genuine_of_canton "Hercegovačko-neretvanski" rfl (kindergarten 73) rfl rfl rfl 200 (by decide) (by decide) (by decide),
    genuine_of_canton "Hercegovačko-neretvanski" rfl (kindergarten 74) rfl rfl rfl 200 (by decide) (by decide) (by decide),
    genuine_of_canton "Hercegovačko-neretvanski" rfl (kindergarten 75) rfl rfl rfl 200 (by decide) (by decide) (by decide),
    genuine_of_canton "Hercegovačko-neretvanski" rfl (kindergarten 77) rfl rfl rfl 200 (by decide) (by decide) (by decide)⟩

/-- In čl. 75 to 77 the one amount both laws allow is 500 KM. -/
theorem shared_amount (f : Fine) : (km 100 ≤ f ∧ f ≤ km 500) ∧ km 500 ≤ f ↔ f = km 500 := by
  rw [Qty.ext_iff']
  show (100 * 100 + 0 ≤ f.val ∧ f.val ≤ 500 * 100 + 0) ∧ 500 * 100 + 0 ≤ f.val ↔ f.val = 500 * 100 + 0
  omega

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict cl76 mitigationFloor :=
  ⟨{ kindergarten 76 with mitigated := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      km 200, ⟨km_le (by decide), km_le (by decide)⟩, km_not_le (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih1776
