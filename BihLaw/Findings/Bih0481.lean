import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0481: a prize in kind from a prize game: the organiser computes, withholds and remits the income tax (FBiH Zakon o porezu na dohodak čl. 34 st. 3 with čl. 23 st. 1 and 3) vs the organiser only computes it and the winner pays it before taking the prize, 'Izuzetno od odredbe člana 34. stav (3) Zakona' (Pravilnik o primjeni Zakona o porezu na dohodak čl. 64 st. 2)

Zakon o porezu na dohodak (FBiH; Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the Tax
Administration's unofficial consolidation, compared in MH-291 with the Government's copies of the law and the four
amending acts). čl. 34 is the text 65/13 čl. 5 wrote (2013); čl. 23 is the 10/08 text (no amending act names it). The
law applies from 1.1.2009 (čl. 53).
The Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21
with the seventeen amending rulebooks to 62/26, applied in `corpus/` from the Tax Administration's copies, MH-295),
adopted under čl. 48 tač. 1 of the law. The amending rulebooks change only st. 7 and 8 of čl. 64 (36/24 čl. 10, 101/24
čl. 1, 43/25 čl. 7, by the edit list in `scripts/corpus/amendments/`): st. 2 is the 48/21 text, in force since the
eighth day after its publication in 2021 (čl. 86). Formalized in MH-577.

Law čl. 4 tač. 5: income from 'učešća u nagradnim igrama i igrama na sreću' is taxed. čl. 23 st. 1: that income is
'vrijednost svake pojedinačne nagrade ili dobitka … koji je dobitniku isplaćen u novcu, proizvodu/ ima, uslugama i/ili u
pravima, osim nagrada i dobitaka iz člana 5. stav (1) tačka 10) i člana 6. stav (1) tačka 14) ovog zakona i dobitaka čija
pojedinačna vrijednost ne prelazi iznos od 100,00 KM.'; st. 3: for prizes in things, services or rights the base is the
market value. čl. 34 st. 1: the tax 'plaća se po odbitku primjenom stope 10%'; st. 3: 'Obračun i obustavu poreza na
dobitke od nagradnih igara i igara na sreću vrši organizator nagradnih igara odnosno priređivač igara na sreću pri
svakoj isplati dobitka fizičkom licu koje je ostvarilo dobitak, a obustavljeni porez su dužni uplatiti do 15. odnosno
posljednjeg dana u mjesecu u kojem je porez obustavljen.' čl. 48 tač. 1 delegates to the rulebook 'način utvrđivanja
porezne osnovice, oblik i način izdavanja porezne kartice, …, način vršenja godišnjeg obračuna …, te sačinjavanja i
podnošenja godišnje prijave'; not who withholds and remits.
Rulebook čl. 64 st. 2: 'Izuzetno od odredbe člana 34. stav (3) Zakona, kod ostvarenja nagrade ili dobitka od igara na
sreću u stvarima, pravima ili uslugama, organizator nagradne igre odnosno igre na sreću dužan je utvrditi poreznu
osnovicu i iznos poreza na ostvareni dobitak, a porezni obveznik koji je ostvario dobitak je dužan izvršiti uplatu
obračunatog poreza prije preuzimanja nagrade odnosno dobitka i organizatoru nagradnih igara, odnosno priređivaču igre na
sreću, dostaviti uplatnicu sa plaćenim porezom.'

Modelling choices.
* Situation: one prize or win paid to a natural person from a prize game or game of chance; whether it is in things,
  services or rights; its value in fening; whether it is one of the prizes the law takes out of income (čl. 5 st. 1
  tač. 10 quiz prizes, čl. 6 st. 1 tač. 14 promotional prizes of own products up to 1.000 KM). Conduct: whether the
  organiser withholds the tax and remits it itself.
* Law čl. 34 st. 3 is a duty of the organiser to withhold and remit ('vrši', 'dužni su uplatiti'), for every prize that
  is income under čl. 23 st. 1, prizes in kind included ('proizvodu/ ima, uslugama i/ili u pravima'; st. 3).
* Rulebook čl. 64 st. 2 is read as a permission for the organiser not to withhold and remit: its words derogate from
  law čl. 34 st. 3 ('Izuzetno od'), leave the organiser only the computation ('dužan je utvrditi poreznu osnovicu i
  iznos poreza') and put the payment on the winner ('dužan je izvršiti uplatu obračunatog poreza'). One tax is paid
  once; the organiser who remitted it as well would pay it twice. That the derogation releases the organiser is a
  reading of 'Izuzetno od'.
* The rulebook's words for the prize ('nagrade ili dobitka od igara na sreću') are read with its own addressee
  ('organizator nagradne igre odnosno igre na sreću') as covering prize games as well as games of chance; the witness is
  a prize game.
* The doubt: one may read law čl. 34 st. 3 as unworkable for prizes in kind (nothing in money to withhold from), so that
  the rulebook fills a gap. The law counts prizes in kind expressly, and the organiser can comply by collecting the tax
  before handing over the prize and remitting it itself; the finding holds on that reading.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`. A bylaw's 'izuzetno od' is no priority rule over its law.
-/

namespace BihLaw.Findings.Bih0481

/-- One prize or win from a prize game or game of chance, paid to a natural person in the Federation. -/
structure Prize where
  /-- The prize or win is paid to a natural person who won it in a prize game or game of chance. -/
  gameWin : Bool
  /-- It is in things, services or rights ('u stvarima, pravima ili uslugama'), not in money. -/
  inKind : Bool
  /-- Its value (market value for a prize in kind, law čl. 23 st. 3), in fening. -/
  valueFening : Nat
  /-- It is a prize the law takes out of income: čl. 5 st. 1 tač. 10 (quizzes) or čl. 6 st. 1 tač. 14 (promotional
  prizes of own products up to 1.000 KM). -/
  excludedPrize : Bool
  deriving Repr

/-- What the organiser does. -/
structure Conduct where
  /-- The organiser withholds the tax and remits it itself. -/
  organiserWithholdsAndRemits : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Law čl. 34 st. 3 with čl. 23 st. 1: "Obračun i obustavu poreza na dobitke od nagradnih igara i igara na sreću vrši
organizator nagradnih igara odnosno priređivač igara na sreću pri svakoj isplati dobitka fizičkom licu koje je ostvarilo
dobitak, a obustavljeni porez su dužni uplatiti …"; "… koji je dobitniku isplaćen u novcu, proizvodu/ ima, uslugama
i/ili u pravima, osim nagrada i dobitaka iz člana 5. stav (1) tačka 10) i člana 6. stav (1) tačka 14) ovog zakona i
dobitaka čija pojedinačna vrijednost ne prelazi iznos od 100,00 KM."

Conditions encoded: a win paid to a natural person from a prize game or game of chance, above 100,00 KM, not a prize the
law takes out of income; in money or in kind alike. Compliant: the organiser withholds and remits. -/
def organiserWithholds : Norm Prize Conduct :=
  { source := lawSrc "čl. 34 st. 3"
    scope := fun p => p.gameWin = true ∧ 10000 < p.valueFening ∧ p.excludedPrize = false
    deontic := .duty fun _ c => c.organiserWithholdsAndRemits = true }

/-- Rulebook čl. 64 st. 2: "Izuzetno od odredbe člana 34. stav (3) Zakona, kod ostvarenja nagrade ili dobitka od igara
na sreću u stvarima, pravima ili uslugama, organizator nagradne igre odnosno igre na sreću dužan je utvrditi poreznu
osnovicu i iznos poreza na ostvareni dobitak, a porezni obveznik koji je ostvario dobitak je dužan izvršiti uplatu
obračunatog poreza prije preuzimanja nagrade …"

Conditions encoded: a win from a prize game or game of chance in things, rights or services (the winner being the
taxpayer, so a taxable win). Allowed: the organiser does not withhold and remit (it computes; the winner pays). -/
def winnerPays : Norm Prize Conduct :=
  { source := rulebookSrc "čl. 64 st. 2"
    scope := fun p => p.gameWin = true ∧ p.inKind = true
    deontic := .permission fun _ c => c.organiserWithholdsAndRemits = false }

/-- Witness: a car worth 30.000,00 KM won in a retailer's prize game. -/
def witness : Prize := { gameWin := true, inKind := true, valueFening := 3000000, excludedPrize := false }

theorem collide : Collide winnerPays organiserWithholds witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: in 2026 a retailer in the Federation runs a prize game open to all customers and awards a car
with a market value of 30.000,00 KM to a natural person (not a quiz prize, not a promotional prize of its own products).
Under law čl. 34 st. 3 with čl. 23 st. 1 and 3 the retailer computes the 10 % tax (3.000,00 KM), withholds it at the
award and remits it by the 15th or the last day of the month. Under rulebook čl. 64 st. 2, which derogates from that
paragraph, the retailer only computes the tax; the winner pays it into the account before taking the car and hands the
retailer the payment slip, so the retailer does not withhold or remit. The rulebook allows what the law forbids. It is
a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict winnerPays organiserWithholds :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: for a prize in money the rulebook's paragraph does not govern; nothing collides. -/
theorem no_collision_in_money (p : Prize) (h : p.inKind = false) : ¬ Collide winnerPays organiserWithholds p := by
  intro ⟨⟨⟨_, hk⟩, _⟩, _, _⟩
  rw [h] at hk
  exact Bool.noConfusion hk

/-- Control: a prize of at most 100,00 KM is no income under law čl. 23 st. 1; nothing collides. -/
theorem no_collision_small (p : Prize) (h : p.valueFening ≤ 10000) : ¬ Collide winnerPays organiserWithholds p := by
  intro ⟨_, ⟨⟨_, hv, _⟩, _⟩, _⟩
  omega

/-- Control: a prize the law takes out of income (quiz, small promotional prize) is outside the law's paragraph. -/
theorem no_collision_excluded (p : Prize) (h : p.excludedPrize = true) : ¬ Collide winnerPays organiserWithholds p := by
  intro ⟨_, ⟨⟨_, _, he⟩, _⟩, _⟩
  rw [h] at he
  exact Bool.noConfusion he

end BihLaw.Findings.Bih0481
