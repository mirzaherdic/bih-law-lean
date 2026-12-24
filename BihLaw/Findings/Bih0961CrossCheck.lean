import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0961, cross-check (MH-1198)

Second formalization, written without reading `BihLaw.Findings.Bih0961` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1198 and the text in
`corpus/canton-10/zakon-o-placama-i-naknadama-policijskih-sluzbenika-kantona-10/` (8/22 with 1/24 applied).

**The text.** čl. 10 st. 1 (as replaced by 1/24 čl. 6): "Zbog prirode poslova koje obavljaju, njihove složenosti,
rizika, odgovornosti, ovlaštenja koja primjenjuju i poslova za čije se obavljanje izdaju posebna sigurnosna
ovlaštenja policijski službenik ima pravo na poseban (trajni) dodatak na plaću od 30% na neto plaću policijskog
službenika, bez minulog rada iz članka 6. stavak (1) Zakona." čl. 10 st. 3 (8/22, not amended): "Dodatak iz stavka
(1) ovog članka utvrđuje ministar unutarnjih poslova … na prijedlog policijskog komesara zavisno od rizika,
odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima." čl. 33 tač. b fines the
responsible head (the minister or the commissioner) who "ne odredi dodatak na plaću u skladu sa člankom 10. Zakona".

**Reading.** st. 1 gives every police officer (čl. 2 tač. a) the same rate: "od 30%", with risk, responsibility and
complexity as the reason for the right, not as a measure. st. 3 makes the same supplement ("Dodatak iz stavka (1)")
depend on those criteria at the posts. An amount that depends on the criteria is not the same at two posts that
differ in them. In 8/22 st. 1 said "do 30% od osnovne plaće" (item 304, read in the gazette), a ceiling
inside which st. 3 worked, as it still does in the FBiH, ZDK and SBK laws; 1/24 made it a fixed rate and left st. 3
(`no_clash_under_ceiling`).

**Scope of st. 3.** Not a special rule for some posts: its object is the whole supplement of st. 1, and "na
određenim radnim mjestima" says where the criteria are measured. Particular posts have their own rule, the extra
10 % of st. 4 (and st. 2), paid "uz dodatak iz stavka (1)": those are other supplements and are not modelled. The
commissioner's proposal is a step of the minister's act, so it is part of the conduct, not a condition of the scope.
st. 5 (the posts must be defined in the rulebook) is a duty on the rulebook and leaves no officer out.

**Open term.** Whether two posts differ in risk, responsibility, complexity or special working conditions is for the
minister to assess; the conflict holds if they are found to differ.

**Priority.** One article of one law, the same scope, no clause on priority: neither norm is settled. That st. 1 has
the later wording orders nothing within one consolidated act.
-/

namespace BihLaw.Findings.Bih0961CrossCheck

open BihLaw BihLaw.Patterns

/-- Two persons whose special supplement is to be set. čl. 2 tač. a: "policijski službenik … je uposlenik tijela
unutarnjih poslova sa policijskim ovlaštenjima u Kantonu 10". -/
structure Situation where
  /-- both are employed by the internal affairs body of Kanton 10 -/
  bothEmployedByInternalAffairsBody : Bool
  /-- both have police powers -/
  bothHavePolicePowers : Bool
  deriving DecidableEq, Repr

/-- How the minister sets the special supplement of the two. -/
structure Conduct where
  /-- the first officer's supplement, in percent of the base of st. 1 -/
  firstPercent : Nat
  /-- the second officer's supplement, in percent of the same base -/
  secondPercent : Nat
  /-- "na prijedlog policijskog komesara" -/
  onCommissionersProposal : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Kantona 10"
    gazette := "Narodne novine Hercegbosanske županije 8/22, 1/24", article }

/-- Both are police officers in the sense of čl. 2 tač. a. -/
def BothOfficers (s : Situation) : Prop :=
  s.bothEmployedByInternalAffairsBody = true ∧ s.bothHavePolicePowers = true

/-- The posts of the two officers differ in the criteria of st. 3. -/
def criteriaDiffer : OpenTerm Situation :=
  { term := "zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima"
    source := src "čl. 10 st. 3"
    decidedBy := "the minister of internal affairs, on the police commissioner's proposal"
    why := "the law gives no measure of risk, responsibility, complexity or special working conditions" }

/-- čl. 10 st. 1: "policijski službenik ima pravo na poseban (trajni) dodatak na plaću od 30%". -/
def fixedRate : Norm Situation Conduct :=
  { source := src "čl. 10 st. 1"
    enacted := 20240131
    scope := BothOfficers
    deontic := .duty fun _ c => c.firstPercent = 30 ∧ c.secondPercent = 30 }

/-- čl. 10 st. 3: "Dodatak iz stavka (1) ovog članka utvrđuje ministar … na prijedlog policijskog komesara zavisno
od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima." -/
def byCriteria : Norm Situation Conduct :=
  { source := src "čl. 10 st. 3"
    enacted := 20220722
    scope := BothOfficers
    deontic := .duty fun s c => c.onCommissionersProposal = true ∧
      (criteriaDiffer.Holds s → c.firstPercent ≠ c.secondPercent) }

/-- Two police officers of the Kanton 10 ministry. -/
def witness : Situation :=
  { bothEmployedByInternalAffairsBody := true, bothHavePolicePowers := true }

/-- Two police officers serve at posts the minister finds to differ in risk (say, a patrol and an office post). Both
are officers under čl. 2 tač. a, so st. 1 gives each 30 %; the supplement of both is "dodatak iz stavka (1)", so st. 3
requires it to depend on that difference. Equal rates break st. 3, unequal rates break st. 1. -/
theorem conflict (h : Determined [criteriaDiffer] witness) : GenuineConflict fixedRate byCriteria :=
  genuine_of_one_act_same_scope (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
     fun _ hc => hc.2.2 (h criteriaDiffer (by simp)) (hc.1.1.trans hc.1.2.symm)⟩
    rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: where the posts do not differ in the criteria, 30 % for both honours st. 1 and st. 3. -/
theorem no_clash_if_criteria_equal (s : Situation) (h : ¬ criteriaDiffer.Holds s) :
    ¬ Deontic.Clash fixedRate.deontic byCriteria.deontic s :=
  fun hc => hc ⟨30, 30, true⟩ ⟨⟨rfl, rfl⟩, rfl, fun hd => absurd hd h⟩

/-- st. 1 as published in 8/22: "do 30% od osnovne plaće", a ceiling. -/
def ceiling2022 : Norm Situation Conduct :=
  { fixedRate with
    enacted := 20220722
    deontic := .duty fun _ c => c.firstPercent ≤ 30 ∧ c.secondPercent ≤ 30 }

/-- Control: under the 2022 ceiling the two paragraphs could always be honoured together (30 % and 20 %); the
collision came with 1/24. -/
theorem no_clash_under_ceiling (s : Situation) :
    ¬ Deontic.Clash ceiling2022.deontic byCriteria.deontic s :=
  fun hc => hc ⟨30, 20, true⟩ ⟨⟨by decide, by decide⟩, rfl, fun _ => by decide⟩

end BihLaw.Findings.Bih0961CrossCheck
