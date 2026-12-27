import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3550: the Constitutional Court of BiH leaves a decision unpublished (Pravila čl. 71 st. 1, čl. 67 st. 4 vs Ustav BiH čl. VI st. 2 tač. b)

Formalized in MH-2437.

* Pravila čl. 71 st. 1: 'Ustavni sud prilikom donošenja odluka odlučuje o njihovom objavljivanju u "Službenom glasniku BiH" i u službenim glasilima entitetā
  i Brčko distrikta Bosne i Hercegovine.' Čl. 67 st. 4: 'Odluke i rješenja koji se ne objavljuju dostavljaju se strankama …'. Čl. 33 st. 3: the operative
  part says 'da li se odluka objavljuje u službenim glasilima'.
* Ustav BiH čl. VI st. 2 tač. b: 'Sud će voditi javne rasprave, a svoje odluke će javno obrazlagati i objavljivati.'

Text: the Rules from the consolidated text 94/14 with 47/23 and 41/24 applied by the project; the Constitution from the Constitutional Court's Bosnian
text, a translation (the English original is not in the corpus).

Modelling choices.
* 'Svoje odluke' are all decisions of the Court; the Rules count those on admissibility among them (čl. 57 st. 2 tač. a).
* The Constitution does not say where they are to be published. The weaker duty is encoded: any publication meets it.
* The Rules have to allow no publication at all for a collision. Čl. 71 st. 1 speaks of the gazettes; čl. 67 st. 4 of decisions 'koji se ne objavljuju', which
  go to the parties only. Čl. 13 st. 2 tač. f ('objavljivanjem donesenih odluka') lists publication among the ways to keep the proceedings public and does not
  say of every decision; tač. g has only the 'značajnije odluke' in the Court's publications. Were tač. f an order to publish otherwise what the gazettes
  leave out, nothing would collide (`no_collision_if_published_otherwise`).
* Two groups of decisions are exceptions of the permission, because the Rules want them published: those with a separate opinion (čl. 43 st. 4) and those
  that end the force of provisions (čl. 61 st. 3, 6).
-/

namespace BihLaw.Findings.Bih3550

/-- A provision of the Rules. Čl. VI st. 2 tač. b of the Constitution is their authority. -/
def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravila Ustavnog suda Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    article }

/-- A provision of the Constitution of BiH. -/
def constitution (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution,
    act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
    article }

/-- A decision of the Court. -/
structure Decision where
  separateOpinion : Bool
  endsProvisions : Bool
  deriving Repr, DecidableEq

structure Publication where
  gazettes : Bool
  /-- On the web site, in the Court's publications or in any other way. -/
  otherwise : Bool
  deriving Repr, DecidableEq

/-- Čl. 43 st. 4: 'Odluka se objavljuje u službenim glasilima i publikaciji Ustavnog suda zajedno sa izdvojenim mišljenjem.' -/
def withOpinion : Exception Decision :=
  { source := rules "čl. 43 st. 4", holds := fun d => d.separateOpinion = true }

/-- Čl. 61 st. 3 (and st. 6): annulled provisions 'prestaju važiti narednog dana od dana objavljivanja odluke Ustavnog suda u "Službenom glasniku BiH"'. -/
def endsForce : Exception Decision :=
  { source := rules "čl. 61 st. 3, 6", holds := fun d => d.endsProvisions = true }

/-- Pravila čl. 71 st. 1 with čl. 67 st. 4 (quoted above). No conditions of their own, two exceptions. Allowed: not to publish the decision in the gazettes,
whether or not it is published otherwise. -/
def courtChooses : Norm Decision Publication :=
  { source := rules "čl. 71 st. 1, čl. 67 st. 4"
    scope := fun _ => True
    exceptions := [withOpinion, endsForce]
    deontic := .permission fun _ p => p.gazettes = false }

/-- Ustav BiH čl. VI st. 2 tač. b, second sentence (quoted above). No conditions. Compliant: the decision is published somewhere. -/
def publishes : Norm Decision Publication :=
  { source := constitution "čl. VI st. 2 tač. b"
    scope := fun _ => True
    deontic := .duty fun _ p => p.gazettes = true ∨ p.otherwise = true }

/-- An appeal is rejected as manifestly ill-founded (čl. 18 st. 4), without a separate opinion. -/
def rejectedAppeal : Decision := { separateOpinion := false, endsProvisions := false }

theorem rules_apply : courtChooses.applies rejectedAppeal := by
  refine ⟨trivial, fun e he => ?_⟩
  simp only [courtChooses, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => absurd (show false = true from h) (by decide)

/-- The Court has the decision sent to the parties and publishes it nowhere: allowed by the Rules, against the Constitution. -/
theorem conflict : GenuineConflict courtChooses publishes :=
  ⟨rejectedAppeal, ⟨rules_apply, Norm.applies_of_no_exceptions rfl trivial, { gazettes := false, otherwise := false }, rfl, by simp⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

theorem constitution_superior : PrevailsBy .superior publishes courtChooses :=
  ⟨.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- The Rules read as ordering another publication wherever the gazettes are not used. -/
def choosesPlace : Norm Decision Publication :=
  { courtChooses with deontic := .permission fun _ p => p.gazettes = false ∧ p.otherwise = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_published_otherwise (d : Decision) : ¬ Collide choosesPlace publishes d := by
  rintro ⟨_, _, _, ⟨_, h⟩, hn⟩
  exact hn (.inr h)

end BihLaw.Findings.Bih3550
