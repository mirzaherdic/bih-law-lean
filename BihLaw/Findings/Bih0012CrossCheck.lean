import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0012, cross-check (MH-267)

Second formalization, written without reading `BihLaw.Findings.Bih0012` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
3/00 … 48/11 (prečišćeni tekst), 21/18, 23/19; the Assembly's unofficial consolidated text),
čl. 272 st. 1, temporary conclusion to secure execution (privremeni zaključak):

* sentence 1: "Ako postoji ili je bar učinjena vjerovatnom obaveza stranke, a postoji opasnost da će
  obavezana stranka raspolaganjem imovine, dogovorom s trećim licima ili na drugi način, osujetiti ili
  znatno otežati izvršenje te obaveze, organ nadležan za donošenje rješenja o obavezi stranke može,
  prije donošenja rješenja o toj obavezi, donijeti privremeni zaključak radi osiguranja izvršenja
  obaveze."
* sentence 2: "Pri donošenju privremenog zaključka nadležni organ je dužan da vodi računa o odredbi
  člana 237 ovog zakona i priloži rješenje uz zaključak."

Sentence 1 allows the conclusion only before the decision on the obligation is adopted; sentence 2
requires that decision to be attached to the conclusion when it is issued. Before its adoption there
is no decision to attach, so every use of the permission breaches the duty (`collide_whenever`), and
in any case where the danger is found the two collide (`conflict`).

Not modelled: the duty to "voditi računa o odredbi člana 237" (čl. 237 governs deciding on a proposal
to reopen proceedings and has no evident bearing on a temporary conclusion; whatever it asks, it
cannot make attaching a decision that does not exist possible), and st. 2 (the organ "može" make the
conclusion conditional on security: a further option, not a condition of sentence 1).

Another reading of sentence 2 ("rješenje" meaning some other act, e.g. the conclusion's reasoning, or
the decision to be attached once adopted) is a correction of the words, not a reading of them; under
it there would be no conflict.
-/

namespace BihLaw.Findings.Bih0012CrossCheck

open BihLaw

/-- The moment an organ considers issuing a temporary conclusion in an administrative matter under
this act (čl. 1, 1a).

* `competentForObligation`: the organ is the one "nadležan za donošenje rješenja o obavezi stranke".
* `obligationShown`: the party's obligation "postoji ili je bar učinjena vjerovatnom".
* `decisionAdopted`: the decision on that obligation ("rješenje o toj obavezi") has been adopted. -/
structure Case where
  competentForObligation : Bool
  obligationShown : Bool
  decisionAdopted : Bool
  deriving Repr, DecidableEq

/-- What the organ does: whether it issues the temporary conclusion, and whether it attaches the
decision on the obligation to it. -/
structure Act where
  issues : Bool
  attachesDecision : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- The danger condition of sentence 1. Whether the danger exists is the organ's assessment. -/
def danger : OpenTerm Case :=
  { term := "postoji opasnost da će obavezana stranka raspolaganjem imovine, dogovorom s trećim licima ili na drugi način, osujetiti ili znatno otežati izvršenje te obaveze",
    source := src "čl. 272 st. 1",
    decidedBy := "the organ competent to decide on the party's obligation, under appeal (čl. 272 st. 3 with čl. 269 st. 3)",
    why := "a forecast of the party's conduct ('opasnost', 'znatno otežati'); the act gives no criteria" }

/-- The conditions of sentence 1: "Ako postoji ili je bar učinjena vjerovatnom obaveza stranke, a
postoji opasnost da će obavezana stranka … osujetiti ili znatno otežati izvršenje te obaveze, organ
nadležan za donošenje rješenja o obavezi stranke može, prije donošenja rješenja o toj obavezi, …".
Sentence 2 speaks of the same conclusion ("Pri donošenju privremenog zaključka"), so it has the same
conditions. -/
def Scope (s : Case) : Prop :=
  s.competentForObligation = true ∧ s.obligationShown = true ∧ danger.Holds s ∧
    s.decisionAdopted = false

/-- čl. 272 st. 1 sentence 1: the organ "može … donijeti privremeni zaključak radi osiguranja
izvršenja obaveze". -/
def permit : Norm Case Act :=
  { source := src "čl. 272 st. 1 rečenica 1", scope := Scope,
    deontic := .permission fun _ a => a.issues = true }

/-- čl. 272 st. 1 sentence 2: "Pri donošenju privremenog zaključka nadležni organ je dužan da … priloži
rješenje uz zaključak." Issuing the conclusion is lawful only with the decision attached, and only a
decision that has been adopted can be attached. -/
def attach : Norm Case Act :=
  { source := src "čl. 272 st. 1 rečenica 2", scope := Scope,
    deontic := .duty fun s a => a.issues = true → s.decisionAdopted = true ∧ a.attachesDecision = true }

/-- Wherever sentence 1 allows the conclusion, issuing it breaches sentence 2: the permission can never
be used lawfully. No determination of the danger is needed for this. -/
theorem collide_whenever (s : Case) (h : permit.applies s) : Collide permit attach s := by
  refine ⟨h, Norm.applies_of_no_exceptions rfl h.1, ⟨true, true⟩, rfl, ?_⟩
  intro hd
  have hn : s.decisionAdopted = false := h.1.2.2.2
  have hy : s.decisionAdopted = true := (hd rfl).1
  rw [hn] at hy
  cases hy

/-- The witness: the competent organ, the obligation made probable, the decision on it not yet
adopted. -/
def witness : Case :=
  { competentForObligation := true, obligationShown := true, decisionAdopted := false }

/-- Where the organ finds the danger in the witness, sentence 1 allows it to issue the temporary
conclusion and sentence 2 makes issuing it lawful only with the (not yet adopted) decision attached.
Both sentences are in one paragraph with the same conditions and no clause on priority, so no
priority rule settles the collision. -/
theorem conflict (h : danger.Holds witness) : GenuineConflict permit attach :=
  ⟨witness,
    collide_whenever witness (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h, rfl⟩),
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0012CrossCheck
