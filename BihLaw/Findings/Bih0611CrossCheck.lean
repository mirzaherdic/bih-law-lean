import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0611, cross-check (MH-696)

Second formalization, written without reading `BihLaw.Findings.Bih0611` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-696 and the text in
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26; the issue gives tač. 3.1.2, 3.1.3 and 3.1.5 as
unchanged since 54/20).

**The texts** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i
Hercegovine, Službene novine Federacije BiH 54/20 … 84/26):

* tač. 3.1.2: "Vrste javnih prihoda od poreza na dobit su: … 2. Porez na dobit mikrokreditnih organizacija
  711912; 3. Porez na dobit društava za osiguranje imovine i lica 711913; 4. Porez na dobit društava za
  reosiguranje imovine i lica 711914; …".
* tač. 3.1.3: "Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta
  Federacije."
* tač. 3.1.5: "Prihode iz tačke 3.1.3. ovog pravilnika … uplaćuju pravna lica koja su u skladu sa Klasifikacijom
  djelatnosti Bosne i Hercegovine 2010 razvrstana prema sljedećim djelatnostima koje obavljaju:" and in the
  table, under "65 Osiguranje, reosiguranje i penzijski fondovi, osim obaveznog socijalnog osiguranja": "65.1.
  Osiguranje 711912", "65.2. Reosiguranje 711914", "65.3. Penzijski fondovi 711919" (and "64.1. Novčarsko
  posredovanje 711911/ 711912", where both bank and microcredit kinds are given).
* tač. 10.1: "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za plaćanje u skladu sa
  odredbama ovog pravilnika." tač. 10.2, field 11: "Vrsta prihoda: Vrsta javnih prihoda propisana ovim
  pravilnikom".

**The two duties.** Field 11 of a payment order of an insurance company's profit tax must carry a kind.

* `activityTable` (tač. 3.1.5 with 3.1.3 and 10.2 field 11): a legal person classified in 65.1 Osiguranje that
  pays the federal profit tax enters 711912.
* `kindList` (tač. 3.1.2 rbr 3 with 10.1 and 10.2 field 11): the profit tax of an insurance company ("društava
  za osiguranje imovine i lica") is the kind 711913, and the order carries "vrsta javnih prihoda propisana ovim
  pravilnikom", that kind.

No kind is both 711912 and 711913, so no order honours both (`collision`). Both are points of one bylaw: neither
is later (`posterior` needs two acts), neither says it prevails or yields, and their conditions cross as written
(a legal person in 65.1 need not be described as an insurance company, nor an insurance company classified in
65.1), so `specialis` does not pick one (`unsettled_within_act_of_incomparable`). Read with the Classification and
the insurance law, every insurance company doing insurance is in 65.1 and every legal person in 65.1 is an
insurance company: then the two conditions are the same, and two norms of one act with the same conditions are
not settled either (`unsettled_within_act`, proved as `genuine_if_same_conditions`). So the conflict is genuine
on both readings.

**The witness.** An insurance company (property and persons insurance) classified in 65.1 Osiguranje paying its
profit tax for the Federation's budget. 3.1.5 tells it to write 711912, the microcredit organisations' kind; 3.1.2
names 711913 as its kind.

**Reading.** 711912 in the 65.1 row is very likely a slip for 711913 (the 65.2 row gives the reinsurers' kind
711914 by the same pattern). The finding rests on the text as written; the slip is the defect.
-/

namespace BihLaw.Findings.Bih0611CrossCheck

open BihLaw

/-- A legal person paying profit tax. -/
structure Situation where
  /-- classified in 65.1 Osiguranje under the Klasifikacija djelatnosti BiH 2010 -/
  classified651 : Bool
  /-- a "društvo za osiguranje imovine i lica" -/
  insuranceCompany : Bool
  /-- it pays profit tax that is a revenue of tač. 3.1.2 rbr 1 to 9 (tač. 3.1.3) -/
  paysFederalProfitTax : Bool

/-- The payment order's field 11 (tač. 10.2): the kind of revenue entered. -/
structure Conduct where
  kind : Nat

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20 … 84/26 (neslužbena prečišćena verzija Porezne uprave)",
    article }

/-- Tač. 3.1.5 (with 3.1.3, 10.2 field 11): "Prihode iz tačke 3.1.3. … uplaćuju pravna lica koja su …
razvrstana prema sljedećim djelatnostima …: 65.1. Osiguranje 711912". Conditions: classified in 65.1, paying the
profit tax of tač. 3.1.3. -/
def activityTable : Norm Situation Conduct :=
  { source := pravilnik "čl. 3.1 st. 5"
    scope := fun s => s.classified651 = true ∧ s.paysFederalProfitTax = true
    deontic := .duty fun _ c => c.kind = 711912 }

/-- Tač. 3.1.2 rbr 3 (with 10.1, 10.2 field 11): "3. Porez na dobit društava za osiguranje imovine i lica
711913"; the order carries "Vrsta javnih prihoda propisana ovim pravilnikom". Conditions: an insurance company,
paying its profit tax. -/
def kindList : Norm Situation Conduct :=
  { source := pravilnik "čl. 3.1 st. 2"
    scope := fun s => s.insuranceCompany = true ∧ s.paysFederalProfitTax = true
    deontic := .duty fun _ c => c.kind = 711913 }

/-- The witness: an insurance company classified in 65.1 paying its profit tax. -/
def witness : Situation := { classified651 := true, insuranceCompany := true, paysFederalProfitTax := true }

theorem collision : Collide activityTable kindList witness :=
  ⟨⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩, ⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩,
   fun c ⟨h1, h2⟩ => by
     have : (711912 : Nat) = 711913 := h1.symm.trans h2
     exact absurd this (by decide)⟩

theorem not_moreSpecific_ab : ¬ MoreSpecific activityTable kindList :=
  not_moreSpecific_of (t := { classified651 := true, insuranceCompany := false, paysFederalProfitTax := true })
    ⟨rfl, rfl⟩ (fun h => by cases h.1)

theorem not_moreSpecific_ba : ¬ MoreSpecific kindList activityTable :=
  not_moreSpecific_of (t := { classified651 := false, insuranceCompany := true, paysFederalProfitTax := true })
    ⟨rfl, rfl⟩ (fun h => by cases h.1)

/-- An insurance company classified in 65.1 paying its profit tax must enter 711912 (tač. 3.1.5) and 711913
(tač. 3.1.2): no order does both, and no priority rule decides between two points of one bylaw whose conditions
cross. -/
theorem conflict : GenuineConflict activityTable kindList :=
  ⟨witness, collision,
    unsettled_within_act_of_incomparable rfl not_moreSpecific_ab not_moreSpecific_ba
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ### The same on the reading that 65.1 and insurance company coincide -/

/-- The situations where the classification and the company type agree. -/
structure SituationAligned where
  insurer651 : Bool
  paysFederalProfitTax : Bool

def activityTable' : Norm SituationAligned Conduct :=
  { source := pravilnik "čl. 3.1 st. 5"
    scope := fun s => s.insurer651 = true ∧ s.paysFederalProfitTax = true
    deontic := .duty fun _ c => c.kind = 711912 }

def kindList' : Norm SituationAligned Conduct :=
  { source := pravilnik "čl. 3.1 st. 2"
    scope := fun s => s.insurer651 = true ∧ s.paysFederalProfitTax = true
    deontic := .duty fun _ c => c.kind = 711913 }

theorem genuine_if_same_conditions : GenuineConflict activityTable' kindList' :=
  ⟨{ insurer651 := true, paysFederalProfitTax := true },
    ⟨⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩, ⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩,
     fun c ⟨h1, h2⟩ => by
       have : (711912 : Nat) = 711913 := h1.symm.trans h2
       exact absurd this (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0611CrossCheck
