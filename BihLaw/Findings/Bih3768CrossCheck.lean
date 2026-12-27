import BihLaw.Defeasible

/-!
# BIH-3768, second formalization (MH-2565)

Written from the claim and the articles alone. The Constitution of Republika Srpska čl. 83 st. 2 has the President elected "na vrijeme od četiri
godine". Izborni zakon BiH čl. 14.3 st. 4 ends the term of those elected at early elections with the current term of the organs elected at the
regular ones.

Readings:

* **The President is an elected organ in čl. 14.3.** The act has no definition of "organ". Čl. 4.9 speaks of standing "za organ" and excepts from
  that the election of the President of Republika Srpska, čl. 1.10 speaks of a member of an "organ vlasti na svim nivoima", and čl. 14.3a has early
  elections for a mayor, an office of one person. An inference; if čl. 14.3 meant assemblies only, nothing would collide:
  `no_collision_if_assemblies_only`.
* **Čl. 83 st. 2 has no exception for early elections.** Čl. 87 ends a term early only by resignation or recall of the person elected, and čl. 89
  st. 1 leaves the procedure of election to a law, not the length of the term.
* **"Na vrijeme od četiri godine" fixes the length.** If it were only the longest term allowed, nothing would collide:
  `no_collision_if_only_a_maximum`.
* Čl. 12.4 of the election law (four years) is the general rule beside čl. 14.3 st. 4, which is the special one for early elections. It agrees
  with the Constitution and takes nothing from the collision with čl. 14.3 st. 4.
-/

namespace BihLaw.Findings.Bih3768CrossCheck

/-- The election of one President of Republika Srpska and the term that follows. Times are in months. -/
structure Situation where
  /-- Elected by the citizens by direct and secret vote. -/
  electedByCitizens : Bool
  /-- Elected at early elections, called because the term of the predecessor ended (čl. 14.3 st. 1). -/
  earlyElection : Bool
  /-- Months of the current term, that of the organs elected at the regular elections, already past when the new term begins. -/
  elapsed : Nat
  /-- The person elected resigns, is recalled, or loses the office on another ground of čl. 1.10 before the term is over. -/
  endsForPersonalGround : Bool
  /-- War or an immediate danger of war at the end of the term (Constitution čl. 85). -/
  warAtEnd : Bool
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
  { source := ustavArt "čl. 87 st. 1", holds := fun s => s.endsForPersonalGround = true }

/-- Constitution čl. 85 st. 1: in war or an immediate danger of war "mandat predsjednika Republike produžava se". -/
def warExtension : Exception Situation :=
  { source := ustavArt "čl. 85 st. 1", holds := fun s => s.warAtEnd = true }

/-- Election law čl. 1.10 st. 1: "Izabranom članu organa vlasti na svim nivoima prestaje mandat prije isteka vremena na koje je izabran: …". -/
def personalGrounds : Exception Situation :=
  { source := izborniArt "čl. 1.10 st. 1", holds := fun s => s.endsForPersonalGround = true }

/-- Constitution čl. 83 st. 2: "Predsjednika i potpredsjednike Republike biraju građani neposrednim i tajnim glasanjem na vrijeme od četiri
godine." The conduct is the length of the term, in months. -/
def electedForFourYears : Norm Situation Nat :=
  { source := ustavArt "čl. 83 st. 2"
    scope := fun s => s.electedByCitizens = true
    exceptions := [resignationOrRecall, warExtension]
    deontic := .duty fun _ c => c = fourYears }

/-- Election law čl. 14.3 st. 4: "Mandat članova organa izabranih na prijevremenim izborima traje do isteka tekućeg mandata organa izabranih na
redovnim izborima." St. 1: early elections are called "Ako je neki izabrani organ raspušten, odnosno ako mu prestane mandat u skladu s ustavom i
zakonom". -/
def restOfCurrentTerm : Norm Situation Nat :=
  { source := izborniArt "čl. 14.3 st. 4"
    scope := fun s => s.earlyElection = true ∧ s.elapsed < fourYears
    exceptions := [personalGrounds]
    deontic := .duty fun s c => c = fourYears - s.elapsed }

/-- The President resigned and the successor's term begins when 36 months of the regular term are past. The successor neither resigns nor is
recalled, and there is no war. -/
def witness : Situation :=
  { electedByCitizens := true, earlyElection := true, elapsed := 36, endsForPersonalGround := false, warAtEnd := false }

theorem collide : Collide electedForFourYears restOfCurrentTerm witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp [electedForFourYears] at he
    rcases he with rfl | rfl <;> simp [resignationOrRecall, warExtension, witness]
  · intro e he
    simp [restOfCurrentTerm] at he
    subst he
    simp [personalGrounds, witness]
  · intro c h
    have h₁ : c = 48 := h.1
    have h₂ : c = 48 - 36 := h.2
    omega

/-- The successor of `witness` was elected by the citizens, so the Constitution gives four years. The election was an early one, so the election law
gives the twelve months left of the regular term. The two are norms of two legal orders and no clause orders them. -/
theorem conflict : GenuineConflict electedForFourYears restOfCurrentTerm :=
  ⟨witness, collide,
    unsettled_of_order_ne (by simp [electedForFourYears, restOfCurrentTerm, ustavArt, izborniArt]) (fun h => h) (fun h => h)⟩

/-- Any time of the regular term already past is enough. -/
theorem collide_iff_some_time_past (s : Situation) (ha : electedForFourYears.applies s) (hb : restOfCurrentTerm.applies s) :
    Collide electedForFourYears restOfCurrentTerm s ↔ 0 < s.elapsed := by
  have hlt : s.elapsed < 48 := hb.1.2
  constructor
  · intro ⟨_, _, h⟩
    refine Nat.pos_of_ne_zero fun h0 => h 48 ⟨rfl, ?_⟩
    show 48 = 48 - s.elapsed
    omega
  · intro hp
    refine ⟨ha, hb, fun c h => ?_⟩
    have h₁ : c = 48 := h.1
    have h₂ : c = 48 - s.elapsed := h.2
    omega

/-- Control: if čl. 14.3 st. 4 were about assemblies only, it would not govern a President and nothing would collide. -/
theorem no_collision_if_assemblies_only (s : Situation) :
    ¬ Collide electedForFourYears { restOfCurrentTerm with scope := fun _ => False } s :=
  fun h => h.2.1.1

/-- Control: if čl. 83 st. 2 only set the longest term, the rest of the regular term would honour both. -/
theorem no_collision_if_only_a_maximum (s : Situation) :
    ¬ Collide { electedForFourYears with deontic := .duty fun _ c => c ≤ fourYears } restOfCurrentTerm s :=
  fun ⟨_, _, h⟩ => h (fourYears - s.elapsed) ⟨Nat.sub_le _ _, rfl⟩

end BihLaw.Findings.Bih3768CrossCheck
