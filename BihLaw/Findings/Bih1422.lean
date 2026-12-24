import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1422: the head of an administration within a body: promotion by the head of the body (USK Zakon o državnoj službi čl. 44 st. 3) or appointment by the executive authority after a public competition (čl. 14 st. 3)

Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25). Formalized in MH-1029.

* Čl. 11 st. 1 tač. a: 'Rukovodeći državni službenici: 1) sekretar s posebnim zadatkom, 2) rukovodilac samostalne uprave …,
  3) rukovodilac uprave i upravne organizacije koja se nalazi u sastavu organa državne službe, 4) sekretar organa državne službe,
  5) pomoćnik rukovodioca organa državne službe, 6) glavni kantonalni inspektor.'
* Čl. 14 st. 2: 'Rukovodilac za svoj rad i upravljanje odgovara rukovodiocu organa državne službe i organu izvršne vlasti koji ga je
  imenovao na tu poziciju.'
* Čl. 14 st. 3: 'Rukovodioca uprave i upravne organizacije u sastavu organa državne službe imenuje nadležni organ izvršne vlasti na
  osnovu javnog konkursa kojeg provodi posebna komisija …'
* Čl. 44 st. 3: 'Izuzetno od stava (1) i (2) ovog člana, unapređenje na radno mjesto rukovodećeg državnog službenika rukovodilac organa
  državne službe može izvršiti ukoliko ocijeni da je državni službenik stečenim iskustvom, vještinama i znanjem pokazao da bi odgovorno i
  stručno obavljao poslove tog radnog mjesta. Unapređenje se u tom slučaju može izvršiti samo ako se državni službenik u organu državne
  službe nalazi na radnom mjestu stručnog savjetnika i višem radnom mjestu, te ukoliko je pozicija rukovodećeg radnog mjesta upražnjena.'
* Čl. 44 st. 4: 'Rješenje o unapređenju donosi rukovodilac organa državne službe.'

**The conditions cross.** Čl. 14 st. 3 names one post and governs whoever is to fill it, also from outside; čl. 44 st. 3 needs a civil
servant of the body on a high enough post, and covers every managing post. Neither is the special rule for the other
(`not_narrower_promotion`, `not_narrower_appointment`). The exception in čl. 44 st. 3 is made from its own st. 1 and 2 only.

**Čl. 14 is about the post, not about one instrument.** Its st. 2 (and čl. 57 st. 3, 'organa koji je izvršio imenovanje') takes for
granted that every such head was appointed by the executive authority, so it is not a rule on appointments beside which a promotion
could stand.

**The reading not taken**: 'rukovodeći' in čl. 44 st. 3 means only points 4 to 6, whose filling no article gives to another authority.
Then nothing collides (`apart_if_points_4_to_6`). The act names points 4 to 6 where it means them (čl. 32 st. 1), and does not here.
-/

namespace BihLaw.Findings.Bih1422

open BihLaw

/-- The managing posts of čl. 11 st. 1 tač. a, points 1 to 6. -/
inductive Managing where
  | specialSecretary | independentHead | headWithin | secretary | assistant | chiefInspector
  deriving DecidableEq

/-- Where the person to be placed works now. -/
inductive Present where
  /-- not a civil servant of the body -/
  | outside
  /-- a civil servant of the body below senior adviser -/
  | lower
  /-- a civil servant of the body, senior adviser or higher -/
  | adviserOrHigher
  deriving DecidableEq

/-- A managing post of a state service body and a person who might be placed on it. -/
structure Placement where
  post : Managing
  vacant : Bool
  person : Present

inductive Authority where
  | headOfBody | executive
  deriving DecidableEq

/-- How the post is filled. -/
structure Filling where
  decidedBy : Authority
  /-- after a public competition run by a special commission -/
  competition : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

/-- The head's assessment in čl. 44 st. 3. -/
def ability : OpenTerm Placement :=
  { term := "ukoliko ocijeni da je državni službenik stečenim iskustvom, vještinama i znanjem pokazao da bi odgovorno i stručno obavljao poslove tog radnog mjesta",
    source := src "čl. 44 st. 3",
    decidedBy := "the head of the state service body",
    why := "the article leaves it to the head's assessment of the civil servant's experience, skills and knowledge" }

/-- Čl. 44 st. 3, 4 (quoted above). Conditions: a vacant managing post (čl. 11 st. 1 tač. a, all six points), a civil servant of the body
who is a senior adviser or higher, and the head's assessment. Allowed: the head of the body decides, without a competition. -/
def mayPromote : Norm Placement Filling :=
  { source := src "čl. 44 st. 3"
    scope := fun p => p.vacant = true ∧ p.person = .adviserOrHigher ∧ ability.Holds p
    deontic := .permission fun _ f => f.decidedBy = .headOfBody }

/-- Čl. 14 st. 3 (quoted above). Condition: the vacant post is that of the head of an administration or administrative organisation within a
state service body. Compliant: the executive authority decides, after a public competition. -/
def appointment : Norm Placement Filling :=
  { source := src "čl. 14 st. 3"
    scope := fun p => p.vacant = true ∧ p.post = .headWithin
    deontic := .duty fun _ f => f.decidedBy = .executive ∧ f.competition = true }

/-- The post of the head of an administration within a ministry is vacant; a senior adviser of the ministry is to have it. -/
def witness : Placement := { post := .headWithin, vacant := true, person := .adviserOrHigher }

/-- Čl. 14 st. 3 also governs filling the post with someone from outside the body. -/
theorem not_narrower_appointment : ¬ MoreSpecific appointment mayPromote :=
  not_moreSpecific_of (t := ⟨.headWithin, true, .outside⟩) ⟨rfl, rfl⟩ fun h => Present.noConfusion h.2.1

/-- Čl. 44 st. 3 also governs the other managing posts, if the head finds the adviser able to be secretary of the body. -/
theorem not_narrower_promotion (h : ability.Holds ⟨.secretary, true, .adviserOrHigher⟩) : ¬ MoreSpecific mayPromote appointment :=
  not_moreSpecific_of (t := ⟨.secretary, true, .adviserOrHigher⟩) ⟨rfl, rfl, h⟩ fun h => Managing.noConfusion h.2

/-- The witness falls under both articles: a vacant managing post and a senior adviser of the ministry whom the minister finds able
(čl. 44 st. 3); the post is that of the head of an administration within the ministry (čl. 14 st. 3). The minister's promotion decision is
allowed by the one and excluded by the other. The conflict rests on the assessment, for this post and, so that čl. 44 st. 3 is not a rule
for this post alone, for one other managing post. -/
theorem conflict (h : ability.Holds witness) (hs : ability.Holds ⟨.secretary, true, .adviserOrHigher⟩) :
    GenuineConflict mayPromote appointment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.headOfBody, false⟩, rfl, fun hc => Authority.noConfusion hc.1⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl (not_narrower_promotion hs) not_narrower_appointment
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: čl. 44 st. 3 covers only points 4 to 6 of čl. 11 st. 1 tač. a. -/
def mayPromoteNarrow : Norm Placement Filling :=
  { mayPromote with
    scope := fun p => mayPromote.scope p ∧ (p.post = .secretary ∨ p.post = .assistant ∨ p.post = .chiefInspector) }

theorem apart_if_points_4_to_6 : ¬ GenuineConflict mayPromoteNarrow appointment := by
  intro ⟨p, ⟨ha, hb, _⟩, _⟩
  have h3 : p.post = .headWithin := hb.1.2
  have h := ha.1.2
  rw [h3] at h
  rcases h with h | h | h <;> exact Managing.noConfusion h

end BihLaw.Findings.Bih1422
