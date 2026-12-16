import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.RsOdlukaOVelikimIzlozenostima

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
finding's explanation); this module formalizes the text in `corpus/`. Section `Dated` (MH-376) dates the
norms: the conflict as cited exists from 31. 12. 2026.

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

/-! ## From which day (MH-376)

The conflict above is read on the text in `corpus/`, timeless. Here the two norms carry their dates
(`BihLaw.Temporal`, `docs/method.md` "Temporal scope"), on a situation with its date: the day on which the
bank holds the exposures (the limits bind at every moment: 'банкa je дужнa у сваком тренутку поштовати
релевантно ограничење из става 1. овог члана', Odluka čl. 6 st. 2).

* Odluka čl. 3a (with its st. 8) has the dates of `group1` in
  `BihLaw/Validity/Generated/RsOdlukaOVelikimIzlozenostima.lean`, generated from `meta.json` `validity`:
  inserted by 103/26 (its čl. 2), applied from 31. 12. 2026 ('Члан 1. став 1. и члан 2. ове одлуке
  примјењује се од 31.12.2026. године', 103/26 čl. 5 st. 2), unrepealed.
* Odluka čl. 6 st. 1 (the 25 % limit) has the act's dates (`act`): 103/26 changed only its st. 4
  (`group2`). The act's first day of application is **unknown**: čl. 22 st. 1 applies the decision 'у
  складу са примјеном члана 292а. Закона о банкама Републике Српске', which gives no day.
* The law has no `validity` record. Published in 4/17 on 17. 1. 2017 (the masthead, `meta.json`
  `published`), in force on the eighth day (čl. 296: 'Ovaj zakon stupa na snagu osmog dana od dana
  objavlјivanja u „Službenom glasniku Republike Srpske”.'), so 25. 1. 2017. But čl. 107 st. 1 reads
  'osnovnog kapitala' in the wording of 45/25 čl. 13, applied by 45/25 čl. 46, whose text is not in
  `corpus/`: the first day of application of the two provisions in this wording is **unknown**
  (`lawStart`). No act repealing the law was found (`Ends.unrepealed`, the check of MH-318).

What is proved: before 31. 12. 2026 the dated norms do not collide at all (`no_conflict_before`): čl. 3a
does not yet govern, whatever the unknown dates are. On any day from 31. 12. 2026 the witness is a genuine
conflict of the dated norms (`conflict_from`, by `genuineAt_dated`), given that the two unknown first days
of application (the decision's, čl. 22; the law's wording, 45/25 čl. 46) have been reached by then: the
conflict as cited exists from 31. 12. 2026. Until 30. 12. 2026 the same rule stood in the decision's earlier
čl. 2 st. 1 tač. 2 (the wording 103/26 čl. 1 st. 1 replaced, in
`scripts/corpus/amendments/rs-odluka-o-velikim-izlozenostima.json`); that earlier window is not modelled
here.
-/

namespace Dated

open BihLaw

/-- The generated dates of the decision. -/
abbrev odlukaAct (S : Type) : Validity S := BihLaw.Validity.Generated.RsOdlukaOVelikimIzlozenostima.act S
abbrev odluka3a (S : Type) : Validity S := BihLaw.Validity.Generated.RsOdlukaOVelikimIzlozenostima.group1 S

/-- A situation of `Case` on a day: the day on which the bank holds the exposures. -/
structure At where
  case : Case
  date : Date

/-- A norm on `Case` read on dated situations by their case: the same source, conditions, exceptions,
priority data and content. -/
def lift (n : Norm Case Exposures) : Norm At Exposures :=
  { source := n.source, enacted := n.enacted, scope := fun s => n.scope s.case,
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun s => e.holds s.case },
    overrides := n.overrides, yields := n.yields, outranks := n.outranks,
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f s.case c
      | .permission p => .permission fun s c => p s.case c }

/-- The first day čl. 3a applies (103/26 čl. 5 st. 2). -/
def firstDay : Date := ⟨2026, 12, 31⟩

theorem firstDay_generated : (odluka3a At).appliesFrom.date? = some firstDay := rfl

/-- Čl. 3a (st. 8): applied from 31. 12. 2026. -/
def τ3a : Temporal At :=
  { validity := odluka3a At,
    source := BihLaw.Validity.Generated.RsOdlukaOVelikimIzlozenostima.src "čl. 5 of 103/26",
    time := At.date }

/-- Čl. 6 st. 1: the act's dates (first day of application unknown, čl. 22 st. 1). -/
def τ6 : Temporal At :=
  { validity := odlukaAct At,
    source := BihLaw.Validity.Generated.RsOdlukaOVelikimIzlozenostima.src "čl. 22",
    time := At.date }

/-- The unknown first day of application of ZB RS čl. 2 st. 1 tač. 24 podtač. 1 and čl. 107 st. 1 in the
wording in `corpus/` (čl. 107 st. 1 as amended by 45/25 čl. 13). -/
def lawStart : OpenTerm At :=
  { term := "dan početka primjene: Zakon o bankama Republike Srpske čl. 107 st. 1 u tekstu 45/25 čl. 13 ('osnovnog kapitala')",
    source := zbSource "čl. 107 st. 1",
    decidedBy := "the final article (čl. 46) of the Zakon o izmjenama i dopunama Zakona o bankama Republike Srpske (Službeni glasnik Republike Srpske 45/25) and that issue's publication day in the gazette's act list",
    why := "the law has no validity record; 45/25 čl. 46, which dates its čl. 12 to 14 (čl. 106, 107 and 109), is a provision of the amending law and not in corpus/ (meta.json notes: 'six months after it', not read here)" }

/-- The law's dates as far as the corpus gives them. -/
def lawValidity : Validity At :=
  { published := .known ⟨2017, 1, 17⟩
      (.gazette "4/17" "the masthead of Službeni glasnik Republike Srpske 4/17 on its gazette page ('Уторак, 17. јануар 2017. године'), meta.json published"),
    inForce := .known ⟨2017, 1, 25⟩
      (.reckoned "published_plus_8: the publication day plus eight, the day of publication not counted" "čl. 296"
        "Ovaj zakon stupa na snagu osmog dana od dana objavlјivanja u „Službenom glasniku Republike Srpske”."),
    appliesFrom := .unknown lawStart,
    ends := .unrepealed
      "the act lists of Službeni glasnik Republike Srpske 2017–2026 (gazette_toc.py --match 'O BANKAMA', read 2026-12-15, MH-318) list 19/18, 54/19, 63/24 and 45/25 as the only acts amending the law and none repealing it (unchecked issues: 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104); the National Assembly's list of adopted laws ('combine=bankama', 2026-12-15) shows the same" }

theorem lawValidity_inForce_reckoned :
    lawValidity.published.date?.map (·.addDays 8) = lawValidity.inForce.date? := by decide

theorem lawValidity_wellFormed : lawValidity.wellFormed = true := rfl

def τLaw : Temporal At :=
  { validity := lawValidity, source := zbSource "čl. 296", time := At.date }

/-- The decision's norm, governing where čl. 6 st. 1 and čl. 3a both apply. -/
def separateGroupsDated : Norm At Exposures := ((lift separateGroups).dated τ6).dated τ3a

/-- The law's norm, governing where its provisions apply. -/
def groupLimitDated : Norm At Exposures := (lift groupLimit).dated τLaw

/-- **No collision before 31. 12. 2026.** On a day before čl. 3a applies, the dated norms collide in no
situation, in either order, whatever the unknown dates are. -/
theorem no_conflict_before (s : At) (h : s.date < firstDay) :
    ¬ Collide separateGroupsDated groupLimitDated s ∧ ¬ Collide groupLimitDated separateGroupsDated s := by
  have hn : ¬ separateGroupsDated.applies s := fun ha =>
    Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h (Norm.dated_applies.1 ha).2.1)
  exact ⟨fun hc => hn hc.1, fun hc => hn hc.2.1⟩

/-- The witness on day `t`. -/
def witnessAt (t : Date) : At := ⟨witness, t⟩

/-- **The conflict from 31. 12. 2026.** On any day `t` from 31. 12. 2026 on, the witness is a genuine
conflict of the dated norms, given that the decision's own first day of application (čl. 22 st. 1, unknown)
and the law's (its wording of 45/25, `lawStart`) have been reached by `t`. -/
theorem conflict_from (t : Date) (ht : firstDay ≤ t)
    (hOdluka : (odlukaAct At).appliesFrom.Reached (witnessAt t) t)
    (hLaw : lawStart.Holds (witnessAt t)) :
    GenuineConflictAt separateGroupsDated groupLimitDated (witnessAt t) := by
  have inner : GenuineConflictAt ((lift separateGroups).dated τ6) (lift groupLimit) (witnessAt t) :=
    ⟨⟨Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, hOdluka, Or.inl trivial⟩,
        Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
        ⟨[1300, 1300], show ∀ x ∈ ([1300, 1300] : List Nat), x ≤ 2500 by decide,
          show ¬ (([1300, 1300] : List Nat).sum ≤ 2500) by decide⟩⟩,
      unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  exact (genuineAt_dated _ _ τ3a τLaw (witnessAt t)).2
    ⟨inner, ⟨ht, Or.inl trivial⟩, ⟨hLaw, Or.inl trivial⟩⟩

/-- The same as an existence statement, on 31. 12. 2026 itself. -/
theorem conflict_dated
    (hOdluka : (odlukaAct At).appliesFrom.Reached (witnessAt firstDay) firstDay)
    (hLaw : lawStart.Holds (witnessAt firstDay)) :
    GenuineConflict separateGroupsDated groupLimitDated :=
  ⟨witnessAt firstDay, conflict_from firstDay (Nat.le_refl _) hOdluka hLaw⟩

end Dated

end BihLaw.Findings.Bih0115
