import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0594 (rejected): the annual contribution data by the end of January (Zakon o doprinosima čl. 11 st. 3) and the annual overview of fees for other self-employment to the recipient by the end of February (Pravilnik o primjeni Zakona o porezu na dohodak čl. 35)

Zakon o doprinosima (Službene novine Federacije BiH 35/98 … 33/25; the unofficial consolidation in `corpus/`, corrected
to the official texts in MH-665), čl. 11 st. 3: "Isplatilac, odnosno obveznik plaćanja doprinosa dužan je podatke o
uplaćenim doprinosima, uplaćenom porezu na dohodak i isplaćenoj plaći, odnosno primanju za svakog obveznika dostaviti
obvezniku doprinosa i nadležnoj jedinici Porezne uprave do kraja januara tekuće godine za proteklu godinu."
Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21 … 62/26), čl. 35: "Poslodavci i
drugi isplatioci oporezivih prihoda po osnovu drugih samostalnih djelatnosti iz člana 12. stav (4) tač. 2) i 3)
Zakona dužni su, po isteku poreznog perioda za svako fizičko lice kojem je u proteklom poreznom periodu izvršena
isplata naknade, sačiniti zbirni godišnji pregled sa podacima o bruto i neto iznosima naknada, kao i podacima o
obračunatoj, obustavljenoj i uplaćenoj akontaciji poreza na dohodak, doprinosu za zdravstveno osiguranje i doprinosu
na penzijsko i invalidsko osiguranje, i isti dostaviti svakom primaocu naknade najkasnije do kraja februara tekuće
godine, za prethodnu godinu."

The recipient of such fees is a payer of contributions from them (čl. 5 st. 1 al. 6: "koja ostvaruje primanja od
drugih vrsta samostalne djelatnosti i povremenog nesamostalnog rada, u skladu sa propisima o porezu na dohodak"; the
base, čl. 6 tač. 11; the rates, čl. 10a), so čl. 11 st. 3 ("za svakog obveznika") owes them the data.

**Two duties (`Reading.separate`), the reading this module takes, as for BIH-0593:**
* The rulebook regulates the application of the income tax law (čl. 1 st. 1: "Ovim pravilnikom detaljnije se
  propisuje primjena odredaba Zakona o porezu na dohodak …"), not the Zakon o doprinosima; where it carries out a
  provision of that law it says so (čl. 29 st. 4, "shodno članu 11. stav (2) Zakona o doprinosima"), and čl. 35 cites
  none.
* The overview is another instrument than the law's: čl. 35 sends it to the recipient only, while čl. 11 st. 3 sends
  the data to the payer and to the Tax Administration alike; čl. 35 names its addressees by the income tax law ("iz
  člana 12. stav (4) tač. 2) i 3) Zakona"), and its content by the income tax and the two contributions of čl. 10a.
* Nothing in čl. 35 says that the contribution data may wait until February or that the overview is how the law's
  data are delivered. The payer that delivers the data by the end of January (in the overview itself, delivered in
  January, or in another statement) honours both, as in BIH-0088 (two dates, the earlier honours both). `not_genuine`.

**The overview as the vehicle (`Reading.formIsVehicle`)**: the data reach the recipient only in the overview, and its
deadline is a permission. Then the rulebook allows the overview on 25 February, which the law forbids:
`conflict_formIsVehicle` (a bylaw against its law, neither yields). The finding is rejected because the text does not
support this reading, not because the collision would be settled.

Modelling choices: days counted from 1 January of the 'tekuća godina' (31 January is day 31; the last day of February
day 59, or 60 in a leap year). Conduct: the day the overview is delivered to the recipient, and the first day the
recipient holds the čl. 11 st. 3 data in any document (the overview among them). The Tax Administration's copy of the
law's data is left out: čl. 35 sends nothing to it.
-/

namespace BihLaw.Findings.Bih0594

open BihLaw

/-- A payer of fees for other self-employment and one recipient after the end of a calendar year. -/
structure Year where
  /-- the payer paid fees for an activity of Zakon o porezu na dohodak čl. 12 st. 4 tač. 2 or 3 (membership of an
  assembly or supervisory board, a management board, a bankruptcy administrator, a lay judge; occasional activities)
  and pays the contributions on them ("Isplatilac", čl. 11 st. 1 and 3; "Poslodavci i drugi isplatioci", rulebook
  čl. 35) -/
  payer : Bool
  /-- the recipient is a resident natural person paid such fees in the past year, a payer of contributions from them
  (čl. 5 st. 1 al. 6; "svako fizičko lice kojem je u proteklom poreznom periodu izvršena isplata naknade") -/
  recipientPaid : Bool
  /-- February of the current year has 29 days -/
  leap : Bool
  deriving Repr

/-- What the payer does: the day (from 1 January) it delivers the overview, and the first day the recipient holds the
čl. 11 st. 3 data for the past year in any document (the overview among them). -/
structure Delivery where
  overviewDay : Nat
  dataDay : Nat
  deriving Repr

/-- The day number of the last day of February. -/
def lastFeb (s : Year) : Nat := 59 + (if s.leap then 1 else 0)

theorem le_lastFeb (s : Year) : 59 ≤ lastFeb s := Nat.le_add_right _ _

/-- The two readings of how the rulebook's overview relates to the law's data. -/
inductive Reading where
  /-- two duties: the data in any document by the end of January, the overview by the end of February -/
  | separate
  /-- the data reach the recipient only in the overview, whose deadline is a permission -/
  | formIsVehicle
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o doprinosima",
    gazette := "Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25",
    article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Both norms govern a payer of such fees and a recipient paid them in the past year. -/
def governs (s : Year) : Prop := s.payer = true ∧ s.recipientPaid = true

/-- When the recipient holds the law's data, on each reading. -/
def dataArrive : Reading → Delivery → Nat
  | .separate, c => c.dataDay
  | .formIsVehicle, c => c.overviewDay

/-- Zakon o doprinosima čl. 11 st. 3 (quoted above), as owed to the recipient.

Conditions encoded: the addressee paid the fees and pays the contributions on them; the recipient is a payer of
contributions from them, paid in the past year. Compliant: the recipient holds the data by 31 January (day 31). -/
def lawAt (r : Reading) : Norm Year Delivery :=
  { source := lawSrc "čl. 11 st. 3"
    scope := governs
    deontic := .duty fun _ c => dataArrive r c ≤ 31 }

/-- Rulebook čl. 35 on the separate reading, as the duty it states ("najkasnije do kraja februara"): the overview
delivered by the last day of February. The permission its ceiling implies is about the overview; on this reading it
allows nothing about the law's data. -/
def rulebookSeparate : Norm Year Delivery :=
  { source := rulebookSrc "čl. 35"
    scope := governs
    deontic := .duty fun s c => c.overviewDay ≤ lastFeb s }

/-- Rulebook čl. 35 on the other reading: a permission to deliver the overview, and with it the data, on any day up to
the last day of February. -/
def rulebookVehicle : Norm Year Delivery :=
  { source := rulebookSrc "čl. 35"
    scope := governs
    deontic := .permission fun s c => c.overviewDay ≤ lastFeb s }

/-- On the separate reading the two duties never collide: delivering the overview with the data on 20 January meets
both. -/
theorem no_collision (s : Year) : ¬ Collide rulebookSeparate (lawAt .separate) s := by
  rintro ⟨_, _, h⟩
  exact h ⟨20, 20⟩ ⟨Nat.le_trans (by decide) (le_lastFeb s), show 20 ≤ 31 by decide⟩

/-- The theorem the rejection names: on the separate reading there is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict rulebookSeparate (lawAt .separate) :=
  fun ⟨s, hc, _⟩ => no_collision s hc

/-- A situation both govern: a company paid a supervisory board member monthly fees in 2026; 2027 is not a leap
year. -/
def witness : Year := { payer := true, recipientPaid := true, leap := false }

/-- On the other reading, the overview delivered on 25 February 2027 (day 56) is allowed by the rulebook and late
under the law, a bylaw against its law with neither yielding. -/
theorem conflict_formIsVehicle : GenuineConflict rulebookVehicle (lawAt .formIsVehicle) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨56, 56⟩, by decide, by decide⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0594
