import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0485: an employer gives an employee a New Year gift worth more than 30 % of the last published average monthly net pay but not more than 30 % of the average monthly pay the Federal statistics office publishes for the month of the gift: the gift is not taxed (FBiH Pravilnik o primjeni Zakona o porezu na dohodak čl. 20 st. 20) vs the gift is employment income and taxed (Zakon o porezu na dohodak čl. 10 st. 4 tač. 5, a contrario, with st. 1)

Federation: Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the Tax
Administration's unofficial consolidation, compared in MH-291 with the texts on the Government's register) and the
Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21, …,
62/26). Formalized in MH-613.

Dates. Law čl. 10 st. 4 tač. 5 is the text 9/10 čl. 3 wrote (`meta.json` notes: '9/10 čl. 3 replaces čl. 10 st. 4
tač. 5'); no later act touched it. Rulebook čl. 20 st. 20 is the text of 85/23 čl. 1, which replaced the whole of čl. 20; the later edits
of čl. 20 (97/23, 33/25, 43/25, 9/26) change st. 2, 3, 8–11 and 17, not st. 20. Both texts govern a gift given in
December 2026, the witness.

Delegation. Law čl. 48 tač. 1: the Minister issues the 'Pravilnik o primjeni Zakona o porezu na dohodak, kojim će se
detaljnije propisati način utvrđivanja porezne osnovice, …'. Law čl. 5 tač. 11 and čl. 10 st. 2 tač. 1 leave to the
rulebook the amounts of 'naknada, pomoći i/ili nagrada' ('najviše do iznosa utvrđenog Pravilnikom', 'iznad iznosa
utvrđenih Pravilnikom'). Gifts are not among them: čl. 10 st. 4 tač. 5 fixes their ceiling itself, and the rulebook's
st. 20 cites it ('Pokloni iz člana 10. stav (4) tačka 5) Zakona'). So the law's ceiling does not yield to the rulebook.
Zakon o Poreznoj upravi FBiH čl. 2 st. 1 (priority of that law in procedural areas) does not reach an exemption.

The texts.
* Law čl. 10 st. 1: income from employment includes what the employer 'daje u stvarima, koristima, protuuslugama i/ili u
  vidu premija'. St. 4: 'Prihodi koji ne ulaze u dohodak od nesamostalne djelatnosti i koji ne podliježu oporezivanju
  su: … 5) poklon(i) koje poslodavci daju zaposleniku jedanput ili više puta u toku poreznog perioda povodom državnih
  i/ili vjerskih praznika ili jubileja firme, čija ukupna vrijednost nije viša od 30% prosječne mjesečne neto plaće
  isplaćene u Federaciji prema posljednjem objavljenom podatku nadležnog organa za statistiku'. Čl. 27 st. 1: the advance
  tax is calculated and withheld 'pri svakoj isplati plaće i/ili oporezive naknade'.
* Rulebook čl. 20 st. 20: 'Pokloni iz člana 10. stav (4) tačka 5) Zakona, koje poslodavci daju zaposleniku u novcu,
  stvarima, uslugama ili pravima, povodom državnih ili vjerskih praznika i/ili jubileja firme i sl., ne podliježu
  obračunavanju i plaćanju poreza na dohodak ako njihova ukupna vrijednost na godišnjem nivou nije veća od vrijednosti
  koja je jednaka iznosu 30% prosječne mjesečne plaće koju objavljuje Federalni zavod za statistiku za mjesec kada se
  daje poklon.' The same article writes 'prosječne neto plaće' where it means the net figure (st. 7, 12, 13, 15) and
  'prosječne mjesečne plaće' without 'neto' in st. 14, 18 and 20.

Readings the proof rests on.
* **Net or gross (`Reading`).** 'prosječne mjesečne plaće' in st. 20 may be the net figure (`Reading.net`, the law's
  measure, which the rulebook means to apply) or the gross figure (`Reading.gross`; the article writes 'neto' wherever it
  means net, and not here). The result does not turn on it: on both readings the gift of the witness collides
  (`conflict`, `conflict_on_gross`), because the figures compared differ in their **month** as well. The law takes the
  figure last published (on the day the gift is given, when the tax is withheld, čl. 27 st. 1); the rulebook the figure
  for the month of the gift, which the office publishes later. The words 'za mjesec kada se daje poklon' leave no room
  for applying the last published figure instead; a practice that does so follows the law, not the rulebook.
* Law čl. 10 st. 4 tač. 5 is read a contrario with st. 1: gifts on those occasions whose total value is higher than the
  ceiling are not within tač. 5 and are income from employment, on which the employer withholds the tax (čl. 27 st. 1).
  Whether the whole gift or only the excess is then taxed does not matter: some tax is due.
* 'nije viša od' / 'nije veća od' are both read inclusive: a value equal to 30 % of the figure is within the ceiling.
  30 % of an amount in fening is compared exactly (`100 · value ≤ 30 · figure`), with no rounding.

Modelling choices.
* Situation: gifts an employer gives an employee in one tax period on state or religious holidays (the occasion both
  texts name, a restriction of the type); their total value; the average monthly net pay by the figure last published
  when the gift is given; the office's average monthly net and gross pay for the month of the gift. All amounts in
  fening (`BihLaw.Patterns.Numeric`). Conduct: whether the gift is taxed (tax calculated and withheld on it).
* The witness's statistical figures are illustrative, not the office's published data (which are not in `corpus/`);
  `collide_iff` gives the exact condition for any figures.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0485

open BihLaw BihLaw.Patterns

/-- Which figure 'prosječne mjesečne plaće' in rulebook čl. 20 st. 20 names. -/
inductive Reading where
  /-- The average monthly net pay. -/
  | net
  /-- The average monthly gross pay. -/
  | gross
  deriving Repr, DecidableEq

/-- Gifts an employer gives an employee in one tax period on state or religious holidays, and the pay figures. -/
structure Gift where
  /-- Total value of the gifts in the tax period. -/
  value : Qty .fening
  /-- Average monthly net pay paid in the Federation, by the figure last published when the gift is given. -/
  lastPublishedNet : Qty .fening
  /-- Average monthly net pay the Federal statistics office publishes for the month of the gift. -/
  giftMonthNet : Qty .fening
  /-- Average monthly gross pay the office publishes for the month of the gift. -/
  giftMonthGross : Qty .fening
  deriving Repr

/-- The rulebook's figure on each reading. -/
def figure : Reading → Gift → Qty .fening
  | .net, s => s.giftMonthNet
  | .gross, s => s.giftMonthGross

/-- What the employer does. -/
structure Taxing where
  /-- Tax is calculated and withheld on the gift. -/
  taxed : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Law čl. 10 st. 4 tač. 5 (a contrario, with st. 1 and čl. 27 st. 1): gifts are exempt only if their total value "nije
viša od 30% prosječne mjesečne neto plaće isplaćene u Federaciji prema posljednjem objavljenom podatku nadležnog organa
za statistiku".

Conditions encoded: total value above 30 % of the last published average net pay (`30 · figure < 100 · value`).
Compliant: the gift is taxed. -/
def lawCeiling : Norm Gift Taxing :=
  { source := lawSrc "čl. 10 st. 4 tač. 5 (a contrario)"
    scope := fun s => 30 * s.lastPublishedNet.val < 100 * s.value.val
    deontic := .duty fun _ a => a.taxed = true }

/-- Rulebook čl. 20 st. 20: gifts "ne podliježu obračunavanju i plaćanju poreza na dohodak ako njihova ukupna vrijednost
na godišnjem nivou nije veća od vrijednosti koja je jednaka iznosu 30% prosječne mjesečne plaće koju objavljuje
Federalni zavod za statistiku za mjesec kada se daje poklon."

Conditions encoded: total value at most 30 % of the office's figure for the month of the gift (net or gross by the
reading; `100 · value ≤ 30 · figure`). Allowed: the gift is not taxed. -/
def rulebookCeiling (r : Reading) : Norm Gift Taxing :=
  { source := rulebookSrc "čl. 20 st. 20"
    scope := fun s => 100 * s.value.val ≤ 30 * (figure r s).val
    deontic := .permission fun _ a => a.taxed = false }

/-- The two collide exactly when the value lies above the law's ceiling and within the rulebook's. -/
theorem collide_iff (r : Reading) (s : Gift) :
    Collide lawCeiling (rulebookCeiling r) s ↔
      30 * s.lastPublishedNet.val < 100 * s.value.val ∧ 100 * s.value.val ≤ 30 * (figure r s).val := by
  constructor
  · intro ⟨⟨hl, _⟩, ⟨hr, _⟩, _⟩
    exact ⟨hl, hr⟩
  · intro ⟨hl, hr⟩
    exact ⟨Norm.applies_of_no_exceptions rfl hl, Norm.applies_of_no_exceptions rfl hr,
      ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩

/-- Witness (illustrative figures): a gift of 440,00 KM; last published average net pay 1.400,00 KM (ceiling 420,00 KM);
the office's figures for the month of the gift 1.500,00 KM net (ceiling 450,00 KM) and 2.300,00 KM gross (ceiling
690,00 KM). -/
def witness : Gift :=
  { value := km 440, lastPublishedNet := km 1400, giftMonthNet := km 1500, giftMonthGross := km 2300 }

/-- The witness in words: on 28 December 2026 an employer in Mostar gives each employee a New Year gift voucher of
440,00 KM, the only gift of the year. The last figure the statistics office has published by then puts the average
monthly net pay at 1.400,00 KM, so the law's ceiling is 420,00 KM; the figure the office later publishes for December is
1.500,00 KM net (2.300,00 KM gross), so the rulebook's ceiling is 450,00 KM (690,00 KM). Law čl. 10 st. 4 tač. 5: the
gift is above the ceiling, so it is employment income and the employer must withhold the tax. Rulebook čl. 20 st. 20:
the gift is within the ceiling and not taxed. The rulebook allows what the law forbids. It is a bylaw of the law and
neither yields, so no reconciling rule decides (*lex superior* names the law). Proved on the net reading; the gross
reading gives the same (`conflict_on_gross`). -/
theorem conflict : GenuineConflict lawCeiling (rulebookCeiling .net) :=
  ⟨witness, (collide_iff .net witness).2 ⟨by decide, by decide⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the gross reading the same witness collides. -/
theorem conflict_on_gross : GenuineConflict lawCeiling (rulebookCeiling .gross) :=
  ⟨witness, (collide_iff .gross witness).2 ⟨by decide, by decide⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the rulebook's figure is not above the last published net figure, nothing collides: the rulebook's
ceiling is then no higher than the law's. -/
theorem no_collision_if_figure_not_higher (r : Reading) (s : Gift)
    (h : (figure r s).val ≤ s.lastPublishedNet.val) : ¬ Collide lawCeiling (rulebookCeiling r) s := by
  intro hc
  have ⟨hl, hr⟩ := (collide_iff r s).1 hc
  omega

/-- Control: a gift within the law's ceiling is exempt under both; nothing collides. -/
theorem no_collision_within_law (r : Reading) (s : Gift)
    (h : 100 * s.value.val ≤ 30 * s.lastPublishedNet.val) : ¬ Collide lawCeiling (rulebookCeiling r) s := by
  intro hc
  have ⟨hl, _⟩ := (collide_iff r s).1 hc
  omega

end BihLaw.Findings.Bih0485
