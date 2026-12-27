import BihLaw.Defeasible

/-!
# BIH-3769, second formalization (MH-2565)

Written from the claim and the articles alone. The Constitution of Republika Srpska čl. 72 st. 3 extends the term of the National Assembly while a
state of war and an immediate danger of war last. Izborni zakon BiH čl. 11.1 st. 4 and čl. 1.3a st. 2 give its deputies four years from the
publication of the results.

Readings:

* **The term of the Assembly is the term of its deputies.** They are elected together for four years (čl. 72 st. 1) and an extended Assembly has no
  members but them.
* **"Ratnog stanja i neposredne ratne opasnosti"**: either is enough, as čl. 85 st. 1 says of the President ("ili"). An inference. The result does
  not depend on it: in `witness` both exist, and `conflict_if_both_needed` proves the narrower reading.
* **"Traje četiri godine" fixes the end of the term too.** The election law has no extension for war, and its own answer to an election that cannot be
  held is a postponement of at most thirty days (čl. 14.2 st. 4). An inference; if the four years were only secured to the deputy, nothing would
  collide: `no_collision_if_only_a_minimum`.
* **Čl. 71 st. 4 of the Constitution** leaves "izbor i prestanak mandata narodnih poslanika" to a law. It is read as the grounds on which one deputy's
  term ends, since čl. 72 itself settles the length and the extension. If it made čl. 72 st. 3 give way to the election law, the pair would be
  settled: `settled_if_term_left_to_law`.
* A deputy elected at early elections has the rest of the current term (čl. 14.3 st. 4), an exception here.
-/

namespace BihLaw.Findings.Bih3769CrossCheck

/-- The term of one deputy of the National Assembly. Times are in months from the publication of the results. -/
structure Situation where
  /-- A state of war exists at the end of the fourth year. -/
  stateOfWar : Bool
  /-- An immediate danger of war exists at the end of the fourth year. -/
  immediateDanger : Bool
  /-- When that state (or danger) ends. -/
  warEnds : Nat
  /-- Elected at regular elections, not early ones. -/
  regularElection : Bool
  /-- The Assembly shortened its term or was dissolved before the fourth year ended. -/
  assemblyEndedEarly : Bool
  /-- The deputy resigned or lost the seat on another ground of čl. 1.10. -/
  personalGround : Bool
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

/-- Constitution čl. 72 st. 2 and 7: the Assembly may shorten its term, and the President may dissolve it. -/
def shortenedOrDissolved : Exception Situation :=
  { source := ustavArt "čl. 72 st. 2 i 7", holds := fun s => s.assemblyEndedEarly = true }

/-- Constitution čl. 71 st. 4: "Izbor i prestanak mandata narodnih poslanika … uređuju se zakonom": one deputy's seat may end before. -/
def seatEnded : Exception Situation :=
  { source := ustavArt "čl. 71 st. 4", holds := fun s => s.personalGround = true }

/-- Election law čl. 1.10 st. 1: "Izabranom članu organa vlasti na svim nivoima prestaje mandat prije isteka vremena na koje je izabran: …". -/
def personalGrounds : Exception Situation :=
  { source := izborniArt "čl. 1.10 st. 1", holds := fun s => s.personalGround = true }

/-- Election law čl. 14.3 st. 1: the elected organ "raspušten, odnosno ako mu prestane mandat u skladu s ustavom i zakonom". -/
def organEnded : Exception Situation :=
  { source := izborniArt "čl. 14.3 st. 1", holds := fun s => s.assemblyEndedEarly = true }

/-- Constitution čl. 72 st. 3: "Za vrijeme ratnog stanja i neposredne ratne opasnosti mandat Narodne skupštine se produžava dok to stanje traje."
There is something to extend only where the state lasts beyond the four years of st. 1. The conduct is the month in which the term ends. -/
def extendedInWar : Norm Situation Nat :=
  { source := ustavArt "čl. 72 st. 3"
    scope := fun s => (s.stateOfWar = true ∨ s.immediateDanger = true) ∧ fourYears < s.warEnds
    exceptions := [shortenedOrDissolved, seatEnded]
    deontic := .duty fun s c => c = s.warEnds }

/-- Election law čl. 11.1 st. 4: "Mandat poslanika Narodne skupštine Republike Srpske traje četiri (4) godine." Čl. 1.3a st. 2: "Mandat članova
predstavničkih tijela izabranih na redovnim izborima traje četiri godine i teče od dana objavljivanja rezultata izbora u Službenom glasniku BiH." -/
def fourYearTerm : Norm Situation Nat :=
  { source := izborniArt "čl. 11.1 st. 4"
    scope := fun s => s.regularElection = true
    exceptions := [personalGrounds, organEnded]
    deontic := .duty fun _ c => c = fourYears }

/-- A state of war and an immediate danger of war exist when the fourth year ends and last a year longer. The deputy was elected at regular
elections, holds the seat, and the Assembly was not dissolved. -/
def witness : Situation :=
  { stateOfWar := true, immediateDanger := true, warEnds := 60, regularElection := true, assemblyEndedEarly := false, personalGround := false }

theorem fourYearTerm_applies : fourYearTerm.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [fourYearTerm] at he
  rcases he with rfl | rfl <;> simp [personalGrounds, organEnded, witness]

theorem not_excepted : ∀ e ∈ extendedInWar.exceptions, ¬ e.holds witness := by
  intro e he
  simp [extendedInWar] at he
  rcases he with rfl | rfl <;> simp [shortenedOrDissolved, seatEnded, witness]

theorem clash : Deontic.Clash extendedInWar.deontic fourYearTerm.deontic witness := by
  intro c h
  have h₁ : c = 60 := h.1
  have h₂ : c = 48 := h.2
  omega

/-- In `witness` the war lasts beyond the fourth year, so the Constitution keeps the Assembly and its deputies in office until month 60. The deputy was
elected at regular elections, so the election law ends the term with month 48. The norms are of two legal orders and no clause orders them. -/
theorem conflict : GenuineConflict extendedInWar fourYearTerm :=
  ⟨witness, ⟨⟨⟨Or.inl rfl, by decide⟩, not_excepted⟩, fourYearTerm_applies, clash⟩,
    unsettled_of_order_ne (by simp [extendedInWar, fourYearTerm, ustavArt, izborniArt]) (fun h => h) (fun h => h)⟩

/-- The same if čl. 72 st. 3 needs a state of war and an immediate danger of war together. -/
theorem conflict_if_both_needed :
    GenuineConflict { extendedInWar with scope := fun s => (s.stateOfWar = true ∧ s.immediateDanger = true) ∧ fourYears < s.warEnds }
      fourYearTerm :=
  ⟨witness, ⟨⟨⟨⟨rfl, rfl⟩, by decide⟩, not_excepted⟩, fourYearTerm_applies, clash⟩,
    unsettled_of_order_ne (by simp [extendedInWar, fourYearTerm, ustavArt, izborniArt]) (fun h => h) (fun h => h)⟩

/-- Control: if the election law only secured the seat for four years, the extended term would honour both. -/
theorem no_collision_if_only_a_minimum (s : Situation) :
    ¬ Collide extendedInWar { fourYearTerm with deontic := .duty fun _ c => fourYears ≤ c } s :=
  fun ⟨ha, _, h⟩ => h s.warEnds ⟨rfl, Nat.le_of_lt ha.1.2⟩

/-- Control: if čl. 71 st. 4 made the extension give way to the election law, that law's four years would prevail. -/
theorem settled_if_term_left_to_law :
    Settled fourYearTerm { extendedInWar with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β <;> simp [PrevailsBy, SameOrder, StateConstitutionOver, extendedInWar, fourYearTerm, ustavArt, izborniArt] at hp

end BihLaw.Findings.Bih3769CrossCheck
