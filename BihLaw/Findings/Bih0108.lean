import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0108: companies controlled by the FBiH Government form one group of connected clients unless the contrary is proven (ZoB čl. 2 tač. u alineja 1, čl. 90 st. 1) vs they need not be treated as one group, 'neovisno o' that definition (Odluka o velikim izloženostima čl. 3 st. 8–9)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; 22/25 rewrote čl. 2 and čl. 90) and the Agency's Odluka o velikim izloženostima
(Službene novine Federacije BiH 98/25, under ZoB čl. 89 and 90). Formalized in MH-328.

The law: 'Grupa povezanih lica znači jedno od slјedećeg: 1) dva ili više fizičkih ili pravnih lica koje,
ako se ne dokaže drugačije, predstavlјaju jedan rizik, jer jedno od njih, direktno ili indirektno, ima
kontrolu nad drugim licem ili drugim licima' (čl. 2 tač. u); 'Kontrolno učešće postoji kada jedno lice:
1) … ima direktno ili indirektno 50% ili više glasačkih prava u pravnom licu' (čl. 2 tač. k); 'Izloženost
banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika ne smije
prelaziti 25% osnovnog kapitala banke' (čl. 90 st. 1). The decision: 'neovisno o članu 2. tačka u)
alineja 1) i 2) Zakona o bankama … kada centralna vlada … ima direktnu kontrolu, odnosno kontrolno učešće
nad … jednim ili više fizičkih ili pravnih lica, grupa koju čine centralna vlada i sva fizička ili pravna
lica nad kojima ona … ima direktnu ili indirektnu kontrolu … ne mora se smatrati jednom grupom povezanih
lica. Umjesto toga, postojanje grupe povezanih lica … može se procjenjivati posebno za svako lice nad
kojim ona … ima direktnu kontrolu' (čl. 3 st. 8), 'Odredbe iz stava (8) ovog člana se odnose i na Vladu
FBiH' (st. 9); the limit is 25 % per person or group (čl. 9 st. 1).

Modelling choices.
* Situation: a bank in FBiH holds exposures to several companies in each of which the Federation, its
  shareholder rights exercised by the FBiH Government, holds 50 % or more of the votes. Fixed for both
  norms alike (left out of the type): the exposures are not exempt from the limit (Odluka čl. 14: the
  companies are commercial companies, not bodies whose claims carry a 0 % risk weight), they are not in
  the trading book (ZoB čl. 90 st. 3, Odluka čl. 9 st. 3), and the bank has no exposure to the Government
  itself.
* The Government (or the Federation it represents) is read as the controlling 'lice' of the law's
  definition. The decision reads the law so: it speaks of the government having 'kontrolno učešće' (st. 8)
  and of control relationships of 'centralne vlade' (čl. 4 st. 3 tač. c), and derogates from the
  definition 'neovisno o' it, which would be pointless if the law did not group such companies.
* 'ako se ne dokaže drugačije' is the bank's rebuttal: `rebutted` (the bank has shown that the companies
  are not one risk). The decision's st. 8 asks no proof; its own st. 10 (documented exceptions) is a
  separate route and not modelled.
* Two companies that control or depend economically on each other fall into one group under st. 8 too
  ('sva … lica nad kojima to lice … ima kontrolu … ili koja su … međusobno povezana sa tim licem'):
  `companiesLinked`, a condition of the decision's permission.
* Conduct: the exposure, after credit risk mitigation, to each company, in basis points of Tier 1 capital
  (2 500 = 25 %). The witness's exposures are bonds of the companies, so the 10 % limit on credits not
  secured by collateral (ZoB čl. 90 st. 2) is not in play; it is met at 9 % per company anyway.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile; the
  decision's 'neovisno o' is no clause of the law by which the definition yields. Bylaw against its law:
  genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0108

/-- A bank in FBiH with exposures to companies in which the Federation (the FBiH Government) holds
50 % or more of the votes; the exposures are not exempt and not in the trading book. -/
structure Case where
  /-- The FBiH Government has direct control (kontrolno učešće, ZoB čl. 2 tač. k) of each company. -/
  governmentControls : Bool
  /-- The bank has shown that the companies are not one risk ('ako se ne dokaže drugačije'). -/
  rebutted : Bool
  /-- The companies control, or depend economically on, one another (Odluka čl. 3 st. 8 second
  sentence). -/
  companiesLinked : Bool
  deriving Repr

/-- Conduct: the exposure to each company after credit risk mitigation, in basis points of Tier 1
capital. -/
abbrev Exposures := List Nat

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- ZoB čl. 2 tač. u alineja 1: "dva ili više fizičkih ili pravnih lica koje, ako se ne dokaže
drugačije, predstavlјaju jedan rizik, jer jedno od njih, direktno ili indirektno, ima kontrolu nad drugim
licem ili drugim licima"; čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon
primjene tehnika smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke."

Conditions encoded: the Government controls each company and the bank has not shown otherwise; the
Government and the companies are then one group. Compliant: the exposures to the group together at most
25 %. -/
def groupLimit : Norm Case Exposures :=
  { source := zobSource "čl. 2 tač. u alineja 1, čl. 90 st. 1"
    scope := fun s => s.governmentControls = true ∧ s.rebutted = false
    deontic := .duty fun _ e => e.sum ≤ 2500 }

/-- Odluka čl. 3 st. 8: "neovisno o članu 2. tačka u) alineja 1) i 2) Zakona o bankama … kada centralna
vlada … ima direktnu kontrolu, odnosno kontrolno učešće nad … jednim ili više fizičkih ili pravnih lica,
grupa koju čine centralna vlada i sva fizička ili pravna lica nad kojima ona … ima direktnu ili
indirektnu kontrolu … ne mora se smatrati jednom grupom povezanih lica. Umjesto toga, postojanje grupe
povezanih lica … može se procjenjivati posebno za svako lice nad kojim ona … ima direktnu kontrolu …";
st. 9: "Odredbe iz stava (8) ovog člana se odnose i na Vladu FBiH"; čl. 9 st. 1: the 25 % limit per
person or group.

Conditions encoded: the Government directly controls each company, and the companies are not linked to
one another. Allows: each company's exposure up to 25 %. -/
def separateGroups : Norm Case Exposures :=
  { source := odlukaSource "čl. 3 st. 8–9, čl. 9 st. 1"
    scope := fun s => s.governmentControls = true ∧ s.companiesLinked = false
    deontic := .permission fun _ e => ∀ x ∈ e, x ≤ 2500 }

/-- Witness: three Government-controlled companies, not linked to one another; the bank has not shown
that they are separate risks. -/
def witness : Case := { governmentControls := true, rebutted := false, companiesLinked := false }

theorem collide : Collide separateGroups groupLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨[900, 900, 900], by decide, by decide⟩⟩

/-- The witness in words: the FBiH Government holds the majority of the votes in three commercial
companies that do not control or depend on one another; a bank holds bonds of each worth 9 % of its Tier 1
capital and has not shown that the companies are not a single risk. Under the law the Government and the
three companies are one group of connected clients, so the exposure is 27 % and above the 25 % limit
(ZoB čl. 2 tač. u alineja 1, čl. 90 st. 1). The Agency's decision lets the bank treat each company (with
the Government) as a separate group, so each exposure is 9 % and allowed (Odluka čl. 3 st. 8–9, čl. 9
st. 1). A bylaw against its law, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict separateGroups groupLimit :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0108
