import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0128

MH-384 (Lexifina 8d), finite-case re-encoding 3 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0128 were opened.

Act read (`corpus/state/zakon-o-centralnoj-banci-bosne-i-hercegovine`): Zakon o Centralnoj banci Bosne i
Hercegovine (Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07; amendments
applied by hand, `meta.json`).

čl. 2 st. 3: "Osnovni zadaci Centralne banke … su: … g. da prima depozite od Bosne i Hercegovine i
komercijalnih banaka radi ispunjenja zahtjeva za obaveznim rezervama. Centralna banka može držati i
depozite Entiteta i drugih javnih institucija, kao i druge rezerve komercijalnih banaka, ukoliko to
one žele;"

čl. 52 st. 4: "Centralna banka neće djelovati kao bankarski ili fiskalni agent bilo Federacije Bosne i
Hercegovine ili Republike Srpske, ukoliko ne postoji zajednička odluka oba Entiteta."

čl. 67 st. 1: "Osim ako nije drugačije propisano ovim zakonom, Centralna banka neće: … b. držati
depozit izražen ili plativ u valuti Bosne i Hercegovine ili rezidenta Bosne i Hercegovine, …"

Kept explicit:
* situation: a deposit an Entity (the Federation or Republika Srpska; the norms treat both alike) could
  place with the Central Bank: whether the Entity wishes it (čl. 2 st. 3 tač. g, "ukoliko to one žele")
  and whether there is a joint decision of both Entities (čl. 52 st. 4). Situation type restriction,
  the same for every norm: the depositor is an Entity (other public institutions and commercial banks,
  also in tač. g, are outside čl. 52 st. 4).
* conduct: whether the Central Bank holds the deposit. Reading (the finding's): holding an Entity's
  deposits is acting as its banker ("bankarski … agent") in the sense of čl. 52 st. 4; čl. 74 tač. a
  ("… u onoj mjeri u kojoj Centralna banka djeluje kao bankar ili fiskalni agent") speaks of the bank
  acting as banker of the Entities' governments in the same terms.
* norms: tač. g as a **permission** (holding allowed where the Entity wishes); čl. 52 st. 4 as a duty
  not to hold without a joint decision; čl. 67 st. 1 tač. b as a duty not to hold, with its express
  clause as `yields` towards every provision of this law. The Entity is a resident (čl. 74 tač. d: "svako
  pravno lice koje ima ured u Bosni i Hercegovini"), so čl. 67 reaches its deposit.
* priority data: all three are provisions of one act (same `source.act`, no `posterior`). Neither
  tač. g nor čl. 52 st. 4 yields to or overrides anything; their conditions cross (a wish without a
  joint decision falls under both, a wish with a joint decision only under tač. g, no wish and no
  joint decision only under čl. 52 st. 4).
* exceptions read article by article: none. "depozit" occurs in čl. 2, 31, 36 (required reserves,
  blocking orders), 54 (deposits of BiH institutions and agencies), 67, 72, 74; "Entitet" in čl. 2, 42,
  52, 74. None carves a case out of tač. g or of čl. 52 st. 4.

Results: over all four situations the search finds tač. g against čl. 52 st. 4 where the Entity wishes
and there is no joint decision (both orders), and tač. g against čl. 67 wherever the Entity wishes
(both orders). The first is carried to `GenuineConflictAt` (`genuine`: one act, crossing conditions,
`unsettled_within_act_of_incomparable`); the second is **settled** by čl. 67's own clause (`settled_67`,
so no genuine conflict anywhere: `not_genuine_67`). Repaired control: tač. g with "uz zajedničku odluku
oba Entiteta" for the Entities is verified clean against čl. 52 st. 4 over the enumeration (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0128

open BihLaw.Search

/-- An Entity's deposit (restriction in the header). -/
structure Case where
  /-- The Entity wishes the Central Bank to hold its deposit (čl. 2 st. 3 tač. g). -/
  wishes : Bool
  /-- There is a joint decision of both Entities (čl. 52 st. 4). -/
  joint : Bool
  deriving DecidableEq, Repr

def allCases : Enumeration Case :=
  (Enumeration.bool.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩) (fun ⟨a, b⟩ => ⟨(a, b), rfl⟩)

def actTitle : String := "Zakon o Centralnoj banci Bosne i Hercegovine"

def zcb (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := actTitle,
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- A norm without exceptions fixing (`.duty`) or allowing (`.permission`) the value `v` where
`test` holds. -/
def plain (src : Source) (k : Stance) (test : Case → Bool) (v : Bool)
    (yields : Source → Prop := fun _ => False) : MixedNorm Case Bool where
  norm := { source := src, scope := fun s => test s = true, yields := yields,
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

/-- čl. 2 st. 3 tač. g: the Central Bank may hold the Entity's deposits if it wishes. -/
def mayHold : MixedNorm Case Bool := plain (zcb "čl. 2 st. 3 tač. g") .permission (fun s => s.wishes) true

/-- čl. 52 st. 4: not the Entity's banker (here: no deposit held) without a joint decision. -/
def notBanker : MixedNorm Case Bool := plain (zcb "čl. 52 st. 4") .duty (fun s => !s.joint) false

/-- čl. 67 st. 1 tač. b: no deposit of a resident, "osim ako nije drugačije propisano ovim zakonom". -/
def noDeposit : MixedNorm Case Bool :=
  plain (zcb "čl. 67 st. 1 tač. b") .duty (fun _ => true) false (yields := fun src => src.act = actTitle)

def norms : List (MixedNorm Case Bool) := [mayHold, notBanker, noDeposit]

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(⟨true, false⟩, "čl. 2 st. 3 tač. g", "čl. 52 st. 4"),
     (⟨true, false⟩, "čl. 2 st. 3 tač. g", "čl. 67 st. 1 tač. b"),
     (⟨true, false⟩, "čl. 52 st. 4", "čl. 2 st. 3 tač. g"),
     (⟨true, false⟩, "čl. 67 st. 1 tač. b", "čl. 2 st. 3 tač. g"),
     (⟨true, true⟩, "čl. 2 st. 3 tač. g", "čl. 67 st. 1 tač. b"),
     (⟨true, true⟩, "čl. 67 st. 1 tač. b", "čl. 2 st. 3 tač. g")] := by decide

theorem found :
    (⟨true, false⟩, mayHold.toDRule, notBanker.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.head _))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- One act, crossing conditions, no clause on priority. -/
theorem unsettled : ¬ Settled mayHold.norm notBanker.norm ∧ ¬ Settled notBanker.norm mayHold.norm :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := (⟨true, true⟩ : Case)) rfl (fun h => nomatch h))
    (not_moreSpecific_of (t := (⟨false, false⟩ : Case)) rfl (fun h => nomatch h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **Genuine**: the Entity wishes the Central Bank to hold its deposit and there is no joint
decision of both Entities; tač. g allows it, čl. 52 st. 4 forbids it. -/
theorem genuine : GenuineConflictAt mayHold.norm notBanker.norm ⟨true, false⟩ :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict mayHold.norm notBanker.norm := ⟨_, genuine⟩

/-- tač. g prevails over čl. 67 st. 1 tač. b by its express clause, and nothing points the other way:
čl. 67 is not narrower (it covers deposits the Entity does not wish to place), one act (no posterior),
one rank, and tač. g neither yields nor is overridden. -/
theorem settled_67 : Settled mayHold.norm noDeposit.norm := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact hp.2.2.2.elim fun _ ⟨_, h⟩ => h rfl
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem not_genuine_67 : ¬ GenuineConflict mayHold.norm noDeposit.norm :=
  not_genuineConflict_of_settled (.inl settled_67)

/-- Repaired control: tač. g with "uz zajedničku odluku oba Entiteta" for the Entities' deposits. -/
def mayHoldRepaired : MixedNorm Case Bool :=
  plain (zcb "čl. 2 st. 3 tač. g (repaired)") .permission (fun s => s.wishes && s.joint) true

def repairedNorms : List (MixedNorm Case Bool) := [mayHoldRepaired, notBanker]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired pair: no collision in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0128
