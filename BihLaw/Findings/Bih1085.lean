import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1085 (rejected): a playroom (igraonica) in Srednjobosanski kanton, which is not a preschool institution, may carry out specialised, intervention, compensatory and rehabilitation programmes with the Ministry's consent (Zakon o predškolskom odgoju i obrazovanju čl. 32a st. 8, čl. 32 st. 4) vs preschool education is carried out in public and private preschool institutions (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 18 st. 1)

Formalized in MH-922.

Texts read: Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07, no
amending law known), 'framework'; Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona
10/17 with 11/21 applied in MH-767, not an official consolidated text), 'SBK'.

**The reading that decides it** (`Reading`): does framework čl. 18 st. 1, 'Predškolski odgoj i obrazovanje realiziraju se
u javnim i privatnim predškolskim ustanovama', forbid preschool education anywhere else?
* Taken (`namesKinds`): no. (1) Čl. 9 of the same act has every child develop 'kroz različite vidove kvalitetnog i
  profesionalno autonomnog institucionalnog i vaninstitucionalnog predškolskog odgoja i obrazovanja': preschool education
  outside institutions is one of the act's own means, which an exclusive čl. 18 st. 1 would forbid. (2) Čl. 18 stands
  under 'Osnivanje ustanova', is titled 'Javne i privatne predškolske ustanove', and st. 2 and 3 say who founds each
  kind: st. 1 introduces the two kinds, and so has work to do without 'only'. In this it differs from čl. 29 st. 2, read
  as a standard in BIH-0346 because čl. 30 would otherwise be idle. (3) The sentence has no 'samo' or 'isključivo'.
  (4) Čl. 23 and 24 list the programmes used in preschool institutions and say nothing of other places.
* Not taken (`exclusive`): the indicative as a rule that only preschool institutions carry it out.
  `conflict_if_exclusive` shows that the pair would then collide and no rule would settle it: the rejection rests on the
  reading alone.

Modelling choices.
* Situation: a programme of SBK čl. 35 st. 1 that somebody means to carry out: who, which programme, the Ministry's
  consent, the playroom's registration and conditions. Conduct: whether it is carried out there.
* For the exclusive reading every programme of čl. 35 st. 1 is taken as preschool education; for tač. d (parents'
  competences) that is doubtful, and the witness uses tač. c (SBK čl. 38 st. 1: 'programima predškolskog odgoja i
  obrazovanja').
* Playrooms must meet the standards for preschool education (SBK čl. 32a st. 1, 10 to 13), so framework čl. 1 st. 2 (the
  standards 'ne mogu se smanjivati') is not touched by the place alone.
* Framework čl. 3 and 51 bind the canton to the framework's norms; they add no prohibition of their own.
-/

namespace BihLaw.Findings.Bih1085

/-- Who carries the programme out. -/
inductive Performer where
  | publicInstitution
  | privateInstitution
  /-- 'igraonica', which 'nema status predškolske ustanove' (SBK čl. 32 st. 4). -/
  | playroom
  | other
  deriving Repr, DecidableEq

/-- The programmes of SBK čl. 35 st. 1. -/
inductive Programme where
  | integral | specialised | interventionCompensatoryRehabilitation | parentalCompetences | compulsory | adapted
  deriving Repr, DecidableEq

/-- SBK čl. 32a st. 8: 'tačkama b), c) i d) stava (1) člana 35.' -/
def Programme.inPlayroom : Programme → Bool
  | .specialised | .interventionCompensatoryRehabilitation | .parentalCompetences => true
  | _ => false

/-- A programme somebody in the canton means to carry out. -/
structure Case where
  performer : Performer
  programme : Programme
  /-- 'uz prethodnu saglasnost Ministarstva'. -/
  ministryConsent : Bool
  /-- The playroom is registered and meets the conditions (SBK čl. 32a st. 1, 3, 4, 11). -/
  registeredAndFit : Bool
  deriving Repr

/-- A public or private preschool institution. -/
def Performer.isInstitution : Performer → Bool
  | .publicInstitution | .privateInstitution => true
  | _ => false

/-- The two readings of framework čl. 18 st. 1. -/
inductive Reading where
  /-- It names the two kinds of institution and lets both carry out preschool education (taken). -/
  | namesKinds
  /-- Only they may. -/
  | exclusive

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21",
    article := article }

/-- Framework čl. 18 st. 1: 'Predškolski odgoj i obrazovanje realiziraju se u javnim i privatnim predškolskim
ustanovama.'

On `namesKinds`: public and private preschool institutions may carry it out. On `exclusive`: whoever is not a preschool
institution must not. -/
def framework : Reading → Norm Case Bool
  | .namesKinds =>
    ({ source := frameworkSource "čl. 18 st. 1"
       applies := fun s => s.performer.isInstitution = true
       allows := fun _ c => c = true } : Permission Case Bool).toNorm
  | .exclusive =>
    ({ source := frameworkSource "čl. 18 st. 1"
       applies := fun s => s.performer.isInstitution = false
       compliant := fun _ c => c = false } : Duty Case Bool).toNorm

/-- SBK čl. 32a st. 8: 'U okviru igraonice mogu se ostvarivati programi definisani tačkama b), c) i d) stava (1) člana
35. Zakona, uz prethodnu saglasnost Ministarstva.'

Conditions encoded: a playroom, registered and fit; one of the three programmes; the Ministry's prior consent. Allowed:
carrying the programme out. -/
def canton : Norm Case Bool :=
  ({ source := cantonSource "čl. 32a st. 8"
     applies := fun s => s.performer = .playroom ∧ s.programme.inPlayroom = true ∧ s.ministryConsent = true ∧
       s.registeredAndFit = true
     allows := fun _ c => c = true } : Permission Case Bool).toNorm

/-- The case in question: in 2026 an entrepreneur in Bugojno, with the Ministry's consent, runs a compensatory programme
for four-year-olds in a registered playroom. -/
def playroomCase : Case :=
  { performer := .playroom, programme := .interventionCompensatoryRehabilitation, ministryConsent := true,
    registeredAndFit := true }

/-- On the reading taken, the two norms collide in no situation: each allows preschool education somewhere, neither
forbids it. -/
theorem no_collision (s : Case) : ¬ Collide (framework .namesKinds) canton s := by
  intro ⟨_, _, h⟩
  exact h

/-- Hence no genuine conflict: the candidate is rejected. -/
theorem no_conflict : ¬ GenuineConflict (framework .namesKinds) canton := by
  intro ⟨s, h, _⟩
  exact no_collision s h

/-- On the reading not taken the pair would be a genuine conflict (two legal orders, no deferring clause). -/
theorem conflict_if_exclusive : GenuineConflict (framework .exclusive) canton :=
  ⟨playroomCase, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1085
