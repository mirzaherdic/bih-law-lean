import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1152, cross-check (MH-1234)

Second formalization, written without reading `BihLaw.Findings.Bih1152` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1234 and the acts in `corpus/`.

**The situation.** A secondary vocational school in the Hercegovačko-neretvanski kanton runs, within its registered
activity, a non-formal vocational training course for adults. **The conduct** is who adopts ('donosi') its programme.

* Canton, Zakon o obrazovanju odraslih čl. 24 st. 3: "Programe iz stava (2) ovog člana donosi organizator obrazovanja.";
  st. 2 tač. b: "programe osposobljavanja"; čl. 13 st. 3: "Neformalno obrazovanje odraslih mogu organizovati i realizovati:
  osnovne škole, srednje škole, …". Formal programmes are adopted by the Ministry (čl. 23 st. 2).
* State, Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 1: "Škole mogu organizirati obuku odraslih u okviru
  svojih registriranih djelatnosti, uz saglasnost nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i
  program za obrazovanje i obuku odraslih." 'Škole' are secondary vocational schools (čl. 2 st. 1 tač. b).

**Why the state rule reaches non-formal courses.** It does not distinguish formal from non-formal training: vocational
education and training 'podrazumjeva različite vrste i oblike … i obuhvata i stručnu obuku djece i odraslih' (čl. 2 st. 1
tač. a), and čl. 4 st. 3 speaks of "druge aktivnosti koje obezbjeđuju kontinuirano/cjeloživotno učenje". It is limited
here to *vocational* training: a language or hobby course of the same school (čl. 24 st. 2 tač. e, m) is outside it.
The cantonal laws had to be brought into line within six months (čl. 24).

**What could remove the conflict.** Čl. 24 st. 4 lets the Ministry approve a non-formal programme of special interest, which
then becomes a publicly valid one. Modelled as an exception to čl. 24 st. 3, in favour of agreement; the witness is an
ordinary course. The state law's consent to organising the training is another act than adopting the programme.
-/

namespace BihLaw.Findings.Bih1152CrossCheck

open BihLaw

/-- An adult course and its organiser. -/
structure Situation where
  /-- the organiser is a secondary vocational school (state čl. 2 st. 1 tač. b; canton čl. 13 st. 3 'srednje škole') -/
  secondaryVocationalSchool : Bool
  /-- "u okviru svojih registriranih djelatnosti" -/
  withinRegisteredActivity : Bool
  /-- participants are adults (canton čl. 4 tač. e) -/
  adults : Bool
  /-- non-formal: outside the formal system, no public document (canton čl. 4 tač. h) -/
  nonFormal : Bool
  /-- training for work ('osposobljavanje', canton čl. 24 st. 2 tač. b; 'obuka', state čl. 2 st. 1 tač. a) -/
  vocationalTraining : Bool
  /-- approved by the Ministry as a publicly valid programme (canton čl. 24 st. 4) -/
  approvedAsPubliclyValid : Bool

/-- Who adopts the programme. -/
inductive AdoptedBy where
  | organiser
  | minister
  deriving DecidableEq

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o obrazovanju odraslih Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/18", article }

def ozssoo : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article := "čl. 21 st. 1" }

/-- čl. 24 st. 4: "može postati javno važeći obrazovni program, ukoliko bude odobren od strane Ministarstva" -/
def approved : Exception Situation :=
  { source := zoo "čl. 24 st. 4", holds := fun s => s.approvedAsPubliclyValid = true }

/-- čl. 24 st. 3 with st. 2 tač. b and čl. 13 st. 3: the organiser adopts a non-formal training programme. 4/18, in force
11 May 2018. -/
def byOrganiser : Norm Situation AdoptedBy :=
  { source := zoo "čl. 24 st. 3", enacted := 20180511
    scope := fun s => s.adults = true ∧ s.nonFormal = true ∧ s.vocationalTraining = true
    exceptions := [approved]
    deontic := .duty fun _ c => c = .organiser }

/-- čl. 21 st. 1: the competent minister adopts the curriculum for the education and training of adults in secondary
vocational schools. 63/08 of 5 August 2008, in force on the eighth day. -/
def byMinister : Norm Situation AdoptedBy :=
  { source := ozssoo, enacted := 20080813
    scope := fun s => s.secondaryVocationalSchool = true ∧ s.withinRegisteredActivity = true ∧ s.adults = true ∧
      s.vocationalTraining = true
    deontic := .duty fun _ c => c = .minister }

/-- A secondary vocational school runs a non-formal welding course for adults in its registered activity. -/
def witness : Situation :=
  { secondaryVocationalSchool := true, withinRegisteredActivity := true, adults := true, nonFormal := true,
    vocationalTraining := true, approvedAsPubliclyValid := false }

/-- The cantonal law has the school adopt the programme of the course, the state law the minister. -/
theorem conflict : GenuineConflict byOrganiser byMinister := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he h
    simp only [byOrganiser, List.mem_singleton] at he
    subst he
    simp [approved, witness] at h
  · intro c ⟨h₁, h₂⟩
    have e : AdoptedBy.organiser = .minister := h₁.symm.trans h₂
    cases e
  · exact unsettled_of_order_ne (by simp [byOrganiser, byMinister, zoo, ozssoo]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih1152CrossCheck
