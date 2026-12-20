import BihLaw.Defeasible

/-!
# BIH-0611: the profit tax of an insurance company, kind 711912 by the activity table of tač. 3.1.5 and kind 711913 by the list of tač. 3.1.2 (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH)

The Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji
Bosne i Hercegovine (Službene novine Federacije BiH 54/20 … 84/26, the Tax Administration's unofficial consolidation
to 84/26 in `corpus/`, MH-688, MH-691; tač. 3.1 and 10 are word for word 54/20 for what is used here: tač. 10 by
`meta.json`, tač. 3.1 as read on the Tax Administration's copy of 54/20 in MH-694; `meta.json` does not list tač. 3.1
among the points compared with 54/20 or named by no amending act, MH-696). Its entries are its points: `čl. 3.1 st. 5` is tačka 3.1.5. Formalized in MH-694.

**The kinds of profit-tax revenue.** Tač. 3.1.1: "Porez na dobit obračunava se i plaća u skladu sa Zakonom o porezu
na dobit". Tač. 3.1.2: "Vrste javnih prihoda od poreza na dobit su: … 1. Porez na dobit banaka 711911 2. Porez na
dobit mikrokreditnih organizacija 711912 3. Porez na dobit društava za osiguranje imovine i lica 711913 4. Porez na
dobit društava za reosiguranje imovine i lica 711914 …". Tač. 3.1.3: "Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog
pravilnika uplaćuju se u korist računa budžeta Federacije."

**The activity table.** Tač. 3.1.5: "Prihode iz tačke 3.1.3. ovog pravilnika … uplaćuju pravna lica koja su u skladu
sa Klasifikacijom djelatnosti Bosne i Hercegovine 2010 razvrstana prema sljedećim djelatnostima koje obavljaju:", and
the table gives each activity its kind ("VRSTA PRIHODA"): "64.1. Novčarsko posredovanje 711911/ 711912 … 65 Osiguranje,
reosiguranje i penzijski fondovi, osim obaveznog socijalnog osiguranja 65.1. Osiguranje 711912 65.2. Reosiguranje
711914 65.3. Penzijski fondovi 711919 …".

**The payment order.** Tač. 10.1: "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za
plaćanje u skladu sa odredbama ovog pravilnika." Tač. 10.2, field 11: "Vrsta prihoda: Vrsta javnih prihoda propisana
ovim pravilnikom". One order carries one kind in field 11 (a six-digit field, tač. 10.4.2: "polje 11 (Vrsta prihoda), 6
cifara").

**The two duties.** For the profit tax of an insurance company the list (tač. 3.1.2 rbr 3, with tač. 10.1 and field
11) prescribes kind 711913, the table (tač. 3.1.5, with the same) kind 711912, which the list names the profit tax of
microcredit organisations. One field takes one kind, so no order meets both.

Modelling choices.
* **The taxpayers are the same.** The table splits area 65 of the classification as the list splits the financial
  institutions: "65.1. Osiguranje" against rbr 3 (insurance of property and persons), "65.2. Reosiguranje" against rbr
  4 (reinsurance, 711914 in both). The situation type therefore has one field, the activity the legal person performs
  as classified (`Activity.osiguranje` for 65.1), and an insurance company of tač. 3.1.2 rbr 3 is a legal person
  classified in 65.1. Both norms get the same conditions; neither is narrower ("specialis compares scopes as written
  in Lean", `docs/method/formalizing.md`). The doubt that tač. 3.1.5 is the special rule is answered in the finding's
  explanation: read so, kind 711913 would belong to no taxpayer at all (`table_never_711913`).
* **The conduct** is the kind entered in field 11 of the payment order (`Nat`). The account (the Federation budget,
  tač. 3.1.3) is the same under both points and is not modelled.
* **Priority data.** Both points are of one act, rank and legal order, adopted together; neither says it yields to or
  overrides the other: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0611

open BihLaw

/-- The activities of the table of tač. 3.1.5 that matter here, by their class of the Klasifikacija djelatnosti BiH 2010
as the table prints them, and every other activity. -/
inductive Activity where
  /-- 64.1. Novčarsko posredovanje -/
  | novcarsko
  /-- 64.9. Ostale finansijske uslužne djelatnosti, osim osiguranja i penzijskih fondova -/
  | ostaleFinansijske
  /-- 65.1. Osiguranje -/
  | osiguranje
  /-- 65.2. Reosiguranje -/
  | reosiguranje
  /-- 65.3. Penzijski fondovi -/
  | penzijskiFondovi
  /-- any other activity -/
  | other
  deriving DecidableEq

/-- A legal person paying profit tax for one period. -/
structure Payer where
  /-- The activity it performs, as classified under the Klasifikacija djelatnosti BiH 2010 (tač. 3.1.5). An insurance
  company of property and persons (tač. 3.1.2 rbr 3) is one classified in 65.1 Osiguranje. -/
  activity : Activity
  /-- It pays the profit tax due under the Zakon o porezu na dobit (tač. 3.1.1). -/
  paysProfitTax : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- An insurance company of property and persons paying its profit tax: the taxpayers of tač. 3.1.2 rbr 3 and of the
row "65.1. Osiguranje" of tač. 3.1.5. -/
def insurerPaying (s : Payer) : Prop := s.paysProfitTax = true ∧ s.activity = .osiguranje

/-- Tač. 3.1.5: "Prihode iz tačke 3.1.3. ovog pravilnika … uplaćuju pravna lica koja su u skladu sa Klasifikacijom
djelatnosti Bosne i Hercegovine 2010 razvrstana prema sljedećim djelatnostima koje obavljaju: … 65.1. Osiguranje
711912", read with tač. 10.1 and field 11 of tač. 10.2.

Conditions encoded: a legal person classified in 65.1 Osiguranje paying its profit tax. Compliant: the order's field
11 carries 711912. -/
def table : Norm Payer Nat :=
  { source := src "čl. 3.1 st. 5",
    scope := insurerPaying,
    deontic := .duty fun _ kind => kind = 711912 }

/-- Tač. 3.1.2: "Vrste javnih prihoda od poreza na dobit su: … 3. Porez na dobit društava za osiguranje imovine i lica
711913", read with tač. 10.1 ("dužni su ispuniti nalog za plaćanje u skladu sa odredbama ovog pravilnika") and field
11 of tač. 10.2 ("Vrsta javnih prihoda propisana ovim pravilnikom").

Conditions encoded: an insurance company of property and persons paying its profit tax. Compliant: the order's field
11 carries 711913. -/
def list : Norm Payer Nat :=
  { source := src "čl. 3.1 st. 2",
    scope := insurerPaying,
    deontic := .duty fun _ kind => kind = 711913 }

/-- The witness: an insurance company seated in Sarajevo, classified in 65.1 Osiguranje, paying an advance of its
profit tax to the account of the Federation budget. -/
def witness : Payer := { activity := .osiguranje, paysProfitTax := true }

/-- Both points govern the witness, and one field 11 cannot carry 711912 and 711913. -/
theorem collide : Collide table list witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- No reconciling rule decides: one act, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled table list ∧ ¬ Settled list table :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: an insurance company paying its profit tax falls under the row 65.1 of the table and under
rbr 3 of the list; the table asks for 711912 in field 11 and the list for 711913, and no reconciling rule decides. -/
theorem conflict : GenuineConflict table list :=
  ⟨witness, collide, unsettled⟩

/-- The rows of the table of tač. 3.1.5 with their kinds ("VRSTA PRIHODA"), as printed. -/
def tableRows : List (String × List Nat) :=
  [("64.1", [711911, 711912]), ("64.2", [711919]), ("64.3", [711919]), ("64.9", [711911, 711912]),
   ("65.1", [711912]), ("65.2", [711914]), ("65.3", [711919]),
   ("35.1", [711915]), ("53.1", [711916]),
   ("61.1", [711916]), ("61.2", [711916]), ("61.3", [711916]), ("61.9", [711916]),
   ("92.0", [711917]), ("66.11", [711919]), ("66.30", [711919])]

/-- The table gives kind 711913 (the profit tax of insurance companies, tač. 3.1.2 rbr 3) to no activity: read as the
special rule, it would leave rbr 3 without a taxpayer. -/
theorem table_never_711913 : ∀ r ∈ tableRows, 711913 ∉ r.2 := by decide

/-- The table gives insurance (65.1) the kind 711912 that it offers 64.1 and 64.9 as the alternative to banks' 711911,
and that tač. 3.1.2 rbr 2 names the profit tax of microcredit organisations. -/
theorem table_711912_shared : ("65.1", [711912]) ∈ tableRows ∧ ("64.9", [711911, 711912]) ∈ tableRows := by decide

end BihLaw.Findings.Bih0611
