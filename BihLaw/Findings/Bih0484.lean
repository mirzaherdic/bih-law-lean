import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0484: a spouse employed all year with an own Porezna kartica and income within 3.600 KM: a dependant whose 0,5 deduction the other spouse may claim (FBiH Zakon o porezu na dohodak čl. 24 st. 2 tač. 1 and st. 3) vs never a dependant (Pravilnik o primjeni Zakona o porezu na dohodak čl. 68 st. 1)

Federation of BiH: Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the Tax
Administration's unofficial consolidation, compared in MH-291 with the Government's copies of the five acts) and the
Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dohodak (48/21 with seventeen amending rulebooks to
62/26 applied in `corpus/`). Formalized in MH-597.

Delegation, read first. Law čl. 48: 'Ministar će … donijeti sljedeće podzakonske akte: 1) Pravilnik o primjeni Zakona o
porezu na dohodak, kojim će se detaljnije propisati način utvrđivanja porezne osnovice, oblik i način izdavanja porezne
kartice, oblik, sadržaj i način vođenja poslovnih knjiga i evidencija, način vršenja godišnjeg obračuna poreza na
dohodak, te sačinjavanja i podnošenja godišnje prijave'. Law čl. 28 st. 1: the Porezna uprava issues the card 'sa
utvrđenim faktorom njegovog ličnog odbitka' on the employee's request. Rulebook čl. 1 st. 1: it prescribes 'detaljnije'
the application of the law. None of this lets the rulebook add a condition to who is a dependant, which law čl. 24
st. 3 itself defines; no clause of the law yields to the rulebook (`yields` unset).

The law. Čl. 24 st. 2: 'Rezidentni porezni obveznici iz člana 2. st. (3) i (4) ovog Zakona, mogu odbiti i lični
odbitak: 1) 0,5 osnovnog ličnog odbitka iz stava (1) ovog člana za izdržavanog bračnog druga, kao i za bivšeg bračnog
druga kojem plaća alimentaciju, …'. St. 3: 'Izdržavanim članovima uže porodice i izdržavanom djecom iz stava (2) ovog
člana smatraju se fizička lica čiji dohodak i drugi prihodi koji se, u smislu ovog Zakona, ne smatraju dohotkom, u
godini za koju se utvrđuje porez na dohodak ne prelaze iznos osnovnog ličnog odbitka iz stava (1) ovog člana.' St. 1:
the basic deduction is 3.600,00 KM for the tax period (pro rata for a shorter one). Every other condition of čl. 24 was
read: st. 4 (sum and equal split among several who support), st. 5 (who counts as a child and as another member), st. 6
(the period in which the person is supported), st. 7–9 (health costs and housing interest) add none for a spouse.
Čl. 24 was last replaced by 7/13 čl. 8 (9/10 čl. 5 before it); in force since 2013.

The rulebook. Čl. 68 st. 1: 'Fizičko lice – rezident Federacije iz člana 2. st. (3) i (4) Zakona, koje je od početka do
kraja poreznog perioda imalo status zaposlenika i kao takvo ima svoju Poreznu karticu (Obrazac PK–1002), ne može se u
istom poreznom periodu smatrati i tretirati izdržavanim licem u smislu člana 24. stav (3) Zakona.' St. 2: such an
employee earning less than 300,00 KM a month 'može se prijaviti i smatrati izdržavanim licem kod člana uže porodice sa
kojim živi u zajedničkom domaćinstvu, ukoliko nije kod Porezne uprave pribavio svoju Poreznu karticu'. Čl. 68 is the
48/21 text (no amending rulebook touches it); in force since June 2021 (čl. 86).

Readings the proof rests on.
* Law čl. 24 st. 3 defines a dependant by income alone ('smatraju se fizička lica čiji dohodak i drugi prihodi …'); it
  does not ask whether the person holds a card or is employed. The 0,5 deduction for a dependent spouse is a right
  ('mogu odbiti'): a permission.
* Rulebook čl. 68 st. 1 forbids treating the person as a dependant 'u smislu člana 24. stav (3) Zakona', so no one may
  claim the dependant's deduction for that person: a prohibition.
* Čl. 68 st. 2 does not remove the witness: it lets an employee **without** a card be a dependant; the witness has a
  card, and a choice the person could have made earlier (not to obtain one) does not make the law's condition
  narrower. The law ties nothing to the card.
* Amounts in fening; 'ne prelaze iznos osnovnog ličnog odbitka' includes 3.600,00 KM itself.
* Zakon o Poreznoj upravi Federacije BiH čl. 2 st. 1 (priority in procedural matters) says nothing on dependants, and
  law čl. 51 orders this law against other laws, not against its rulebook; neither decides the case.

Modelling choices.
* Situation: a resident taxpayer (law čl. 2 st. 3 or 4) and the taxpayer's spouse in one calendar-year tax period: the
  spouse is a resident, employed from the start to the end of the period, holds an own card, and has an income and
  other receipts not deemed income in the year (fening). Conduct: whether the taxpayer deducts 0,5 of the basic
  deduction for the spouse.
* The law permits deducting (`allows` everything: it may claim or not); the rulebook requires not deducting.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0484

open BihLaw BihLaw.Patterns

/-- A taxpayer and the taxpayer's spouse in one tax period that is the calendar year. -/
structure Household where
  /-- The taxpayer is a resident of the Federation (law čl. 2 st. 3 or 4). -/
  taxpayerResident : Bool
  /-- The other person is the taxpayer's spouse (law čl. 24 st. 2 tač. 1). -/
  spouse : Bool
  /-- The spouse is a resident of the Federation (rulebook čl. 68 st. 1). -/
  spouseResident : Bool
  /-- The spouse was an employee from the start to the end of the tax period (rulebook čl. 68 st. 1). -/
  spouseEmployedAllPeriod : Bool
  /-- The spouse holds an own Porezna kartica (Obrazac PK–1002) (rulebook čl. 68 st. 1). -/
  spouseOwnCard : Bool
  /-- The spouse's income and other receipts not deemed income in the year, in fening (law čl. 24 st. 3). -/
  spouseYearIncome : Qty .fening
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Law čl. 24 st. 2 tač. 1 with st. 3 (and st. 1 for the amount): "Rezidentni porezni obveznici iz člana 2. st. (3) i
(4) ovog Zakona, mogu odbiti i lični odbitak: 1) 0,5 osnovnog ličnog odbitka iz stava (1) ovog člana za izdržavanog
bračnog druga …" / "Izdržavanim članovima uže porodice … smatraju se fizička lica čiji dohodak i drugi prihodi koji se,
u smislu ovog Zakona, ne smatraju dohotkom, u godini za koju se utvrđuje porez na dohodak ne prelaze iznos osnovnog
ličnog odbitka iz stava (1) ovog člana."

Conditions encoded: a resident taxpayer, the person is the spouse, the spouse's income and other receipts in the year do
not exceed 3.600,00 KM. Allowed: deducting (or not). -/
def mayDeduct : Norm Household Bool :=
  { source := lawSrc "čl. 24 st. 2 tač. 1 and st. 3"
    scope := fun h => h.taxpayerResident = true ∧ h.spouse = true ∧ h.spouseYearIncome ≤ km 3600
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 68 st. 1: "Fizičko lice – rezident Federacije iz člana 2. st. (3) i (4) Zakona, koje je od početka do
kraja poreznog perioda imalo status zaposlenika i kao takvo ima svoju Poreznu karticu (Obrazac PK–1002), ne može se u
istom poreznom periodu smatrati i tretirati izdržavanim licem u smislu člana 24. stav (3) Zakona."

Conditions encoded: the spouse is a resident, employed from the start to the end of the period, with an own card.
Compliant: no one deducts for the spouse as a dependant. -/
def notDependant : Norm Household Bool :=
  { source := rulebookSrc "čl. 68 st. 1"
    scope := fun h => h.spouseResident = true ∧ h.spouseEmployedAllPeriod = true ∧ h.spouseOwnCard = true
    deontic := .duty fun _ deducts => deducts = false }

/-- Witness: in 2025 the wife works part-time all year for 250 KM a month after contributions (3.000 KM a year), holds
her own card, and has no other receipts; her husband, a resident employee, claims the dependent-spouse deduction. -/
def witness : Household :=
  { taxpayerResident := true, spouse := true, spouseResident := true, spouseEmployedAllPeriod := true,
    spouseOwnCard := true, spouseYearIncome := km 3000 }

theorem collide_of (h : Household) (ht : h.taxpayerResident = true) (hs : h.spouse = true)
    (hi : h.spouseYearIncome ≤ km 3600) (hr : h.spouseResident = true) (he : h.spouseEmployedAllPeriod = true)
    (hc : h.spouseOwnCard = true) : Collide mayDeduct notDependant h :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ht, hs, hi⟩, Norm.applies_of_no_exceptions rfl ⟨hr, he, hc⟩,
    ⟨true, trivial, fun e => Bool.noConfusion e⟩⟩

theorem collide : Collide mayDeduct notDependant witness := collide_of witness rfl rfl (by decide) rfl rfl rfl

/-- The witness in words: the wife's income in 2025 is 3.000 KM, within the 3.600 KM of law čl. 24 st. 3, so she is a
dependent spouse and her husband may deduct 0,5 of the basic deduction (st. 2 tač. 1). She was employed all year and
holds her own card, so rulebook čl. 68 st. 1 forbids treating her as a dependant: the deduction the law allows the
rulebook forbids. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex
superior* names the law). -/
theorem conflict : GenuineConflict mayDeduct notDependant :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- For a resident spouse employed all year with an own card, the texts collide exactly when the spouse's income is
within the law's 3.600 KM. -/
theorem collide_iff (h : Household) (ht : h.taxpayerResident = true) (hs : h.spouse = true)
    (hr : h.spouseResident = true) (he : h.spouseEmployedAllPeriod = true) (hc : h.spouseOwnCard = true) :
    Collide mayDeduct notDependant h ↔ h.spouseYearIncome ≤ km 3600 :=
  ⟨fun ⟨⟨⟨_, _, hi⟩, _⟩, _⟩ => hi, fun hi => collide_of h ht hs hi hr he hc⟩

/-- Control: a spouse without an own card (the case of rulebook čl. 68 st. 2) is outside st. 1: nothing collides. -/
theorem no_collision_without_card (h : Household) (hc : h.spouseOwnCard = false) :
    ¬ Collide mayDeduct notDependant h := by
  intro ⟨_, ⟨⟨_, _, hc'⟩, _⟩, _⟩
  rw [hc] at hc'
  exact Bool.noConfusion hc'

/-- Control: a spouse whose income exceeds 3.600 KM is no dependant under the law either: nothing collides. -/
theorem no_collision_above_threshold (h : Household) (hi : km 3600 < h.spouseYearIncome) :
    ¬ Collide mayDeduct notDependant h := by
  intro ⟨⟨⟨_, _, hle⟩, _⟩, _⟩
  have a : h.spouseYearIncome.val ≤ (km 3600).val := hle
  have b : (km 3600).val < h.spouseYearIncome.val := hi
  omega

end BihLaw.Findings.Bih0484
