import BihLaw.Defeasible

/-!
# BIH-4372, second formalization (MH-3964)

Written from the claim and the articles alone.

The social protection law of Srednjobosanski kanton gives the surviving wife of a civilian victim of war the family benefit
(porodična invalidnina) from 55 and the surviving husband from 65. The state law forbids different treatment because of sex in
social protection. The situation holds the facts a widow and a widower share; the conduct is what the centre for social work
decides on each claim.

The federal law on civilian victims of war (60/23, čl. 34 tač. a) gives a benefit of the same name to a widow from 50 and a widower
from 60. Čl. 122 st. 1 of the cantonal law refuses its right to whoever "zadovoljava kriterije za ostvarenje prava prema nekim drugim
propisima". Read by its words this takes the cantonal benefit from the widow of 55 too, in every case the federal law covers. So the
conflict is proved for a death the cantonal law covers and the federal one does not: a civilian killed in a terrorist attack after
the war (cantonal čl. 103 st. 1 tač. 4, without a period; federal čl. 8: 30. 4. 1991 to 14. 2. 1996, later only left-over war material).
-/

namespace BihLaw.Findings.Bih4372CrossCheck

inductive Sex where
  | widow
  | widower
  deriving Repr, DecidableEq

/-- Two surviving spouses, a widow and a widower, whose facts are the same. -/
structure Situation where
  /-- The other spouse is a civilian victim of war by čl. 103 st. 3: "poginulo, umrlo ili nestalo pod okolnostima iz stava 1.". -/
  killedVictim : Bool
  /-- The death is one of the federal law 60/23 as well (its čl. 8, 10 st. 1 tač. c). -/
  federalVictim : Bool
  /-- "bračni drug" (čl. 6 st. 2) with citizenship and residence by čl. 106. -/
  spouse : Bool
  /-- A conviction (čl. 8, 126, 127), a new marriage or abandoned children (čl. 128). -/
  excluded : Bool
  /-- The same right under a law other than 60/23 (čl. 122 st. 1), e.g. as the family of a soldier. -/
  rightElsewhere : Bool
  /-- Completed years of life. -/
  age : Nat
  /-- "nesposobni za privređivanje". -/
  incapable : Bool
  /-- A child of čl. 112 st. 1 tač. 2 has the benefit, so the spouse shares it (čl. 112 st. 3). -/
  childEntitled : Bool
  deriving Repr, DecidableEq

/-- What the centre decides on the claim of each: `true` grants the cantonal benefit. -/
structure Conduct where
  grants : Sex → Bool

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
    article := "čl. 112 st. 1 tač. 1" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. c" }

/-- Čl. 112 st. 1 tač. 1: "udovica kad navrši 55 godina života ili udovac kad navrši 65 godina života". -/
def ageLimit : Sex → Nat
  | .widow => 55
  | .widower => 65

/-- Federal law 60/23 čl. 34 tač. a: "udovica - kad navrši 50 godina života ili udovac - kad navrši 60 godina života". -/
def federalAgeLimit : Sex → Nat
  | .widow => 50
  | .widower => 60

/-- Who has the benefit under the federal law (čl. 34 tač. a, c). -/
def FederalRight (s : Situation) (x : Sex) : Prop :=
  s.federalVictim = true ∧ (federalAgeLimit x ≤ s.age ∨ s.incapable = true ∨ s.childEntitled = true)

/-- Čl. 112: the age; "a i prije navršenih 55 godina, odnosno 65 godina života ako su nesposobni za privređivanje"; with a child who has
it, "bez obzira na uvjete iz stava 1. tačke 1." (st. 3). St. 4 is on the spouse of a disabled victim, not of one killed. -/
def Ground (s : Situation) (x : Sex) : Prop :=
  ageLimit x ≤ s.age ∨ s.incapable = true ∨ s.childEntitled = true

/-- A ground, nothing that excludes the right, and no such right under other rules (čl. 122 st. 1, by its words). -/
def Entitled (s : Situation) (x : Sex) : Prop :=
  s.excluded = false ∧ s.rightElsewhere = false ∧ ¬ FederalRight s x ∧ Ground s x

/-- Čl. 112 st. 1: "Pravo na porodičnu invalidninu imaju članovi uže porodice civilne žrtve rata, i to: …". Čl. 184 fines the director
of a centre that withholds a right (al. 4) or lets a person use one "kojem ne pripada pravo na osnovu ovoga zakona" (al. 5), and čl. 137
has what was paid without a right returned. So the centre grants the claim exactly where the conditions hold. No clause gives way to
another law. -/
def canton : Norm Situation Conduct :=
  { source := cantonSource
    scope := fun s => s.killedVictim = true ∧ s.spouse = true
    deontic := .duty fun s c => ∀ x, c.grants x = true ↔ Entitled s x }

/-- Čl. 5, first sentence: "ako su zasnovane na objektivnoj i razumnoj opravdanosti". -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether the reasons for two ages are objective and reasonable is a judgment on the aims of the law and on facts outside it" }

/-- Čl. 5, second sentence, on the measures of tač. a to h: "kada se njima ostvaruje legitiman cilj i ako postoji razuman odnos
proporcionalnosti". Tač. a ("privremenih posebnih mjera", among others for "žene" and "civilne žrtve rata") could cover the lower age
of widows; whether it does is part of the term. Tač. d is on retirement and tač. g on rights from family relations. -/
def specialMeasure : OpenTerm Situation :=
  { term := "ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti"
    source := { banSource with article := "čl. 5 tač. a" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether an age limit without an end date is a listed measure, serves a legitimate aim and is in proportion to it is a judgment" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s ∨ specialMeasure.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … na osnovu …
spola"; čl. 3 st. 1: "u sličnim situacijama", here the same facts; čl. 2 st. 2: "sve javne organe … socijalne zaštite"; čl. 6: public
bodies "na nivou države, entiteta, kantona", tač. c: "socijalne naknade". The clause of čl. 24 st. 1 ("u postupcima po ovom zakonu") is
left out; between two legal orders `overrides` would have no effect. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun _ c => c.grants .widower = c.grants .widow }

/-- Both are 58, able to work, without children who have the benefit; their spouses were civilians killed in a terrorist attack in the
Canton after the war. -/
def witness : Situation :=
  { killedVictim := true, federalVictim := false, spouse := true, excluded := false, rightElsewhere := false, age := 58
    incapable := false, childEntitled := false }

/-- Where the two norms clash. -/
def Gap (s : Situation) : Prop :=
  s.excluded = false ∧ s.rightElsewhere = false ∧ s.federalVictim = false ∧ 55 ≤ s.age ∧ s.age < 65 ∧
    s.incapable = false ∧ s.childEntitled = false

theorem widow_entitled {s : Situation} (h : Gap s) : Entitled s .widow :=
  ⟨h.1, h.2.1, (fun f => by have := f.1; rw [h.2.2.1] at this; cases this), Or.inl h.2.2.2.1⟩

theorem widower_not_entitled {s : Situation} (h : Gap s) : ¬ Entitled s .widower := by
  obtain ⟨_, _, _, _, h65, hi, hc⟩ := h
  intro ⟨_, _, _, hg⟩
  rcases hg with hg | hg | hg
  · exact absurd hg (Nat.not_le_of_lt h65)
  · rw [hi] at hg; cases hg
  · rw [hc] at hg; cases hg

/-- The collision in every situation of the gap, if a court finds neither ground of čl. 5. -/
theorem genuine_in_gap (s : Situation) (hv : s.killedVictim = true) (hs : s.spouse = true) (hg : Gap s)
    (hj : ¬ justified.Holds s) (hm : ¬ specialMeasure.Holds s) : GenuineConflictAt canton ban s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hv, hs⟩, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.canton "Srednjobosanski" ≠ .state by decide) id id⟩
  · intro e he
    cases he with
    | head => exact fun h => h.elim hj hm
    | tail _ h' => cases h'
  · intro c hc
    have hw : c.grants .widow = true := (hc.1 .widow).2 (widow_entitled hg)
    have he : c.grants .widower = c.grants .widow := hc.2
    exact widower_not_entitled hg ((hc.1 .widower).1 (he.trans hw))

/-- **BIH-4372**, if a court finds that čl. 5 does not justify the difference. A widow and a widower, both 58 and able to work, claim the
benefit after a civilian spouse was killed in a terrorist attack after the war. The cantonal law gives it to her and refuses it to him;
the state law wants one answer for both. -/
theorem conflict (hj : ¬ justified.Holds witness) (hm : ¬ specialMeasure.Holds witness) : GenuineConflict canton ban :=
  ⟨witness, genuine_in_gap witness rfl rfl ⟨rfl, rfl, rfl, by decide, by decide, rfl, rfl⟩ hj hm⟩

/-- Control: if a court finds either ground of čl. 5, nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s ∨ specialMeasure.Holds s) :
    ¬ GenuineConflictAt canton ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- Where the cantonal law treats both alike nothing collides. -/
theorem no_collision_of_same_right (s : Situation) (h : Entitled s .widow ↔ Entitled s .widower) :
    ¬ GenuineConflictAt canton ban s := by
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

/-- Control: for a victim the federal law covers, čl. 122 st. 1 read by its words leaves neither spouse a cantonal benefit, since each
ground of the canton is one of the federal law at a lower age. So nothing collides there. -/
theorem no_collision_for_federal_victim (s : Situation) (h : s.federalVictim = true) :
    ¬ GenuineConflictAt canton ban s := by
  have key : ∀ x, ¬ Entitled s x := by
    intro x e
    apply e.2.2.1
    refine ⟨h, ?_⟩
    rcases e.2.2.2 with ha | hi | hc
    · refine Or.inl (Nat.le_trans ?_ ha)
      cases x <;> decide
    · exact Or.inr (Or.inl hi)
    · exact Or.inr (Or.inr hc)
  exact no_collision_of_same_right s ⟨fun e => absurd e (key _), fun e => absurd e (key _)⟩

/-- Control: if the cantonal law only gave rights and did not order a refusal, granting both would honour both laws. -/
theorem no_collision_if_only_a_right (s : Situation) :
    ∃ c : Conduct, (∀ x, Entitled s x → c.grants x = true) ∧ c.grants .widower = c.grants .widow :=
  ⟨⟨fun _ => true⟩, fun _ _ => rfl, rfl⟩

end BihLaw.Findings.Bih4372CrossCheck
