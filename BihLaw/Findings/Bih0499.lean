import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0499: the adjustment period for real property: ten years from the tax period of the deduction (Zakon o PDV čl. 36 st. 2–3) vs ten calendar years including the year use began (Pravilnik o primjeni Zakona o PDV čl. 76 st. 1)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). The Indirect Taxation Authority
Governing Board's Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen
amending rulebooks to 45/26 applied in `corpus/`). Formalized in MH-591.

Delegation. Law čl. 36 st. 6: 'UIO može bliže regulirati primjenu odredbi ovog člana u pogledu ispravke odbitaka
ulaznog poreza.' Law čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona …'. Rulebook čl. 76 st. 1 cites the
law's period itself: 'Periodom za ispravku iz člana 36. stav (2) Zakona smatra se …'. Neither delegation is read as
letting the UIO shorten the period the law fixes; neither is a clause the law yields to (`yields` unset).

Dates. Law čl. 36 is the text of 9/05: the amending laws were read in MH-591 in the Authority's copies
(uino.gov.ba, PROPISI/2_Porezi/1_PDV/1_Zakon_o_PDV/B/): 35/05 changes čl. 29, 32 and 72–83, 100/08 čl. 29 and 32,
33/17 čl. 26, 46/23 čl. 5, 80/23 čl. 57, 20/25 čl. 54a and 67; the 9/05 copy has čl. 36 word for word as the
consolidation. Rulebook čl. 76 st. 1 is the text of 35/08 čl. 17 (which replaced the whole article); 47/22 čl. 6
replaced only st. 2 and edited st. 3 (`scripts/corpus/amendments/`). Both wordings govern in 2026, the year of the
witness's change of use.

The norms.
* Law čl. 36 st. 2: 'Obveznik, koji je ostvario pravo na odbitak ulaznog poreza pri nabavci opreme i objekata za
  vršenje svoje poslovne djelatnosti, dužan je izvršiti ispravku odbitka ulaznog poreza ako prestane ispunjavati uslove
  za ostvarivanje ovog prava, i to u roku od pet godina od kalendarske godine u kojoj je počela upotreba opreme, a u
  slučaju nepokretne imovine, deset godina od momenta početka upotrebe objekata.' St. 3: 'Momenat početka upotrebe
  opreme i objekata iz stava 2. ovog člana smatra se poreskim periodom u kojem je izvršen odbitak ulaznog poreza.' The
  tax period is one calendar month (čl. 38 st. 1). St. 5: 'Ispravka odbitka ulaznog poreza ne vrši se ako je iznos
  ispravke dijela PDV-a koji se može odbiti manji od pet procenata (najniži nivo).' (an exception).
* Rulebook čl. 76 st. 1: 'Periodom za ispravku iz člana 36. stav (2) Zakona smatra se period od pet kalendarskih
  godina, uključujući godinu početka upotrebe opreme. U slučaju nepokretne imovine, radi se o periodu od deset
  kalendarskih godina, uključujući godinu početka upotrebe objekta.' St. 3 has the adjustment made per calendar year
  ('Ispravka za svaku kalendarsku godinu …'). St. 2 proves the moment use began by the books or other documents.

Modelling choices.
* Situation: a VAT taxpayer that deducted input VAT on acquiring real property (a building) for its business and
  later stops meeting the conditions for that deduction (here: it lets the building for housing, exempt under law
  čl. 25 st. 1 tač. 3, with no deduction under čl. 32 st. 4 tač. 1); the month of the deduction, the calendar year use
  began in the rulebook's sense (st. 2), the month of the change; whether the adjustment would be below 5 %.
  Conduct: whether the taxpayer adjusts the deduction.
* Months are counted as whole calendar months, `year * 12 + (month - 1)`; ten years are 120 calendar months (a year is
  exactly twelve calendar months, no approximation). 'Deset godina od momenta početka upotrebe' is read as the change
  falling in a month **before** the tenth anniversary month of the deduction's tax period; the anniversary month itself
  is left out, the narrower reading, against the conflict.
* The law is a duty to adjust. The rulebook defines the law's period; a change after the rulebook's period gives no
  adjustment, so the rulebook is read as allowing the taxpayer not to adjust there (a permission). That reading is the
  least the rulebook says (`explanation`); the kind is `permission_conflict`.
* The equipment period ('pet godina od kalendarske godine u kojoj je počela upotreba opreme') is not claimed.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0499

open BihLaw

/-- A taxpayer's building and a change in its use. -/
structure Case where
  /-- The taxpayer deducted input VAT on acquiring real property (a building) for its business (law čl. 36 st. 2). -/
  deductedOnRealProperty : Bool
  /-- It stopped meeting the conditions for the deduction ('prestane ispunjavati uslove', law čl. 36 st. 2). -/
  stopsMeetingConditions : Bool
  /-- The tax period (calendar month, law čl. 38 st. 1) of the deduction, as `year * 12 + (month - 1)`. -/
  deductionMonth : Nat
  /-- The calendar year use of the building began, as proved under rulebook čl. 76 st. 2. -/
  useStartYear : Nat
  /-- The month of the change, as `year * 12 + (month - 1)`. -/
  changeMonth : Nat
  /-- The adjustment of the deductible share is below five per cent (law čl. 36 st. 5). -/
  belowFivePercent : Bool
  deriving Repr

/-- What the taxpayer does. -/
structure Conduct where
  /-- It adjusts the deduction. -/
  adjusts : Bool
  deriving DecidableEq, Repr

/-- The calendar year of a month counted as `year * 12 + (month - 1)`. -/
def yearOf (m : Nat) : Nat := m / 12

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 36 st. 5: "Ispravka odbitka ulaznog poreza ne vrši se ako je iznos ispravke dijela PDV-a koji se može
odbiti manji od pet procenata (najniži nivo)." -/
def belowMinimum : Exception Case :=
  { source := lawSrc "čl. 36 st. 5", holds := fun c => c.belowFivePercent = true }

/-- Law čl. 36 st. 2: "… dužan je izvršiti ispravku odbitka ulaznog poreza ako prestane ispunjavati uslove za
ostvarivanje ovog prava, i to … u slučaju nepokretne imovine, deset godina od momenta početka upotrebe objekata.",
with st. 3: "Momenat početka upotrebe opreme i objekata iz stava 2. ovog člana smatra se poreskim periodom u kojem je
izvršen odbitak ulaznog poreza."

Conditions encoded: a deduction on real property for the business, the conditions no longer met, the change in or
after the deduction's tax period and before the month ten years after it. Exception: st. 5. Compliant: the taxpayer
adjusts. -/
def lawPeriod : Norm Case Conduct :=
  { source := lawSrc "čl. 36 st. 2"
    scope := fun c => c.deductedOnRealProperty = true ∧ c.stopsMeetingConditions = true ∧
      c.deductionMonth ≤ c.changeMonth ∧ c.changeMonth < c.deductionMonth + 120
    exceptions := [belowMinimum]
    deontic := .duty fun _ k => k.adjusts = true }

/-- Rulebook čl. 76 st. 1: "U slučaju nepokretne imovine, radi se o periodu od deset kalendarskih godina,
uključujući godinu početka upotrebe objekta." (the period 'iz člana 36. stav (2) Zakona').

Conditions encoded: a deduction on real property, the conditions no longer met, the change in a calendar year after
the ten calendar years beginning with the year use began. Allowed: no adjustment. -/
def rulebookPeriod : Norm Case Conduct :=
  { source := rulebookSrc "čl. 76 st. 1"
    scope := fun c => c.deductedOnRealProperty = true ∧ c.stopsMeetingConditions = true ∧
      c.useStartYear + 10 ≤ yearOf c.changeMonth
    deontic := .permission fun _ k => k.adjusts = false }

/-- December 2016 as a month count. -/
def dec2016 : Nat := 2016 * 12 + 11

/-- March 2026 as a month count. -/
def mar2026 : Nat := 2026 * 12 + 2

/-- Witness: deduction and start of use in December 2016, change of use in March 2026. -/
def witness : Case :=
  { deductedOnRealProperty := true, stopsMeetingConditions := true, deductionMonth := dec2016,
    useStartYear := 2016, changeMonth := mar2026, belowFivePercent := false }

theorem collide_of (c : Case) (hd : c.deductedOnRealProperty = true) (hs : c.stopsMeetingConditions = true)
    (hb : c.belowFivePercent = false) (h1 : c.deductionMonth ≤ c.changeMonth)
    (h2 : c.changeMonth < c.deductionMonth + 120) (h3 : c.useStartYear + 10 ≤ yearOf c.changeMonth) :
    Collide rulebookPeriod lawPeriod c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hd, hs, h3⟩,
    ⟨⟨hd, hs, h1, h2⟩, by
      intro e he
      simp only [lawPeriod, List.mem_singleton] at he
      subst he
      simp [belowMinimum, hb]⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide rulebookPeriod lawPeriod witness :=
  collide_of witness rfl rfl rfl (by decide) (by decide) (by decide)

/-- The witness in words: a VAT taxpayer buys a new office building and deducts the input VAT in its return for
December 2016; it starts using the building in December 2016. In March 2026 it starts letting the building as flats
for more than 60 days, a supply exempt under law čl. 25 st. 1 tač. 3 with no deduction (čl. 32 st. 4 tač. 1), so it no
longer meets the conditions for the deduction; the adjustment is far above 5 %. Under law čl. 36 st. 2–3 the ten years
run from the tax period December 2016, so March 2026 is within them and the taxpayer must adjust. Under rulebook čl. 76
st. 1 the period is the calendar years 2016 to 2025, so in 2026 no adjustment is due. The rulebook allows what the law
forbids. It is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookPeriod lawPeriod :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the deduction falls in January of the year use began, the two periods coincide: the law's ends
before the calendar year the rulebook's permission starts in, so nothing collides. -/
theorem no_collision_january (c : Case) (hj : c.deductionMonth = c.useStartYear * 12) :
    ¬ Collide rulebookPeriod lawPeriod c := by
  intro ⟨⟨⟨_, _, hr⟩, _⟩, ⟨⟨_, _, _, hl⟩, _⟩, _⟩
  simp only [yearOf] at hr
  omega

/-- Control: within the rulebook's ten calendar years its permission does not apply, so nothing collides there. -/
theorem no_collision_within_calendar_years (c : Case) (h : yearOf c.changeMonth < c.useStartYear + 10) :
    ¬ Collide rulebookPeriod lawPeriod c := by
  intro ⟨⟨⟨_, _, hr⟩, _⟩, _, _⟩
  omega

/-- Control: an adjustment below 5 % is not made under the law either (st. 5), so nothing collides. -/
theorem no_collision_below_minimum (c : Case) (h : c.belowFivePercent = true) :
    ¬ Collide rulebookPeriod lawPeriod c :=
  fun ⟨_, ⟨_, hall⟩, _⟩ => hall belowMinimum (List.mem_singleton.mpr rfl) h

end BihLaw.Findings.Bih0499
