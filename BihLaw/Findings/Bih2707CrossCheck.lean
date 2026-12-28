import BihLaw.Defeasible

/-!
# BIH-2707, second formalization (MH-2757)

Written from the claim and the articles alone.

The FBiH veterans' law gives the widow of a killed veteran the family benefit (porodična invalidnina) from 45 and the widower
from 60. The state law forbids different treatment because of sex in social protection. The situation holds the facts that a
widow and a widower share; the conduct is what the municipal service decides on each of them. So a decision that takes the
benefit from both is among the conducts too: it breaches the veterans' law, which gives it to the widow.
-/

namespace BihLaw.Findings.Bih2707CrossCheck

inductive Sex where
  | widow
  | widower
  deriving Repr, DecidableEq

/-- Two surviving spouses, a widow and a widower, who claim the benefit (čl. 32 st. 1) and whose facts are the same. -/
structure Situation where
  /-- The other spouse was a "branilac" (čl. 2) who was killed, died or went missing as čl. 4 st. 1 says. -/
  fallenVeteran : Bool
  /-- "bračni drug" (čl. 17 tač. 1). The unmarried partner of tač. 7 is left out. -/
  spouse : Bool
  /-- A ground of čl. 36 (desertion, a self-inflicted wound, a conviction) excludes the family. -/
  excluded : Bool
  /-- A new marriage or cohabitation, or neglect of parental duties (čl. 37 st. 1 tač. 4, 5). -/
  ended : Bool
  /-- Completed years of life. -/
  age : Nat
  /-- "nadležna ljekarska komisija proglasi trajno nesposobnim za privređivanje". -/
  incapable : Bool
  /-- The spouse has or had children by the veteran. -/
  hadChildren : Bool
  /-- At least one of the children has the benefit now (čl. 20 st. 1 tač. 2). -/
  childEntitled : Bool
  /-- The children had the right and lost it. -/
  childrenRightEnded : Bool
  deriving Repr, DecidableEq

/-- What the service decides on the claim of each: `true` grants the benefit. -/
structure Conduct where
  grants : Sex → Bool

def veteransSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26"
    article := "čl. 20 st. 1 tač. 1" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. c" }

/-- Čl. 20 st. 1 tač. 1: "udovica kada navrši 45 godina života ili udovac kada navrši 60 godina života". -/
def ageLimit : Sex → Nat
  | .widow => 45
  | .widower => 60

/-- Every way in which the law gives a surviving spouse the benefit:
* čl. 20 st. 1 tač. 1: the age, "kao i prije navršenih 45 odnosno 60 godina života, ako ih nadležna ljekarska komisija
  proglasi trajno nesposobnim za privređivanje, ili ako je djeci prestalo pravo prema ovom Zakonu";
* čl. 20 st. 2: with a child who has it, "kao sauživalac … bez obzira na uvjete iz stava 1. tačka 1.";
* čl. 21 st. 3: "bez obzira na godine života, ako ne ostvaruje druge prihode, čija su djeca prestala biti korisnici", a case
  of children whose right ended;
* čl. 21 st. 7: "mlađi od 45 godina i sposobni za privređivanje a nemaju djece" (43 % or, with income, 20 % of the base). -/
def Ground (s : Situation) (x : Sex) : Prop :=
  ageLimit x ≤ s.age ∨ s.incapable = true ∨ s.childrenRightEnded = true ∨ s.childEntitled = true ∨
    (s.age < 45 ∧ s.incapable = false ∧ s.hadChildren = false)

/-- A ground, and nothing that excludes or ends the right (čl. 36 st. 1, čl. 37 st. 1 tač. 4, 5). -/
def Entitled (s : Situation) (x : Sex) : Prop :=
  s.excluded = false ∧ s.ended = false ∧ Ground s x

/-- Čl. 20 st. 1: "imaju pravo na porodičnu invalidninu pod sljedećim uvjetima"; čl. 34 st. 1: rights "mogu se koristiti dok
postoje uvjeti", st. 3: otherwise the first-instance body ends them. So the service grants the claim exactly where the
conditions hold; no article lets it grant the benefit as a favour. No clause makes room for another law. -/
def veterans : Norm Situation Conduct :=
  { source := veteransSource
    enacted := 20040620
    scope := fun s => s.fallenVeteran = true ∧ s.spouse = true
    deontic := .duty fun s c => ∀ x, c.grants x = true ↔ Entitled s x }

/-- Čl. 5, first sentence: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje
ili različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti." -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether the reasons for two ages are objective and reasonable is a judgment on the aims of the law and on facts outside it" }

/-- Čl. 5, second sentence, on the measures of tač. a to h: "kada se njima ostvaruje legitiman cilj i ako postoji razuman
odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati". Tač. a ("privremenih posebnih
mjera", among others for "žene") is the one that could cover the lower age of widows; whether it does is part of the term.
Tač. d is on the age for retirement and tač. g on rights from family relations; this benefit is neither a pension nor a
right one relative has against another. -/
def specialMeasure : OpenTerm Situation :=
  { term := "ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti"
    source := { banSource with article := "čl. 5 tač. a" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether an age limit without an end date is a temporary special measure, serves a legitimate aim and is in proportion to it is a judgment" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s ∨ specialMeasure.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … na osnovu …
spola"; čl. 3 st. 1: a less favourable position than another person's "u sličnim situacijama", here the same facts; čl. 2 st. 2:
the ban binds "sve javne organe … u svim oblastima, a naročito: … socijalne zaštite"; čl. 6: "postupanje svih javnih tijela na
nivou države, entiteta, kantona … općinskih institucija", tač. c: "socijalne zaštite, uključujući … socijalne naknade". It
binds the service in every situation of the type. The priority clause of čl. 24 st. 1 holds "u postupcima po ovom zakonu"
and is left out; between two legal orders `overrides` would have no effect. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun _ c => c.grants .widower = c.grants .widow }

/-- Both are 50, able to work, without children and not married again; their spouses were killed as veterans. -/
def witness : Situation :=
  { fallenVeteran := true, spouse := true, excluded := false, ended := false, age := 50, incapable := false
    hadChildren := false, childEntitled := false, childrenRightEnded := false }

/-- Where the two norms clash: the ages from 45 to 59, with no other ground and nothing that excludes the right. -/
def Gap (s : Situation) : Prop :=
  s.excluded = false ∧ s.ended = false ∧ 45 ≤ s.age ∧ s.age < 60 ∧ s.incapable = false ∧
    s.childrenRightEnded = false ∧ s.childEntitled = false

theorem widow_entitled {s : Situation} (h : Gap s) : Entitled s .widow :=
  ⟨h.1, h.2.1, Or.inl h.2.2.1⟩

theorem widower_not_entitled {s : Situation} (h : Gap s) : ¬ Entitled s .widower := by
  obtain ⟨_, _, h45, h60, hi, hr, hc⟩ := h
  intro ⟨_, _, hg⟩
  rcases hg with hg | hg | hg | hg | hg
  · exact absurd hg (Nat.not_le_of_lt h60)
  · rw [hi] at hg; cases hg
  · rw [hr] at hg; cases hg
  · rw [hc] at hg; cases hg
  · exact absurd hg.1 (Nat.not_lt_of_le h45)

/-- The collision in every situation of the gap, if a court finds neither ground of čl. 5. -/
theorem genuine_in_gap (s : Situation) (hv : s.fallenVeteran = true) (hs : s.spouse = true) (hg : Gap s)
    (hj : ¬ justified.Holds s) (hm : ¬ specialMeasure.Holds s) : GenuineConflictAt veterans ban s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hv, hs⟩, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.fbih ≠ .state by decide) id id⟩
  · intro e he
    cases he with
    | head => exact fun h => h.elim hj hm
    | tail _ h' => cases h'
  · intro c hc
    have hw : c.grants .widow = true := (hc.1 .widow).2 (widow_entitled hg)
    have he : c.grants .widower = c.grants .widow := hc.2
    exact widower_not_entitled hg ((hc.1 .widower).1 (he.trans hw))

/-- **BIH-2707**, if a court finds that čl. 5 does not justify the difference. A widow and a widower, both 50, without children
and able to work, claim the benefit. The veterans' law gives it to her and refuses it to him; the state law wants one answer
for both. -/
theorem conflict (hj : ¬ justified.Holds witness) (hm : ¬ specialMeasure.Holds witness) :
    GenuineConflict veterans ban :=
  ⟨witness, genuine_in_gap witness rfl rfl ⟨rfl, rfl, by decide, by decide, rfl, rfl, rfl⟩ hj hm⟩

/-- Control: if a court finds either ground of čl. 5, nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s ∨ specialMeasure.Holds s) :
    ¬ GenuineConflictAt veterans ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- Control: where the law treats both alike (from 60, under 45, or on a ground without regard to sex) nothing collides. -/
theorem no_collision_of_same_right (s : Situation) (h : Entitled s .widow ↔ Entitled s .widower) :
    ¬ GenuineConflictAt veterans ban s := by
  intro hg
  by_cases hw : Entitled s .widow
  · refine hg.1.2.2 ⟨fun _ => true⟩ ⟨?_, rfl⟩
    intro x
    cases x with
    | widow => exact ⟨fun _ => hw, fun _ => rfl⟩
    | widower => exact ⟨fun _ => h.1 hw, fun _ => rfl⟩
  · refine hg.1.2.2 ⟨fun _ => false⟩ ⟨?_, rfl⟩
    intro x
    cases x with
    | widow => exact ⟨fun h' => (by cases h'), fun h' => absurd h' hw⟩
    | widower => exact ⟨fun h' => (by cases h'), fun h' => absurd (h.2 h') hw⟩

/-- From 60 both have the right by age. -/
theorem same_right_from_60 (s : Situation) (h : 60 ≤ s.age) : Entitled s .widow ↔ Entitled s .widower :=
  ⟨fun e => ⟨e.1, e.2.1, Or.inl h⟩, fun e => ⟨e.1, e.2.1, Or.inl (Nat.le_trans (by decide) h)⟩⟩

/-- Under 45 čl. 21 st. 7 and the other grounds do not look at sex. A childless widower therefore has the benefit at 44, loses
it at 45 and has it again at 60 (`childless_widower_loses_at_45`). -/
theorem same_right_under_45 (s : Situation) (h : s.age < 45) : Entitled s .widow ↔ Entitled s .widower := by
  have key : ∀ x, ¬ ageLimit x ≤ s.age := by
    intro x hx
    cases x with
    | widow => exact absurd hx (Nat.not_le_of_lt h)
    | widower => exact absurd hx (Nat.not_le_of_lt (Nat.lt_trans h (by decide)))
  exact ⟨fun e => ⟨e.1, e.2.1, Or.inr (e.2.2.resolve_left (key _))⟩,
    fun e => ⟨e.1, e.2.1, Or.inr (e.2.2.resolve_left (key _))⟩⟩

theorem childless_widower_loses_at_45 :
    Entitled { witness with age := 44 } .widower ∧ ¬ Entitled { witness with age := 45 } .widower ∧
      Entitled { witness with age := 60 } .widower :=
  ⟨⟨rfl, rfl, Or.inr (Or.inr (Or.inr (Or.inr ⟨by decide, rfl, rfl⟩)))⟩,
    widower_not_entitled ⟨rfl, rfl, by decide, by decide, rfl, rfl, rfl⟩,
    ⟨rfl, rfl, Or.inl (by decide)⟩⟩

end BihLaw.Findings.Bih2707CrossCheck
