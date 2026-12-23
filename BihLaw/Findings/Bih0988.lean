import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0988: A child over 15 without finished primary school in primary education for adults in Zeničko-dobojski kanton: costs not covered from public funds may be met by the participant (Zakon o obrazovanju odraslih čl. 44 st. 1 tač. a, čl. 46) vs free primary education for every child under 18 (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5–6)

Formalized in MH-906. Adult education law: 5/14 with 13/18 applied (of the articles used, 13/18 adds only čl. 24 st. 6 and
čl. 44 st. 3, on other matters).

Framework law čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci.'
st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života.' čl. 20 st. 3: adult education is
regulated by the entities and cantons 'u skladu s principima i standardima definiranim ovim zakonom'.

Adult education law čl. 2 tač. a, čl. 23 st. 2: a person over 15 without finished primary school and without the status of
pupil may be a participant. čl. 44 st. 1 tač. a: the canton's budget must hold funds for 'troškove izvođenja programa osnovnog
obrazovanja odraslih za osobe koje imaju neprekidno mjesto prebivališta na području Zeničko-dobojskog kantona najmanje 12
mjeseci prije raspisivanja javnog poziva'. čl. 46: 'Troškovi obrazovanja odraslih koji nisu pokriveni iz javnih sredstava
mogu biti finansirani iz sredstava polaznika programa obrazovanja, …'. čl. 24 st. 4 tač. f: the competition states 'visinu
školarine po jednom polazniku, ukoliko obrazovanje nije finansirano ili sufinansirano iz budžeta, javnih prihoda i dr.'
čl. 50 st. 1 tač. c fines charging only for costs that public funds cover.

**The reading the result rests on.** The canton's later Zakon o osnovnoj školi (3/18) čl. 5 st. 1–2 repeats the framework:
'Osnovno obrazovanje je obavezno i besplatno za svu djecu', a child being anyone under 18. If that reaches the adult
programme, the canton's own later law takes children out of čl. 46 and there is no collision (`no_collision_primaryLaw`).
But čl. 19 st. 13 of the same law says 'Vlada Kantona osigurava uslove za osnovno obrazovanje odraslih u skladu sa Zakonom o
obrazovanju odraslih', which leaves the adult programme, and who pays for it, to the adult education law; čl. 53 st. 6–7 also
sends ninth-graders to finish under that law. The theorem `conflict` is proved on this second reading
(`Reading.leftToAdultLaw`). The text does not settle which is right.

Other modelling choices.
* Situation: a person in a programme of primary education for adults (or not: `adultPrimary`). Conduct: what the person pays
  for it, in fening.
* The framework's second sentence of st. 5 speaks of all children and of primary education as such, not only of regular
  school; so it covers a child who acquires it in the adult programme.
* Čl. 46 is a permission ('mogu biti finansirani'). It opens only for costs public funds do not cover. Čl. 44 obliges the canton
  to cover residents of 12 months; for others cover is possible (čl. 45 tač. c, čl. 48) but not owed: `otherPublicFunds`.
  With such cover there is no collision (`no_collision_covered`).
* That a regular primary school might take the child free of charge does not make the adult programme free.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0988

/-- How the canton's Zakon o osnovnoj školi (3/18) bears on a child in the adult programme. -/
inductive Reading where
  /-- čl. 19 st. 13: the adult programme is left to the adult education law. -/
  | leftToAdultLaw
  /-- čl. 5 st. 1–2: primary education is free for every child, also in the adult programme. -/
  | freeForEveryChild
  deriving DecidableEq

/-- A person in education in Zeničko-dobojski kanton. -/
structure Participant where
  /-- In a programme of primary education for adults ('program osnovnog obrazovanja odraslih'). -/
  adultPrimary : Bool
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  pupilOrStudent : Bool
  /-- Months of uninterrupted 'prebivalište' in the canton before the public call. -/
  residenceMonths : Nat
  /-- Public funds other than those čl. 44 st. 1 tač. a obliges the canton to hold cover the costs. -/
  otherPublicFunds : Bool
  /-- The costs of the person's place in the programme, in fening. -/
  cost : Nat

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }

def aduSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Zeničko-dobojskog kantona 5/14, 13/18", article := "čl. 46" }

def primaryLawSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article := "čl. 5 st. 1" }

/-- Framework čl. 16 st. 5–6 (quoted above). Conditions: primary education; under 18. Compliant: nothing is paid. -/
def frameworkFree : Norm Participant Nat :=
  { source := frameworkSource
    scope := fun p => p.adultPrimary = true ∧ p.ageMonths < 216
    deontic := .duty fun _ paid => paid = 0 }

/-- Zakon o osnovnoj školi čl. 5 st. 1–2, on the reading that it reaches the adult programme. -/
def primaryLawFree (r : Reading) : Exception Participant :=
  { source := primaryLawSource
    holds := fun p => r = .freeForEveryChild ∧ p.ageMonths < 216 }

/-- Adult education law čl. 46 with čl. 44 st. 1 tač. a and čl. 23 st. 2 (quoted above).

Conditions: a participant (over 15, primary school not finished, not a pupil or student) in the primary programme; costs not
covered from public funds: fewer than 12 months of residence and no other public funds. Allowed: that the participant pays
up to the costs. -/
def participantPays (r : Reading) : Norm Participant Nat :=
  { source := aduSource
    scope := fun p => p.adultPrimary = true ∧ 180 < p.ageMonths ∧ p.finishedPrimary = false ∧
      p.pupilOrStudent = false ∧ p.residenceMonths < 12 ∧ p.otherPublicFunds = false
    exceptions := [primaryLawFree r]
    deontic := .permission fun p paid => paid ≤ p.cost }

/-- Every such participant under 18 whose place costs anything. -/
theorem collide_of (p : Participant) (hs : (participantPays .leftToAdultLaw).scope p) (ha : p.ageMonths < 216)
    (hc : 0 < p.cost) : Collide frameworkFree (participantPays .leftToAdultLaw) p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hs.1, ha⟩, ⟨hs, ?_⟩, p.cost, Nat.le_refl _, ?_⟩
  · intro e he
    simp only [participantPays, List.mem_singleton] at he
    subst he
    intro h
    exact absurd h.1 (by decide)
  · intro h
    have h' : p.cost = 0 := h
    omega

/-- Witness: a person of 16 who left school in the seventh grade moves from Tuzla to Zenica in June and enrols in September
in primary education for adults. No public funds cover the place, which costs 500 KM (an assumed figure; any does). -/
def witness : Participant :=
  { adultPrimary := true, ageMonths := 195, finishedPrimary := false, pupilOrStudent := false, residenceMonths := 3,
    otherPublicFunds := false, cost := 50000 }

/-- The cantonal law lets the child be charged; the framework law makes the child's primary education free. Different legal
orders and no deferring clause: genuine, on the reading that the adult programme is left to the adult education law. -/
theorem conflict : GenuineConflict frameworkFree (participantPays .leftToAdultLaw) :=
  ⟨witness, collide_of witness ⟨rfl, by decide, rfl, rfl, by decide, rfl⟩ (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading: the canton's own later law makes the programme free for children, and nothing collides. -/
theorem no_collision_primaryLaw (p : Participant) :
    ¬ Collide frameworkFree (participantPays .freeForEveryChild) p := by
  intro h
  exact not_collide_of_defeated_right
    ⟨primaryLawFree .freeForEveryChild, List.mem_singleton.mpr rfl, rfl, h.1.1.2⟩ h

/-- Control: a resident of 12 months, whom čl. 44 st. 1 tač. a obliges the canton to fund. -/
theorem no_collision_resident (r : Reading) (p : Participant) (h : 12 ≤ p.residenceMonths) :
    ¬ Collide frameworkFree (participantPays r) p := by
  intro ⟨_, ⟨⟨_, _, _, _, h', _⟩, _⟩, _⟩
  omega

/-- Control: other public funds cover the costs. -/
theorem no_collision_covered (r : Reading) (p : Participant) (h : p.otherPublicFunds = true) :
    ¬ Collide frameworkFree (participantPays r) p := by
  intro ⟨_, ⟨⟨_, _, _, _, _, h'⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: from 18 on the framework law promises nothing. -/
theorem no_collision_of_age (r : Reading) (p : Participant) (h : 216 ≤ p.ageMonths) :
    ¬ Collide frameworkFree (participantPays r) p := by
  intro ⟨⟨⟨_, h'⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih0988
