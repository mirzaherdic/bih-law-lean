import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0076: direct agreement not in the procurement plan: a special decision opening the procedure (ZJN čl. 17 st. 3–4) vs no written decision opening a direct agreement (ZJN čl. 18 st. 3)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text). Both paragraphs are as worded by 59/22. Formalized in MH-313.

Čl. 17 st. 1 lets a contracting authority start a procurement procedure only if the purchase is in its
procurement plan; st. 3, 'izuzetno od stava (1)', requires for a purchase not in the plan 'posebnu odluku o
pokretanju postupka javne nabavke kojom mijenja plan javnih nabavki', which contains the twelve data of the
plan (st. 4: subject, JRJN code, kind of procedure, value, funding, …), and the authority publishes every
amendment of the plan on the procurement portal (st. 7). Čl. 18 st. 1 starts every procedure by a written
decision; st. 3: 'U postupku direktnog sporazuma ugovorni organ ne donosi odluku ili rješenje o pokretanju
postupka u pisanoj formi.' The direct agreement is a procurement procedure (čl. 87 st. 1 tač. b).

Modelling choices.
* Situation: one purchase under the law, with its procedure (direct agreement or another) and whether it
  is in the plan.
* Conduct: whether the authority adopts a written decision opening the procedure. The čl. 17 st. 3
  decision is written: it must hold the plan's data (st. 4), it amends a plan published on the portal and
  is itself published there (st. 5, 7), and the law calls 'u pisanoj formi' any expression in words or
  numbers that can be read, copied and communicated, electronic ones included (čl. 2 tač. s). A decision
  that names the subject, code, value and funding of a purchase and is published on the portal is such
  an expression.
* Čl. 18 st. 3 is read as written: 'ne donosi' in the indicative of a legal rule says what the authority
  does not do, like 'donosi' in čl. 17 st. 3 says what it does. Read as a mere dispensation from st. 1
  ('need not adopt'), an `Exception` of st. 1 and no rule of its own, it would leave čl. 17 st. 3 to
  apply and no collision would remain (`no_collision_if_dispensation`); that reading is the finding's
  main doubt.
* Neither paragraph refers to the other, and their conditions cross: an unplanned purchase by another
  procedure falls under čl. 17 st. 3 only, a planned direct agreement under čl. 18 st. 3 only.
-/

namespace BihLaw.Findings.Bih0076

inductive Procedure where
  /-- Direct agreement (čl. 87 st. 1 tač. b, čl. 90). -/
  | directAgreement
  /-- Any other procedure of the law. -/
  | other
  deriving Repr, DecidableEq

/-- A purchase by a contracting authority under the law. -/
structure Purchase where
  procedure : Procedure
  /-- The purchase is in the authority's procurement plan (čl. 17 st. 1). -/
  inPlan : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- ZJN čl. 17 st. 3: "Izuzetno od stava (1) ovog člana, za nabavke koje nisu predviđene u planu nabavki
ugovorni organ donosi posebnu odluku o pokretanju postupka javne nabavke kojom mijenja plan javnih
nabavki." St. 4: "Posebna odluka o pokretanju postupka javne nabavke iz stava (3) ovog člana sadrži
podatke iz stava (2) ovog člana." St. 7: "Ugovorni organ objavljuje sve izmjene i dopune plana javnih
nabavki na portalu javnih nabavki."

Conditions encoded: a purchase not in the plan, by any procedure of the law. Compliant: a written
decision opening the procedure is adopted (written: st. 4, st. 7, čl. 2 tač. s). -/
def specialDecision : Norm Purchase Bool :=
  { source := lawSource "čl. 17 st. 3–4, 7"
    scope := fun p => p.inPlan = false
    deontic := .duty fun _ written => written = true }

/-- ZJN čl. 18 st. 3: "U postupku direktnog sporazuma ugovorni organ ne donosi odluku ili rješenje o
pokretanju postupka u pisanoj formi."

Conditions encoded: a direct agreement, planned or not. Compliant: no written decision opening the
procedure is adopted. -/
def noWrittenDecision : Norm Purchase Bool :=
  { source := lawSource "čl. 18 st. 3"
    scope := fun p => p.procedure = .directAgreement
    deontic := .duty fun _ written => written = false }

/-- Witness: a direct agreement for a purchase that is not in the plan. -/
def witness : Purchase := { procedure := .directAgreement, inPlan := false }

theorem collide : Collide specialDecision noWrittenDecision witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; cases h2⟩

/-- An unplanned purchase by another procedure is under čl. 17 st. 3 only; a planned direct agreement
under čl. 18 st. 3 only. -/
theorem incomparable :
    ¬ MoreSpecific specialDecision noWrittenDecision ∧ ¬ MoreSpecific noWrittenDecision specialDecision :=
  ⟨not_moreSpecific_of (t := { procedure := .other, inPlan := false }) rfl
      (show ¬ (Procedure.other = .directAgreement) by decide),
    not_moreSpecific_of (t := { procedure := .directAgreement, inPlan := true }) rfl
      (show ¬ (true = false) by decide)⟩

/-- The witness in words: a contracting authority buys office supplies worth 2 000 KM by direct agreement
(čl. 87 st. 3, čl. 90), a purchase its procurement plan does not list. Čl. 17 st. 3–4 requires a special
decision opening the procedure, with the plan's data, which amends the plan and is published on the
portal; čl. 18 st. 3 says that in a direct agreement the authority adopts no written decision opening the
procedure. No conduct meets both. One act, conditions that cross, no clause on priority: the collision is
genuine. -/
theorem conflict : GenuineConflict specialDecision noWrittenDecision :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- ZJN čl. 18 st. 1: "Ugovorni organ pokreće postupak javne nabavke donošenjem odluke ili rješenja u
pisanom obliku …", with st. 3 read the other way: as an exception that only lifts this duty for direct
agreements (`asDispensation`), not as a rule of its own. -/
def asDispensation : Exception Purchase :=
  { source := lawSource "čl. 18 st. 3", holds := fun p => p.procedure = .directAgreement }

def writtenDecision : Norm Purchase Bool :=
  { source := lawSource "čl. 18 st. 1"
    scope := fun _ => True
    exceptions := [asDispensation]
    deontic := .duty fun _ written => written = true }

/-- On that reading nothing forbids the čl. 17 decision: in every purchase a written decision opening the
procedure meets čl. 17 st. 3 and čl. 18 st. 1 alike, so the two never collide. -/
theorem no_collision_if_dispensation (p : Purchase) : ¬ Collide specialDecision writtenDecision p :=
  fun ⟨_, _, h⟩ => h true ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0076
