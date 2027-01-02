import BihLaw.Defeasible

/-!
# BIH-4387: whether the review postpones a decision that recognises a civilian victim of war and a right left to the canton, Tuzlanski kanton

Formalized in MH-3752.

* "KZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Tuzlanskog kantona 18/23, 7/24). Čl. 91 st. 1: the centre for
  social work decides in the first instance. Čl. 100 st. 1: 'Ministarstvo će, na osnovu ukazane potrebe, vršiti reviziju rješenja o priznatim pravima iz ovog
  zakona.' St. 3: 'Postupak revizije ne odlaže izvršenje rješenja.'
* KZ čl. 73 st. 1 lists the rights of civilian victims, among them (item 7) help with the costs of treatment and orthopaedic aids. St. 2: 'Права из става 1. тачке од
  1. до 5. овог члана остварују се под условима, на начин и по поступку утврђеним Законом о заштити цивилних жртава рата'.
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23) čl. 39 st. 1: 'Rješenje o priznavanju prava, za podnosioce koji su
  zahtjev za ostvarivanje prava podnijeli nakon stupanja na snagu ovog zakona, podliježe reviziji.' St. 2: 'Reviziji podliježe i rješenje kojim je podnosiocu
  zahtjeva utvrđen status civilne žrtve rata iako mu istim rješenjem nije priznato niti jedno od prava iz člana 11. stav (1) tačka a) do e) ovog zakona.' St. 3:
  the cantonal body does it ex officio. St. 7: 'Revizija odlaže izvršenje rješenja.'
* FZ čl. 10 st. 1 a): the status from 20 % of damage; čl. 18: the allowances from 60 %. Čl. 58: in force 17. 8. 2023, applied from 1. 1. 2024.
* FBiH Zakon o upravnom postupku čl. 267: an enforceable decision is enforced.

**The five allowances do not collide.** KZ čl. 73 st. 2 has them exercised 'по поступку' of FZ, and FZ čl. 39 stands in its chapter X, 'Postupak ostvarivanja
prava'. So the reference brings in the federal review with its effect, and čl. 100 st. 3 gives way: an exception (`allowances_do_not_collide`). An inference: the
reference is no clause 'osim', and the conflict without it is the control `conflict_for_allowance_without_reference`.

**What is left.** The reference names items 1 to 5 only. A person with 20 to 59 % of damage gets the status and no allowance; if the same decision grants help with the costs of treatment (item 7), FZ
čl. 39 st. 2 puts it under review and st. 7 postpones it, while KZ čl. 100 st. 3 has it enforced.

**Readings.** FZ čl. 11 st. 3 leaves the rights of items f) to m) to cantonal rules. If that took the granting of such a right out of st. 7, so that only the part on the status waited, nothing would
collide (`no_collision_if_only_status_waits`); but st. 7 speaks of the decision, not of a part of it. KZ čl. 100 does the review 'na osnovu ukazane potrebe', FZ always: the
review is open in the situation, so this does not matter.

**Priority.** Two legal orders, no clause by which one yields; FZ čl. 56 only told the cantons to align their rules.
-/

namespace BihLaw.Findings.Bih4387

open BihLaw

/-- A first-instance decision of a centre for social work in Tuzlanski kanton for a civilian victim of war. -/
structure Decision where
  /-- it establishes the status of a civilian victim of war (FZ čl. 39 st. 2) -/
  establishesStatus : Bool
  /-- it recognises one of the five allowances (KZ čl. 73 st. 1 items 1 to 5, FZ čl. 11 st. 1 a) to e)) -/
  allowance : Bool
  /-- it recognises another right of KZ čl. 73 st. 1 (items 6 to 13, FZ f) to m)) -/
  cantonalRight : Bool
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- the day looked at, `YYYYMMDD` -/
  today : Nat
  /-- the time for appeal is over without an appeal, and the time for performance has run (ZUP čl. 267) -/
  enforceableOtherwise : Bool
  /-- the Ministry's review is not finished -/
  reviewOpen : Bool

/-- What is done with the recognised rights while the review is open. -/
inductive Act where
  | enforce
  | wait
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- KZ čl. 100 st. 1 and 3 (quoted above) without the reference of čl. 73. Conditions: a decision recognising a right, under review, which nothing else keeps from
being enforced. Compliant: it is enforced. -/
def notPostponedAlone : Norm Decision Act :=
  { source := cantonal "čl. 100 st. 1, 3"
    scope := fun d => (d.allowance = true ∨ d.cantonalRight = true) ∧ d.reviewOpen = true ∧ d.enforceableOtherwise = true
    deontic := .duty fun _ a => a = .enforce }

/-- The same with KZ čl. 73 st. 2 (quoted above) as its exception: a decision on one of the five allowances follows the federal procedure. -/
def notPostponed : Norm Decision Act :=
  { notPostponedAlone with exceptions := [⟨cantonal "čl. 73 st. 2", fun d => d.allowance = true⟩] }

/-- FZ čl. 39 st. 1, 2, 3 and 7 with čl. 58 (quoted above). Conditions: a decision recognising an allowance or establishing the status, a request filed after
17. 8. 2023, the law already applied, the review open. A decision only on a right of f) to m), for a person whose status was established before, is left out:
whether st. 1 reaches it is not clear. Compliant: it waits. -/
def postponed : Norm Decision Act :=
  { source := federal "čl. 39 st. 1, 2, 3, 7"
    enacted := 20230817
    scope := fun d => (d.allowance = true ∨ d.establishesStatus = true) ∧ 20230817 < d.requested ∧ 20240101 ≤ d.today ∧ d.reviewOpen = true
    deontic := .duty fun _ a => a = .wait }

/-- Hurt by a leftover mine, 30 % of damage. A request in Tuzla in March 2025; in May the centre establishes the status and grants help with the costs of treatment.
Nobody appeals; in July the file is with the Ministry for review. -/
def witness : Decision := ⟨true, false, true, 20250310, 20250715, true, true⟩

/-- No allowance is recognised, so the reference to the federal procedure does not reach the decision and the canton has it enforced during the review; it
establishes the status, so the federal law has it wait. -/
theorem conflict : GenuineConflict notPostponed postponed := by
  refine ⟨witness, ⟨⟨⟨.inr rfl, rfl, rfl⟩, ?_⟩,
      Norm.applies_of_no_exceptions rfl ⟨.inr rfl, (by decide : 20230817 < 20250310), (by decide : 20240101 ≤ 20250715), rfl⟩,
      fun _ ⟨h1, h2⟩ => Act.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

/-- KZ čl. 100 st. 3 read as an effect only: the decision may be enforced. -/
def mayBeEnforced : Norm Decision Act :=
  { notPostponed with deontic := .permission fun _ a => a = .enforce }

theorem conflict_as_permission : GenuineConflict mayBeEnforced postponed := by
  obtain ⟨d, ⟨ha, hb, _⟩, _⟩ := conflict
  exact ⟨d, ⟨ha, hb, .enforce, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A decision that recognises one of the five allowances never collides: KZ čl. 73 st. 2 sends it to the federal procedure. -/
theorem allowances_do_not_collide (d : Decision) (h : d.allowance = true) : ¬ Collide notPostponed postponed d :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- Control: without that reference a decision granting the personal disability allowance would collide. -/
theorem conflict_for_allowance_without_reference : GenuineConflict notPostponedAlone postponed :=
  ⟨⟨true, true, false, 20250310, 20250715, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨.inl rfl, (by decide : 20230817 < 20250310), (by decide : 20240101 ≤ 20250715), rfl⟩,
      fun _ ⟨h1, h2⟩ => Act.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, a reading not taken: FZ čl. 11 st. 3 leaves the effect of granting the other rights to the canton, and only the status waits. -/
theorem no_collision_if_only_status_waits (d : Decision) :
    ¬ Collide notPostponed
      { postponed with exceptions := [⟨federal "čl. 11 st. 3", fun d => d.cantonalRight = true ∧ d.allowance = false⟩] } d := by
  intro ⟨ha, hb, _⟩
  have hn : ¬ d.allowance = true := ha.2 _ (List.mem_singleton.2 rfl)
  exact hb.2 _ (List.mem_singleton.2 rfl) ⟨ha.1.1.resolve_left hn, Bool.eq_false_iff.2 hn⟩

/-- Control: a request filed by the day FZ entered into force is outside its čl. 39. -/
theorem no_collision_older_request (d : Decision) (h : d.requested ≤ 20230817) : ¬ Collide notPostponed postponed d :=
  fun ⟨_, hb, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hb.1.2.1 h)

end BihLaw.Findings.Bih4387
