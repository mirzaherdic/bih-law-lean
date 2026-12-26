import BihLaw.Defeasible

/-!
# BIH-3150: applicant sentenced only outside Republika Srpska: proof of no conviction from the country of origin required (RS evidence rulebook 86/14 čl. 4) vs only sentences passed in Republika Srpska exclude (Zakon o državljanstvu RS čl. 11 st. 1 tač. d)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 11 st. 1 tač. d: 'da nije osuđivan **u Republici Srpskoj** na izdržavanje kazne za krivična djela sa umišljajem na duže od tri godine u periodu od osam
  godina prije podnošenja zahtjeva'.
* Rulebook čl. 4: 'Доказ о неосуђивању прибавља се **у земљи поријекла странца**, а доказ о невођењу кривичног поступка прибавља се у земљи поријекла странца и у
  Босни и Херцеговини.' Čl. 7 st. 1: applicants under čl. 16 obtain both in BiH; it describes the first as 'доказ да није осуђиван дуже од три године у периоду од
  осам година прије подношења захтјева'. Čl. 9 st. 1: the guarantee is issued on a request 'са прописаним доказима'.

**What the rulebook asks for.** A body of the country of origin can attest what was judged there, so the proof the rulebook orders is that the applicant was not
sentenced there. The measure (more than three years, eight years) is taken from tač. d and čl. 7 st. 1, the reading kindest to the rulebook; 'неосуђивање' without a
measure would ask for more. Without the prescribed proofs there is no guarantee (čl. 9 st. 1), and without a guarantee no citizenship (law tač. k). So the applicant must be able
to bring it.

**The other reading.** Čl. 4 says only where a paper is to be asked for, and the ministry then measures it by tač. d: a sentence passed abroad is noted and
does not count. Then nothing collides (`no_collision_if_measured_by_d`). It leaves the order without a purpose: a paper from the country of origin is asked for as
proof of a condition on which it has nothing to say. The cross-check has to weigh this.

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition.

Modelling choices.
* Conduct: whether the body takes tač. d as met and proved. Refusal under čl. 11 st. 2 (danger, contrary interests) is another question and open under both.
* The refugees of rulebook čl. 7 st. 1 are an exception. Their proof comes from 'надлежни орган у Босни и Херцеговини', which may be a body of Republika Srpska: no
  collision is claimed there.
-/

namespace BihLaw.Findings.Bih3150

open BihLaw

/-- Where a sentence was passed. -/
inductive Place where
  | republikaSrpska
  | restOfBiH
  | origin
  | elsewhere
  deriving DecidableEq, Repr

/-- A final sentence of imprisonment. -/
structure Sentence where
  place : Place
  /-- length in months -/
  months : Nat
  intentional : Bool
  /-- whole years between the sentence and the request -/
  yearsBefore : Nat
  deriving DecidableEq, Repr

structure Applicant where
  /-- the ground keeps tač. d among its conditions (čl. 11, 13, 16, 17, 28) -/
  conditionDApplies : Bool
  /-- applied under čl. 16 of the law (refugee, stateless person) -/
  underArticle16 : Bool
  sentences : List Sentence
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- The measure of tač. d: an intentional offence, more than three years of prison, within eight years before the request. -/
def Grave (x : Sentence) : Prop := x.intentional = true ∧ 36 < x.months ∧ x.yearsBefore < 8

/-- No grave sentence passed in place `p`. -/
def CleanIn (p : Place) (s : Applicant) : Prop := ∀ x ∈ s.sentences, x.place = p → ¬ Grave x

/-- Law tač. d (quoted above). Conditions encoded: tač. d applies; no grave sentence passed in Republika Srpska. Allowed: the body takes tač. d as met. -/
def onlySentencesHere : Norm Applicant Bool :=
  { source := law "čl. 11 st. 1 tač. d"
    scope := fun s => s.conditionDApplies = true ∧ CleanIn .republikaSrpska s
    deontic := .permission fun _ accepts => accepts = true }

/-- Rulebook čl. 4 (quoted above), with `proved` for what the paper from the country of origin has to show. Condition encoded: tač. d applies. Exception: čl. 7 st. 1.
Compliant: tač. d is taken as met only when it shows that. -/
def proofFromOriginWith (proved : Applicant → Prop) : Norm Applicant Bool :=
  { source := rulebook "čl. 4"
    scope := fun s => s.conditionDApplies = true
    exceptions := [{ source := rulebook "čl. 7 st. 1", holds := fun s => s.underArticle16 = true }]
    deontic := .duty fun s accepts => accepts = true → proved s }

/-- As read here: that the applicant was not so sentenced there. -/
def proofFromOrigin : Norm Applicant Bool := proofFromOriginWith (CleanIn .origin)

/-- A foreigner with permanent residence in Banja Luka, sentenced in the country of origin to four years for an intentional offence six years ago. -/
def witness : Applicant := ⟨true, false, [⟨.origin, 48, true, 6⟩]⟩

/-- `witness`: nothing was judged in Republika Srpska, so tač. d is met; the proof of no conviction from the country of origin cannot be brought. -/
theorem conflict : GenuineConflict onlySentencesHere proofFromOrigin := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro x hx hp
    cases hx with
    | head => exact Place.noConfusion hp
    | tail _ h => cases h
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h => cases h
  · intro hd
    exact hd rfl _ (List.Mem.head _) rfl ⟨rfl, by decide, by decide⟩

/-- Control: if the paper is only measured by tač. d, nothing collides. -/
theorem no_collision_if_measured_by_d (s : Applicant) :
    ¬ Collide onlySentencesHere (proofFromOriginWith (CleanIn .republikaSrpska)) s :=
  fun ⟨hl, _, _, _, hn⟩ => hn fun _ => hl.1.2

/-- Control: nothing collides for an applicant without a grave sentence in the country of origin, though the paper shows nothing the law asks about. -/
theorem no_collision_if_clean_in_origin (s : Applicant) (h : CleanIn .origin s) : ¬ Collide onlySentencesHere proofFromOrigin s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih3150
