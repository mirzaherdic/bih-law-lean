import BihLaw.Defects
import BihLaw.Findings.Bih0608

/-!
# BIH-0609: the annual tax on income from several sources of a resident domiciled in the Republika Srpska or Brčko (čl. 2 st. 4), payable "prema mjestu prebivališta" (Zakon o porezu na dohodak FBiH čl. 37 st. 7), where the payment rules know no place outside the Federation

Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the corpus text, MH-291),
čl. 37 st. 7, read with the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i
Hercegovine (54/20 … 84/26, the Tax Administration's unofficial consolidation in `corpus/`, MH-688). The payment model
(`Place`, `PaymentOrder`, the 79 codes of tač. 12.2) is BIH-0608's, whose doc comment quotes the points it rests on
(tač. 1.1, 1.2, 1.4, 10.1, 10.2 fields 6 and 14, 3.3.10, 12.2). Formalized in MH-690.

**The duty.** Čl. 37 st. 7: "Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora plaća se
prema mjestu prebivališta poreznog obveznika." This is the tax of the annual return: "Porez na dohodak, za koji je
propisana obaveza podnošenja godišnje porezne prijave, porezni obveznik obračunava po isteku poreznog perioda." (čl. 35
st. 1); the return is due from a taxpayer who "je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih
u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više
izvora" (čl. 36 st. 3); "Porezni obveznik dužan je u roku propisanom za podnošenje porezne prijave u cijelosti izmiriti
obaveze na osnovu poreza na dohodak za prethodni porezni period" (čl. 35 st. 6). The rulebook's revenue for it is
"Porez na dohodak po konačnom obračunu 716117" (tač. 3.3.2 no. 7), "porez na prihode utvrđene prema članu 35. Zakona o
porezu na dohodak" (tač. 3.3.9), paid like all income tax under tač. 3.3.10.

**The taxpayer.** Čl. 2 st. 4: "Izuzetno, rezidentima Federacije smatraju se i fizička lica-povratnici koji su
ostvarili povratak na područje Republike Srpske i/ili Brčko Distrikta kao i druga fizička lica koja imaju prebivalište
na području Republike Srpske i/ili Brčko Distrikta a koja ostvaruju dohodak od nesamostalne djelatnosti kod poslodavaca
koji imaju sjedište na području Federacije." A resident is taxed on income "na teritoriji Federacije i izvan teritorije
Federacije" (čl. 2 st. 1 tač. 1), and "Rezidentu koji dohodak ostvari u inozemstvu, odnosno na drugoj teritoriji Bosne
i Hercegovine porez na dohodak utvrdit će se na osnovu odredbi ovog Zakona uz priznavanje plaćenog poreza po odbitku i
akontacija poreza na dohodak plaćenih u inozemstvu, odnosno na drugoj teritoriji Bosne i Hercegovine." (čl. 35 st. 4).
The rate is 10% (čl. 9); the Republika Srpska taxes salaries at 8% (Zakon o porezu na dohodak RS čl. 4 st. 1: "Porez na
dohodak od ličnih primanja plaća se po stopi od 8%."), so a salary from an employer in the Republika Srpska can leave a
balance after the credit. The tax withheld by the Federation employer is final for that salary (čl. 27 st. 7), which
does not touch the balance on the other source.

**Why no conduct complies.** St. 7 asks for payment by the taxpayer's place of prebivalište, here a municipality of the
Republika Srpska. A payment order of income tax carries a code of tač. 12.2, and each names a municipality of the
Federation (BIH-0608). The rulebook sends a revenue to accounts in the Republika Srpska and Brčko where it wants to
(tač. 6.1.6, a contribution: "Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i
Hercegovine, 89,8% iznosa se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu Bosne i
Hercegovine."); for income tax it does not. Its fallback for persons domiciled outside the Federation, "šifra općine
isplatioca" (tač. 3.3.10, second sentence), pays by another place, and for this tax there is no single payer: the
taxpayer pays the balance alone, with two employers (one outside the Federation).

**The reading.** As in BIH-0608: `Reading.text` (st. 7 governs every taxpayer who owes the annual tax) and
`Reading.fbihDomicile` (only those with a prebivalište in the Federation), on which the duty is meetable
(`fbihDomicile_meetable`). The finding rests on the first reading.

Modelling choices.
* **Who owes the annual tax**: a resident (čl. 2 st. 3 or st. 4: the annual tax of čl. 35 is a resident's, st. 4;
  a non-resident's base is the income paid, čl. 7 st. 2) with income from several sources (čl. 36 st. 3) whose return
  shows tax to pay beyond the advances and the tax credited (čl. 35 st. 4, 6: `balanceDue`; with none to pay, st. 7
  asks nothing).
* Čl. 2 st. 4's closing "a koja ostvaruju dohodak … kod poslodavaca koji imaju sjedište na području Federacije" is read
  as binding both groups, as BIH-0599 reads it; the witness is of the second group and has such an employer, so the
  reading does not matter here.
* Exception: čl. 3, as in BIH-0599 and BIH-0608.
-/

namespace BihLaw.Findings.Bih0609

open BihLaw
open BihLaw.Findings.Bih0608 (Place PaymentOrder not_byPlace_of_not_fbih meetable_of_inFbih Reading src)

/-- One taxpayer's annual income tax for one tax period, with the facts čl. 2, 35, 36 and 37 st. 7 test. -/
structure Taxpayer where
  /-- The place of the taxpayer's prebivalište (čl. 2 st. 3 tač. 1 and 3, st. 4; čl. 37 st. 7). -/
  domicile : Place
  /-- Days stayed on the territory of the Federation in the tax period (čl. 2 st. 3 tač. 2). -/
  daysInFbih : Nat
  /-- Income from the Federation's or the State's budget for employment outside the Federation (čl. 2 st. 3 tač. 3). -/
  budgetPaidAbroad : Bool
  /-- A returnee who returned to the Republika Srpska and/or Brčko District (čl. 2 st. 4). -/
  returneeRsBd : Bool
  /-- Earns a salary from an employer whose seat is in the Federation (čl. 2 st. 4). -/
  employerSeatInFbih : Bool
  /-- Taxable income from several sources of čl. 4, or from employment from two or more sources at the same time
  (čl. 36 st. 3). -/
  severalSources : Bool
  /-- The annual return shows tax to pay beyond the advances paid and the tax credited (čl. 35 st. 4, 6, 7). -/
  balanceDue : Bool
  /-- A person čl. 3 exempts from the tax. -/
  exemptArt3 : Bool

def Taxpayer.inRsBd (s : Taxpayer) : Prop := ∃ i, s.domicile = .rsBd i

/-- Čl. 2 st. 3: a resident under tač. 1, 2 or 3. -/
def residentArt2_3 (s : Taxpayer) : Prop :=
  s.domicile.InFbih ∨ 183 ≤ s.daysInFbih ∨ (s.domicile.InFbih ∧ s.budgetPaidAbroad = true)

/-- Čl. 2 st. 4: a returnee to, or a person with a prebivalište in, the RS or Brčko District, earning from an employer
seated in the Federation. -/
def residentArt2_4 (s : Taxpayer) : Prop :=
  (s.returneeRsBd = true ∨ s.inRsBd) ∧ s.employerSeatInFbih = true

/-- Čl. 3, as in BIH-0608. -/
def exemption : Exception Taxpayer :=
  { source := src "čl. 3", holds := fun s => s.exemptArt3 = true }

/-- Čl. 37 st. 7: "Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora plaća se prema mjestu
prebivališta poreznog obveznika."

Conditions encoded: a resident (čl. 2 st. 3 or 4) with income from several sources (čl. 36 st. 3) and a balance of
annual tax to pay (čl. 35 st. 1, 4, 6); on `Reading.fbihDomicile` also a prebivalište in the Federation. Exception:
čl. 3.

Complying (conduct: the taxpayer's payment order): an order the rulebook allows (tač. 10.1, 10.2 fields 6 and 14,
3.3.10) whose code names the taxpayer's place of prebivalište. -/
def payAt (r : Reading) : Norm Taxpayer PaymentOrder :=
  { source := src "čl. 37 st. 7",
    scope := fun s => (residentArt2_3 s ∨ residentArt2_4 s) ∧ s.severalSources = true ∧ s.balanceDue = true ∧
      (r = .fbihDomicile → s.domicile.InFbih),
    exceptions := [exemption],
    deontic := .duty fun s o => o.Allowed ∧ o.ByPlace s.domicile }

/-- The paragraph on the reading the finding rests on. -/
def pay : Norm Taxpayer PaymentOrder := payAt .text

/-- The witness: a person with a prebivalište in Bijeljina (Republika Srpska), employed by a company seated in Tuzla
and at the same time part-time by a company seated in Bijeljina, in the Federation 100 days of the tax period (so a
resident under čl. 2 st. 4 only). The person files the annual return (two sources of employment at the same time,
čl. 36 st. 3), and the Federation tax on the Bijeljina salary (10%) exceeds the Republika Srpska tax credited (8%), so
the return shows a balance to pay by its deadline (čl. 35 st. 4, 6). -/
def witness : Taxpayer :=
  { domicile := .rsBd 1, daysInFbih := 100, budgetPaidAbroad := false, returneeRsBd := false,
    employerSeatInFbih := true, severalSources := true, balanceDue := true, exemptArt3 := false }

/-- The witness in words: st. 7 governs the balance (a čl. 2 st. 4 resident with income from several sources and tax
to pay, no čl. 3 exemption), and asks for it to be paid by the place of prebivalište, Bijeljina. A payment order of
income tax carries one of the 79 codes of tač. 12.2, each a municipality of the Federation, so no order pays by that
place. -/
theorem defect : ImpossibleDuty pay := by
  refine (impossibleDuty_iff (n := pay) rfl).2
    ⟨witness, ⟨⟨Or.inr ⟨Or.inr ⟨1, rfl⟩, rfl⟩, rfl, rfl, fun h => nomatch h⟩, ?_⟩, ?_⟩
  · intro e he hh
    simp only [pay, payAt, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion (hh : witness.exemptArt3 = true)
  · intro o ⟨_, hb⟩
    exact not_byPlace_of_not_fbih (fun c h => Place.noConfusion h) o hb

/-- Read as governing only taxpayers with a prebivalište in the Federation, the paragraph can be met in every
situation it governs. -/
theorem fbihDomicile_meetable : ¬ ImpossibleDuty (payAt .fbihDomicile) :=
  not_impossibleDuty_of_meetable (n := payAt .fbihDomicile) rfl fun _ ⟨⟨_, _, _, hd⟩, _⟩ =>
    meetable_of_inFbih (hd rfl)

end BihLaw.Findings.Bih0609
