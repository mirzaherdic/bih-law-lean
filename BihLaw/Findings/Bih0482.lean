import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0482: a resident without a Porezna kartica claims the basic personal deduction in the annual return: allowed (FBiH Zakon o porezu na dohodak čl. 24 st. 1) vs only with a tax card obtained from the Tax Administration (Pravilnik o primjeni Zakona o porezu na dohodak čl. 65 st. 1, with čl. 67 st. 4)

Zakon o porezu na dohodak (FBiH; Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the Tax
Administration's unofficial consolidation, compared article by article with the Government's copies of the law and its
four amending acts). Čl. 24 is the text 7/13 čl. 8 wrote (`meta.json`); čl. 28 and čl. 48 are the 10/08 text, applied
since 1.1.2009 (čl. 53); 7/13 and 65/13 are the last amendments the gazette's act lists show (checked 2026-12-14). The
Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21,
77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26;
48/21 with the seventeen amending rulebooks applied in `corpus/`), adopted under čl. 48 tač. 1 of the law, in force on
the eighth day after its publication in June 2021 (čl. 86). The only amendment to čl. 65–67 replaces čl. 65 st. 5 (85/23
čl. 5), so čl. 65 st. 1 and čl. 67 st. 4 are the 48/21 text. Formalized in MH-567.

Law čl. 24 st. 1: 'Prema članu 4. ovog Zakona, rezidentnim poreznim obveznicima iz člana 2. st. (3) i (4) ovog Zakona,
ukupan iznos ostvarenog dohotka umanjuje se za osnovni lični odbitak u visini od 3.600,00 KM za porezni period za koji
postoji obaveza plaćanja poreza.' čl. 28 st. 1: 'Pravo na umanjenje osnovice za obračun mjesečne akontacije poreza na
dohodak, u skladu sa članom 24. st. od (1) do (6) ovog Zakona, zaposlenik stiče na osnovu svoje porezne kartice, koju je
poslodavcu … dostavio pri zasnivanju radnog odnosa. Na lični zahtjev zaposlenika poreznu karticu sa utvrđenim faktorom
njegovog ličnog odbitka besplatno izdaje Porezna uprava.' čl. 32 st. 1: the monthly advance on rental income 'Kod
utvrđivanja akontacije poreza ne uzima se u obzir lični odbitak poreznog obveznika.' čl. 48 tač. 1: the rulebook
prescribes 'oblik i način izdavanja porezne kartice … način vršenja godišnjeg obračuna poreza na dohodak'.
Rulebook čl. 65 st. 1: 'Na osnovu člana 24. Zakona, obveznici poreza na dohodak – rezidenti Federacije, imaju pravo na
osnovni lični odbitak i lične odbitke … ukoliko su od Porezne uprave pribavili svoju Poreznu karticu (Obrazac PK–1002).'
čl. 67 st. 4, for a taxpayer whose only income was from letting property: 'Po isteku godine za taj porezni period
obveznik može, ukoliko je od Porezne uprave pribavio svoju Poreznu karticu (Obrazac PK– 1002), utvrditi lični odbitak i
za isti umanjiti poreznu osnovicu i tako ostvariti pravo na povrat više plaćene akontacije poreza na dohodak od
imovine.'

Modelling choices.
* Situation: a natural person in one tax period: whether a resident under law čl. 2 st. 3 or 4; whether tax is owed on
  income that enters the annual computation (not only income taxed finally at source 'bez prava na lični odbitak', čl. 32
  st. 2 and 3); whether the person obtained a Porezna kartica from the Tax Administration. Conduct: whether the person
  reduces the annual tax base by the basic personal deduction.
* Law čl. 24 st. 1 is read as a permission to the taxpayer: the income 'umanjuje se' by 3.600,00 KM. Read as a duty on
  the Tax Administration to apply it, it collides all the more. The law ties the card to the employer's monthly
  advance only (čl. 28 st. 1, 'mjesečne akontacije'); čl. 48 lets the minister prescribe the card's form and the way it
  is issued, not a condition of the right.
* Rulebook čl. 65 st. 1 is read *a contrario* as a prohibition: the right exists 'ukoliko su … pribavili svoju Poreznu
  karticu', so without the card the deduction may not be claimed; čl. 67 st. 4 says the same for the case of the witness.
  The other reading, that the card only proves the deduction factor, is not followed: for the basic deduction nothing
  is to be proved beyond residence, and the words make the card a condition.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0482

/-- A natural person's position in one tax period, at the annual computation. -/
structure Person where
  /-- A resident taxpayer under law čl. 2 st. 3 or 4. -/
  resident : Bool
  /-- Tax is owed for the period on income that enters the annual computation. -/
  taxOwedOnAnnualIncome : Bool
  /-- The person obtained a Porezna kartica (Obrazac PK-1002) from the Tax Administration. -/
  hasTaxCard : Bool
  deriving Repr

/-- What the person does in the annual return. -/
structure Claim where
  /-- The person reduces the annual tax base by the basic personal deduction. -/
  claimsBasicDeduction : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Law čl. 24 st. 1: "… rezidentnim poreznim obveznicima iz člana 2. st. (3) i (4) ovog Zakona, ukupan iznos
ostvarenog dohotka umanjuje se za osnovni lični odbitak u visini od 3.600,00 KM za porezni period za koji postoji obaveza
plaćanja poreza."

Conditions encoded: a resident of čl. 2 st. 3 or 4; tax owed for the period on income in the annual computation.
Allowed: claiming the basic deduction. -/
def basicDeduction : Norm Person Claim :=
  { source := lawSrc "čl. 24 st. 1"
    scope := fun p => p.resident = true ∧ p.taxOwedOnAnnualIncome = true
    deontic := .permission fun _ c => c.claimsBasicDeduction = true }

/-- Rulebook čl. 65 st. 1 (a contrario): "… obveznici poreza na dohodak – rezidenti Federacije, imaju pravo na osnovni
lični odbitak … ukoliko su od Porezne uprave pribavili svoju Poreznu karticu (Obrazac PK–1002)."

Conditions encoded: a resident taxpayer with income in the annual computation who has not obtained a tax card.
Compliant: the basic deduction is not claimed. -/
def onlyWithCard : Norm Person Claim :=
  { source := rulebookSrc "čl. 65 st. 1 (a contrario)"
    scope := fun p => p.resident = true ∧ p.taxOwedOnAnnualIncome = true ∧ p.hasTaxCard = false
    deontic := .duty fun _ c => c.claimsBasicDeduction = false }

/-- Witness: a resident whose only income in the year is rent from a flat, with no tax card. -/
def witness : Person := { resident := true, taxOwedOnAnnualIncome := true, hasTaxCard := false }

theorem collide : Collide basicDeduction onlyWithCard witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a person domiciled in Sarajevo (law čl. 2 st. 3 tač. 1) whose only income in 2025 is the rent
from a flat let on a long lease, not to tourists, pays the monthly advance of law čl. 32 st. 1 (computed without the
personal deduction) and files the annual return. The person never asked the Tax Administration for a Porezna kartica.
Law čl. 24 st. 1 reduces the year's income by the basic personal deduction of 3.600,00 KM; rulebook čl. 65 st. 1 and
čl. 67 st. 4 give the deduction, and with it the refund of the advance paid on that amount, only to one who obtained the
card. The rulebook forbids what the law allows. It is a bylaw of the law and neither yields, so no reconciling rule
decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict basicDeduction onlyWithCard :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a resident who has obtained the card is outside the rulebook's condition; nothing collides. -/
theorem no_collision_with_card (p : Person) (h : p.hasTaxCard = true) :
    ¬ Collide basicDeduction onlyWithCard p := by
  intro ⟨_, ⟨⟨_, _, hc⟩, _⟩, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

/-- Control: a non-resident has no basic deduction under the law (and is outside the rulebook's paragraph). -/
theorem no_collision_if_nonresident (p : Person) (h : p.resident = false) :
    ¬ Collide basicDeduction onlyWithCard p := by
  intro ⟨⟨⟨hr, _⟩, _⟩, _, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

end BihLaw.Findings.Bih0482
