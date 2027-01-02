import BihLaw.Patterns.Numeric

/-!
# BIH-4222: pay earned in prison sent to the family: only with the director's approval (RS house rules for prison sentences 58/20 čl. 27 st. 2) vs free disposal of the pay (čl. 44 st. 2)

Formalized in MH-3680. Text: the house rules as the prison in Banja Luka reprints them; the gazette page was not read.

* Čl. 25 st. 2: 'новац од награде и накнаде за рад депонује се на депозит затвореника'; čl. 27 st. 1: this money is kept on the personal deposit; čl. 26 st. 1: 'Затвореник не може да држи код себе новац.' On release what is left is paid out (čl. 26 st. 4).
* Čl. 27 st. 2: 'Новац који се налази на личном депозиту затвореника може се користити за куповину у продавници – кантини, а по одобрењу директора установе и за друге сврхе (подмиривање потреба породице, потребе адвоката …).'
* Čl. 44 st. 2: 'Затвореник слободно располаже новцем оствареним од накнаде и награде за свој рад, изузев у случајевима прописаним Законом.'

**The exception of čl. 44** names only the Law (čl. 3 st. 2: the law on the execution of sanctions, 63/18 with 55/23 and 29/26). That law takes 5% of the pay as compulsory savings (čl. 119 st. 1) and lets up to half be seized on a court decision (st. 3). For the
rest čl. 119 st. 2 says 'raspolaže u skladu sa Pravilnikom o kućnom redu': it sends back to these house rules and has no case of an approval, so it does not decide between two of their articles.

**No rule decides.** One act. Čl. 27 covers money of any origin for a use other than the canteen, čl. 44 pay for any use: the conditions cross. Three other readings are proved as controls. (1) Čl. 27 st. 2 compared whole, canteen included, covers all money on the
deposit; if čl. 44 speaks only of pay on the deposit, it is the narrower rule and prevails (`settled_if_compared_whole`). (2) If čl. 44 also covers pay no longer on the deposit, paid out on release, the conditions cross even then
(`conflict_compared_whole_with_released_pay`). (3) 'Slobodno' may mean only that the prisoner chooses the use, within the order of čl. 27 (`no_collision_if_within_order`). No words decide between them.
-/

namespace BihLaw.Findings.Bih4222

open BihLaw BihLaw.Patterns

/-- A prisoner wants to use a sum of money. -/
structure Use where
  /-- earned as pay or reward for work (čl. 44); otherwise brought in, or received from others (čl. 25) -/
  fromWork : Bool
  /-- on the personal deposit; `false`: already paid out on release -/
  onDeposit : Bool
  /-- for a purchase in the canteen -/
  canteen : Bool
  /-- a case of the Law: the compulsory 5%, or a part seized (law čl. 119 st. 1, 3) -/
  takenByLaw : Bool
  /-- the director has approved this use -/
  approved : Bool
  deriving Repr

/-- Whether the sum is used as the prisoner wants. -/
abbrev Used := Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

/-- Čl. 27 st. 2, second part. Conditions: money on the deposit, a use other than the canteen. Compliant: used only if the director has approved. -/
def approval : Norm Use Used :=
  { source := src "čl. 27 st. 2, čl. 25 st. 2"
    scope := fun u => u.onDeposit = true ∧ u.canteen = false
    deontic := .duty fun u c => c = true → u.approved = true }

/-- 'Изузев у случајевима прописаним Законом' (čl. 44 st. 2). -/
def casesOfTheLaw : Exception Use :=
  { source := src "čl. 44 st. 2", holds := fun u => u.takenByLaw = true }

/-- Čl. 44 st. 2. Condition: money earned by work. Allowed: any use. -/
def freeDisposal : Norm Use Used :=
  { source := src "čl. 44 st. 2"
    scope := fun u => u.fromWork = true
    exceptions := [casesOfTheLaw]
    deontic := .permission fun _ _ => True }

/-- This month's pay without the 5%, on the deposit, to be sent to the family; the director has not approved. -/
def witness : Use := { fromWork := true, onDeposit := true, canteen := false, takenByLaw := false, approved := false }

theorem free_applies (f : Norm Use Used) (he : f.exceptions = [casesOfTheLaw]) (hs : f.scope witness) : f.applies witness :=
  ⟨hs, fun e h => by rw [he] at h; rw [List.mem_singleton.1 h]; exact Bool.noConfusion⟩

/-- The witness in words: a prisoner asks the prison to send the family this month's pay, less the 5% of savings; no court has seized any of it; the director does not approve. Čl. 27 st. 2 asks for the approval and names the needs of the family as such a use.
Čl. 44 st. 2 lets the prisoner dispose of the pay freely, and the Law prescribes no case against it. -/
theorem conflict : GenuineConflict approval freeDisposal :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, free_applies _ rfl rfl, true, trivial, fun h => Bool.noConfusion (h rfl)⟩ rfl
    (t₁ := { witness with fromWork := false }) (t₂ := { witness with canteen := true })
    ⟨rfl, rfl⟩ Bool.noConfusion rfl (fun h => Bool.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- Nothing collides once the director approves. -/
theorem no_collision_if_approved (u : Use) (h : u.approved = true) : ¬ Collide approval freeDisposal u :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Nor for money the Law takes, nor in the canteen, nor for money of another origin. -/
theorem no_collision_elsewhere (u : Use) (h : u.takenByLaw = true ∨ u.canteen = true ∨ u.fromWork = false) : ¬ Collide approval freeDisposal u := by
  intro hc
  rcases h with h | h | h
  · exact hc.2.1.2 _ (List.mem_singleton.2 rfl) h
  · exact Bool.noConfusion (h.symm.trans hc.1.1.2)
  · exact Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Čl. 27 st. 2 whole: all money on the deposit, for the canteen or with approval. -/
def depositWhole : Norm Use Used :=
  { approval with
    scope := fun u => u.onDeposit = true
    deontic := .duty fun u c => c = true → u.canteen = true ∨ u.approved = true }

/-- Čl. 44 st. 2 for pay on the deposit only. -/
def freeOnDeposit : Norm Use Used := { freeDisposal with scope := fun u => u.fromWork = true ∧ u.onDeposit = true }

/-- Compared so, čl. 44 st. 2 is the narrower rule and prevails: the finding would fall. -/
theorem settled_if_compared_whole : Settled freeOnDeposit depositWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with fromWork := false }, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With pay already paid out on release among the cases of čl. 44, the conditions cross again. -/
theorem conflict_compared_whole_with_released_pay : GenuineConflict depositWhole freeDisposal :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl rfl, free_applies _ rfl rfl, true, trivial, fun h => (h rfl).elim Bool.noConfusion Bool.noConfusion⟩ rfl
    (t₁ := { witness with fromWork := false }) (t₂ := { witness with onDeposit := false })
    rfl Bool.noConfusion rfl Bool.noConfusion
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- 'Slobodno' as the choice of the use, within the order of čl. 27. -/
def freeChoice : Norm Use Used :=
  { freeDisposal with deontic := .permission fun u c => c = true → u.onDeposit = true → u.canteen = true ∨ u.approved = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_within_order (u : Use) : ¬ Collide approval freeChoice u := by
  intro ⟨ha, _, c, hc, hn⟩
  refine hn fun h => ?_
  rcases hc h ha.1.1 with h' | h'
  · exact Bool.noConfusion (h'.symm.trans ha.1.2)
  · exact h'

end BihLaw.Findings.Bih4222
