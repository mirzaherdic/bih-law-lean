import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-2484, cross-check (MH-2290)

Second formalization, written without reading `BihLaw.Findings.Bih2484` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2290 and the text in
`corpus/state/zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine/` (unofficial consolidation to
93/17, with 18/24 applied by the project).

**The duty**, čl. 24 st. 2: "komisiju za izbor sačinjava pet članova, od kojih su dva člana državni
službenici iz institucije na koju se javni konkurs odnosi i koji imaju akademsko i profesionalno iskustvo u
oblastima obuhvaćenim procesom javnog konkursa, dok se ostala tri člana imenuju s liste eksperata koju
utvrdi Agencija." Čl. 24 st. 1: the Agency appoints the commission that carries out the public competition.

**Who is a civil servant of the institution**: a person appointed by an administrative act to a post in the
civil service (čl. 1 st. 2, čl. 7). The minister and the advisers are not (čl. 4), nor is a person employed
under čl. 28a ("u statusu zaposlenika").

**The ways out the act writes**, each an exception of st. 2:
* čl. 24 st. 6: "Kada institucija nema na raspolaganju jednog ili oba državna službenika iz stava 2. ovog
  člana, u komisiju za izbor sekretara s posebnim zadatkom koji rukovodi samostalnom upravnom organizacijom
  institucija uz saglasnost Agencije predlaže rukovodećeg državnog službenika iz drugih institucija."
* čl. 25 st. 2: where a member has resigned and the institution "ne može osigurati novog člana", "Agencija
  imenuje novog člana s liste eksperata".

**How an institution gets civil servants without a competition.** Čl. 19 st. 2 and 32 st. 2 (transfer from
another institution), čl. 32b (taking over from an entity, by agreement, with the servant's consent and two
agencies' approval), čl. 19 st. 4 and 32a (transferred competences). Nothing in the act sets a day for naming
the commission (čl. 60 st. 5 only dates the publication of the competition), so servants who come this way
before it is named can sit in it. The act itself provides for the case in which this fails: čl. 19 st. 3
"Ako ovakav eksterni premještaj nije moguć, upražnjeno mjesto oglašava se putem javnog konkursa". The model
counts such servants (`obtainable`), and the witness has none.
-/

namespace BihLaw.Findings.Bih2484CrossCheck

open BihLaw

/-- The post the competition is for. -/
inductive Post where
  /-- "sekretar s posebnim zadatkom koji rukovodi samostalnom upravnom organizacijom" (čl. 24 st. 6) -/
  | secretaryHeadingIndependentOrganisation
  /-- "stručni savjetnik" (čl. 7 st. 1 tač. b) 3) -/
  | expertAdviser
  /-- any other post of čl. 7 -/
  | other
  deriving DecidableEq

/-- A commission to be named. -/
structure Situation where
  /-- a public competition for a post in an institution under the act (čl. 1, 19 st. 3, 24 st. 1) -/
  publicCompetition : Bool
  post : Post
  /-- civil servants of the institution with the experience st. 2 asks for -/
  own : Nat
  /-- further such servants it can get, before the commission is named, without a competition
  (čl. 19 st. 1, 2 and 4, 32, 32a, 32b) -/
  obtainable : Nat
  /-- a member from the institution resigned and it cannot provide another (čl. 25 st. 2) -/
  replacementAfterResignation : Bool

/-- The commission named: members by origin. -/
structure Commission where
  ownServants : Nat
  otherInstitutions : Nat
  experts : Nat

def zds (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- Complying with čl. 24 st. 2: two civil servants of the institution and three experts, five in all. The
two can be named only if the institution has them or gets them first. -/
def Compliant (s : Situation) (c : Commission) : Prop :=
  c.ownServants = 2 ∧ c.experts = 3 ∧ c.otherInstitutions = 0 ∧ c.ownServants ≤ s.own + s.obtainable

/-- čl. 24 st. 6, for the one kind of post it names. -/
def secretaryException : Exception Situation :=
  { source := zds "čl. 24 st. 6"
    holds := fun s => s.post = .secretaryHeadingIndependentOrganisation ∧ s.own < 2 }

/-- čl. 25 st. 2, second sentence. -/
def replacementException : Exception Situation :=
  { source := zds "čl. 25 st. 2", holds := fun s => s.replacementAfterResignation = true }

/-- čl. 24 st. 2: every commission for a public competition, whatever the post. -/
def commissionDuty : Norm Situation Commission :=
  { source := zds "čl. 24 st. 2"
    scope := fun s => s.publicCompetition = true
    exceptions := [secretaryException, replacementException]
    deontic := .duty Compliant }

/-- A newly founded institution without a civil servant; the first competition, for an expert adviser; no
servant can be transferred or taken over. -/
def witness : Situation := ⟨true, .expertAdviser, 0, 0, false⟩

/-- Every first naming of a commission, for a post st. 6 does not name, where the institution has fewer than
two such servants and cannot get the missing ones. -/
theorem impossibleAt_of_fewer_than_two (s : Situation) (hp : s.publicCompetition = true)
    (hs : s.post ≠ .secretaryHeadingIndependentOrganisation) (hr : s.replacementAfterResignation = false)
    (hn : s.own + s.obtainable < 2) : ImpossibleDutyAt commissionDuty s := by
  refine ⟨⟨hp, ?_⟩, ?_⟩
  · intro e he
    simp only [commissionDuty, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact fun h => hs h.1
    · intro h
      simp [replacementException, hr] at h
  · intro c ⟨h2, _, _, hle⟩
    omega

/-- čl. 24 st. 2 is an impossible duty: the witness must have two civil servants of its own in the
commission and has none, nor can it get any without a competition. -/
theorem defect : ImpossibleDuty commissionDuty :=
  ⟨witness, impossibleAt_of_fewer_than_two witness rfl (by decide) rfl (by decide)⟩

/-- The same institution with one civil servant. -/
theorem one_servant_impossible : ImpossibleDutyAt commissionDuty ⟨true, .expertAdviser, 1, 0, false⟩ :=
  impossibleAt_of_fewer_than_two _ rfl (by decide) rfl (by decide)

/-- Control: where the missing servants can first be transferred or taken over, the duty can be met, also by
an institution that starts with none. So the lack of servants alone does not make it impossible. -/
theorem meetable_by_transfer (s : Situation) (h : 2 ≤ s.own + s.obtainable) : ∃ c, Compliant s c :=
  ⟨⟨2, 0, 3⟩, rfl, rfl, rfl, h⟩

/-- Control, the reading not taken: čl. 24 st. 6 or 25 st. 2 extended to every post for which the servants
cannot be had. The words of both limit them to one case, so nothing in the text carries this. -/
theorem not_impossible_if_extended :
    ¬ ImpossibleDuty { commissionDuty with
      exceptions := [⟨zds "čl. 24 st. 6, 25 st. 2", fun s => s.own + s.obtainable < 2⟩] } :=
  not_impossibleDuty_of_meetable (compliant := Compliant) rfl fun s ha =>
    meetable_by_transfer s (Nat.le_of_not_lt (ha.2 _ (List.mem_cons_self ..)))

end BihLaw.Findings.Bih2484CrossCheck
