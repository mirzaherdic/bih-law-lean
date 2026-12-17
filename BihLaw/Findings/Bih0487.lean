import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0487: a natural person's monthly wage of more than 250 and up to 300 KM: exempt from enforced collection (FBiH Zakon o Poreznoj upravi čl. 43 st. 5, '300,00 KM' since 40/10) vs half of the part above 250 KM seizable (Pravilnik o procedurama prinudne naplate poreznih obaveza čl. 37 st. 1 tač. 2, with čl. 30 st. 1 tač. 4 and čl. 37 st. 1 tač. 1)

Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10,
27/12, 7/13, 71/14, 91/15, 44/22; not an official consolidated text: 33/02 with the eight amending acts applied in
`corpus/`) and the Federal Minister of Finance's Pravilnik o procedurama prinudne naplate poreznih obaveza (Službene
novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25; the Tax Administration's unofficial
consolidation, corrected after a comparison with 50/02 and the seven amending rulebooks), adopted under čl. 95 with
čl. 43 st. 1 of the law. Formalized in MH-553.

The law's paragraphs are not numbered; they are cited by position. Law čl. 43 st. 5: 'Postupci prinudne naplate se
mogu primjenjivati bilo kojim redoslijedom … Imovina fizičkih lica koja se izuzima od postupaka prinudne naplate je:
… - plaće u iznosu do 300,00 KM mjesečno,'. 33/02 printed '250,00 KM'; 40/10 čl. 19 replaced it by '300,00 KM'
(edit list `scripts/corpus/amendments/fbih-zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine.json`). No later
amending act touches the indent. čl. 95 st. 3: 'Podzakonski akti Ministarstva ne mogu biti u suprotnosti sa poreznim
zakonima i drugim zakonima Federacije.'
Rulebook čl. 30 st. 1: 'Imovina fizičkih lica koja ne podliježe pljenidbi je: … 4) plate ili naknade i druga lična
primanja u iznosu do 250 KM mjesečno'. čl. 37 st. 1: 'Zapljena plaća, naknada, nadnica i penzija vrši se iz neto
primanja sa slijedećim ograničenjima: 1) Zapljena se ne nalaže prema članu 43. stav 5. Zakona ako primanja ne prelaze
mjesečni iznos od 250 KM; 2) Ako su mjesečna primanja od 250 KM do 500 KM, plijeni se 50% od iznosa primanja većih od
250 KM, a ako su primanja veća od 500 KM, onda se zapljena vrši u 100% iznosu.' None of the amending rulebooks changed
čl. 30 or 37 (the edits listed in `meta.json` touch čl. 4, 17, 38, 48, 52, 53 and 64): they are the 50/02 text, which
cites the 250 KM the law's indent held in 2002.

Modelling choices.
* Situation: enforced collection of a tax debt from a natural person (the decision on it taken under law čl. 43
  st. 3), by seizure of the person's monthly wage, and that wage in fening. Conduct: the amount seized from one month's
  wage, in fening.
* The wage is the net wage the person is paid. The rulebook seizes 'iz neto primanja' and gives its own 250 KM as the
  figure of 'članu 43. stav 5. Zakona', so it reads the law's amount as net too; tax and contributions withheld from a
  gross wage are never the person's property, which is what the law's list exempts ('Imovina fizičkih lica').
* Law čl. 43 st. 5 is a duty (a prohibition): a wage 'u iznosu do 300,00 KM mjesečno' is not seized. 'Do' is read
  inclusive. The law's words also allow a second reading, that the first 300 KM of any wage is exempt; on both readings
  nothing may be seized from a wage of at most 300 KM, and only such wages are modelled (`scope`).
* Rulebook čl. 37 st. 1 tač. 2 is read as a permission: the article sets 'ograničenja' (limits) on a seizure the
  Service may order (law čl. 43 st. 5, 'mogu se primjenjivati'), so it allows seizing up to 50 % of the part above
  250 KM. Read as a duty to seize that half, it collides all the more.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0487

open BihLaw BihLaw.Patterns

/-- Enforced collection against a natural person by seizure of a monthly wage. -/
structure Seizure where
  /-- The debtor is a natural person ('fizičko lice'). -/
  naturalPerson : Bool
  /-- Enforced collection of a tax debt has been started (law čl. 43 st. 2–3). -/
  collectionStarted : Bool
  /-- What is seized is the debtor's wage ('plaća'). -/
  wage : Bool
  /-- The monthly net wage, in fening. -/
  monthlyNet : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    gazette := "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25", article }

/-- Law čl. 43 st. 5: "Imovina fizičkih lica koja se izuzima od postupaka prinudne naplate je: … - plaće u iznosu do
300,00 KM mjesečno,"

Conditions encoded: enforced collection against a natural person, a wage, a monthly wage of at most 300,00 KM.
Compliant: nothing is seized from it. -/
def exempt : Norm Seizure (Qty .fening) :=
  { source := lawSrc "čl. 43 st. 5 alineja 4"
    scope := fun s => s.naturalPerson = true ∧ s.collectionStarted = true ∧ s.wage = true ∧ s.monthlyNet ≤ 30000
    deontic := atMost fun _ => km 0 }

/-- What rulebook čl. 37 st. 1 tač. 2 lets the Service seize: 50 % of the part of the monthly wage above 250 KM. -/
def halfAbove250 (s : Seizure) : Qty .fening := ⟨(s.monthlyNet - 25000) / 2⟩

/-- Rulebook čl. 37 st. 1: "Zapljena plaća, naknada, nadnica i penzija vrši se iz neto primanja sa slijedećim
ograničenjima: … 2) Ako su mjesečna primanja od 250 KM do 500 KM, plijeni se 50% od iznosa primanja većih od 250 KM, …"

Conditions encoded: enforced collection against a natural person, a wage, a monthly net wage from 250 KM to 500 KM.
Allowed: seizing up to half of the part above 250 KM. -/
def halfSeizable : Norm Seizure (Qty .fening) :=
  { source := rulebookSrc "čl. 37 st. 1 tač. 2"
    scope := fun s => s.naturalPerson = true ∧ s.collectionStarted = true ∧ s.wage = true ∧
      25000 ≤ s.monthlyNet ∧ s.monthlyNet ≤ 50000
    deontic := mayUpTo halfAbove250 }

/-- Witness: a net monthly wage of 290,00 KM. -/
def witness : Seizure := { naturalPerson := true, collectionStarted := true, wage := true, monthlyNet := 29000 }

theorem collide : Collide halfSeizable exempt witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    clash_mayUpTo_atMost (by decide)⟩

/-- The witness in words: in 2026 the Tax Administration of FBiH collects an unpaid tax debt from a natural person by
seizing their wage; their net wage is 290,00 KM a month. Law čl. 43 st. 5 exempts it: it does not exceed 300,00 KM. Rulebook
čl. 37 st. 1 tač. 2 lets the Service seize half of the 40,00 KM above 250 KM, 20,00 KM a month, and order the employer
to withhold it. The rulebook allows what the law forbids. It is a bylaw of the law and neither yields (law čl. 95
st. 3 forbids the contradiction; it does not reconcile it), so no reconciling rule decides (*lex superior* names the
law). -/
theorem conflict : GenuineConflict halfSeizable exempt :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The collision is confined to wages above 250 KM and up to 300 KM: at or below 250 KM the rulebook allows nothing
to be seized, and above 300 KM the law's indent (as modelled) does not govern. -/
theorem only_between_250_and_300 (s : Seizure) (h : Collide halfSeizable exempt s) :
    25000 < s.monthlyNet ∧ s.monthlyNet ≤ 30000 := by
  obtain ⟨⟨⟨_, _, _, _, _⟩, _⟩, ⟨⟨_, _, _, hle⟩, _⟩, c, hc, hn⟩ := h
  refine ⟨?_, hle⟩
  apply Classical.byContradiction
  intro hlt
  apply hn
  have a : c.val ≤ (s.monthlyNet - 25000) / 2 := hc
  show c.val ≤ 0 * 100 + 0
  omega

end BihLaw.Findings.Bih0487
