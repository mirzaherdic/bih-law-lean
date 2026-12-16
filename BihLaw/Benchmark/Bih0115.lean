import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0115

MH-388 (Lexifina 8f), finite-case re-encoding 3 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0115 were opened.

Acts read (`corpus/rs/zakon-o-bankama-republike-srpske`, `corpus/rs/odluka-o-velikim-izlozenostima`
with its `meta.json` validity record): Zakon o bankama Republike Srpske (Službeni glasnik Republike
Srpske 4/17, 19/18, 54/19, 63/24, 45/25) and the Banking Agency's Одлука о великим изложеностима
(Službeni glasnik Republike Srpske 106/25, 103/26), consolidated with 103/26 in `corpus/`.

ZB RS čl. 2 st. 1 tač. 24: "grupa povezanih lica (klijenata) su: 1. dva ili više fizičkih ili pravnih
lica koja, ako se ne dokaže drugačije, predstavlјaju jedan rizik za banku, jer jedno od njih neposredno
ili posredno ima kontrolu nad drugim licem ili drugim licima, 2. …" (economic interdependence). čl. 107
st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica … prelazi 25% njenog
osnovnog kapitala." čl. 109 st. 5: "Agencija donosi akt kojim propisuje postupak i način obračuna velike
izloženosti …" (a delegation, no `yields`).

Odluka čl. 3a st. 1: grouping "врши се у складу са чланом 2. став 1. тачка 24. Закона". čl. 3b st. 1:
"Банка примјењује поступак формирања групе повезаних лица по основу контроле/контролног учешћа у складу
са чланом 2. ставом 1. тачком 24. подтачком 1. Закона …, која, ако се не докаже другачије, представљају
један ризик за банку." čl. 3a st. 8: "Независно од дефиниције групе повезаних лица из члана 2. став 1.
тачка 24. подт. 1. и 2. Закона о банкама Републике Српске, када Савјет министара Босне и Херцеговине,
Влада Републике Српске, Влада Федерације Босне и Херцеговине, Влада Брчко Дистрикта Босне и Херцеговине
и централне владе других земаља имају контролно учешће/контролу у правном лицу …, група сваког од горе
побројаних субјеката … не мора се сматрати групом повезаних лица. Умјесто тога, постојање групе
повезаних лица утврђује се појединачно … и може се процјењивати одвојено за свако наведено лице …".
St. 9: "Банка није у обавези да формира групу повезаних лица по основу контроле или међусобне
повезаности … када може детаљно документовати релевантне околности које указују на то да не постоји
један ризик упркос постојању односа контроле …". St. 10: st. 9 "предвиђена је у изузетним случајевима и
потребно је одобрење наведеног изузетка од стране управе банке …".

Validity (`meta.json`, MH-376): 103/26 inserted čl. 3a–3c; its čl. 5 st. 2: "Члан 1. став 1. и члан 2.
ове одлуке примјењује се од 31.12.2026. године." The decision as a whole applies "у складу са примјеном
члана 292а. Закона о банкама Републике Српске" (čl. 22 st. 1), a day not recorded (`applies_from`
unknown).

Kept explicit:
* situation: persons to whom an RS bank is exposed, one of which (the controller) may control the
  others, on a given day: the controller's kind (one of the four BiH governments st. 8 names: the
  Council of Ministers, the RS, FBiH and Brčko District Governments; a central government of another
  country; an FBiH cantonal government, which st. 8 does **not** name, unlike the FBiH decision; anyone
  else); whether it controls the others; what the bank has proven about one risk (nothing; the contrary
  of tač. 24 podtač. 1; the documentation of st. 9 with the management's approval of st. 10, read as a
  proof of the contrary: three-valued, so "st. 9 met, nothing proven" does not occur); and whether the
  day is on or after 31.12.2026, when čl. 3a and 3b start to apply (103/26 čl. 5 st. 2: an `Exception`
  of each Odluka norm before that day).
  Situation type restrictions, the same for every norm: control only, no economic interdependence
  (podtač. 2, which st. 8 also reaches; the finding is about podtač. 1); and only days on which the
  decision as a whole applies (čl. 22 st. 1 with ZB čl. 292a). The second is the finding's open term:
  the module does not decide on which day the decision starts to apply, and its witness day (on or after
  31.12.2026) holds only on days it does.
* conduct: whether the bank treats the controller and everyone it controls as one group of connected
  clients (a coarsening into the Odluka's own class, as in BIH-0108; the 25 % limit of čl. 107 the group
  bears is not searched).
* norms: the law's duty (tač. 24 podtač. 1 with čl. 107 st. 1: one group where there is control) with
  "ако се не докаже другачије" as an `Exception`; Odluka čl. 3b st. 1 (the same duty, its own "ако се не
  докаже другачије" an `Exception`); čl. 3a st. 8 as a **permission** (need not be one group: a named
  government in control) with `overrides` for "Независно од дефиниције … Закона о банкама Републике
  Српске"; čl. 3a st. 9–10 as a permission (need not be one group, its documentation and approval).
* exceptions read article by article: the law's own "ако се не докаже другачије"; ZB čl. 109 st. 1
  (trading book) concerns the limit, not the grouping. In the Odluka, čl. 3a st. 6 (group even if the
  controller is no client) and st. 7 (regardless of exemptions under čl. 11) and čl. 3b st. 2–4 (indicators
  and presumptions of control) take nothing out; čl. 1 st. 3 (questions the Odluka does not define go to
  the law) is a gap rule, not a `yields` clause.

Results: over all 48 situations the search finds 8 entries: the law against st. 8, and Odluka čl. 3b
st. 1 against st. 8, for a named BiH government or a foreign central government in control with
nothing proven on or after 31.12.2026 (2 situations); each both orders. st. 9 meets nothing: where it
applies the contrary is proven, which defeats both duties. Before 31.12.2026 nothing collides on the text in
`corpus/` (čl. 3a and 3b do not apply yet). **Added after the comparison (MH-388):** until 30.12.2026 the
decision's earlier čl. 2 st. 1 tač. 2, which 103/26 čl. 1 st. 1 replaced (its old wording is in
`scripts/corpus/amendments/rs-odluka-o-velikim-izlozenostima.json`), held the same permission ("Независно од
подт. 1. и 2. дефиниције групе повезаних лица …"), as the first module notes; that wording is not in
`corpus/` and was not searched, so "nothing before 31.12.2026" is a statement about the text searched, not
about the law on those days. The law against st. 8 is carried to `GenuineConflictAt` (law against bylaw,
`unsettled_of_rank_ne`; "независно од" as `overrides`, which reaches only the same rank). The čl. 3b entries
are **settled**: st. 8 is strictly narrower within one act (`settled_govt`). Repaired control: st. 8 limited
to a group whose contrary is proven is verified clean (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0115

open BihLaw.Search

/-- Who the controller is (Odluka čl. 3a st. 8). -/
inductive Controller where
  /-- The Council of Ministers of BiH, the RS, FBiH or Brčko District Government (named in st. 8). -/
  | bih
  /-- A central government of another country (named in st. 8). -/
  | foreign
  /-- An FBiH cantonal government (not named in st. 8). -/
  | canton
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- What the bank has proven about one risk. -/
inductive Proof where
  | none
  /-- The contrary of ZB čl. 2 st. 1 tač. 24 podtač. 1 ("ako se ne dokaže drugačije"). -/
  | contrary
  /-- The documentation of Odluka čl. 3a st. 9 with the approval of st. 10 (read as a proof of the
  contrary). -/
  | st9
  deriving DecidableEq, Repr

/-- Persons an RS bank is exposed to, on a day the decision applies (restrictions in the header). -/
structure Case where
  controller : Controller
  /-- The controller controls the others (ZB čl. 2 st. 1 tač. 12, 24 podtač. 1). -/
  control : Bool
  proof : Proof
  /-- The day is on or after 31.12.2026 (103/26 čl. 5 st. 2: čl. 3a–3c apply). -/
  from31Dec2026 : Bool
  deriving DecidableEq, Repr

def controllers : Enumeration Controller :=
  ⟨[.bih, .foreign, .canton, .other], fun k => by cases k <;> simp⟩

def proofs : Enumeration Proof := ⟨[.none, .contrary, .st9], fun k => by cases k <;> simp⟩

def allCases : Enumeration Case :=
  (((controllers.prod Enumeration.bool).prod proofs).prod Enumeration.bool).map
    (fun p => ⟨p.1.1.1, p.1.1.2, p.1.2, p.2⟩) (fun ⟨k, b, q, d⟩ => ⟨(((k, b), q), d), rfl⟩)

def zb (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def odluka (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- A norm fixing (`.duty`) or allowing (`.permission`) `v` where `test` holds, with its exceptions. -/
def mk (src : Source) (k : Stance) (test : Case → Bool) (v : Bool)
    (excs : List (Source × (Case → Bool)) := [])
    (overrides : Source → Prop := fun _ => False) : MixedNorm Case Bool where
  norm := { source := src, scope := fun s => test s = true, overrides := overrides,
            exceptions := excs.map fun e => { source := e.1, holds := fun s => e.2 s = true },
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := fun s => test s && excs.all fun e => !e.2 s
  value := fun _ => v
  test_iff := fun s => by
    simp only [Norm.applies, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true', List.mem_map]
    constructor
    · rintro ⟨h, hx⟩
      refine ⟨h, ?_⟩
      rintro _ ⟨e, he, rfl⟩ hs
      have := hx e he
      simp_all
    · rintro ⟨h, hx⟩
      refine ⟨h, fun e he => ?_⟩
      have := hx _ ⟨e, he, rfl⟩
      cases h' : e.2 s <;> simp_all
  fixes := rfl

/-- A government st. 8 names. -/
def named (s : Case) : Bool := s.controller == .bih || s.controller == .foreign

/-- The contrary of podtač. 1 is proven (with or without st. 9–10). -/
def proven (s : Case) : Bool := s.proof != .none

/-- Not yet governed: the day is before 31.12.2026 (103/26 čl. 5 st. 2). -/
def notYet : Source × (Case → Bool) :=
  (odluka "103/26 čl. 5 st. 2 (čl. 3a–3c apply from 31.12.2026)", fun s => !s.from31Dec2026)

/-- ZB čl. 2 st. 1 tač. 24 podtač. 1 with čl. 107 st. 1: persons one of which controls the others are
one group of connected clients, unless the contrary is proven. -/
def law : MixedNorm Case Bool :=
  mk (zb "čl. 2 st. 1 tač. 24 podtač. 1") .duty (fun s => s.control) true
    [(zb "čl. 2 st. 1 tač. 24 podtač. 1 (ako se ne dokaže drugačije)", proven)]

/-- Odluka čl. 3b st. 1: the bank groups by control as podtač. 1 says, unless the contrary is proven. -/
def odlukaGroup : MixedNorm Case Bool :=
  mk (odluka "čl. 3b st. 1") .duty (fun s => s.control) true
    [(odluka "čl. 3b st. 1 (ако се не докаже другачије)", proven), notYet]

/-- Odluka čl. 3a st. 8: a named government in control and the persons it controls need not be one
group, "Независно од дефиниције … Закона о банкама Републике Српске". -/
def govt : MixedNorm Case Bool :=
  mk (odluka "čl. 3a st. 8") .permission (fun s => s.control && named s) false [notYet]
    (overrides := fun src => src.act = "Zakon o bankama Republike Srpske")

/-- Odluka čl. 3a st. 9–10: the bank need not group where it documents that there is no one risk,
approved by its management. -/
def st9 : MixedNorm Case Bool :=
  mk (odluka "čl. 3a st. 9") .permission (fun s => s.control && s.proof == .st9) false [notYet]

def norms : List (MixedNorm Case Bool) := [law, odlukaGroup, govt, st9]

/-- A situation (controller, control, proof, on or after 31.12.2026). -/
abbrev c (k : Controller) (b : Bool) (q : Proof) (d : Bool) : Case := ⟨k, b, q, d⟩

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(c .bih true .none true, "čl. 2 st. 1 tač. 24 podtač. 1", "čl. 3a st. 8"),
     (c .bih true .none true, "čl. 3b st. 1", "čl. 3a st. 8"),
     (c .bih true .none true, "čl. 3a st. 8", "čl. 2 st. 1 tač. 24 podtač. 1"),
     (c .bih true .none true, "čl. 3a st. 8", "čl. 3b st. 1"),
     (c .foreign true .none true, "čl. 2 st. 1 tač. 24 podtač. 1", "čl. 3a st. 8"),
     (c .foreign true .none true, "čl. 3b st. 1", "čl. 3a st. 8"),
     (c .foreign true .none true, "čl. 3a st. 8", "čl. 2 st. 1 tač. 24 podtač. 1"),
     (c .foreign true .none true, "čl. 3a st. 8", "čl. 3b st. 1")] := by decide

theorem search_length : (MixedNorm.report norms allCases.all).length = 8 := by decide

/-- The witness: the RS Government controlling companies, nothing proven, on 31.12.2026 or later. -/
def point : Case := ⟨.bih, true, .none, true⟩

theorem found : (point, law.toDRule, govt.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- Law against bylaw: neither yields; st. 8's `overrides` does not reach across ranks. -/
theorem unsettled : ¬ Settled law.norm govt.norm ∧ ¬ Settled govt.norm law.norm :=
  unsettled_of_rank_ne (by decide) (fun h => nomatch h) (fun h => nomatch h)

/-- **Genuine**: the RS Government controlling companies, nothing proven, on a day čl. 3a applies;
the law makes them one group, the Odluka allows assessing each controlled company separately. -/
theorem genuine : GenuineConflictAt law.norm govt.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict law.norm govt.norm := ⟨point, genuine⟩

theorem found_foreign :
    (⟨.foreign, true, .none, true⟩, law.toDRule, govt.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- The same for a foreign central government. -/
theorem genuine_foreign : GenuineConflictAt law.norm govt.norm ⟨.foreign, true, .none, true⟩ :=
  (Candidate.ofMixedMem found_foreign).genuine unsettled.1 unsettled.2

/-- Before 31.12.2026 st. 8 does not apply yet (103/26 čl. 5 st. 2). -/
theorem exception_notYet : ¬ GenuineConflictAt law.norm govt.norm ⟨.bih, true, .none, false⟩ :=
  not_genuine_of_defeated (.inr ⟨_, List.Mem.head _, rfl⟩)

/-- Where the contrary is proven, the law's own exception defeats it. -/
theorem exception_proven : ¬ GenuineConflictAt law.norm govt.norm ⟨.bih, true, .contrary, true⟩ :=
  not_genuine_of_defeated (.inl ⟨_, List.Mem.head _, rfl⟩)

/-- Within the Odluka, st. 8 is *lex specialis* to čl. 3b st. 1 (a canton or anyone else falls under
čl. 3b st. 1 only); its `overrides` names the law, not the Odluka. -/
theorem settled_govt : Settled govt.norm odlukaGroup.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        show t.control = true
        revert h; show (t.control && named t) = true → _; cases t.control <;> simp,
      ⟨⟨.canton, true, .none, true⟩, rfl, show ¬ ((true && named ⟨.canton, true, .none, true⟩) = true) by decide⟩⟩
    (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h)

theorem not_genuine_govt : ¬ GenuineConflict govt.norm odlukaGroup.norm :=
  not_genuineConflict_of_settled (.inl settled_govt)

/-- Repaired control: st. 8 only where the contrary is proven (the law's "ako se ne dokaže drugačije"). -/
def govtRepaired : MixedNorm Case Bool :=
  mk (odluka "čl. 3a st. 8 (repaired)") .permission (fun s => s.control && named s && proven s) false
    [notYet]

def repairedNorms : List (MixedNorm Case Bool) := [law, odlukaGroup, govtRepaired, st9]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0115
