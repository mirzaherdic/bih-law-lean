import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0108

MH-386 (Lexifina 8e), finite-case re-encoding 3 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0108 were opened.

Acts read (`corpus/fbih/zakon-o-bankama`, `corpus/fbih/odluka-o-velikim-izlozenostima`, and the
definitions of `corpus/fbih/odluka-o-izracunavanju-kapitala-banke` čl. 2 tač. w–y): Zakon o bankama
(Službene novine Federacije BiH 27/17, 22/25, 59/26) and the Banking Agency's Odluka o velikim
izloženostima (Službene novine Federacije BiH 98/25), adopted "Na osnovu čl. 89. i 90. Zakona o
bankama" (preamble).

ZoB čl. 2 tač. u: "Grupa povezanih lica znači jedno od slјedećeg: 1) dva ili više fizičkih ili
pravnih lica koje, ako se ne dokaže drugačije, predstavlјaju jedan rizik, jer jedno od njih, direktno
ili indirektno, ima kontrolu nad drugim licem ili drugim licima; 2) …" (economic interdependence).
čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica … ne smije prelaziti 25%
osnovnog kapitala banke." St. 7: "Agencija propisuje bliže uslove i način izračuna velike izloženosti
…" (a delegation, no `yields`).

Odluka čl. 2 tač. c: the group of connected clients is that of ZoB čl. 2 tač. u "uzimajući dodatno pri
tome u obzir i odredbe poglavlja I. ove odluke". čl. 3 st. 1 tač. a and čl. 4 st. 1: "banka će dva ili
više lica svrstati u jednu grupu povezanih lica po osnovu odnosa kontrole ukoliko je utvrđeno
kontrolno učešće …". čl. 3 st. 8: "Zbog posebnosti profila rizika centralne vlade, neovisno o članu 2.
tačka u) alineja 1) i 2) Zakona o bankama, …, kada centralna vlada … ima direktnu kontrolu, odnosno
kontrolno učešće nad … jednim ili više fizičkih ili pravnih lica, grupa koju čine centralna vlada i sva
fizička ili pravna lica nad kojima ona … ima direktnu ili indirektnu kontrolu … ne mora se smatrati
jednom grupom povezanih lica. Umjesto toga, postojanje grupe … može se procjenjivati posebno za svako
lice nad kojim ona … ima direktnu kontrolu …". St. 9: "Odredbe iz stava (8) ovog člana se odnose i na
Vladu FBiH, Vladu Republike Srpske, Vladu Brčko distrikta i vlade kantona u FBiH." St. 10: the bank
need not group persons "samo u iznimnim i rijetkim slučajevima", when it "a) detaljno i cjelovito
dokumentuje …; b) neosporno dokaže da dva ili više lica ne predstavljaju, niti je vjerovatno da će
predstavljati jedan rizik …; c) osigura odobrenje … uprave banke …; d) ima prethodno uspostavljen
sistem praćenja … (ne veće od 3% u odnosu na osnovi kapital banke) …".

Kept explicit:
* situation: persons to whom an FBiH bank is exposed, one of which (the controller) may control the
  others: the controller's kind (a central government, Odluka o izračunavanju kapitala čl. 2 tač. w;
  the FBiH, RS or Brčko District Government; a cantonal government; any other person, municipalities
  included, which st. 9 does not name), whether it controls the others (ZoB čl. 2 tač. k, u), and what
  the bank has proven about one risk: nothing, the contrary of ZoB tač. u ("ako se ne dokaže
  drugačije"), or that together with the conditions of Odluka čl. 3 st. 10 (a three-valued feature:
  st. 10 tač. b is a proof of the contrary, so st. 10 without the law's proof does not occur).
  Situation type restriction, the same for every norm: control only, no economic interdependence
  (alineja 2, which st. 8 also reaches; the finding is about alineja 1). "Direktnu kontrolu" of st. 8
  is no feature: a government that controls anyone directly or indirectly controls someone directly
  (the first link of the chain).
* conduct: whether the bank treats the controller and everyone it controls as one group of connected
  clients. The 3 % cap of st. 10 tač. d is a computed bound; it is in the proof feature, which the
  search cannot check.
* norms: the law's duty (tač. u alineja 1 with čl. 90 st. 1: one group where there is control), with
  "ako se ne dokaže drugačije" as an `Exception`; Odluka čl. 4 st. 1 with čl. 3 st. 1 tač. a (a duty:
  one group where there is control); čl. 3 st. 8–9 as a **permission** (need not be one group: a
  government of st. 8 or st. 9 in control), with `overrides` set for "neovisno o članu 2. tačka u) …
  Zakona o bankama"; čl. 3 st. 10 as a permission (need not be one group, its conditions met).
* exceptions read article by article: the law's own "ako se ne dokaže drugačije"; ZoB čl. 90 st. 3
  (trading book) concerns the 25 % limit, not the grouping. In the Odluka, čl. 3 st. 7 (grouping
  regardless of exemption from čl. 9) and čl. 4 st. 2–3 (how to establish control; st. 3 tač. c names
  central governments among the controllers to consider) take nothing out; čl. 1 st. 3 (questions the
  Odluka does not define go to the law) is a gap rule, not a `yields` clause, and st. 8 defines this
  question.

Results: over all 24 situations the search finds 32 entries: the law against st. 8–9 for each
government in control with nothing proven (3 situations); Odluka čl. 4 st. 1 against st. 8–9 for each
government in control whatever is proven (9); čl. 4 st. 1 against st. 10 for any controller with st.
10's conditions met (4); each both orders. The law against st. 10 never: where st. 10 applies the
law's own exception holds. The law against st. 8–9 is carried to `GenuineConflictAt` (law against
bylaw, `unsettled_of_rank_ne`; st. 8's "neovisno o" is an `overrides` clause, which reaches only norms
of the same rank). The intra-Odluka entries are **settled**: st. 8–9 and st. 10 are each strictly
narrower than čl. 4 st. 1 within one act (`settled_govt`, `settled_st10`). The law's exception defeats
it where the contrary is proven (`exception_proven`). Repaired control: st. 8–9 limited to a group whose
contrary is proven (in line with the law) is verified clean against the law and st. 10 (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0108

open BihLaw.Search

/-- Who the controller is (Odluka čl. 3 st. 8–9). -/
inductive Controller where
  /-- A central government (Odluka o izračunavanju kapitala čl. 2 tač. w). -/
  | central
  /-- The FBiH, RS or Brčko District Government. -/
  | entity
  /-- A cantonal government in FBiH. -/
  | canton
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- What the bank has proven about one risk. -/
inductive Proof where
  | none
  /-- The contrary of ZoB čl. 2 tač. u alineja 1 ("ako se ne dokaže drugačije"). -/
  | contrary
  /-- The contrary, with the conditions of Odluka čl. 3 st. 10 tač. a–d. -/
  | st10
  deriving DecidableEq, Repr

/-- Persons an FBiH bank is exposed to (restriction in the header). -/
structure Case where
  controller : Controller
  /-- The controller controls the others (ZoB čl. 2 tač. k, u alineja 1). -/
  control : Bool
  proof : Proof
  deriving DecidableEq, Repr

def controllers : Enumeration Controller :=
  ⟨[.central, .entity, .canton, .other], fun k => by cases k <;> simp⟩

def proofs : Enumeration Proof := ⟨[.none, .contrary, .st10], fun k => by cases k <;> simp⟩

def allCases : Enumeration Case :=
  ((controllers.prod Enumeration.bool).prod proofs).map (fun p => ⟨p.1.1, p.1.2, p.2⟩)
    (fun ⟨k, b, q⟩ => ⟨((k, b), q), rfl⟩)

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- A norm fixing (`.duty`) or allowing (`.permission`) `v` where `test` holds, with at most one
exception (`exc`: its source, and a test true where the exception holds). -/
def mk (src : Source) (k : Stance) (test : Case → Bool) (v : Bool)
    (exc : Option (Source × (Case → Bool)) := none)
    (overrides : Source → Prop := fun _ => False) : MixedNorm Case Bool where
  norm := { source := src, scope := fun s => test s = true, overrides := overrides,
            exceptions := match exc with
              | none => []
              | some (e, t) => [{ source := e, holds := fun s => t s = true }],
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := fun s => match exc with
    | none => test s
    | some (_, t) => test s && !t s
  value := fun _ => v
  test_iff := fun s => by
    cases exc with
    | none => exact ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
    | some p =>
      obtain ⟨e, t⟩ := p
      simp only [Norm.applies, List.mem_singleton, forall_eq, Bool.and_eq_true, Bool.not_eq_true']
      cases t s <;> simp
  fixes := rfl

/-- A government of Odluka čl. 3 st. 8 or st. 9. -/
def government (s : Case) : Bool := s.controller != .other

/-- The contrary of tač. u is proven (with or without st. 10's conditions). -/
def proven (s : Case) : Bool := s.proof != .none

/-- ZoB čl. 2 tač. u alineja 1 with čl. 90 st. 1: persons one of which controls the others are one
group of connected clients, unless the contrary is proven. -/
def law : MixedNorm Case Bool :=
  mk (zob "čl. 2 tač. u alineja 1") .duty (fun s => s.control) true
    (some (zob "čl. 2 tač. u alineja 1 (ako se ne dokaže drugačije)", proven))

/-- Odluka čl. 4 st. 1 with čl. 3 st. 1 tač. a: the bank groups persons where control is established. -/
def odlukaGroup : MixedNorm Case Bool :=
  mk (odluka "čl. 4 st. 1") .duty (fun s => s.control) true

/-- Odluka čl. 3 st. 8–9: a government in control and the persons it controls need not be one
group, "neovisno o članu 2. tačka u) … Zakona o bankama". -/
def govt : MixedNorm Case Bool :=
  mk (odluka "čl. 3 st. 8") .permission (fun s => s.control && government s) false
    (overrides := fun src => src.act = "Zakon o bankama")

/-- Odluka čl. 3 st. 10: the bank need not group persons when its conditions are met. -/
def st10 : MixedNorm Case Bool :=
  mk (odluka "čl. 3 st. 10") .permission (fun s => s.control && s.proof == .st10) false

def norms : List (MixedNorm Case Bool) := [law, odlukaGroup, govt, st10]

/-- A situation (controller, control, proof). -/
abbrev c (k : Controller) (b : Bool) (q : Proof) : Case := ⟨k, b, q⟩

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(c .central true .none, "čl. 2 tač. u alineja 1", "čl. 3 st. 8"),
     (c .central true .none, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .central true .none, "čl. 3 st. 8", "čl. 2 tač. u alineja 1"),
     (c .central true .none, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .central true .contrary, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .central true .contrary, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .central true .st10, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .central true .st10, "čl. 4 st. 1", "čl. 3 st. 10"),
     (c .central true .st10, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .central true .st10, "čl. 3 st. 10", "čl. 4 st. 1"),
     (c .entity true .none, "čl. 2 tač. u alineja 1", "čl. 3 st. 8"),
     (c .entity true .none, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .entity true .none, "čl. 3 st. 8", "čl. 2 tač. u alineja 1"),
     (c .entity true .none, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .entity true .contrary, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .entity true .contrary, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .entity true .st10, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .entity true .st10, "čl. 4 st. 1", "čl. 3 st. 10"),
     (c .entity true .st10, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .entity true .st10, "čl. 3 st. 10", "čl. 4 st. 1"),
     (c .canton true .none, "čl. 2 tač. u alineja 1", "čl. 3 st. 8"),
     (c .canton true .none, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .canton true .none, "čl. 3 st. 8", "čl. 2 tač. u alineja 1"),
     (c .canton true .none, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .canton true .contrary, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .canton true .contrary, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .canton true .st10, "čl. 4 st. 1", "čl. 3 st. 8"),
     (c .canton true .st10, "čl. 4 st. 1", "čl. 3 st. 10"),
     (c .canton true .st10, "čl. 3 st. 8", "čl. 4 st. 1"),
     (c .canton true .st10, "čl. 3 st. 10", "čl. 4 st. 1"),
     (c .other true .st10, "čl. 4 st. 1", "čl. 3 st. 10"),
     (c .other true .st10, "čl. 3 st. 10", "čl. 4 st. 1")] := by decide

theorem search_length : (MixedNorm.report norms allCases.all).length = 32 := by decide

/-- The witness: an entity government (say the FBiH Government) controlling companies, nothing
proven. -/
def point : Case := ⟨.entity, true, .none⟩

theorem found : (point, law.toDRule, govt.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- Law against bylaw: neither yields; st. 8's `overrides` does not reach across ranks. -/
theorem unsettled : ¬ Settled law.norm govt.norm ∧ ¬ Settled govt.norm law.norm :=
  unsettled_of_rank_ne (by decide) (fun h => nomatch h) (fun h => nomatch h)

/-- **Genuine**: an entity government controlling companies, nothing proven; the law makes them one
group, the Odluka allows assessing each controlled company separately. -/
theorem genuine : GenuineConflictAt law.norm govt.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict law.norm govt.norm := ⟨point, genuine⟩

theorem found_central :
    (⟨.central, true, .none⟩, law.toDRule, govt.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- The same for a central government (st. 8 itself). -/
theorem genuine_central : GenuineConflictAt law.norm govt.norm ⟨.central, true, .none⟩ :=
  (Candidate.ofMixedMem found_central).genuine unsettled.1 unsettled.2

/-- Within the Odluka, st. 8–9 is *lex specialis* to čl. 4 st. 1 (another controller falls under
čl. 4 st. 1 only); its `overrides` names the law, not the Odluka. -/
theorem settled_govt : Settled govt.norm odlukaGroup.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        show t.control = true
        revert h; show (t.control && government t) = true → _; cases t.control <;> simp,
      ⟨⟨.other, true, .none⟩, rfl, show ¬ ((true && government ⟨.other, true, .none⟩) = true) by decide⟩⟩
    (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h)

/-- Likewise st. 10. -/
theorem settled_st10 : Settled st10.norm odlukaGroup.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        show t.control = true
        revert h; show (t.control && t.proof == .st10) = true → _; cases t.control <;> simp,
      ⟨⟨.other, true, .none⟩, rfl, show ¬ ((true && Proof.none == .st10) = true) by decide⟩⟩
    (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h)

/-- Where the contrary is proven, the law's own exception defeats it. -/
theorem exception_proven : ¬ GenuineConflictAt law.norm govt.norm ⟨.entity, true, .contrary⟩ :=
  not_genuine_of_defeated (.inl ⟨_, List.Mem.head _, rfl⟩)

/-- Repaired control: st. 8–9 for a government's group only where the contrary is proven (the law's
"ako se ne dokaže drugačije"). -/
def govtRepaired : MixedNorm Case Bool :=
  mk (odluka "čl. 3 st. 8 (repaired)") .permission
    (fun s => s.control && government s && proven s) false

def repairedNorms : List (MixedNorm Case Bool) := [law, govtRepaired, st10]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0108
