import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0079

MH-386 (Lexifina 8e), finite-case re-encoding 2 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0079 were opened.

Act read (`corpus/brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine`): Zakon o koncesijama
u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 39/25, no amending act).

čl. 2 tač. i: "ponuđač je privredni ili poslovni subjekt koji je dostavio ponudu u postupku davanja
koncesije". čl. 21 st. 1: "Poslovni subjekti dostavljaju pismene ponude u roku određenom u obavještenju
o namjeri davanja koncesije, …". St. 2: "Rok za dostavljanje ponude ne može biti kraći od 30 dana od
dana objave obavještenja …". St. 4: "Ponuda je obavezujuća za ponuđača koji je dostavio ponudu, do
isteka roka iz stava 2 ovog člana." St. 6: "U roku za dostavu ponude ponuđač može izmijeniti svoju
ponudu, dopuniti je ili odustati od ponude, a nakon isteka roka za dostavljanje ponuda, ponuda se može
samo pojašnjavati ili dopuniti na zahtjev Komisije." St. 7: "Na zahtjev davaoca koncesije, ponuđač može
produžiti rok važenja svoje ponude."

Kept explicit:
* situation: a business entity in a concession procedure, by whether it has submitted a tender
  (čl. 2 tač. i, čl. 21 st. 4 "koji je dostavio ponudu") and whether the deadline for tenders has
  expired. The phase is a feature: the deadline is a date set by the notice (čl. 20 st. 2 tač. e,
  čl. 21 st. 1), at least 30 days (st. 2) and restarted when the notice or documentation is amended
  (čl. 15 st. 6, čl. 20 st. 5), so as a date it is computed from the case. Situation type
  restriction, the same for every norm: a procedure not annulled (čl. 27); none enters a proof.
* reading of "roka iz stava 2": the deadline for tenders that st. 2 bounds ("Rok za dostavljanje
  ponude"), the one fixed by the notice (st. 1), not the 30-day minimum on its own. Under the other
  reading st. 4 binds until day 30 and st. 6 allows withdrawal until the later notice deadline; the
  collision before day 30 is the same.
* conduct: whether the tenderer withdraws its tender ("odustati od ponude"). Reading: a tender that is
  "obavezujuća" for the tenderer cannot be withdrawn by it. Amending and supplementing are left out:
  st. 6 allows them too, and a permission allowing two values does not fit `MixedNorm` (MH-384); the
  withdrawal alone carries the collision.
* norms: st. 4 (a duty: not withdrawn, a tenderer before the deadline); st. 6 first clause as a
  **permission** (withdraw, a tenderer before the deadline: "ponuđač" is by čl. 2 tač. i one that has
  submitted a tender, so the clause tests the same feature as st. 4); st. 6 second clause (a duty: not
  withdrawn after the deadline, "može samo pojašnjavati ili dopuniti"). st. 4 is not read a contrario
  (no longer binding after the deadline): st. 7 and čl. 17 st. 5 speak of the tender's own validity
  period beyond the deadline, so the text gives no permission to withdraw then.
* exceptions read article by article: none. "ponud…" occurs in čl. 8, 11, 15–17, 20–29, 31, 41; čl. 15
  st. 6 and čl. 20 st. 5 move the deadline (the phase), čl. 23 st. 7–9 (clarification on request,
  "u skladu s članom 21") repeat st. 6's second clause, čl. 27 st. 1 (annulment before the deadline) is
  the restriction. No article takes a case out of st. 4 or st. 6.
* priority data: one act and rank; no clause of čl. 21 yields or overrides; one act, so no posterior.

Results: over all four situations the search finds st. 4 against st. 6 (first clause) for a tenderer
before the deadline, both orders, and nothing else: after the deadline st. 4 is silent and st. 6's
second clause has no counterpart. The entry is carried to `GenuineConflictAt` by
`unsettled_within_act`: st. 4 and st. 6's first clause have the same conditions (a submitted tender,
deadline not expired), so neither is *lex specialis*. Had st. 6 been encoded without the submitted
tender (ignoring čl. 2 tač. i), st. 4 would be strictly narrower and settled over it
(`settled_ifUnsubmitted`): the certificate depends on reading "ponuđač" with its definition. Repaired
control: st. 4 as "obavezujuća … od isteka roka" (binding from the expiry of the deadline) is verified
clean over the enumeration (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0079

open BihLaw.Search

/-- A business entity in a concession procedure (restriction in the header). -/
structure Case where
  /-- It has submitted a tender (čl. 2 tač. i). -/
  submitted : Bool
  /-- The deadline for tenders has expired. -/
  expired : Bool
  deriving DecidableEq, Repr

def allCases : Enumeration Case :=
  (Enumeration.bool.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩) (fun ⟨a, b⟩ => ⟨(a, b), rfl⟩)

def zk (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 39/25", article }

/-- A norm without exceptions fixing (`.duty`) or allowing (`.permission`) the value `v` where
`test` holds. -/
def plain (src : Source) (k : Stance) (test : Case → Bool) (v : Bool) : MixedNorm Case Bool where
  norm := { source := src, scope := fun s => test s = true,
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

/-- A tenderer before the deadline for tenders. -/
def before (s : Case) : Bool := s.submitted && !s.expired

/-- čl. 21 st. 4: the tender binds the tenderer until the deadline (not withdrawn). -/
def binding : MixedNorm Case Bool := plain (zk "čl. 21 st. 4") .duty before false

/-- čl. 21 st. 6 first clause: within the deadline the tenderer may withdraw its tender. -/
def mayWithdraw : MixedNorm Case Bool := plain (zk "čl. 21 st. 6") .permission before true

/-- čl. 21 st. 6 second clause: after the deadline the tender may only be clarified or supplemented on
the Commission's request (not withdrawn). -/
def afterDeadline : MixedNorm Case Bool :=
  plain (zk "čl. 21 st. 6 (after the deadline)") .duty (fun s => s.submitted && s.expired) false

def norms : List (MixedNorm Case Bool) := [binding, mayWithdraw, afterDeadline]

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(⟨true, false⟩, "čl. 21 st. 4", "čl. 21 st. 6"),
     (⟨true, false⟩, "čl. 21 st. 6", "čl. 21 st. 4")] := by decide

/-- The witness: a tenderer before the deadline. -/
def point : Case := ⟨true, false⟩

theorem found : (point, binding.toDRule, mayWithdraw.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.head _))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- One act, the same conditions, no clause on priority: neither is settled. -/
theorem unsettled : ¬ Settled binding.norm mayWithdraw.norm ∧ ¬ Settled mayWithdraw.norm binding.norm :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h)

/-- **Genuine**: a tenderer before the deadline for tenders; st. 4 binds it to its tender, st. 6
allows it to withdraw. -/
theorem genuine : GenuineConflictAt binding.norm mayWithdraw.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict binding.norm mayWithdraw.norm := ⟨point, genuine⟩

/-- st. 6's first clause read without the submitted tender (not with čl. 2 tač. i). -/
def mayWithdrawLoose : MixedNorm Case Bool :=
  plain (zk "čl. 21 st. 6") .permission (fun s => !s.expired) true

/-- Under that reading st. 4 is strictly narrower and *lex specialis*: the certificate above depends
on reading "ponuđač" with its definition. -/
theorem settled_ifUnsubmitted : Settled binding.norm mayWithdrawLoose.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        show (!t.expired) = true
        revert h; show before t = true → _; cases t with
        | mk a b => cases a <;> cases b <;> decide,
      ⟨⟨false, false⟩, rfl, show ¬ (before ⟨false, false⟩ = true) by decide⟩⟩
    (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h)

/-- Repaired control: st. 4 as "Ponuda je obavezujuća … od isteka roka iz stava 2" (binding from the
expiry of the deadline). -/
def bindingRepaired : MixedNorm Case Bool :=
  plain (zk "čl. 21 st. 4 (repaired)") .duty (fun s => s.submitted && s.expired) false

def repairedNorms : List (MixedNorm Case Bool) := [bindingRepaired, mayWithdraw, afterDeadline]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0079
