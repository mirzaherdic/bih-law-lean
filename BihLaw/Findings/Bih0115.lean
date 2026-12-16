import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0115: companies controlled by the RS Government form one group of connected clients unless the contrary is proven (ZB RS čl. 2 st. 1 tač. 24 podtač. 1, čl. 107 st. 1) vs they need not be treated as one group, 'nezavisno od' that definition (Odluka o velikim izloženostima RS čl. 3a st. 8)

Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25; the
corpus's rebuild, no official consolidated text) and the Agency's Одлука о великим изложеностима
(Službeni glasnik Republike Srpske 106/25, 103/26, under ZB RS čl. 109). Formalized in MH-328.

The law: 'grupa povezanih lica (klijenata) su: 1. dva ili više fizičkih ili pravnih lica koja, ako se ne
dokaže drugačije, predstavlјaju jedan rizik za banku, jer jedno od njih neposredno ili posredno ima
kontrolu nad drugim licem ili drugim licima' (čl. 2 st. 1 tač. 24); 'kontrolno učešće je kada jedno lice:
1. … ima direktno ili indirektno, 50% ili više vlasništva nad kapitalom ili učešća u glasačkim pravima tog
pravnog lica' (tač. 12); 'Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica
nakon primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala' (čl. 107 st. 1).
The decision: 'Независно од дефиниције групе повезаних лица из члана 2. став 1. тачка 24. подт. 1. и 2.
Закона о банкама Републике Српске, када … Влада Републике Српске … има контролно учешће/контролу у
правном лицу …, група сваког од горе побројаних субјеката коју чине сва физичка или правна лица у којима
они … имају контролно учешће … не мора се сматрати групом повезаних лица. Умјесто тога, постојање групе
повезаних лица утврђује се појединачно … и може се процјењивати одвојено за свако наведено лице у којем
они … имају контролно учешће …' (čl. 3a st. 8); the limit is 25 % per person or group (čl. 6 st. 1).

Timing: čl. 3a was inserted by 103/26 and applies from 31. 12. 2026 (103/26 čl. 5 st. 2); the text here is
the one applying from that day. Until then the decision's earlier čl. 2 held the same rule (see the
finding's explanation); this module formalizes the text in `corpus/`.

Modelling choices.
* Situation: a bank in Republika Srpska holds exposures to several companies in each of which Republika
  Srpska, its shareholder rights exercised by the RS Government, holds 50 % or more of the capital.
  Fixed for both norms alike (left out of the type): the exposures are not exempt from the limit (Odluka
  čl. 11: the companies are commercial companies whose claims carry no 0 % risk weight), they are not in
  the trading book (ZB RS čl. 109, Odluka čl. 6 st. 3), and the bank has no exposure to the Government
  itself.
* The Government (or Republika Srpska it represents) is read as the controlling 'lice' of the law's
  definition. The decision reads the law so: it derogates from the definition 'независно од' it when the
  Government 'има контролно учешће/контролу у правном лицу', which would be pointless if the law did not
  group such companies.
* 'ako se ne dokaže drugačije' is the bank's rebuttal: `rebutted`. The decision's st. 8 asks no proof;
  its st. 9–10 (documented exceptions approved by the management) are a separate route, not modelled.
* Companies that control or depend economically on each other fall into one group under st. 8 too
  (`companiesLinked`, a condition of the decision's permission).
* Conduct: the exposure, after credit risk mitigation, to each company, in basis points of Tier 1 capital
  (2 500 = 25 %). The witness's exposures are bonds of the companies, so the 15 % limit on credit claims not
  secured by collateral (ZB RS čl. 107 st. 2) is not in play; it is met at 13 % per company anyway.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile; the
  decision's 'независно од' is no clause of the law by which the definition yields. Bylaw against its law:
  genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0115

/-- A bank in Republika Srpska with exposures to companies in which Republika Srpska (the RS
Government) holds 50 % or more of the capital; the exposures are not exempt and not in the trading
book. -/
structure Case where
  /-- The RS Government has controlling participation (kontrolno učešće, ZB RS čl. 2 st. 1 tač. 12) in
  each company. -/
  governmentControls : Bool
  /-- The bank has shown that the companies are not one risk ('ako se ne dokaže drugačije'). -/
  rebutted : Bool
  /-- The companies control, or depend economically on, one another (Odluka čl. 3a st. 8 second
  sentence). -/
  companiesLinked : Bool
  deriving Repr

/-- Conduct: the exposure to each company after credit risk mitigation, in basis points of Tier 1
capital. -/
abbrev Exposures := List Nat

def zbSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- ZB RS čl. 2 st. 1 tač. 24 podtač. 1: "dva ili više fizičkih ili pravnih lica koja, ako se ne dokaže
drugačije, predstavlјaju jedan rizik za banku, jer jedno od njih neposredno ili posredno ima kontrolu nad
drugim licem ili drugim licima"; čl. 107 st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili
grupi povezanih lica nakon primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog
kapitala."

Conditions encoded: the Government controls each company and the bank has not shown otherwise; the
Government and the companies are then one group. Compliant: the exposures to the group together at most
25 %. -/
def groupLimit : Norm Case Exposures :=
  { source := zbSource "čl. 2 st. 1 tač. 24 podtač. 1, čl. 107 st. 1"
    scope := fun s => s.governmentControls = true ∧ s.rebutted = false
    deontic := .duty fun _ e => e.sum ≤ 2500 }

/-- Odluka čl. 3a st. 8: "Независно од дефиниције групе повезаних лица из члана 2. став 1. тачка 24.
подт. 1. и 2. Закона о банкама Републике Српске, када … Влада Републике Српске … има контролно
учешће/контролу у правном лицу …, група сваког од горе побројаних субјеката … не мора се сматрати групом
повезаних лица. Умјесто тога, постојање групе повезаних лица утврђује се појединачно … и може се
процјењивати одвојено за свако наведено лице у којем они … имају контролно учешће …"; čl. 6 st. 1: the
25 % limit per person or group.

Conditions encoded: the Government controls each company, and the companies are not linked to one
another. Allows: each company's exposure up to 25 %. -/
def separateGroups : Norm Case Exposures :=
  { source := odlukaSource "čl. 3a st. 8, čl. 6 st. 1"
    scope := fun s => s.governmentControls = true ∧ s.companiesLinked = false
    deontic := .permission fun _ e => ∀ x ∈ e, x ≤ 2500 }

/-- Witness: two Government-controlled companies, not linked to one another; the bank has not shown
that they are separate risks. -/
def witness : Case := { governmentControls := true, rebutted := false, companiesLinked := false }

theorem collide : Collide separateGroups groupLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨[1300, 1300], by decide, by decide⟩⟩

/-- The witness in words: Republika Srpska holds the majority of the capital of two commercial companies
that do not control or depend on each other; a bank holds bonds of each worth 13 % of its Tier 1 capital
and has not shown that they are not a single risk. Under the law the Government and the two companies
are one group of connected clients, so the exposure is 26 % and forbidden (ZB RS čl. 2 st. 1 tač. 24
podtač. 1, čl. 107 st. 1). The Agency's decision lets the bank assess each company separately, so each
exposure is 13 % and allowed (Odluka čl. 3a st. 8, čl. 6 st. 1). A bylaw against its law, neither
yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict separateGroups groupLimit :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0115
