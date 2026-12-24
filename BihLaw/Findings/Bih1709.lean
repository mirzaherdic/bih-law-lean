import BihLaw.Defeasible

/-!
# BIH-1709: bylaw on the long-stay visa, after the consent (čl. 40 st. 4) vs after the opinion (čl. 143 st. 2) of the Ministry of Security and the Service

State Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23). Formalized in MH-1262.

* čl. 40 st. 4: "Nakon pribavljene saglasnosti Ministarstva i Službe, MVP donosi podzakonski propis kojim se uređuje postupak izdavanja vize za
  dugoročni boravak (Viza D) i druga pitanja o uslovima za izdavanje ove vize."
* čl. 143 st. 2: "MVP, nakon pribavljenog mišljenja Ministarstva i Službe, donosi podzakonski propis po članu 40. (…) stav (4) ovog zakona, kojim se uređuje
  postupanje prilikom izdavanja vize za dugoročni boravak (Viza D), te uređuju i druga pitanja o uslovima za izdavanje ove vize."

Both sentences are so in 88/15; 63/23 changed neither.

**Readings.**
* Consent ('saglasnost') binds, an opinion ('mišljenje') does not. The act uses both words for the same kind of step (čl. 40 st. 3 'mišljenja', st. 4
  'saglasnosti').
* Čl. 143 st. 2 is read as saying what the Ministry of Foreign Affairs must have before it adopts the bylaw: the opinions. That is a rule on the same
  adoption, not on a time limit (st. 2, unlike st. 1, sets none).
* The reference 'po članu 40. stav (4)' says which bylaw is meant. Read as also taking over the consent, čl. 143 st. 2 would collide with nothing
  (`no_collision_if_consent_kept`); its own words then name the wrong step.
-/

namespace BihLaw.Findings.Bih1709

open BihLaw

/-- The Ministry of Foreign Affairs before the adoption of a bylaw. -/
structure Draft where
  /-- the bylaw of čl. 40 st. 4, on Visa D -/
  visaD : Bool
  /-- the opinions of the Ministry of Security and the Service have been obtained -/
  opinions : Bool
  /-- both have given their consent -/
  consents : Bool
  deriving DecidableEq, Repr

inductive Step where
  | adopt
  | wait
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

/-- Čl. 143 st. 2 (quoted above): the bylaw on Visa D may be adopted once the opinions have been obtained. -/
def afterOpinion : Norm Draft Step :=
  { source := src "čl. 143 st. 2"
    enacted := 20151125
    scope := fun s => s.visaD = true
    deontic := .permission fun s c => c = .adopt ∧ s.opinions = true }

/-- Čl. 40 st. 4 (quoted above): the same bylaw is adopted only with the consents. -/
def afterConsent : Norm Draft Step :=
  { source := src "čl. 40 st. 4"
    enacted := 20151125
    scope := fun s => s.visaD = true
    deontic := .duty fun s c => c = .adopt → s.consents = true }

/-- The witness in words: the Ministry of Security and the Service have given their opinions on the draft, the Service a negative one, and it
refuses consent. Under čl. 143 st. 2 the Ministry of Foreign Affairs may adopt the bylaw; under čl. 40 st. 4 it may not. One act, the same bylaw, no clause on
priority. -/
theorem conflict : GenuineConflict afterOpinion afterConsent :=
  ⟨⟨true, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .adopt, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with both consents nothing collides. -/
theorem no_collision_with_consents (s : Draft) (h : s.consents = true) : ¬ Collide afterOpinion afterConsent s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- The reading not taken: čl. 143 st. 2 takes over the consent through its reference to čl. 40 st. 4. -/
def afterOpinionAndConsent : Norm Draft Step :=
  { afterOpinion with deontic := .permission fun s c => c = .adopt ∧ s.opinions = true ∧ s.consents = true }

theorem no_collision_if_consent_kept (s : Draft) : ¬ Collide afterOpinionAndConsent afterConsent s :=
  fun ⟨_, _, _, h, hn⟩ => hn fun _ => h.2.2

end BihLaw.Findings.Bih1709
