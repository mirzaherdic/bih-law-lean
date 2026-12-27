import BihLaw.Findings.Bih3951

/-!
# BIH-3952 (rejected): the employer pays the creditor from a worker's salary once the enforcement order is enforceable (RS Zakon o izvršnom postupku čl. 159 st. 1) vs no withholding without consent or a final court decision (Zakon o radu čl. 136 st. 1)

Decided in MH-2642.

**The enforcement law** ("ZIP"): čl. 159 st. 1 'налаже се послодавцу … да новчани износ за који је одређено извршење исплати, односно исплаћује тражиоцу извршења након извршности рјешења о извршењу'. Čl. 13 st. 2, 3: enforceable once the objection is dismissed, final once the appeal is.
Čl. 41 st. 1: 'Извршење се спроводи и прије правоснажности рјешења о извршењу ако за поједине извршне радње овим законом није другачије одређено.' St. 2: on a credible document ('вјеродостојна исправа') only after finality.

**The labour law**, čl. 136 st. 1: 'Poslodavac ne može, bez pristanka radnika ili bez pravosnažne odluke nadležnog suda, svoje ili tuđe potraživanje prema radniku naplatiti obustavljanjem od plate ili naknade plate.' St. 2: 'Prinudno izvršenje na plati ili naknadi plate radnika sprovodi se
u skladu sa odredbama Zakona o izvršnom postupku.'

**Why nothing collides.** St. 2 follows the ban and names the case and the law: forced enforcement on a salary 'sprovodi se' by the ZIP. Whether enforcement 'се спроводи' before finality is exactly what ZIP čl. 41 st. 1 says. So st. 2 is written as an `Exception` of st. 1. St. 1 keeps a field of
its own: withholding without an enforcement order (`ban_keeps_field`). It is no clause 'osim ako', so an inference. The like sentence of the Brčko law (BIH-3892) was not read as taking away a limit on the share: there the limit comes after the reference and says how much, a matter the
reference does not name.

**The reading not taken**: st. 2 speaks of the manner only and st. 1 binds the employer also under an order. Then the result turns on what is compared: every enforceable order, final or not, crosses with the ban, and the later labour law prevails (`settled_if_compared_as_written`); orders not
yet final alone are narrower and of the earlier law, and the conflict is genuine (`conflict_if_only_before_finality`).
-/

namespace BihLaw.Findings.Bih3952

open BihLaw
open Bih3951 (zip)

/-- A claim someone wants satisfied out of a worker's salary. -/
structure Claim where
  /-- a court has ordered enforcement on the salary and served the employer -/
  order : Bool
  /-- the order is enforceable (ZIP čl. 13) -/
  enforceable : Bool
  /-- the order is final (ZIP čl. 13) -/
  final : Bool
  /-- the order rests on a credible document -/
  credible : Bool
  /-- a final judgment has decided on the claim -/
  judgment : Bool
  /-- the worker consents -/
  consent : Bool
  deriving Repr

/-- Whether the employer now withholds the amount and pays the creditor. -/
abbrev Withholds := Bool

def labour (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26", article }

/-- ZIP čl. 41 st. 2. -/
def credibleWaits : Exception Claim :=
  { source := zip "čl. 41 st. 2", holds := fun s => s.credible = true ∧ s.final = false }

/-- ZIP čl. 159 st. 1 (quoted above). -/
def pay : Norm Claim Withholds :=
  { source := zip "čl. 159 st. 1"
    enacted := 20030801
    scope := fun s => s.order = true ∧ s.enforceable = true
    exceptions := [credibleWaits]
    deontic := .duty fun _ c => c = true }

/-- Zakon o radu čl. 136 st. 1 (quoted above). A final order on the salary is a final court decision, as is a final judgment on the claim. -/
def banAlone : Norm Claim Withholds :=
  { source := labour "čl. 136 st. 1"
    enacted := 20160120
    scope := fun s => s.consent = false ∧ s.judgment = false ∧ (s.order = false ∨ s.final = false)
    deontic := .duty fun _ c => c = false }

/-- Zakon o radu čl. 136 st. 2: enforcement carried out under the ZIP. -/
def enforcement : Exception Claim :=
  { source := labour "čl. 136 st. 2", holds := fun s => s.order = true ∧ s.enforceable = true }

/-- Čl. 136 st. 1 read with st. 2. -/
def ban : Norm Claim Withholds := { banAlone with exceptions := [enforcement] }

/-- Wherever the ZIP has the employer pay, st. 2 leaves the case to the ZIP. -/
theorem not_genuine : ¬ GenuineConflict pay ban :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- The ban keeps cases: an employer who sets off a claim without any order. -/
theorem ban_keeps_field : ban.applies ⟨false, false, false, false, false, false⟩ := by
  refine ⟨⟨rfl, rfl, .inl rfl⟩, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact fun h => Bool.noConfusion h.1

/-! ## Controls: st. 2 without effect on st. 1 -/

/-- A notarial deed as title, the objection dismissed, the appeal pending, no consent. -/
def witness : Claim := ⟨true, true, false, false, false, false⟩

theorem pay_applies : pay.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact fun h => Bool.noConfusion h.1

theorem collision_without_st2 : Collide pay banAlone witness :=
  ⟨pay_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inr rfl⟩, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

theorem final_not_banned : ¬ banAlone.scope ⟨true, true, true, false, false, false⟩ :=
  fun h => h.2.2.elim (fun h => Bool.noConfusion h) fun h => Bool.noConfusion h

/-- Every enforceable order against the ban: the conditions cross and the later labour law prevails. -/
theorem settled_if_compared_as_written : Settled banAlone pay := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_moreSpecific_of (a := pay) (b := banAlone) (t := ⟨true, true, true, false, false, false⟩) ⟨rfl, rfl⟩ final_not_banned hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) fun h => h.1

/-- The ZIP's rule cut down to the cases the ban speaks of: orders not yet final, no judgment, no consent. -/
def payBeforeFinality : Norm Claim Withholds :=
  { pay with scope := fun s => s.order = true ∧ s.enforceable = true ∧ s.final = false ∧ s.judgment = false ∧ s.consent = false }

theorem conflict_if_only_before_finality : GenuineConflict payBeforeFinality banAlone :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, pay_applies.2⟩, collision_without_st2.2⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.2.2.2.2, h.2.2.2.1, .inr h.2.2.1⟩, ⟨false, false, false, false, false, false⟩, ⟨rfl, rfl, .inl rfl⟩, fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3952
