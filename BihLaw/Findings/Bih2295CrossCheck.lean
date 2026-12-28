import BihLaw.Defeasible

/-!
# BIH-2295, cross-check (MH-2694): early election of a municipal mayor when the end of the term becomes known late

Written from the articles, before the first module was opened.

* FBiH, Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina (Službene novine Federacije BiH 19/08) čl. 8: 'Nakon prestanka
  mandata načelnika u smislu člana 5. ovog Zakona i opoziva načelnika u smislu člana 6. ovog Zakona, prijevremeni izbori za izbor načelnika
  moraju se održati u roku od 60 dana od dana prestanka mandata ili opoziva.' Čl. 5 sends to čl. 1.10 of the election law for the grounds.
* Izborni zakon BiH čl. 14.3 st. 3: 'Od dana raspisivanja prijevremenih izbora do dana održavanja izbora ne može proći manje od 30 ni više od
  90 dana.' St. 1: if the term of an elected body ends, the Central Election Commission 'donosi odluku o raspisivanju prijevremenih izbora'.
  St. 2: the election is held 'u roku od 90 dana od dana … prestanka mandata'. Čl. 14.3a names the early election of a 'općinskog
  načelnika' among those this chapter governs.
* Izborni zakon čl. 1.10 st. 2: the term ends 'danom nastupanja nekog od razloga', and the Commission decides within 15 days 'od dana kada su
  nastupili razlozi … odnosno od saznanja o razlogu'. So the end of the term and the day the Commission learns of it can lie apart.

**Days.** All days are counted from the end of the term. The Commission can call the election only once it knows of the end, so a conduct is
given by the days from knowledge to the call and from the call to the election.

**The weak point**: FBiH čl. 9, by which 'prijevremeni izbori regulirani su Izbornim zakonom i direktno se primjenjuju na izbor načelnika'. If it
gave the time of the election to the election law, st. 2 (90 days) would apply and čl. 8 (60 days) would never decide anything. It is
therefore read as covering what čl. 8 does not itself lay down. This is an inference; `no_collision_if_reference_governs_time` is the other reading.
-/

namespace BihLaw.Findings.Bih2295CrossCheck

/-- Why the mayor's term ended early. -/
inductive Ground where
  /-- A ground of čl. 1.10 of the election law (FBiH čl. 5), other than recall. -/
  | election110
  /-- Recall by the citizens (FBiH čl. 6; election law čl. 1.10 st. 1 tač. 2). -/
  | recall
  /-- The regular end of the four years: no early election. -/
  | regular
  deriving DecidableEq

structure Case where
  /-- The office is that of a municipal mayor in the Federation (FBiH čl. 1). -/
  fbihMunicipalMayor : Bool
  ground : Ground
  /-- Days from the end of the term until the Commission learns of it. -/
  learned : Nat

/-- What the Commission does: days from its knowledge to the call, and from the call to the day of the election. -/
structure Conduct where
  delay : Nat
  campaign : Nat

/-- The day of the election, counted from the end of the term. -/
def electionDay (s : Case) (c : Conduct) : Nat := s.learned + c.delay + c.campaign

/-- FBiH čl. 8. Conditions: a municipal mayor in the Federation (čl. 1), whose term ended under čl. 5 or by recall under čl. 6. Content: the
election is held within 60 days of the end of the term. -/
def withinSixty : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 19/08", article := "čl. 8" }
    enacted := 20080417
    scope := fun s => s.fbihMunicipalMayor = true ∧ s.ground ≠ .regular
    deontic := .duty fun s c => electionDay s c ≤ 60 }

/-- Election law čl. 14.3 st. 2 and 3. Condition: the term of an elected body ended early (any level: čl. 1.1, 14.3 st. 1, 14.3a). Content: 30 to
90 days from the call to the election, and the election within 90 days of the end of the term. -/
def calledThirtyBefore : Norm Case Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
        article := "čl. 14.3 st. 3 (with st. 2 and čl. 1.10 st. 2)" }
    scope := fun s => s.ground ≠ .regular
    deontic := .duty fun s c => 30 ≤ c.campaign ∧ c.campaign ≤ 90 ∧ electionDay s c ≤ 90 }

theorem unsettled : ¬ Settled withinSixty calledThirtyBefore ∧ ¬ Settled calledThirtyBefore withinSixty :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A municipal mayor in the Federation is finally sentenced to eight months of prison: the term ends that day (čl. 1.10 st. 1 tač. 4, st. 2). The
Commission learns of the judgment 45 days later. An election on day 60 could still be held, but only 15 days after the call. -/
def witness : Case := ⟨true, .election110, 45⟩

/-- Wherever both govern, they collide exactly when the Commission learns of the end after more than 30 days. -/
theorem collide_iff (s : Case) (hm : s.fbihMunicipalMayor = true) (hg : s.ground ≠ .regular) :
    Collide withinSixty calledThirtyBefore s ↔ 30 < s.learned := by
  constructor
  · intro hc
    refine Nat.lt_of_not_le fun hle => hc.2.2 ⟨0, 30⟩ ⟨?_, ?_, ?_, ?_⟩
    · show s.learned + 0 + 30 ≤ 60; omega
    · show 30 ≤ 30; omega
    · show 30 ≤ 90; omega
    · show s.learned + 0 + 30 ≤ 90; omega
  · intro hl
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hg⟩, Norm.applies_of_no_exceptions rfl hg, ?_⟩
    intro c ⟨h1, h2⟩
    have h1 : s.learned + c.delay + c.campaign ≤ 60 := h1
    have h2 : 30 ≤ c.campaign := h2.1
    omega

/-- **BIH-2295.** The Commission learns of the end of the mayor's term on day 45. Under čl. 8 the election must be held by day 60; called on day 45
at the earliest, it may not be held before day 75 under čl. 14.3 st. 3. -/
theorem conflict : GenuineConflict withinSixty calledThirtyBefore :=
  ⟨witness, (collide_iff witness rfl (by decide)).2 (by decide), unsettled⟩

/-- Control: the election law asks nothing impossible of the Commission in the witness (called at once, held on day 75). -/
theorem state_law_can_be_met : ∃ c, 30 ≤ c.campaign ∧ c.campaign ≤ 90 ∧ electionDay witness c ≤ 90 :=
  ⟨⟨0, 30⟩, by decide⟩

/-- Control: nor does čl. 8 alone (called at once, held on day 60). -/
theorem federal_law_can_be_met : ∃ c, electionDay witness c ≤ 60 := ⟨⟨0, 15⟩, by decide⟩

/-- Reading not taken: čl. 9 leaves the time of early elections to the election law. Čl. 8 then never governs. -/
def withinSixtyIfReference : Norm Case Conduct :=
  { withinSixty with
    exceptions := [{ source := { withinSixty.source with article := "čl. 9" }, holds := fun s => s.ground ≠ .regular }] }

theorem no_collision_if_reference_governs_time (s : Case) : ¬ Collide withinSixtyIfReference calledThirtyBefore s :=
  fun hc => hc.1.2 _ (List.Mem.head _) hc.1.1.2

/-- That reading empties čl. 8: it governs no case at all. -/
theorem reference_empties_article_8 (s : Case) : ¬ withinSixtyIfReference.applies s :=
  fun h => h.2 _ (List.Mem.head _) h.1.2

end BihLaw.Findings.Bih2295CrossCheck
