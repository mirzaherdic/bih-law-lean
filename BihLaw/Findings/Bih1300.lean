import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1300 (rejected): taking over an employee by agreement (ŽZH Zakon o namještenicima čl. 22) vs the offence of filling a vacant post by a taking-over without an internal competition (čl. 57 tač. e)

Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)). Formalized in MH-989.

* Čl. 21 st. 1: 'Popuna upražnjenog radnog mjesta u tijelu državne službe obavlja se putem internog natječaja.' St. 2: employees of
  bodies of every level in the canton may apply.
* Čl. 22 st. 1: 'Tijelo državne službe može sporazumno s drugim tijelom državne službe u Županiji, uz suglasnost ili pismeni zahtjev
  namještenika, preuzeti namještenika na poziciju koja je odgovarajuća poziciji s koje se vrši preuzimanje.' St. 2: 'Iznimno …
  ako to traže potrebe službe i bez pristanka namještenika uz obvezno navođenje razloga …'. St. 3: 'Preuzimanje se vrši pismenim
  sporazumom tijela državne službe.'
* Čl. 57: 'Novčanom kaznom … kaznit će se za prekršaj rukovoditelj tijela državne službe ako: … e) popunu upražnjenog radnog mjesta
  namještenika izvrši preuzimanjem namještenika iz drugog tijela državne službe bez objavljivanja internog natječaja (članak 21.);'

Two readings of tač. e.
* With its bracket (`Reading.contraryTo21`): the bracket names the provision breached, as in the other points of čl. 57 ('(članak 12.)',
  '(članak 18.)', '(članak 23.)'). The offence is a taking-over that čl. 21 required to go through an internal competition. Čl. 22 is
  another way of filling a post, with conditions of its own and no competition, so a taking-over that meets them is no breach of čl. 21.
  The two never collide (`compatible`). The item is not empty: it still fines a taking-over outside čl. 22, for instance to a
  position that does not correspond (`still_fines`).
* By its words alone (`Reading.literal`): it covers čl. 22's cases (`literal_collides`) and would punish every use of čl. 22
  (`literal_punishes_all_of_22`). But čl. 22 is then the strictly narrower rule of the same act, and prevails as *lex specialis*
  (`literal_settled`).
On neither reading is there a genuine conflict (`not_genuine`). BIH-0166 was rejected on the same reading of a bracket.
BIH-0627 differs: there the penal item names a consenting body the cited provision no longer names, and the permission is not a
narrower rule.

Modelling: a situation is a taking-over of an employee from another body to a vacant post; a body can only post an employee to a free post of
its rulebook (čl. 18, 20), so the vacancy is common to both norms. The conduct is whether the head takes the employee over with no
competition published.
-/

namespace BihLaw.Findings.Bih1300

open BihLaw

/-- A vacant post and an employee of another body considered for it. -/
structure TakingOver where
  /-- the other body is a state service body in the canton (čl. 22 st. 1) -/
  bodyInCanton : Bool
  /-- a written agreement of the two bodies (čl. 22 st. 1, 3) -/
  writtenAgreement : Bool
  /-- the employee consents or asked in writing (čl. 22 st. 1) -/
  consent : Bool
  /-- the needs of the service call for it and the reasons are stated (čl. 22 st. 2) -/
  needsStated : Bool
  /-- the position corresponds to the one the employee leaves (čl. 22 st. 1, 2) -/
  corresponding : Bool

inductive Conduct where
  /-- the employee is taken over and no internal competition was published -/
  | takeOverUnpublished
  /-- the post is not filled so -/
  | refrain
  deriving DecidableEq

/-- The conditions of čl. 22, st. 1 or st. 2, with st. 3. -/
def Meets22 (s : TakingOver) : Prop :=
  s.bodyInCanton = true ∧ s.writtenAgreement = true ∧ s.corresponding = true ∧
    (s.consent = true ∨ s.needsStated = true)

inductive Reading where
  /-- any taking-over with no competition published -/
  | literal
  /-- one in breach of čl. 21, the article the bracket names -/
  | contraryTo21

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

/-- Čl. 22 st. 1–3 (quoted above), all conditions. Allows the taking-over; no competition is asked for. -/
def art22 : Norm TakingOver Conduct :=
  { source := src "čl. 22 st. 1–3"
    scope := Meets22
    deontic := .permission fun _ c => c = .takeOverUnpublished }

/-- Čl. 57 tač. e (quoted above). Punishing is read as forbidding. The taking-over and the vacancy are the situation type. -/
def art57e (r : Reading) : Norm TakingOver Conduct :=
  { source := src "čl. 57 tač. e"
    scope := fun s => match r with
      | .literal => True
      | .contraryTo21 => ¬ Meets22 s
    deontic := .duty fun _ c => c ≠ .takeOverUnpublished }

/-- With the bracket the two never collide. -/
theorem compatible (s : TakingOver) : ¬ Collide art22 (art57e .contraryTo21) s :=
  fun h => h.2.1.1 h.1.1

/-- With the bracket the item still fines: a taking-over by agreement and with consent, to a position that does not correspond. -/
theorem still_fines : (art57e .contraryTo21).applies ⟨true, true, true, false, false⟩ :=
  Norm.applies_of_no_exceptions rfl fun h => Bool.noConfusion h.2.2.1

/-- By its words alone the item forbids every taking-over čl. 22 allows. -/
theorem literal_punishes_all_of_22 (s : TakingOver) (h : Meets22 s) : Collide art22 (art57e .literal) s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    .takeOverUnpublished, rfl, fun h => h rfl⟩

theorem literal_collides : Collide art22 (art57e .literal) ⟨true, true, true, false, true⟩ :=
  literal_punishes_all_of_22 _ ⟨rfl, rfl, rfl, Or.inl rfl⟩

/-- Then čl. 22 is strictly narrower and prevails. -/
theorem literal_settled : Settled art22 (art57e .literal) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨true, true, true, false, false⟩, trivial, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- No genuine conflict on either reading. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict art22 (art57e r) := by
  intro ⟨s, h⟩
  cases r with
  | literal => exact not_genuine_of_settled (Or.inl literal_settled) h
  | contraryTo21 => exact compatible s h.1

end BihLaw.Findings.Bih1300
