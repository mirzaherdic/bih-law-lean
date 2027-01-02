import BihLaw.Defeasible

/-!
# BIH-4381: who is a 'dobrovoljac', Srednjobosanski kanton

Srednjobosanski kanton, Zakon o dopunskim pravima branilaca (7/16, 6/26):

* čl. 2 st. 3: 'Dobrovoljac i organizator otpora, u smislu ovoga zakona, jeste pripadnik vojne jedinice koji je učestvovao u pripremi za odbranu i u odbrani Bosne i
  Hercegovine u periodu do 19. juna 1992. godine te drugo lice koje nije bilo vojni obveznik u vrijeme dobrovoljnog stupanja u oružane snage i koje je ostalo
  neprekidno u jedinici do kraja Odbrambeno-oslobodilačkog rata ili ga je ranije demobilizirao nadležni vojni organ.'
* čl. 2 st. 6: 'Pojmovi i definicije iz ovoga člana koriste se i primjenjuju prilikom regulisanja prava i pogodnosti u svim oblastima te na svim nivoima vlasti, koje se
  tiču branilaca i članova njihovih porodica.'
* čl. 57: the municipalities lay down by their own rules the rights of the persons of čl. 1, 2 and 3.

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26):

* čl. 2 st. 2: 'Dobrovoljcem, u smislu ovog zakona, smatra se pripadnik vojnih jedinica koji je učestvovao u pripremi za odbranu i u odbrani Bosne i Hercegovine u periodu od
  18.09.1991. do 09.04.1992. godine, kao i drugo lice koje nije bilo vojni obveznik …' and stayed to the end of the war or was demobilised earlier.
* čl. 2 st. 5: 'Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u svim oblastima i nivoima vlasti koje se tiču branilaca i
  članova njihovih porodica.'

**Conduct.** Whether the regulation, where it says 'dobrovoljac', covers the man. Each law orders that its own definition be used for that.

**'U smislu ovoga zakona'** could confine each definition to its own law; then nothing collides (`no_collision_if_confined`). St. 6 and st. 5 say the opposite in so
many words: all fields and all levels of government.

**Priority.** Two legal orders and no clause by which either yields. Federal čl. 30 lets the cantons give further rights; it says nothing on the terms.
-/

namespace BihLaw.Findings.Bih4381

open BihLaw

/-- A day as `YYYYMMDD`. -/
abbrev Day := Nat

/-- A man and his service. -/
structure Man where
  /-- Member of a military unit who took part in the preparation for the defence and in the defence. -/
  tookPart : Bool
  /-- First and last day of that. -/
  first : Day
  last : Day
  /-- Liable for military service when he joined. -/
  liable : Bool
  /-- Stayed to the end of the war without a break, or was demobilised earlier by the military body. -/
  stayedOrDemobilised : Bool

/-- The act that uses the word. -/
inductive Act where
  | cantonalLaw
  | federalLaw
  | other
  deriving DecidableEq

/-- A rule on a right or benefit, applied to a man. -/
structure Case where
  man : Man
  act : Act
  /-- It regulates a right or benefit that concerns veterans or their families. -/
  regulatesVeteransRight : Bool
  /-- It uses the word 'dobrovoljac'. -/
  usesTerm : Bool
  /-- It is made by the canton or one of its municipalities. -/
  inCanton : Bool

/-- The second kind, the same in both laws: not liable for service, and stayed or was demobilised. -/
def NotLiable (m : Man) : Prop := m.liable = false ∧ m.stayedOrDemobilised = true

/-- Čl. 2 st. 3 of the cantonal law. -/
def CantonalVolunteer (m : Man) : Prop := (m.tookPart = true ∧ m.first ≤ 19920619) ∨ NotLiable m

/-- Čl. 2 st. 2 of the federal law. -/
def FederalVolunteer (m : Man) : Prop := (m.tookPart = true ∧ m.first ≤ 19920409 ∧ 19910918 ≤ m.last) ∨ NotLiable m

def cantonal : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o dopunskim pravima branilaca"
    gazette := "Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26", article := "čl. 2 st. 3, 6" }

def federal : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 2 st. 2, 5" }

/-- Čl. 2 st. 6 with st. 3 of the cantonal law. Conditions: a rule on a right of veterans that uses the word, made where the cantonal law reaches. The word covers exactly
the men of st. 3. -/
def cantonalDefinition : Norm Case Bool :=
  { source := cantonal
    scope := fun s => s.regulatesVeteransRight = true ∧ s.usesTerm = true ∧ s.inCanton = true
    deontic := .duty fun s covered => covered = true ↔ CantonalVolunteer s.man }

/-- Čl. 2 st. 5 with st. 2 of the federal law. The same conditions at every level of government. The word covers exactly the men of st. 2. -/
def federalDefinition : Norm Case Bool :=
  { source := federal
    scope := fun s => s.regulatesVeteransRight = true ∧ s.usesTerm = true
    deontic := .duty fun s covered => covered = true ↔ FederalVolunteer s.man }

/-- A man liable for military service who joined a unit on 1 May 1992 and stayed to the end of the war. The second kind of both laws does not reach him, since he was
liable; no ground of exclusion (čl. 36 of the federal law: leaving the unit at will) touches him. -/
def man : Man :=
  { tookPart := true, first := 19920501, last := 19951223, liable := true, stayedOrDemobilised := true }

/-- Witness: a municipality in the canton lays down a single cash benefit for volunteers (čl. 57 a) of the cantonal law), and the man asks for it. -/
def witness : Case := { man := man, act := .other, regulatesVeteransRight := true, usesTerm := true, inCanton := true }

theorem cantonal_yes : CantonalVolunteer man := Or.inl ⟨rfl, by decide⟩

theorem federal_no : ¬ FederalVolunteer man := by
  intro h
  rcases h with ⟨_, h, _⟩ | ⟨h, _⟩
  · exact absurd h (by decide)
  · exact Bool.noConfusion h

/-- The municipality must count the man as a volunteer by the cantonal law and must not by the federal one. -/
theorem conflict : GenuineConflict cantonalDefinition federalDefinition :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => federal_no (h.2.1 (h.1.2 cantonal_yes))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The cantonal law's own rules, which give rights to the persons of its čl. 2 (čl. 20, 45, 49), meet the same clash. -/
theorem collide_in_cantonal_law : Collide cantonalDefinition federalDefinition { witness with act := .cantonalLaw } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => federal_no (h.2.1 (h.1.2 cantonal_yes))⟩

/-! ## Controls -/

/-- Where both definitions give the same answer nothing collides. -/
theorem no_collision_if_same (s : Case) (h : CantonalVolunteer s.man ↔ FederalVolunteer s.man) :
    ¬ Collide cantonalDefinition federalDefinition s := by
  intro hc
  by_cases hv : CantonalVolunteer s.man
  · exact hc.2.2 true ⟨⟨fun _ => hv, fun _ => rfl⟩, ⟨fun _ => h.1 hv, fun _ => rfl⟩⟩
  · exact hc.2.2 false ⟨⟨fun h' => Bool.noConfusion h', fun h' => absurd h' hv⟩,
      ⟨fun h' => Bool.noConfusion h', fun h' => absurd (h.2 h') hv⟩⟩

/-- A rule that does not use the word may cover whom it likes. -/
theorem no_collision_without_term (s : Case) (h : s.usesTerm = false) : ¬ Collide cantonalDefinition federalDefinition s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

/-- The reading not taken: each definition only for its own law. -/
def confinedCantonal : Norm Case Bool :=
  { cantonalDefinition with scope := fun s => cantonalDefinition.scope s ∧ s.act = .cantonalLaw }

def confinedFederal : Norm Case Bool :=
  { federalDefinition with scope := fun s => federalDefinition.scope s ∧ s.act = .federalLaw }

theorem no_collision_if_confined (s : Case) : ¬ Collide confinedCantonal confinedFederal s :=
  fun hc => Act.noConfusion (hc.1.1.2.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih4381
