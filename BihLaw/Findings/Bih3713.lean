import BihLaw.Defeasible

/-!
# BIH-3713: who runs the voluntary liquidation of a company that chose nobody (RS Закон о привредним друштвима čl. 344 st. 1 vs Zakon o likvidacionom postupku čl. 13, 14 st. 1)

Formalized in MH-2462 from the corpus text of Službeni glasnik Republike Srpske 127/08 (consolidated here to 45/25; no amendment touches čl. 338 to 356) and 82/19.
This module also holds what BIH-3714 to 3716 share: the sources, the proceedings, the two readings not taken and a lemma on *lex posterior*.

**The common question.** Both laws regulate the voluntary liquidation of a company. The company law is earlier and speaks only of companies and only of voluntary
liquidation (čl. 338); the liquidation law is later and speaks of every business entity and every kind (čl. 1, 5, 6). Read here: neither displaced the other, so
*lex specialis* and *lex posterior* point opposite ways and the pairs are genuine. The text gives three grounds:

* čl. 61 of the liquidation law repeals only its predecessor 64/02, and čl. 338 still says that a company's voluntary liquidation is carried out 'у складу са овим законом';
* the company law was amended in the same gazette issue (82/19) and again by 17/23 and 45/25, and čl. 338 to 356 were left as they were;
* the banks law (4/17, amended to 45/25), čl. 264 st. 1, applies to a bank's voluntary liquidation 'odredbe zakona kojim se uređuje likvidacioni postupak i odredbe
  zakona kojim se uređuje poslovanje privrednih društava koje se odnose na dobrovoljnu likvidaciju': it takes both as law in force, side by side.

It is an inference. The two other readings are proved as controls in each module: the liquidation law as the whole new regulation (`replaced`), and its čl. 6 tač. 4
and čl. 10, which leave 'likvidacioni postupci utvrđeni drugim zakonima' to those laws (`reserved`). The second is weak: čl. 6 names voluntary liquidation as a kind of its own (tač. 1), beside
those of other laws (tač. 4), and čl. 2, 7 and 45 regulate it for 'ortaci, članovi, akcionari', who exist only in companies.
-/

namespace BihLaw.Findings.Bih3713

open BihLaw

/-! ## Shared by BIH-3713 to 3716 -/

def zpd (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

def zlp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o likvidacionom postupku"
    gazette := "Službeni glasnik Republike Srpske 82/19", article }

/-- The company law entered into force on the eighth day after its publication on 31. 12. 2008 and is applied since 1. 1. 2010 (čl. 446). -/
def zpdDate : Nat := 20090108

/-- The liquidation law entered into force on the eighth day after its publication on 4. 10. 2019 (čl. 62). -/
def zlpDate : Nat := 20191012

/-- Regular liquidation proceedings opened under the liquidation law. Outside the type, so outside both norms alike: proceedings begun before 12. 10. 2019 (čl. 60)
and the abbreviated voluntary proceedings (čl. 51 to 56), opened and closed by one ruling and without a liquidator. -/
structure Proceeding where
  /-- 'привредно друштво' (company law čl. 2 st. 2); otherwise another 'poslovni subjekt'. -/
  company : Bool
  /-- Liquidation by the owners' decision, assets covering all debts (company law čl. 338, 339; liquidation law čl. 6 tač. 1, 7). -/
  voluntary : Bool

/-- Čl. 338: 'Добровољна ликвидација привредног друштва спроводи се у складу са овим законом'. -/
def Proceeding.underCompanyLaw (p : Proceeding) : Prop := p.company = true ∧ p.voluntary = true

/-- Reading not taken: the liquidation law regulates liquidation anew and whole, so čl. 338 to 356 of the company law ended without being named. -/
def replaced (S : Type) : Exception S := { source := zlp "čl. 1, 5, 6, 7", holds := fun _ => True }

/-- Reading not taken: a company's voluntary liquidation is one of the 'likvidacioni postupci utvrđeni drugim zakonima', which 'pokreću se i sprovode na način
propisan tim zakonima' (čl. 6 tač. 4, čl. 10). -/
def reserved {S : Type} (p : S → Proceeding) : Exception S :=
  { source := zlp "čl. 6 tač. 4, čl. 10", holds := fun s => (p s).underCompanyLaw }

theorem not_genuine_if_replaced {S C : Type} (a b : Norm S C) (h : replaced S ∈ a.exceptions) : ¬ GenuineConflict a b :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inl ⟨_, h, trivial⟩) hg

theorem not_genuine_if_reserved {S C : Type} (p : S → Proceeding) (a b : Norm S C) (h : reserved p ∈ b.exceptions)
    (ha : ∀ s, a.scope s → (p s).underCompanyLaw) : ¬ GenuineConflict a b :=
  fun ⟨s, hg⟩ => not_genuine_of_defeated (Or.inr ⟨_, h, ha s hg.1.1.1⟩) hg

/-- Two laws of RS with no clause on priority: the later one prevails unless the earlier is strictly narrower. -/
theorem settled_posterior {S C : Type} {a b : Norm S C}
    (hpost : PrevailsBy .posterior a b) (hb : ¬ MoreSpecific b a) (hrsb : b.source.jurisdiction = .rs)
    (hya : ∀ src, ¬ a.yields src) (hob : ∀ src, ¬ b.overrides src) (houtb : ∀ src, ¬ b.outranks src) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hpost⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hb hp.2.2
  | posterior => exact Nat.lt_asymm hpost.2.2.2.2 hp.2.2.2.2
  | express =>
    cases hp with
    | inl h => exact hya _ h
    | inr h => exact hob _ h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · have e : b.source.rank = a.source.rank := hpost.2.1.symm
      exact Rank.above_ne h e
    · rw [hrsb] at h; cases h
    · exact houtb _ h

/-! ## BIH-3713 -/

/-- One liquidation. Persons are numbered. -/
structure Case where
  proceeding : Proceeding
  /-- Who ran the company's business before. One person; with several the clash is the same. -/
  before : Nat
  /-- 'ако друштво не изабере друго лице': whom the company chose, if anyone. -/
  chosen : Option Nat
  /-- 'ako predlagač nije predložio lice': whom the proposal to the court names, if anyone. -/
  proposed : Option Nat
  /-- Persons on the minister's list of bankruptcy trustees. -/
  listed : Nat → Bool
  /-- The court named another liquidator for good reason at the request of a person of čl. 344 st. 1 (čl. 344 st. 3). -/
  courtReplaced : Bool

/-- Čl. 344 st. 3: 'суд може из оправданих разлога именовати другог ликвидационог управника'. -/
def replacedByCourt : Exception Case := { source := zpd "čl. 344 st. 3", holds := fun s => s.courtReplaced = true }

/-- Čl. 344 st. 1: 'У поступку ликвидације дјелатности послове привредног друштва воде лица која су имала иста овлашћења и прије ликвидације, ако друштво не
изабере друго лице или лица.' They are the liquidators (st. 2) and represent the company (čl. 347 st. 3). Conduct: who runs the liquidation. -/
def companyLaw : Norm Case Nat :=
  { source := zpd "čl. 344 st. 1"
    enacted := zpdDate
    scope := fun s => s.proceeding.underCompanyLaw
    exceptions := [replacedByCourt]
    deontic := .duty fun s c => c = s.chosen.getD s.before }

/-- Čl. 14 st. 1: 'Likvidacioni sudija imenuje likvidacionog upravnika rješenjem o otvaranju likvidacionog postupka' (so also čl. 27 st. 1), in every liquidation. Whom: at the
proposer's proposal he may name a member of the management (čl. 13 st. 1); 'ako predlagač nije predložio lice … imenuje … sa liste stečajnih upravnika' (st. 2). The
appointee represents the entity (čl. 14 st. 2). Čl. 13 and 14 are one rule on who is the liquidator, compared whole; `settled_if_paragraph_alone` gives the other division. -/
def liquidationLaw : Norm Case Nat :=
  { source := zlp "čl. 13 st. 1 i 2, čl. 14 st. 1"
    enacted := zlpDate
    scope := fun _ => True
    deontic := .duty fun s c => s.listed c = true ∨ s.proposed = some c }

/-- The assembly of a limited company decides on liquidation; it chose no liquidator and its proposal to the court names none. The director (1) is not on the list; 2 is. -/
def witness : Case :=
  { proceeding := { company := true, voluntary := true }, before := 1, chosen := none, proposed := none, listed := fun n => n == 2, courtReplaced := false }

/-- The clash in the witness: the director stays liquidator by the company law, and the judge must appoint somebody from the list. -/
theorem collision : Collide companyLaw liquidationLaw witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he
    simp only [companyLaw, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro c ⟨h1, h2⟩
    have e : c = 1 := h1
    subst e
    exact absurd h2 (by simp [witness])

/-- The company law's rule reaches only voluntary liquidation of companies, the liquidation law's every liquidation. -/
theorem narrower : MoreSpecific companyLaw liquidationLaw :=
  ⟨fun _ _ => trivial, { witness with proceeding := { company := false, voluntary := true } }, trivial, fun h => Bool.noConfusion h.1⟩

/-- **BIH-3713.** A limited company in voluntary liquidation that named nobody falls under čl. 344 st. 1 (a company, by its own decision) and under čl. 13 and 14 (every
liquidation before the court). The director and a person from the list cannot both be the one who runs and represents it. The special law is the earlier one. -/
theorem conflict : GenuineConflict companyLaw liquidationLaw :=
  ⟨witness, collision, unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! ## Controls -/

/-- If the proposal names the director, one person satisfies both laws. -/
theorem no_clash_if_director_proposed :
    ∃ c, c = ({ witness with proposed := some 1 } : Case).chosen.getD witness.before ∧
      (witness.listed c = true ∨ ({ witness with proposed := some 1 } : Case).proposed = some c) :=
  ⟨1, rfl, Or.inr rfl⟩

/-- Reading not taken: the liquidation law replaced čl. 338 to 356. -/
theorem no_conflict_if_replaced : ¬ GenuineConflict { companyLaw with exceptions := [replacedByCourt, replaced Case] } liquidationLaw :=
  not_genuine_if_replaced _ _ (by simp)

/-- Reading not taken: čl. 10 of the liquidation law leaves a company's voluntary liquidation to the company law. -/
theorem no_conflict_if_reserved : ¬ GenuineConflict companyLaw { liquidationLaw with exceptions := [reserved Case.proceeding] } :=
  not_genuine_if_reserved Case.proceeding _ _ (by simp) fun _ h => h

/-- Čl. 13 st. 2 taken alone, with its own condition that the proposer named nobody. -/
def paragraphAlone : Norm Case Nat :=
  { liquidationLaw with source := zlp "čl. 13 st. 2", scope := fun s => s.proposed = none, deontic := .duty fun s c => s.listed c = true }

/-- Division not taken: then the conditions cross (a company that chose nobody while a proposer named someone falls only under čl. 344), and the later law prevails. -/
theorem settled_if_paragraph_alone : Settled paragraphAlone companyLaw :=
  settled_posterior ⟨rfl, rfl, by decide, by decide, by decide⟩
    (not_moreSpecific_of (t := { witness with proposed := some 1 }) ⟨rfl, rfl⟩ (fun h => Option.noConfusion h))
    rfl (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3713
