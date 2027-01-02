import BihLaw.Defeasible

/-!
# BIH-2800, cross-check (MH-3533)

Second formalization, made from the claim and the articles alone.

Tuzlanski kanton: a person stays in a park closed by an order against an infectious disease. One item of the public order
law fines the breach of an order that bars a place with 150 to 1.500 KM, a later item the breach of an order on measures
against infectious diseases with 100 to 500 KM. The ranges overlap; what collides is the choice each gives.
-/

namespace BihLaw.Findings.Bih2800CrossCheck

open BihLaw

/-- In what capacity the person breaks the order. Legal persons, responsible persons and whoever keeps a shop have fines
of their own for epidemic orders (čl. 8a). -/
inductive Capacity where
  | privatePerson
  | business
  deriving DecidableEq, Repr

/-- One natural person and one order in force in the canton, under the law in force since its last amendment. -/
structure Case where
  capacity : Capacity
  /-- The order comes from the authority competent for it, in the exercise of public powers. -/
  competentAuthority : Bool
  /-- It is a 'naredba' (a 'rješenje' only if false): the item on places names both, the item on epidemics the first. -/
  isNaredba : Bool
  /-- It bars access to, or staying in, a given place. -/
  barsPlace : Bool
  /-- It lays down measures to protect the population from infectious diseases. -/
  epidemicMeasures : Bool
  /-- The person does not act as the order says. -/
  disobeys : Bool
  /-- Another limb of item 5: hinders or belittles the authorities, or ignores an official's lawful request. -/
  otherLimb : Bool
  /-- Zakon o prekršajima čl. 19: no graver consequences, and mitigating circumstances. -/
  mitigation : Bool
  /-- Zakon o prekršajima čl. 27: grounds for a reprimand. -/
  reprimandGrounds : Bool

/-- What the court does with the person found liable (Zakon o prekršajima čl. 21 st. 1): a fine in KM, a conditional
sentence with the fine it determines (čl. 25 st. 1), or a reprimand (čl. 27). -/
inductive Sanction where
  | fine (km : Nat)
  | conditional (km : Nat)
  | reprimand

/-- The sanction keeps to a fine of `lo` to `hi` KM, read with čl. 19 (below the range only in mitigation, and never below
the 30 KM of čl. 22 st. 4) and čl. 27. -/
def Within (lo hi : Nat) (c : Case) : Sanction → Prop
  | .fine n | .conditional n => (lo ≤ n ∧ n ≤ hi) ∨ (c.mitigation = true ∧ 30 ≤ n ∧ n < lo)
  | .reprimand => c.reprimandGrounds = true

def placeSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21",
    article := "čl. 3 st. 1 tač. 5; čl. 7 st. 1 tač. 3" }

def epidemicSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21",
    article := "čl. 3 st. 1 tač. 34; čl. 7 st. 1 tač. 4" }

/-- Čl. 3 st. 1 tač. 5: "ko ne postupi po naredbi ili rješenju organa vlasti kojim se zabranjuje pristup ili zadržavanje na
određenom mjestu ili ometa ili omalovažava organe vlasti, … ili ko ne postupi na licu mjesta po određenom
zakonitom zahtjevu njihovog službenog lica"; čl. 7 st. 1 tač. 3:
"za prekršaj iz člana 3. stav 1. od tačke 2. do 19., … ovog zakona, novčanom kaznom od 150,00 do 1.500,00 KM". -/
def PlaceScope (c : Case) : Prop :=
  (c.competentAuthority = true ∧ c.barsPlace = true ∧ c.disobeys = true) ∨ c.otherLimb = true

/-- Čl. 3 st. 1 tač. 34: "ko ne postupi po naredbi nadležnog organa kojom se propisuju mjere za zaštitu stanovništva od zaraznih bolesti";
čl. 7 st. 1 tač. 4: "za prekršaj iz članka 3. stavak 1. točka 34., novčanom kaznom od 100,00 do 500,00 KM".
The order is a 'naredba', and the fine is that of a private person. -/
def EpidemicScope (c : Case) : Prop :=
  c.capacity = .privatePerson ∧ c.competentAuthority = true ∧ c.isNaredba = true ∧ c.epidemicMeasures = true ∧
    c.disobeys = true

/-- The fine for the order on a place, as the limit it puts on the court. -/
def place : Norm Case Sanction where
  source := placeSource
  scope := PlaceScope
  deontic := .duty (Within 150 1500)

/-- The fine for the epidemic order, as a limit. -/
def epidemic : Norm Case Sanction where
  source := epidemicSource
  scope := EpidemicScope
  deontic := .duty (Within 100 500)

/-- The same rules as the choice each gives the court: any amount within the range may be set. -/
def placeChoice : Norm Case Sanction :=
  { place with deontic := .permission (Within 150 1500) }

def epidemicChoice : Norm Case Sanction :=
  { epidemic with deontic := .permission (Within 100 500) }

/-- A private person stays in a park that the competent authority has closed by an order laying down measures against an
infectious disease. No mitigating circumstances, no grounds for a reprimand. -/
def witness : Case :=
  { capacity := .privatePerson, competentAuthority := true, isNaredba := true, barsPlace := true,
    epidemicMeasures := true, disobeys := true, otherLimb := false, mitigation := false, reprimandGrounds := false }

/-- The same order breached by not wearing a mask: no place is barred. -/
def maskOnly : Case := { witness with barsPlace := false }

/-- A place closed for another reason (a danger of collapse). -/
def otherClosure : Case := { witness with epidemicMeasures := false }

theorem place_applies : place.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [place, PlaceScope, witness])

theorem epidemic_applies : epidemic.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [epidemic, EpidemicScope, witness])

theorem not_narrower_epidemic : ¬ ∀ c, EpidemicScope c → PlaceScope c :=
  fun h => by simpa [PlaceScope, EpidemicScope, maskOnly, witness] using h maskOnly

theorem not_narrower_place : ¬ ∀ c, PlaceScope c → EpidemicScope c :=
  fun h => by simpa [PlaceScope, EpidemicScope, otherClosure, witness] using h otherClosure

/-- **The conflict.** The witness breaks one order by one act and falls under both items. The item on barred places lets the
court set 1.000 KM; the epidemic item forbids anything over 500 KM.
The items stand in one act, their conditions cross (a mask not worn; a place closed for another reason), and no clause
says which prevails. -/
theorem conflict : GenuineConflict placeChoice epidemic := by
  refine ⟨witness, ⟨place_applies, epidemic_applies, .fine 1000, Or.inl (by decide), ?_⟩,
    unsettled_within_act_of_incomparable rfl (fun h => not_narrower_place h.1) (fun h => not_narrower_epidemic h.1)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  simp [Within, witness]

/-- The other end: the epidemic item lets the court set 100 KM, which the item on barred places forbids. -/
theorem conflict_other_end : GenuineConflict epidemicChoice place := by
  refine ⟨witness, ⟨epidemic_applies, place_applies, .fine 100, Or.inl (by decide), ?_⟩,
    unsettled_within_act_of_incomparable rfl (fun h => not_narrower_epidemic h.1) (fun h => not_narrower_place h.1)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  simp [Within, witness]

/-! ## Controls -/

/-- Read as two duties only, the ranges never clash: 150 KM meets both. What collides is the choice. -/
theorem no_duty_clash (c : Case) : ¬ Deontic.Clash place.deontic epidemic.deontic c :=
  fun h => h (.fine 150) ⟨Or.inl (by decide), Or.inl (by decide)⟩

/-- The epidemic item with only its closures of places taken out of the class of measures. -/
def epidemicClosures : Norm Case Sanction :=
  { epidemicChoice with scope := fun c => EpidemicScope c ∧ c.barsPlace = true }

/-- If the closures were compared alone, the epidemic item would be the narrower one and prevail. Not adopted: 'mjere za
zaštitu stanovništva od zaraznih bolesti' names a class of measures without listing closures, so it is compared whole.
An inference. -/
theorem settled_if_closures_apart : Settled epidemicClosures place := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, otherClosure, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro c h
    exact Or.inl ⟨h.1.2.1, h.2, h.1.2.2.2.2⟩
  · simp [place, PlaceScope, otherClosure, witness]
  · simp [epidemicClosures, EpidemicScope, otherClosure, witness]

/-- If there were two misdemeanours, each fine would keep to its own range (Zakon o prekršajima čl. 24 st. 1) and nothing
would collide. Not adopted: one order is broken by one act, and both items punish exactly the breach of that order. An
inference. -/
theorem no_collision_if_two (c : Case) :
    ∃ forPlace forEpidemic : Sanction, Within 150 1500 c forPlace ∧ Within 100 500 c forEpidemic :=
  ⟨.fine 150, .fine 100, Or.inl (by decide), Or.inl (by decide)⟩

end BihLaw.Findings.Bih2800CrossCheck
