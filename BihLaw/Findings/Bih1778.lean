import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1778: an investor who is a natural person and goes on building after the site was closed, fined 10.000 to 15.000 KM (BPK Zakon o prostornom uređenju i građenju čl. 178) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-1285.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed čl. 18, 56,
75 and 97 only).
* čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, za odgovornu osobu u pravnom licu do
  20.000,00 KM, a za pravno lice do 200.000,00 KM.' St. 6: for one who runs a trade ('obrt') a law may prescribe up to 20.000,00 KM.
* St. 2 allows more in some fields, but only for fines set as a multiple or a percentage; building is not among them.
* čl. 12 st. 2: bodies may prescribe penalties only 'u granicama koje određuje ovaj zakon'.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
St. 5 is worded for the legislator. It meets the court's power to fine through čl. 113 st. 2: whoever applies the cantonal range is to apply the
ZP where the range is contrary to it, so the part over 10.000 KM is not to be imposed on a natural person (the same question for the lowest
amounts in BIH-1776). If st. 5 did not reach the court, nothing would collide (`no_conflict_if_ceiling_does_not_reach`).

**The cantonal law** ("ZPU"): Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog
kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26 (amendments applied in `corpus/`; none
after the consolidated text touches čl. 94 or 178); 15/09 in force 6. 1. 2010.
* čl. 178: 'Novčanom kaznom u iznosu od 10.000 do 15.000 KM kaznit će se za prekršaj svaki od sudionika: i investitor i izvođač ako se nastavi
  gradnja, odnosno izvođenje pojedinih radova nakon zatvaranja gradilišta, odnosno objekta od strane nadležne inspekcije, u skladu sa članom 156.
  stav (4) ovog Zakona.'
* čl. 94 st. 1: 'Investitor je pravno ili fizičko lice u čije ime i za čiji račun se gradi građevina …'; st. 5 and 6 speak of the investor who is a
  natural person building for his own needs.

**Does čl. 178 cover a natural person? Yes.** It fines 'investitor' without more, and čl. 94 st. 1 defines the investor as a legal or a natural
person. The other articles give natural persons a range of their own (čl. 169 st. 1: 1.000 to 3.000 KM, for legal persons 5.000 to 15.000 KM; also
176, 177, 181, 182); čl. 178 gives one range for all. The readings not taken, that it means legal persons only, or natural persons only up to
10.000 KM, leave no collision (`no_conflict_if_legal_persons_only`, `no_conflict_if_capped`); no word of the article supports them.

**Is the same act a crime?** ZPU čl. 164 st. 2 calls going on with the works after the closing 'i označavanja posebnom službenom oznakom' a
punishable act 'prema odredbama Krivičnog zakona', and ZP čl. 2 st. 1 speaks of values not protected by criminal laws. The FBiH Krivični zakon has
no crime of going on with the works as such; čl. 366 punishes one who removes or damages an official seal or sign, or without that opens the secured
object or enters such premises. The canton itself lays the act down as a misdemeanour, so čl. 178 is read as applying where the offender is
tried for the misdemeanour. If the act could only be tried as a crime, čl. 178 would apply to nobody and nothing would collide
(`no_conflict_if_only_a_crime`).

Modelling choices. Conduct: the amount of the fine, where one is imposed. The cantonal norm is a permission: within the range the court fixes the
amount (ZP čl. 22 st. 3). A fine of exactly 10.000 KM honours both (`shared_amount`), and with mitigating circumstances a lower one (ZP čl. 19). The
contractor is left out of the witness: one who builds professionally as a natural person may fall under st. 6.

**Priority.** Two legal orders: neither the later nor the special law prevails, and no cantonal clause yields. ZP čl. 113 st. 2 is written as
`overrides`, which has effect only within one order; `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law") keeps a cantonal law
outside the limits as a finding.
-/

namespace BihLaw.Findings.Bih1778

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- The part a person has in the building. -/
inductive Role where
  | investor
  | contractor
  | other
  deriving Repr, DecidableEq

/-- An offender on whom a fine is imposed. -/
structure Case where
  /-- 'fizičko lice', not fined as the responsible person in a legal person. -/
  naturalPerson : Bool
  /-- Runs a trade ('osoba koja obavlja samostalnu poslovnu djelatnost - obrt') and is fined as such (ZP čl. 22 st. 6). -/
  craftsman : Bool
  role : Role
  /-- The competent inspection closed the site or the building (ZPU čl. 156 st. 4). -/
  siteClosed : Bool
  /-- Building, or some works, went on after that. -/
  worksContinued : Bool
  /-- The act is tried as a misdemeanour. -/
  triedAsMisdemeanour : Bool
  deriving Repr

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2 (quoted above). Conditions: a natural person, not a craftsman fined as such (st. 6), a misdemeanour.
Compliant: at most 10.000 KM. It overrides contrary laws in the Federation (čl. 113 st. 2). -/
def ceiling : Norm Case Fine :=
  { source := federalSource
    enacted := 20140814
    scope := fun c => c.naturalPerson = true ∧ c.craftsman = false ∧ c.triedAsMisdemeanour = true
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧
      src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article := "čl. 178" }

/-- ZPU čl. 178 (quoted above). Conditions: an investor or a contractor, legal or natural person (čl. 94 st. 1), the site or building closed by the
inspection, works gone on with after that, tried as a misdemeanour. Allowed: 10.000 to 15.000 KM. -/
def cantonal : Norm Case Fine :=
  { source := cantonalSource
    enacted := 20100106
    scope := fun c => (c.role = .investor ∨ c.role = .contractor) ∧ c.siteClosed = true ∧ c.worksContinued = true ∧
      c.triedAsMisdemeanour = true
    deontic := .permission fun _ f => km 10000 ≤ f ∧ f ≤ km 15000 }

/-- A natural person who has a family house built and goes on after the inspection closed the site. -/
def witness : Case :=
  { naturalPerson := true, craftsman := false, role := .investor, siteClosed := true, worksContinued := true, triedAsMisdemeanour := true }

/-- No rule reconciles norms of the two legal orders. -/
theorem unsettled : ¬ Settled cantonal ceiling ∧ ¬ Settled ceiling cantonal :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- The witness in words: a natural person who has a family house built goes on with the works after the inspection closed the site, and is fined
12.000 KM. ZPU čl. 178 allows that amount; ZP čl. 22 st. 5 allows at most 10.000 KM for a natural person. -/
theorem conflict : GenuineConflict cantonal ceiling :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      km 12000, ⟨by decide, by decide⟩, by show ¬ km 12000 ≤ km 10000; decide⟩,
    unsettled⟩

/-- The one amount both laws allow is 10.000 KM. -/
theorem shared_amount (f : Fine) : (km 10000 ≤ f ∧ f ≤ km 15000) ∧ f ≤ km 10000 ↔ f = km 10000 := by
  rw [Qty.ext_iff']
  show (10000 * 100 + 0 ≤ f.val ∧ f.val ≤ 15000 * 100 + 0) ∧ f.val ≤ 10000 * 100 + 0 ↔ f.val = 10000 * 100 + 0
  omega

/-! ## Readings not taken -/

/-- Čl. 178 for legal persons only. -/
def cantonalLegalOnly : Norm Case Fine :=
  { cantonal with scope := fun c => cantonal.scope c ∧ c.naturalPerson = false }

theorem no_conflict_if_legal_persons_only : ¬ GenuineConflict cantonalLegalOnly ceiling :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.1.1.2.symm.trans h.2.1.1.1)

/-- Čl. 178 with the federal ceiling read into it for natural persons. -/
def cantonalCapped : Norm Case Fine :=
  { cantonal with deontic := .permission fun c f => km 10000 ≤ f ∧ f ≤ km 15000 ∧ (c.naturalPerson = true → f ≤ km 10000) }

theorem no_conflict_if_capped : ¬ GenuineConflict cantonalCapped ceiling :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hf => hf.2 (hf.1.2.2 h.2.1.1.1)

/-- The federal ceiling if it did not reach the court (`reaches` false). -/
def ceilingIf (reaches : Bool) : Norm Case Fine :=
  { ceiling with scope := fun c => ceiling.scope c ∧ reaches = true }

theorem no_conflict_if_ceiling_does_not_reach : ¬ GenuineConflict cantonal (ceilingIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-- Where the act is not tried as a misdemeanour, čl. 178 does not apply and nothing collides. -/
theorem no_conflict_if_only_a_crime (c : Case) (h : c.triedAsMisdemeanour = false) : ¬ Collide cantonal ceiling c :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.1.1.2.2.2)

end BihLaw.Findings.Bih1778
