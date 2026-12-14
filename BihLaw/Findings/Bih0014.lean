import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0014: second-instance interruption order, no special appeal (čl. 135 st. 1) vs appeal against every interruption order (čl. 139a st. 4)

Zakon o upravnom postupku of BiH (state), official consolidated text (Službeni glasnik BiH 29/02,
12/04, 88/07, 93/09, 41/13, 53/16). Rejected candidate, proved here (MH-268).

čl. 135 st. 1 allows a special appeal against an order interrupting the procedure for a
preliminary question, "osim ako je zaključak donio drugostepeni organ"; the candidate reads the
exception as excluding the appeal against such an order of a second-instance body. čl. 139a st. 4,
added later, allows an appeal against every order interrupting the procedure. On that reading they
collide for a second-instance body's interruption for a preliminary question (`collide`), and čl.
135 st. 1 is strictly narrower (one ground of interruption, one kind of body): *lex specialis*
settles it (`settled`). Both are provisions of one consolidated act, so the 2016 date of čl. 139a
does not make it 'later' (*lex posterior* does not order them, `docs/method.md`); the rejection's
"a later general rule does not displace an earlier special one" is therefore not needed.

On the other possible reading, the 'osim ako' only limits čl. 135 st. 1's own grant and forbids
nothing; then čl. 135 st. 1 is silent on second-instance orders and there is no collision at all.
-/

namespace BihLaw.Findings.Bih0014

/-- Why the procedure is interrupted: čl. 139a st. 1 tač. 4 (the body decides not to resolve a
preliminary question itself, or may not, čl. 135 st. 1) or another ground of čl. 139a st. 1. -/
inductive Ground where
  | preliminaryQuestion
  | other
  deriving Repr, DecidableEq

/-- An order ('zaključak') interrupting an administrative procedure. -/
structure Order where
  ground : Ground
  /-- The order was made by the second-instance body. -/
  secondInstance : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- čl. 135 st. 1: "Ako organ koji vodi postupak naiđe na pitanje bez čijeg se rješenja ne može
riješiti sama stvar, a to pitanje čini samostalnu pravnu cjelinu za čije je rješenje nadležan sud
ili koji drugi organ (prethodno pitanje), on može, pod uslovima iz ovog zakona, sam raspraviti to
pitanje, ili postupak prekinuti dok nadležni organ to pitanje ne riješi. O prekidu postupka donosi
se zaključak, protiv kog je dopuštena posebna žalba, osim ako je zaključak donio drugostepeni organ."

Conditions encoded: an order interrupting the procedure for a preliminary question, made by the
second-instance body. Compliant (the candidate's reading of 'osim ako'): no appeal (`false`). -/
def noAppealSecondInstance : Norm Order Bool :=
  { source := source "čl. 135 st. 1"
    scope := fun s => s.ground = .preliminaryQuestion ∧ s.secondInstance = true
    deontic := .duty fun _ appeal => appeal = false }

/-- čl. 139a st. 4: "Protiv zaključka kojim se prekida postupak dozvoljena je žalba, koja ne
zadržava izvršenje zaključka."

Conditions encoded: an order interrupting the procedure (every `Order`). Allowed: an appeal
(`true`). -/
def appealAnyInterruption : Norm Order Bool :=
  { source := source "čl. 139a st. 4"
    scope := fun _ => True
    deontic := .permission fun _ appeal => appeal = true }

/-- Witness: a second-instance body interrupts the procedure for a preliminary question; čl. 139a
st. 4 allows an appeal, čl. 135 st. 1 (read as the candidate reads it) excludes it. -/
theorem collide : Collide noAppealSecondInstance appealAnyInterruption ⟨.preliminaryQuestion, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, by decide⟩

/-- čl. 135 st. 1 is strictly narrower (a first-instance interruption falls under čl. 139a st. 4
only), same act, rank and legal order, no clause on priority: *lex specialis* settles the collision.
The rejection of BIH-0014, proved. -/
theorem settled : Settled noAppealSecondInstance appealAnyInterruption :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨⟨.preliminaryQuestion, false⟩, trivial, fun h => absurd h.2 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt noAppealSecondInstance appealAnyInterruption s :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0014
