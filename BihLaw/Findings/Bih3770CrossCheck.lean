import BihLaw.Defeasible

/-!
# BIH-3770, second formalization (MH-2565)

Written from the claim and the articles alone. The Constitution of Republika Srpska čl. 85 st. 1 extends the President's term in war or an immediate
danger of war until that state ends, "odnosno" until the conditions for an election exist. Izborni zakon BiH čl. 12.4 gives the President four years.

Readings:

* **"Dok takvo stanje traje, odnosno dok se ne stvore uslovi za izbor"**: the text leaves open which of the two ends the extension when they fall
  apart. Both are allowed here, and the norm governs only where both lie after the fourth year. So the collision does not depend on the choice.
* **"Traje četiri (4) godine" fixes the end of the term too.** The election law has no extension for war, and postpones an election that cannot be held
  by at most thirty days (čl. 14.2 st. 4). An inference; if the four years were only secured to the President, nothing would collide:
  `no_collision_if_only_a_minimum`.
* **Čl. 89 st. 1 of the Constitution** leaves the procedure of nomination, election and recall to a law, not the length of the term.
* A President elected at early elections has the rest of the current term (čl. 14.3 st. 4), an exception here.
* Čl. 85 st. 2 has the same rule for the Vice-President, and čl. 12.4 names the Vice-Presidents too; the claim is about the President.
-/

namespace BihLaw.Findings.Bih3770CrossCheck

/-- The term of one President of Republika Srpska. Times are in months from its beginning. -/
structure Situation where
  /-- A state of war exists at the end of the fourth year. -/
  stateOfWar : Bool
  /-- An immediate danger of war exists at the end of the fourth year. -/
  immediateDanger : Bool
  /-- When that state (or danger) ends. -/
  warEnds : Nat
  /-- When the conditions for electing a President exist. -/
  electionPossible : Nat
  /-- Elected at early elections. -/
  earlyElection : Bool
  /-- The President resigned, was recalled, or lost the office on another ground of čl. 1.10 before. -/
  endedEarly : Bool
  deriving Repr, DecidableEq

def ustavArt (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article }

def izborniArt (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- Four years. -/
def fourYears : Nat := 48

/-- Constitution čl. 87 st. 1: "Predsjedniku Republike prestaje mandat prije isteka vremena na koje je biran u slučaju ostavke ili opoziva." -/
def resignationOrRecall : Exception Situation :=
  { source := ustavArt "čl. 87 st. 1", holds := fun s => s.endedEarly = true }

/-- Election law čl. 1.10 st. 1: "Izabranom članu organa vlasti na svim nivoima prestaje mandat prije isteka vremena na koje je izabran: …". -/
def personalGrounds : Exception Situation :=
  { source := izborniArt "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

/-- Election law čl. 14.3 st. 4: "Mandat članova organa izabranih na prijevremenim izborima traje do isteka tekućeg mandata organa izabranih na
redovnim izborima." -/
def earlyElections : Exception Situation :=
  { source := izborniArt "čl. 14.3 st. 4", holds := fun s => s.earlyElection = true }

/-- Constitution čl. 85 st. 1: "U slučaju neposredne ratne opasnosti ili ratnog stanja, mandat predsjednika Republike produžava se dok takvo stanje
traje, odnosno dok se ne stvore uslovi za izbor predsjednika Republike." The conduct is the month in which the term ends. -/
def extendedInWar : Norm Situation Nat :=
  { source := ustavArt "čl. 85 st. 1"
    scope := fun s => (s.immediateDanger = true ∨ s.stateOfWar = true) ∧ fourYears < s.warEnds ∧ fourYears < s.electionPossible
    exceptions := [resignationOrRecall]
    deontic := .duty fun s c => c = s.warEnds ∨ c = s.electionPossible }

/-- Election law čl. 12.4: "Mandat predsjednika i potpredsjednika Republike Srpske traje četiri (4) godine." -/
def fourYearTerm : Norm Situation Nat :=
  { source := izborniArt "čl. 12.4"
    scope := fun _ => True
    exceptions := [personalGrounds, earlyElections]
    deontic := .duty fun _ c => c = fourYears }

/-- A state of war exists when the fourth year ends and lasts a year longer; an election is possible three months after it. The President was elected at
regular elections and neither resigned nor was recalled. -/
def witness : Situation :=
  { stateOfWar := true, immediateDanger := false, warEnds := 60, electionPossible := 63, earlyElection := false, endedEarly := false }

/-- Whichever of its two ends is taken, the extension collides with the four years wherever both norms govern. -/
theorem collide_everywhere (s : Situation) (ha : extendedInWar.applies s) (hb : fourYearTerm.applies s) : Collide extendedInWar fourYearTerm s := by
  refine ⟨ha, hb, fun c h => ?_⟩
  have h₁ : c = s.warEnds ∨ c = s.electionPossible := h.1
  have h₂ : c = 48 := h.2
  have h₃ : 48 < s.warEnds := ha.1.2.1
  have h₄ : 48 < s.electionPossible := ha.1.2.2
  omega

theorem collide : Collide extendedInWar fourYearTerm witness := by
  refine collide_everywhere _ ⟨⟨Or.inr rfl, by decide, by decide⟩, ?_⟩ ⟨trivial, ?_⟩
  · intro e he
    simp [extendedInWar] at he
    subst he
    simp [resignationOrRecall, witness]
  · intro e he
    simp [fourYearTerm] at he
    rcases he with rfl | rfl <;> simp [personalGrounds, earlyElections, witness]

/-- In `witness` the war lasts beyond the fourth year and no election is possible before it ends, so the Constitution keeps the President in office
until month 60 or 63. The election law ends the term with month 48. The norms are of two legal orders and no clause orders them. -/
theorem conflict : GenuineConflict extendedInWar fourYearTerm :=
  ⟨witness, collide,
    unsettled_of_order_ne (by simp [extendedInWar, fourYearTerm, ustavArt, izborniArt]) (fun h => h) (fun h => h)⟩

/-- Control: if the election law only secured the office for four years, the extended term would honour both. -/
theorem no_collision_if_only_a_minimum (s : Situation) :
    ¬ Collide extendedInWar { fourYearTerm with deontic := .duty fun _ c => fourYears ≤ c } s :=
  fun ⟨ha, _, h⟩ => h s.warEnds ⟨Or.inl rfl, Nat.le_of_lt ha.1.2.1⟩

end BihLaw.Findings.Bih3770CrossCheck
