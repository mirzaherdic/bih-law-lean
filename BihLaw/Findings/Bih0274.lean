import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0274: an adult education organiser that does not run its activity according to the education programme: fined 2.000–10.000 KM with a mandatory permanent ban (Zakon o obrazovanju odraslih čl. 65 st. 1 tač. b, st. 3) vs fined 1.000–5.000 KM with an optional ban of one to three years (čl. 66 st. 1 tač. c, st. 3)

Formalized in MH-641, on the shape of the certified BIH-0096 (two fine ranges for one offence: the range of one article
allows what the other forbids).

Zakon o obrazovanju odraslih (Službeni glasnik Unsko-sanskog kantona 15/21), čl. 65 st. 1: 'Novčanom kaznom u iznosu od
2.000 do 10.000 KM kaznit će se za prekršaj organizator obrazovanja odraslih koji: … b) ne obavlja djelatnost u skladu s
programom obrazovanja (član 32. ovog zakona);' st. 3: 'Za prekršaje iz stava (1) ovog člana organizatoru obrazovanja
odraslih izriče se zaštitna mjera trajne zabrane izvođenja programa obrazovanja odraslih i briše se iz Registra
obrazovanja odraslih.' čl. 66 st. 1: 'Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj organizator
obrazovanja odraslih ako: … c) ne obavlja djelatnost u skladu s programom obrazovanja iz članova 32., 33.,35., 39., 40.,
41., 42., 43. i 44. ovog zakona;' st. 3: 'Za prekršaje iz stava (1) ovog člana organizatoru obrazovanja odraslih mogu se
izreći i zaštitne mjere zabrane izvođenja programa obrazovanja u trajanju od jedne do tri godine.'

čl. 32: 'Obrazovanje odraslih zasniva se na planovima i programima obrazovanja odraslih …'; čl. 35 st. 1: 'Program
obrazovanja odraslih (u daljnjem tekstu: Program obrazovanja) je dokument koji donosi Ministarstvo …'.

Modelling choices.
* Situation: an organiser of adult education (a legal person that runs adult education) that does not run its
  activity in accordance with the education programme.
* Conduct: the fine imposed on the organiser, in KM (`Nat`).
* **The two descriptions are one offence.** Both points use the same words, 'ne obavlja djelatnost u skladu s programom
  obrazovanja', and 'program obrazovanja' is one term of the act (čl. 35 st. 1). The articles each point cites only
  locate the programme: čl. 65 tač. b names čl. 32, the general article on which all adult education rests; čl. 66
  tač. c names čl. 32 too, with the articles on the plan, the programme and its kinds and delivery. Every failure to
  run the activity according to the programme is one under the programme of čl. 32, so the two points have the same
  cases (`unsettled_within_act`). The other reading (čl. 65 tač. b, citing čl. 32 alone, as the special rule for a
  breach of čl. 32) would need a breach of the programme that is not one of the programme čl. 32 speaks of, which the
  act does not know, and would leave čl. 66 tač. c's citation of čl. 32 without effect; it is not taken.
* A statutory range both bounds the court and leaves the amount within it to the court ('kaznit će se … novčanom
  kaznom od … do …'). As in BIH-0096, čl. 65 st. 1 is modelled as the permission to fine any amount within
  2.000–10.000 KM and čl. 66 st. 1 as the duty to stay within 1.000–5.000 KM. Read as two duties only, the ranges
  overlap at 2.000–5.000 KM; the finding is that one article lets the court fine 7.000 KM for the very offence for
  which the other forbids more than 5.000 KM.
* The protective measures clash too (čl. 65 st. 3 makes the permanent ban and deletion mandatory, čl. 66 st. 3 allows a
  ban of one to three years at most); the responsible person's ranges (2.000–5.000 against 1.000–3.000 KM) follow the
  same points. They are not modelled: the organiser's fine shows the collision.
* Priority: one act, so posterior does not order them; neither point names the other; their conditions are the same:
  `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0274

/-- An offender before the misdemeanour court. -/
structure Case where
  /-- An organiser of adult education ('organizator obrazovanja odraslih', čl. 65 st. 1, čl. 66 st. 1). -/
  organiser : Bool
  /-- It does not run its activity in accordance with the education programme ('ne obavlja djelatnost u skladu s
  programom obrazovanja'). -/
  notPerProgramme : Bool
  deriving Repr

/-- Conduct: the fine imposed on the organiser, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21", article }

/-- čl. 65 st. 1 tač. b: 'Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj organizator obrazovanja
odraslih koji: … b) ne obavlja djelatnost u skladu s programom obrazovanja (član 32. ovog zakona);'

Conditions encoded: an organiser of adult education that does not run its activity according to the programme.
Allowed: any fine from 2.000 to 10.000 KM. -/
def range65 : Norm Case FineKM :=
  { source := src "čl. 65 st. 1 tač. b"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 10000 }

/-- čl. 66 st. 1 tač. c: 'Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj organizator obrazovanja odraslih
ako: … c) ne obavlja djelatnost u skladu s programom obrazovanja iz članova 32., 33.,35., 39., 40., 41., 42., 43. i 44.
ovog zakona;'

Conditions encoded: an organiser of adult education that does not run its activity according to the programme.
Compliant: a fine from 1.000 to 5.000 KM. -/
def range66 : Norm Case FineKM :=
  { source := src "čl. 66 st. 1 tač. c"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 5000 }

/-- Witness: an organiser delivers an approved retraining programme with far fewer hours and modules than the programme
prescribes. -/
def witness : Case := { organiser := true, notPerProgramme := true }

theorem collide : Collide range65 range66 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨7000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: an organiser that runs a retraining programme with far fewer hours and modules than the
programme prescribes does not run its activity in accordance with the education programme; čl. 65 st. 1 tač. b and
čl. 66 st. 1 tač. c describe that offence in the same words. A fine of 7.000 KM, which the court may impose under
čl. 65 st. 1, is above the 5.000 KM that čl. 66 st. 1 allows. One act, the same conditions, no clause on priority: the
conflict is genuine. -/
theorem conflict : GenuineConflict range65 range66 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: an organiser that runs its activity according to the programme falls under neither point. -/
theorem no_collision_per_programme : ¬ Collide range65 range66 { witness with notPerProgramme := false } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-! ## The rule on several misdemeanours (MH-1161)

FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 24 st. 1: 'Ukoliko okrivljeni jednom ili sa više radnji
počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj, a onda će biti izrečena jedinstvena novčana kazna …'. It
presupposes several misdemeanours; a misdemeanour is the breach of a regulation (čl. 2 st. 1).
Both points punish, in the same words, one departure from the programme of čl. 32 by the same organiser. So there is one
misdemeanour, described twice.
Čl. 24 then has nothing to join, and the one fine is bound by both ranges. The theorem below shows that the finding rests on this reading. -/

/-- Which article a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | under65
  | under66
  deriving DecidableEq, Repr

/-- A fine fixed for one of two misdemeanours (Zakon o prekršajima čl. 24 st. 1), in KM. -/
structure Fixing where
  offence : Offence
  amount : FineKM
  deriving DecidableEq, Repr

/-- `range65`, bounding only the fine for its own misdemeanour. -/
def range65IfTwo : Norm Case Fixing :=
  { source := range65.source
    scope := range65.scope
    deontic := .permission fun _ f => f.offence = .under65 ∧ 2000 ≤ f.amount ∧ f.amount ≤ 10000 }

/-- `range66`, bounding only the fine for its own misdemeanour. -/
def range66IfTwo : Norm Case Fixing :=
  { source := range66.source
    scope := range66.scope
    deontic := .duty fun _ f => f.offence = .under66 → 1000 ≤ f.amount ∧ f.amount ≤ 5000 }

/-- On the reading not taken (čl. 65 and čl. 66 as two misdemeanours, each with its own fine) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range65IfTwo range66IfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih0274
