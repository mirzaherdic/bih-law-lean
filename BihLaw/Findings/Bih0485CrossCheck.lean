import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0485, cross-check (MH-616)

Second formalization, written without reading `BihLaw.Findings.Bih0485` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The texts.**

* Zakon o porezu na dohodak (FBiH; Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; čl. 10 st. 4
  tač. 5 as 9/10 čl. 3 wrote it), čl. 10 st. 1: income from employment is the gross pay the employer pays "ili daje
  u stvarima, koristima, protuuslugama i/ili u vidu premija i drugih prihoda za rad"; st. 2 tač. 4: taxable are also
  "svi drugi prihodi na osnovu i u vezi sa nesamostalnom djelatnošću"; st. 4: "Prihodi koji ne ulaze u dohodak od
  nesamostalne djelatnosti i koji ne podliježu oporezivanju su: … 5) poklon(i) koje poslodavci daju zaposleniku
  jedanput ili više puta u toku poreznog perioda povodom državnih i/ili vjerskih praznika ili jubileja firme, čija
  ukupna vrijednost nije viša od 30% prosječne mjesečne neto plaće isplaćene u Federaciji prema posljednjem
  objavljenom podatku nadležnog organa za statistiku,". Čl. 9: the tax rate is 10%.
* Pravilnik o primjeni Zakona o porezu na dohodak (FBiH; Službene novine Federacije BiH 48/21 … 62/26; čl. 20 as
  85/23 čl. 1 replaced it, with the later edits applied in `corpus/`), čl. 20 st. 20: "Pokloni iz člana 10. stav
  (4) tačka 5) Zakona, koje poslodavci daju zaposleniku u novcu, stvarima, uslugama ili pravima, povodom državnih
  ili vjerskih praznika i/ili jubileja firme i sl., ne podliježu obračunavanju i plaćanju poreza na dohodak ako
  njihova ukupna vrijednost na godišnjem nivou nije veća od vrijednosti koja je jednaka iznosu 30% prosječne
  mjesečne plaće koju objavljuje Federalni zavod za statistiku za mjesec kada se daje poklon."

**Readings.**

1. *Two different bases.* The law's cap is 30% of the average monthly *net* pay by the *last published* figure;
   the rulebook's is 30% of the "prosječne mjesečne plaće" the Federal Statistics Office publishes *for the month
   the gift is given*. Whether the rulebook's "plaće" is gross or net, the text does not say (the same paragraph
   writes no "neto", and čl. 20 st. 7, 12, 13 and 15 write "neto" where they mean it); on the gross reading its base
   is always higher, on the net reading it is higher whenever the gift month's average exceeds the last published
   one. Both bases are facts of the situation (`netLastPublished`, `avgGiftMonth`, in fening); the witness takes a
   rulebook base above the law's, which both readings allow.
2. *A gift above the law's cap is taxable income from employment* (st. 1 "daje u stvarima", st. 2 tač. 4): the law's
   duty is to tax it, and st. 4 tač. 5 is its exception, kept as an `Exception`. "nije viša od" and "nije veća od"
   both include the cap; amounts are compared exactly in fening (value · 100 ≤ 30 · base).
3. *One gift in the year,* given in kind on a state holiday: the law's "ukupna vrijednost" over the tax period and
   the rulebook's "ukupna vrijednost na godišnjem nivou" are the same amount, and the occasion falls under both
   texts.
4. "ne podliježu obračunavanju i plaćanju poreza" allows the employer not to calculate and withhold the tax: a
   permission; the conduct is whether the gift is taxed.

**Priority.** An FBiH law and its implementing rulebook; neither yields (the rulebook implements st. 4 tač. 5 by
name; st. 2 tač. 1's reference to amounts "utvrđenih Pravilnikom" concerns "naknada, pomoći i sl.", not the gifts
of tač. 5, which the law caps itself). Different ranks: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0485CrossCheck

open BihLaw

/-- A gift an employer gives its employee, and the statistics that set the caps (amounts in fening). -/
structure Situation where
  /-- the recipient is the giver's employee ("zaposleniku") -/
  employee : Bool
  /-- the giver is the employer ("poslodavci daju") -/
  fromEmployer : Bool
  /-- given on a state or religious holiday or the firm's jubilee ("povodom državnih i/ili vjerskih praznika ili
  jubileja firme") -/
  holidayOrJubilee : Bool
  /-- total value of the gifts in the tax period (the year), in fening -/
  total : Nat
  /-- average monthly net pay in the Federation, last figure published by the statistics authority, in fening -/
  netLastPublished : Nat
  /-- average monthly pay the Federal Statistics Office publishes for the month the gift is given, in fening -/
  avgGiftMonth : Nat
  deriving Repr, DecidableEq

/-- Whether income tax is calculated and paid on the gift. -/
structure Conduct where
  taxed : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Zakon čl. 10 st. 1 and st. 2 tač. 4 with the exception of st. 4 tač. 5: what the employer gives the employee in
things for work is income from employment and taxable, except "poklon(i) koje poslodavci daju zaposleniku … povodom
državnih i/ili vjerskih praznika ili jubileja firme, čija ukupna vrijednost nije viša od 30% prosječne mjesečne
neto plaće isplaćene u Federaciji prema posljednjem objavljenom podatku nadležnog organa za statistiku".

Conditions encoded: an employer gives its employee a gift. Duty: tax it. Exception (st. 4 tač. 5): a holiday or
jubilee gift whose total is at most 30% of the last published average net pay. -/
def lawGift : Norm Situation Conduct :=
  { source := zakon "čl. 10 st. 4 tač. 5 (with st. 1, st. 2 tač. 4)",
    scope := fun s => s.employee = true ∧ s.fromEmployer = true,
    exceptions := [{ source := zakon "čl. 10 st. 4 tač. 5",
                     holds := fun s => s.holidayOrJubilee = true ∧ s.total * 100 ≤ 30 * s.netLastPublished }],
    deontic := .duty fun _ c => c.taxed = true }

/-- Pravilnik čl. 20 st. 20: "Pokloni … koje poslodavci daju zaposleniku u novcu, stvarima, uslugama ili pravima,
povodom državnih ili vjerskih praznika i/ili jubileja firme i sl., ne podliježu obračunavanju i plaćanju poreza na
dohodak ako njihova ukupna vrijednost na godišnjem nivou nije veća od vrijednosti koja je jednaka iznosu 30%
prosječne mjesečne plaće koju objavljuje Federalni zavod za statistiku za mjesec kada se daje poklon."

Conditions encoded: an employer's gift to its employee on a holiday or jubilee (the "i sl." can only widen the
occasions; the witness's state holiday is named), with an annual total of at most 30% of the published average
monthly pay for the gift month. Permission: do not tax it. No exception; no clause on priority. -/
def bylawGift : Norm Situation Conduct :=
  { source := pravilnik "čl. 20 st. 20",
    scope := fun s => s.employee = true ∧ s.fromEmployer = true ∧ s.holidayOrJubilee = true ∧
      s.total * 100 ≤ 30 * s.avgGiftMonth,
    deontic := .permission fun _ c => c.taxed = false }

/-- A gift in kind worth 500 KM on a state holiday, the only gift of the year; the last published average net pay is
1.200 KM (cap 360 KM), the average pay published for the gift month 1.800 KM (cap 540 KM). -/
def witness : Situation :=
  { employee := true, fromEmployer := true, holidayOrJubilee := true, total := 50000,
    netLastPublished := 120000, avgGiftMonth := 180000 }

theorem law_applies : lawGift.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawGift, List.mem_singleton] at he
  subst he
  intro ⟨_, h⟩
  exact absurd h (by decide)

theorem bylaw_applies : bylawGift.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩

/-- Wherever the gift exceeds the law's cap but not the rulebook's, the rulebook lets it go untaxed and the law
taxes it. -/
theorem clash : Deontic.Clash bylawGift.deontic lawGift.deontic witness :=
  ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩

theorem unsettled : ¬ Settled bylawGift lawGift ∧ ¬ Settled lawGift bylawGift :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: an employer gives its employee a gift in kind worth 500 KM on a state holiday, the only gift that
year. The law's cap, 30% of the last published average net pay of 1.200 KM, is 360 KM: the gift is taxable income.
The rulebook's cap, 30% of the average monthly pay of 1.800 KM published for the gift month, is 540 KM: no tax. A
law and its bylaw, neither yielding: genuine. -/
theorem conflict : GenuineConflict bylawGift lawGift :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- When the rulebook's base is not above the law's, a gift within the rulebook's cap is within the law's too: the
law's exception defeats it and there is no collision. The conflict needs the rulebook's base to be higher. -/
theorem no_collision_of_base_le (s : Situation) (h : s.avgGiftMonth ≤ s.netLastPublished) :
    ¬ Collide bylawGift lawGift s := by
  intro ⟨⟨⟨_, _, hh, hc⟩, _⟩, ⟨_, hl⟩, _⟩
  exact hl _ (List.mem_singleton.2 rfl) ⟨hh, by omega⟩

/-- A gift of 300 KM is within both caps: no collision. -/
theorem no_collision_small : ¬ Collide bylawGift lawGift { witness with total := 30000 } := by
  intro ⟨_, ⟨_, hl⟩, _⟩
  exact hl _ (List.mem_singleton.2 rfl) ⟨rfl, by decide⟩

end BihLaw.Findings.Bih0485CrossCheck
