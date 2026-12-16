import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0071

MH-388 (Lexifina 8f), finite-case re-encoding 1 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0071 were opened.

Acts read (`corpus/state/zakon-o-javnim-nabavkama`, `corpus/state/pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije`):
Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; 59/22 čl. 36 replaced words of
čl. 89) and the Council of Ministers' Pravilnik o uslovima i načinu korištenja e-aukcije (Službeni
glasnik BiH 80/23, applied from 1.1.2024, čl. 14), adopted under ZJN čl. 123 st. 2 (preamble).

ZJN čl. 89 st. 2 (in the chapter on the competitive request, čl. 88–89): "Svaki ponuđač može ponuditi
samo jednu cijenu, i to ukupnu cijenu, koju ne može mijenjati nakon isteka roka za dostavu ponuda.
Ugovorni organ ne može pregovarati o ponudi, kao ni o cijeni." čl. 60 st. 4: "U periodu produženja
važenja ponude ponuda se ne može mijenjati." čl. 123 st. 2: "Elektronske nabavke, elektronska aukcija
… bit će definirani podzakonskim aktom koji donosi Vijeće ministara BiH" (a delegation; it does not
say the bylaw may depart from the law, so no `yields`).

Pravilnik čl. 3 tač. a: "\"E-Aukcija\" je elektronski proces provođenja dijela postupka javne nabavke,
koji uključuje podnošenje novih cijena, izmijenjenih naniže, i/ili novih vrijednosti određenih
elemenata ponude, a odvija se nakon početne ocjene ponuda …". čl. 4 st. 1: "E-Aukciju je moguće
koristiti u postupku dodjele ugovora/okvirnog sporazuma putem otvorenog i ograničenog postupka,
pregovaračkog postupka sa objavom obavještenja o nabavci, konkurentskog zahtjeva za dostavu ponuda i u
sistemu kvalifikacije iz člana 85. Zakona". St. 2: "U slučaju prijema jedne prihvatljive ponude
e-Aukcija se ne zakazuje." St. 3: services or works whose subject is intellectual work "a koji se ne
mogu rangirati pomoću automatskih metoda ocjene, ne mogu biti predmet e-Aukcije." St. 4: "E-Aukcija je
moguća ako je predviđena u obavještenju o nabavci i tenderskoj dokumentaciji." čl. 10 st. 1: "Svako
snižavanje cijene ponude je moguće u rasponu od 0,1% do 10% od ponuđene cijene."

Kept explicit:
* situation: an acceptable tender in a procurement procedure under the ZJN after the deadline for
  tenders and the initial evaluation (the stage at which an e-auction runs, čl. 3 tač. a; situation
  type restriction, the same for every norm). Features: the procedure (open, restricted, negotiated
  with a notice, competitive request, any other: negotiated without a notice, competitive dialogue,
  direct agreement, design contest); whether the e-auction is provided in the notice and the tender
  documentation (Pravilnik čl. 4 st. 4); one acceptable tender only (čl. 4 st. 2); intellectual work
  that automatic methods cannot rank (čl. 4 st. 3); whether the stage falls in an extension of the
  tender's validity the tenderer accepted (ZJN čl. 60 st. 2–4). The qualification system of ZJN čl. 85
  is no category of its own: under čl. 85 st. 11 tenderers are chosen in a restricted or negotiated
  procedure, counted there.
* conduct: what the tenderer does with its price after the deadline: leaves it unchanged, lowers it,
  or raises it (the Pravilnik's own class "izmijenjenih naniže" against any change). The band of
  0,1 % to 10 % per step (čl. 10 st. 1) is a computed bound inside "lowered"; it narrows the
  permission without emptying it, and stays outside the search. Other elements of the tender (the
  economically most advantageous tender's sub-criteria) are left out; the finding is about the price.
* norms: ZJN čl. 89 st. 2 first sentence (a duty: unchanged, in a competitive request); ZJN čl. 60 st. 4
  (a duty: unchanged, during an accepted extension of validity, any procedure); Pravilnik čl. 4 st. 1
  with čl. 3 tač. a and čl. 4 st. 4 (a **permission**: lowered, in the four procedures named, the
  e-auction provided), with čl. 4 st. 2 and st. 3 as `Exception`s.
* left out, with the reason: ZJN čl. 89 st. 2 second sentence and čl. 65 st. 3 (no negotiation in the
  open and restricted procedure) govern the contracting authority's negotiating, another conduct; an
  e-auction is an automatic ranking (čl. 3 tač. a), and whether it is a "negotiation" is a reading this
  module does not take. ZJN čl. 72 st. 5 ("Prilikom dodjele ugovora … cijena navedena u najpovoljnijoj
  ponudi … ne mogu se mijenjati") governs the award, after the e-auction (Pravilnik čl. 7 st. 5, čl. 10
  st. 2). Pravilnik čl. 11 (e-auction for at least 60 % of procedures) is a ratio over procedures.
* exceptions read article by article: the ZJN has none to čl. 89 st. 2 or čl. 60 st. 4 (čl. 87 st. 4
  lets the authority choose another procedure, which changes the procedure, not the rule; čl. 72 st. 5
  "Izuzetno" concerns price variation clauses in the contract). In the Pravilnik, čl. 4 st. 2 and st. 3
  take cases out of st. 1; čl. 9 (cancelling and rescheduling) and čl. 13 (transitional) take nothing
  out; čl. 1 has no clause on priority.

Results: over all 80 situations the search finds 12 entries: ZJN čl. 89 st. 2 against Pravilnik čl. 4
st. 1 in a competitive request with the e-auction provided, more than one acceptable tender and no
unrankable intellectual work (2 situations: inside or outside an extension of validity), and ZJN čl. 60
st. 4 against čl. 4 st. 1 in each of the four procedures with the e-auction provided during an accepted
extension (4); each both orders. The two duties agree everywhere. Law against bylaw, `unsettled_of_rank_ne`.
The čl. 60 st. 4 entries are outside the finding: the search reports them because the module searches
every provision on the conduct; they are not a finding (`documentation/benchmark/mh-369b.md`, "MH-388").
Repaired control: čl. 4 st. 1 without the competitive request and outside an extension of validity is
verified clean against both duties (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0071

open BihLaw.Search

/-- The procedure (ZJN čl. 19, čl. 87 st. 1). -/
inductive Procedure where
  | open_
  | restricted
  /-- Negotiated procedure with a notice (čl. 20, 27). -/
  | negotiatedNotice
  /-- Competitive request for tenders (čl. 87 st. 1 tač. a, čl. 88–89). -/
  | competitiveRequest
  /-- Negotiated without a notice, competitive dialogue, direct agreement, design contest. -/
  | other
  deriving DecidableEq, Repr

/-- What the tenderer does with its price after the deadline for tenders. -/
inductive Price where
  | unchanged
  /-- "izmijenjenih naniže" (Pravilnik čl. 3 tač. a). -/
  | lowered
  | raised
  deriving DecidableEq, Repr

/-- An acceptable tender after the deadline and the initial evaluation (restriction in the header). -/
structure Case where
  procedure : Procedure
  /-- The e-auction is provided in the notice and the tender documentation (Pravilnik čl. 4 st. 4). -/
  provided : Bool
  /-- Only one acceptable tender was received (Pravilnik čl. 4 st. 2). -/
  single : Bool
  /-- Services or works of intellectual work that automatic methods cannot rank (čl. 4 st. 3). -/
  intellectual : Bool
  /-- The stage falls in an extension of validity the tenderer accepted (ZJN čl. 60 st. 4). -/
  extended : Bool
  deriving DecidableEq, Repr

def procedures : Enumeration Procedure :=
  ⟨[.open_, .restricted, .negotiatedNotice, .competitiveRequest, .other], fun p => by cases p <;> simp⟩

def allCases : Enumeration Case :=
  ((((procedures.prod Enumeration.bool).prod Enumeration.bool).prod Enumeration.bool).prod
      Enumeration.bool).map (fun p => ⟨p.1.1.1.1, p.1.1.1.2, p.1.1.2, p.1.2, p.2⟩)
    (fun ⟨a, b, c, d, e⟩ => ⟨((((a, b), c), d), e), rfl⟩)

def zjn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o uslovima i načinu korištenja e-aukcije",
    gazette := "Službeni glasnik BiH 80/23", article }

/-- A norm fixing (`.duty`) or allowing (`.permission`) `v` where `test` holds, with its exceptions
(`excs`: each exception's source, and a test true where it holds). -/
def mk {C : Type} (src : Source) (k : Stance) (test : Case → Bool) (v : C)
    (excs : List (Source × (Case → Bool)) := []) : MixedNorm Case C where
  norm := { source := src, scope := fun s => test s = true,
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

/-- The four procedures of Pravilnik čl. 4 st. 1. -/
def eligible (s : Case) : Bool := s.procedure != .other

/-- ZJN čl. 89 st. 2: in a competitive request the tenderer may not change its price after the
deadline for tenders. -/
def zjn89 : MixedNorm Case Price :=
  mk (zjn "čl. 89 st. 2") .duty (fun s => s.procedure == .competitiveRequest) .unchanged

/-- ZJN čl. 60 st. 4: during an extension of validity the tender cannot be changed. -/
def zjn60 : MixedNorm Case Price :=
  mk (zjn "čl. 60 st. 4") .duty (fun s => s.extended) .unchanged

/-- Pravilnik čl. 4 st. 1 with čl. 3 tač. a and čl. 4 st. 4: in an e-auction provided for in one of
the four procedures, tenderers submit new prices "izmijenjenih naniže"; except a single acceptable
tender (st. 2) and unrankable intellectual work (st. 3). -/
def eAuction : MixedNorm Case Price :=
  mk (pravilnik "čl. 4 st. 1") .permission (fun s => eligible s && s.provided) .lowered
    [(pravilnik "čl. 4 st. 2", fun s => s.single), (pravilnik "čl. 4 st. 3", fun s => s.intellectual)]

def norms : List (MixedNorm Case Price) := [zjn89, zjn60, eAuction]

/-- A situation (procedure, provided, single, intellectual, extended). -/
abbrev c (p : Procedure) (pr si it ex : Bool) : Case := ⟨p, pr, si, it, ex⟩

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(c .open_ true false false true, "čl. 60 st. 4", "čl. 4 st. 1"),
     (c .open_ true false false true, "čl. 4 st. 1", "čl. 60 st. 4"),
     (c .restricted true false false true, "čl. 60 st. 4", "čl. 4 st. 1"),
     (c .restricted true false false true, "čl. 4 st. 1", "čl. 60 st. 4"),
     (c .negotiatedNotice true false false true, "čl. 60 st. 4", "čl. 4 st. 1"),
     (c .negotiatedNotice true false false true, "čl. 4 st. 1", "čl. 60 st. 4"),
     (c .competitiveRequest true false false false, "čl. 89 st. 2", "čl. 4 st. 1"),
     (c .competitiveRequest true false false false, "čl. 4 st. 1", "čl. 89 st. 2"),
     (c .competitiveRequest true false false true, "čl. 89 st. 2", "čl. 4 st. 1"),
     (c .competitiveRequest true false false true, "čl. 60 st. 4", "čl. 4 st. 1"),
     (c .competitiveRequest true false false true, "čl. 4 st. 1", "čl. 89 st. 2"),
     (c .competitiveRequest true false false true, "čl. 4 st. 1", "čl. 60 st. 4")] := by decide

theorem search_length : (MixedNorm.report norms allCases.all).length = 12 := by decide

/-- The witness: a competitive request with the e-auction provided, several acceptable tenders,
no intellectual work, no extension of validity. -/
def point : Case := ⟨.competitiveRequest, true, false, false, false⟩

theorem found : (point, zjn89.toDRule, eAuction.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- Law against bylaw: neither yields (ZJN čl. 123 st. 2 is a delegation). -/
theorem unsettled : ¬ Settled zjn89.norm eAuction.norm ∧ ¬ Settled eAuction.norm zjn89.norm :=
  unsettled_of_rank_ne (by decide) (fun h => nomatch h) (fun h => nomatch h)

/-- **Genuine**: in a competitive request with an e-auction provided and several acceptable tenders,
the law forbids changing the price after the deadline, the Pravilnik allows lowering it. -/
theorem genuine : GenuineConflictAt zjn89.norm eAuction.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict zjn89.norm eAuction.norm := ⟨point, genuine⟩

/-- Outside the finding: an open procedure, e-auction provided, during an accepted extension of
validity (ZJN čl. 60 st. 4). -/
def pointExtended : Case := ⟨.open_, true, false, false, true⟩

theorem found_extended :
    (pointExtended, zjn60.toDRule, eAuction.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.tail _ (List.Mem.head _))
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

theorem unsettled_extended : ¬ Settled zjn60.norm eAuction.norm ∧ ¬ Settled eAuction.norm zjn60.norm :=
  unsettled_of_rank_ne (by decide) (fun h => nomatch h) (fun h => nomatch h)

theorem genuine_extended : GenuineConflictAt zjn60.norm eAuction.norm pointExtended :=
  (Candidate.ofMixedMem found_extended).genuine unsettled_extended.1 unsettled_extended.2

/-- With a single acceptable tender, Pravilnik čl. 4 st. 2 defeats the permission. -/
theorem exception_single :
    ¬ GenuineConflictAt zjn89.norm eAuction.norm ⟨.competitiveRequest, true, true, false, false⟩ :=
  not_genuine_of_defeated (.inr ⟨_, List.Mem.head _, rfl⟩)

/-- For unrankable intellectual work, čl. 4 st. 3 defeats it. -/
theorem exception_intellectual :
    ¬ GenuineConflictAt zjn89.norm eAuction.norm ⟨.competitiveRequest, true, false, true, false⟩ :=
  not_genuine_of_defeated (.inr ⟨_, List.Mem.tail _ (List.Mem.head _), rfl⟩)

/-- Repaired control: the e-auction only in the open, restricted and negotiated procedure with a
notice, and not during an accepted extension of validity. -/
def eAuctionRepaired : MixedNorm Case Price :=
  mk (pravilnik "čl. 4 st. 1 (repaired)") .permission
    (fun s => eligible s && s.procedure != .competitiveRequest && s.provided && !s.extended) .lowered
    [(pravilnik "čl. 4 st. 2", fun s => s.single), (pravilnik "čl. 4 st. 3", fun s => s.intellectual)]

def repairedNorms : List (MixedNorm Case Price) := [zjn89, zjn60, eAuctionRepaired]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0071
