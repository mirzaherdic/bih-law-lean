import BihLaw.Defeasible

/-!
# BIH-4198: who decides what becomes of objects seized as a security measure in criminal proceedings: the court (RS criminal procedure law čl. 91 st. 3) or the Government (RS rulebook 91/20 čl. 121 st. 1, 116 st. 3, 4)

Formalized in MH-3675.

* **Procedure law** čl. 91 st. 3: 'Ако је у пресуди изречена мјера безбједности одузимања предмета, суд ће одлучити хоће ли се такви предмети продати по одредбама које важе за извршни поступак или ће се предати криминалистичком музеју
  или другој установи или ће се уништити.'
* **Rulebook** čl. 121 st. 1: 'одузетим предметима и средствима насталим извршењем кривичног дјела у складу са чланом 82. Кривичног законика' entrusted to the Agency by final court decisions are dealt with like permanently
  confiscated property. Čl. 116 st. 3, 4: the Agency prepares a decision on disposal and carries out the Government's decision.

**Reading** (`Coverage`): does the later confiscation law (65/18) čl. 65 st. 1, 66 st. 1 ('По одлуци Владе, трајно одузета покретна имовина се продаје или се на други начин са њом располаже') take the choice from the court?
* *No* (`courtKeeps`): confiscation in that law is that of property derived from crime, shown by its disproportion to lawful income (čl. 4 st. 1 tač. 2, 8), and its čl. 8 st. 2 has the Agency sell and destroy 'у складу са законом'.
* *Yes*: čl. 8 st. 1 tač. 2 gives the Agency these very objects, and čl. 49 st. 3 ends its task with the disposal 'прописаног овим законом'. Compared by that item (`byItem`), the later law is also the narrower one and prevails over čl. 91 st. 3; the
  rulebook then only repeats it (`settled_for_government`, `no_conflict_if_displaced`). Compared whole, with all permanently confiscated property (`whole`), čl. 91 st. 3 is special and earlier, and the two laws themselves collide (`laws_collide_if_whole`).

No words decide. Unlike čl. 61 st. 3 of the misdemeanour law (BIH-4197), čl. 91 st. 3 does not refer to special regulations.
-/

namespace BihLaw.Findings.Bih4198

/-- What is done with the object. -/
inductive Fate where
  | sold
  | destroyed
  /-- given to the criminal museum or another institution the court names -/
  | toInstitution
  /-- given to somebody else in the public interest or for a social purpose -/
  | toOther
  deriving Repr, DecidableEq

/-- Movable property finally taken by a criminal court (not a vehicle, art or precious metal: rulebook čl. 113 to 115). -/
structure Seized where
  /-- The court decision is final. -/
  final : Bool
  /-- It was seized as an object under the security measure of čl. 82 of the criminal code (otherwise as property derived from crime). -/
  securityMeasure : Bool
  /-- It came into being by the offence (criminal code čl. 82 st. 1), not only used for it (st. 2). -/
  madeByOffence : Bool
  /-- It is entrusted to the Agency. -/
  entrusted : Bool
  /-- What the court decided, where čl. 91 st. 3 gives it the choice. -/
  court : Fate
  /-- What the Government decided, once its decision is in force. -/
  government : Option Fate

inductive Coverage where
  | courtKeeps
  | governmentDecides
  deriving Repr, DecidableEq

/-- How the scope of law 65/18 čl. 65, 66 is compared with čl. 91 st. 3. -/
inductive Compared where
  | byItem
  | whole
  deriving Repr, DecidableEq

def confiscationLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
    gazette := "Službeni glasnik Republike Srpske 65/18", article }

/-- The objects of law 65/18 čl. 8 st. 1 tač. 2, in the same words as the rulebook's čl. 121 st. 1. -/
def Item (s : Seized) : Prop :=
  s.final = true ∧ s.securityMeasure = true ∧ s.madeByOffence = true ∧ s.entrusted = true

/-- The later law takes these objects out of čl. 91 st. 3, if it covers them. -/
def displaced (v : Coverage) : Exception Seized :=
  { source := confiscationLaw "čl. 8 st. 1 tač. 2, čl. 65 st. 1, čl. 66 st. 1", holds := fun s => v = .governmentDecides ∧ Item s }

/-- Procedure law čl. 91 st. 3 (quoted above; st. 4 extends it to rulings under čl. 385). In force since 19. 6. 2012 (53/12); no later law changed the article.

Conditions encoded: a final decision seizing objects as a security measure. Complying: what the court decided is done. -/
def asCourtDecides (exceptions : List (Exception Seized)) : Norm Seized Fate :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
        gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article := "čl. 91 st. 3" }
    enacted := 20120619
    scope := fun s => s.final = true ∧ s.securityMeasure = true
    exceptions := exceptions
    deontic := .duty fun s c => c = s.court }

/-- Rulebook čl. 121 st. 1 with čl. 116 st. 3, 4 (quoted above; destruction: čl. 120).

Conditions encoded: an object of `Item`; the Government's decision is in force. Complying: that decision is carried out. -/
def asGovernmentDecides : Norm Seized Fate :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 121 st. 1, čl. 116 st. 3, 4" }
    scope := fun s => Item s ∧ s.government.isSome = true
    deontic := .duty fun s c => ∀ g, s.government = some g → c = g }

/-- Law 65/18 čl. 65 st. 1, 66 st. 1, read as covering these objects. In force since 24. 7. 2018. -/
def governmentByLaw (k : Compared) : Norm Seized Fate :=
  { source := confiscationLaw "čl. 65 st. 1, čl. 66 st. 1"
    enacted := 20180724
    scope := fun s => match k with
      | .byItem => Item s
      | .whole => s.final = true
    deontic := .duty fun s c => ∀ g, s.government = some g → c = g }

/-- Furniture made from illegally cut timber: the court decides that it is sold, the Government gives it to a school. -/
def witness : Seized :=
  { final := true, securityMeasure := true, madeByOffence := true, entrusted := true, court := .sold, government := some .toOther }

/-- A judgment seizes furniture made from illegally cut timber and the court decides that it is sold under the rules of enforcement; the Agency gets it to manage. The law has the court's decision carried out. The rulebook has the Agency
carry out the Government's decision, which gives the furniture to a school. Both cannot be done. The rulebook ranks below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (asCourtDecides [displaced .courtKeeps]) asGovernmentDecides := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  · intro e he hh
    rw [List.mem_singleton.mp he] at hh
    exact Coverage.noConfusion hh.1
  · intro c ⟨h, hg⟩
    exact Fate.noConfusion (h.symm.trans (hg .toOther rfl))

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (asCourtDecides [displaced .courtKeeps]) asGovernmentDecides :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: if the confiscation law gives these objects to the Government, the rulebook no longer meets čl. 91 st. 3. -/
theorem no_conflict_if_displaced : ¬ GenuineConflict (asCourtDecides [displaced .governmentDecides]) asGovernmentDecides := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (.inl ⟨displaced .governmentDecides, List.mem_singleton.mpr rfl, rfl, hg.1.2.1.1.1⟩) hg

/-- Control, the ground for that displacement: compared by its item on these objects, the confiscation law is both narrower and later. -/
theorem settled_for_government : Settled (governmentByLaw .byItem) (asCourtDecides []) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with entrusted := false } ⟨rfl, rfl⟩).2.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: compared with all permanently confiscated property, čl. 91 st. 3 is special and earlier, so the two laws collide themselves. -/
theorem laws_collide_if_whole : GenuineConflict (asCourtDecides []) (governmentByLaw .whole) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun _ h => h.1, { witness with securityMeasure := false }, rfl, fun h => Bool.noConfusion h.2⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  intro c ⟨h, hg⟩
  exact Fate.noConfusion (h.symm.trans (hg .toOther rfl))

/-- Control: where the Government decides as the court did, both are met. -/
theorem no_collision_if_same (l : List (Exception Seized)) (s : Seized) (h : s.government = some s.court) :
    ¬ Collide (asCourtDecides l) asGovernmentDecides s :=
  fun hc => hc.2.2 s.court ⟨rfl, fun _ hg => Option.some.inj (h.symm.trans hg)⟩

end BihLaw.Findings.Bih4198
