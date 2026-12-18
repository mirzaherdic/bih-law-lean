import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0481, cross-check (MH-582)

Second formalization, written without reading `BihLaw.Findings.Bih0481` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13):

* čl. 23 st. 1: "Dohodak od nagradnih igara i igara na sreću čini vrijednost svake pojedinačne nagrade ili
  dobitka ostvarenog učešćem u nagradnim igrama i igrama na sreću koji je dobitniku isplaćen u novcu, proizvodu/
  ima, uslugama i/ili u pravima, osim nagrada i dobitaka iz člana 5. stav (1) tačka 10) i člana 6. stav (1)
  tačka 14) ovog zakona i dobitaka čija pojedinačna vrijednost ne prelazi iznos od 100,00 KM."
* čl. 23 st. 2: the base is each prize "čija je vrijednost veća od 100,00 KM, odnosno dobitak ostvaren učešćem
  u nagradnim igrama u skladu sa članom 6. stav (1) tačka 14) ovog zakona, čija je pojedinačna vrijednost veća od
  1.000,00 KM"; st. 3: for prizes in things, services or rights the base is their market value.
* čl. 5 st. 1 tač. 10 (prizes "za pokazano znanje u kvizovima i drugim sličnim takmičenjima") and čl. 6 st. 1
  tač. 14 (prizes of advertising prize games of companies, only their own products, "ukoliko tržišna vrijednost
  takvog dobitka nije veća od 1.000,00 KM") are left out of the income.
* čl. 34 st. 1: the tax "plaća se po odbitku primjenom stope 10%".
* čl. 34 st. 3: "Obračun i obustavu poreza na dobitke od nagradnih igara i igara na sreću vrši organizator
  nagradnih igara odnosno priređivač igara na sreću pri svakoj isplati dobitka fizičkom licu koje je ostvarilo
  dobitak, a obustavljeni porez su dužni uplatiti do 15. odnosno posljednjeg dana u mjesecu u kojem je porez
  obustavljen."

*Reading.* Čl. 23 st. 1 calls the handing over of a prize in products, services or rights an "isplata" too
("isplaćen u … proizvodu/ima, uslugama i/ili u pravima"), so čl. 34 st. 3 covers prizes in kind: the organizer
calculates and withholds the tax at each payment to a natural person and pays it in. The law names no other payer.
Encoded as the organizer's duty to pay the tax in. (For a prize in kind the organizer can comply: it collects
the tax from the winner, or bears it, and pays it; `law_compliable`.)

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21, 77/21, 20/22,
57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26), čl. 64
st. 2: "Izuzetno od odredbe člana 34. stav (3) Zakona, kod ostvarenja nagrade ili dobitka od igara na sreću u
stvarima, pravima ili uslugama, organizator nagradne igre odnosno igre na sreću dužan je utvrditi poreznu
osnovicu i iznos poreza na ostvareni dobitak, a porezni obveznik koji je ostvario dobitak je dužan izvršiti
uplatu obračunatog poreza prije preuzimanja nagrade odnosno dobitka i organizatoru nagradnih igara, odnosno
priređivaču igre na sreću, dostaviti uplatnicu sa plaćenim porezom."

*Reading.* For a prize in kind the organizer only calculates; the winner pays the tax in and shows the organizer
the payment slip. The organizer is relieved of paying in: encoded as a permission for the organizer not to pay
the tax in, the winner paying it. The bylaw says it departs from the law ("Izuzetno od odredbe člana 34. stav
(3) Zakona"): encoded as `overrides` of that provision, which has no effect across ranks (`PrevailsBy .express`
needs the same rank), as the theorem `unsettled` shows.

**Conduct.** Who pays the tax on the prize in: the organizer, or the winner directly.
-/

namespace BihLaw.Findings.Bih0481CrossCheck

open BihLaw

inductive Game where
  | prizeGame
  | gameOfChance
  deriving Repr, DecidableEq

/-- A prize won in a prize game or a game of chance. -/
structure Situation where
  game : Game
  /-- the winner is a natural person (čl. 34 st. 3 "fizičkom licu") -/
  winnerNatural : Bool
  /-- the prize is given in things, rights or services, not in money -/
  inKind : Bool
  /-- its market value, in fening (čl. 23 st. 3) -/
  valueFening : Nat
  /-- a prize for knowledge shown in a quiz or a similar competition (čl. 5 st. 1 tač. 10) -/
  quiz : Bool
  /-- a prize of a company's advertising prize game, only its own products (čl. 6 st. 1 tač. 14) -/
  ownProductPromotion : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the organizer pays the tax in (after withholding or collecting it) -/
  organizerPaysIn : Bool
  /-- the winner pays the tax in himself before taking the prize -/
  winnerPaysIn : Bool
  deriving Repr, DecidableEq

/-- Čl. 23 st. 1 and 2 with čl. 5 st. 1 tač. 10 and čl. 6 st. 1 tač. 14: the prize is taxable income. -/
def Taxable (s : Situation) : Prop :=
  s.quiz = false ∧ 10000 < s.valueFening ∧ (s.ownProductPromotion = true → 100000 < s.valueFening)

instance (s : Situation) : Decidable (Taxable s) := by unfold Taxable; infer_instance

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, " ++
      "57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26", article }

/-- ZPDohodak čl. 34 st. 3 (with čl. 23 st. 1): "Obračun i obustavu poreza na dobitke od nagradnih igara …
vrši organizator nagradnih igara … pri svakoj isplati dobitka fizičkom licu …, a obustavljeni porez su dužni
uplatiti". Conditions: a taxable prize paid to a natural person. Duty: the organizer pays the tax in. -/
def lawOrganizerPays : Norm Situation Conduct :=
  { source := zpd "čl. 34 st. 3",
    scope := fun s => s.winnerNatural = true ∧ Taxable s,
    deontic := .duty fun _ c => c.organizerPaysIn = true }

/-- Pravilnik čl. 64 st. 2: "kod ostvarenja nagrade ili dobitka od igara na sreću u stvarima, pravima ili
uslugama … porezni obveznik koji je ostvario dobitak je dužan izvršiti uplatu obračunatog poreza prije
preuzimanja nagrade". Conditions: a taxable prize in kind won by a natural person (the taxpayer). Permission:
the organizer does not pay the tax in; the winner pays it. Its "Izuzetno od odredbe člana 34. stav (3) Zakona"
is the `overrides` clause. -/
def bylawWinnerPays : Norm Situation Conduct :=
  { source := pravilnik "čl. 64 st. 2",
    scope := fun s => s.winnerNatural = true ∧ s.inKind = true ∧ Taxable s,
    overrides := fun src => src.act = "Zakon o porezu na dohodak" ∧ src.article = "čl. 34 st. 3",
    deontic := .permission fun _ c => c.organizerPaysIn = false ∧ c.winnerPaysIn = true }

/-- A company's advertising prize game gives a natural person a car worth 20.000 KM (not its own product, not a
quiz). -/
def witness : Situation :=
  { game := .prizeGame, winnerNatural := true, inKind := true, valueFening := 2000000, quiz := false,
    ownProductPromotion := false }

theorem witness_taxable : Taxable witness := by decide

/-- The winner paying and the organizer not: allowed by the bylaw, against the law. -/
theorem clash (s : Situation) : Deontic.Clash lawOrganizerPays.deontic bylawWinnerPays.deontic s :=
  ⟨⟨false, true⟩, ⟨rfl, rfl⟩, Bool.false_ne_true⟩

/-- The bylaw's "izuzetno od" cannot settle the pair: an `overrides` clause works within one rank only, and
neither norm yields. -/
theorem unsettled :
    ¬ Settled lawOrganizerPays bylawWinnerPays ∧ ¬ Settled bylawWinnerPays lawOrganizerPays :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a car worth 20.000 KM won by a natural person in an advertising prize game. It is taxable
income (čl. 23 st. 1, above 100 KM, no exemption), so ZPDohodak čl. 34 st. 3 requires the organizer to withhold
and pay in the 10 % tax; Pravilnik čl. 64 st. 2 has the winner pay it in before taking the car and leaves the
organizer only to calculate it. A bylaw against its law: genuine. -/
theorem conflict : GenuineConflict lawOrganizerPays bylawWinnerPays :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, witness_taxable⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, witness_taxable⟩, clash witness⟩,
    unsettled⟩

/-- Control: the law's duty can be met for a prize in kind (the organizer pays the tax in, having collected it
from the winner or bearing it): the pair is no impossible duty answered by the bylaw. -/
theorem law_compliable :
    ∃ c : Conduct, c.organizerPaysIn = true := ⟨⟨true, false⟩, rfl⟩

/-- Control: a prize in money falls outside the bylaw; no collision. -/
theorem no_collision_money :
    ¬ Collide lawOrganizerPays bylawWinnerPays { witness with inKind := false } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: a prize of 100 KM or less is no income (čl. 23 st. 1); no collision. -/
theorem no_collision_small :
    ¬ Collide lawOrganizerPays bylawWinnerPays { witness with valueFening := 10000 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0481CrossCheck
