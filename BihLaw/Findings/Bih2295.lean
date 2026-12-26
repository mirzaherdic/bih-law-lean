import BihLaw.Defeasible

/-!
# BIH-2295: early election of a municipal mayor when the Central Election Commission learns late of the end of the term: within 60 days of the end (FBiH law 19/08 čl. 8) vs at least 30 days after the call (Izborni zakon BiH čl. 14.3 st. 3)

Formalized in MH-1740.

**What 19/08 čl. 9 and Izborni zakon čl. 13.7 st. 3 do to čl. 8** (decided first, as the issue asks): neither makes it give way.
* Čl. 9: 'ponovni, odgođeni i prijevremeni izbori regulirani su Izbornim zakonom i direktno se primjenjuju na izbor načelnika'. It says which law
  governs early elections besides this one; it does not say that čl. 8 applies only where the Izborni zakon provides nothing else. That law
  has its own period for every early election (čl. 14.3 st. 2, 90 days), so a čl. 8 that gave way to it would never apply, though the same
  act says that the elections 'moraju se održati u roku od 60 dana'. What čl. 9 does is bring čl. 14.3 to the mayor's election, st. 3 included.
* Čl. 13.7 st. 3: after the end of the term or the recall the mayor is elected 'u skladu s ovim Zakonom, entitetskim zakonom, statutom
  općine odnosno grada'. The election must agree with both laws; neither is named as the one that yields.
* The reading not taken, čl. 9 as a clause by which čl. 8 yields: the state law then prevails and the pair is settled
  (`settled_if_article_9_yields`). It is the finding's main doubt.

Modelling choices.
* Situation: an elected organ whose term has ended early, whether it is a mayor of a municipality in the Federation, and the day on which the
  Commission learned of it, counted from the end of the term. Conduct: the day of the call and the polling day, counted the same way.
* The term ends on the day of the ground, not of the Commission's decision (Izborni zakon čl. 1.10 st. 2, first sentence). The same paragraph
  counts the Commission's 15 days 'odnosno od saznanja o razlogu', so the law itself reckons with late knowledge.
* The Commission cannot call an election before it knows that the term has ended: it first finds that it has (čl. 1.10 st. 2, 14.3 st. 1).
* Čl. 14.3 speaks of an 'izabrani organ' whose term ends; čl. 14.3a names the early election of a mayor among those of this chapter.
* The 60 and the 90 days alone do not collide: an election by day 60 keeps both (`no_collision_if_known_in_time`; BIH-1700).
* A state and an entity law: neither the later nor the special one prevails. `enacted` of the consolidated state text is left out.
-/

namespace BihLaw.Findings.Bih2295

open BihLaw

/-- An elected organ and the end of its term. -/
structure Case where
  /-- the organ is the mayor of a municipality in the Federation -/
  mayor : Bool
  /-- the term ended before its time: a ground of the Izborni zakon čl. 1.10 or the recall (19/08 čl. 5, 6) -/
  endedEarly : Bool
  /-- the day on which the Commission learned of it, in days after the end of the term -/
  learned : Nat
  deriving Repr

/-- What the Commission does, in days after the end of the term. -/
structure Election where
  /-- the day on which the early election is called ('dan raspisivanja') -/
  called : Nat
  /-- the day on which it is held -/
  held : Nat
  deriving Repr

/-- 19/08 čl. 8: "Nakon prestanka mandata načelnika u smislu člana 5. ovog Zakona i opoziva načelnika u smislu člana 6. ovog Zakona, prijevremeni
izbori za izbor načelnika moraju se održati u roku od 60 dana od dana prestanka mandata ili opoziva." Conditions: a municipal mayor (čl. 1) whose
term ended under čl. 5 or 6. In force on 17. 4. 2008 (čl. 13). -/
def mayorsLaw : Norm Case Election :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 19/08", article := "čl. 8" }
    enacted := 20080417
    scope := fun c => c.mayor = true ∧ c.endedEarly = true
    deontic := .duty fun _ e => e.held ≤ 60 }

/-- Izborni zakon čl. 14.3 st. 3: "Od dana raspisivanja prijevremenih izbora do dana održavanja izbora ne može proći manje od 30 ni više od 90
dana." Condition (st. 1): "Ako je neki izabrani organ raspušten, odnosno ako mu prestane mandat u skladu s ustavom i zakonom, Centralna izborna
komisija BiH donosi odluku o raspisivanju prijevremenih izbora". The call follows the knowledge that the term has ended (čl. 1.10 st. 2). With st. 2:
"Prijevremeni izbori bit će održani u roku od 90 dana od dana … prestanka mandata". -/
def stateLaw : Norm Case Election :=
  { source := { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
                article := "čl. 14.3 st. 3" }
    scope := fun c => c.endedEarly = true
    deontic := .duty fun c e => c.learned ≤ e.called ∧ e.called + 30 ≤ e.held ∧ e.held ≤ e.called + 90 ∧ e.held ≤ 90 }

/-- For a mayor the two collide wherever the Commission learns of the end of the term after more than 30 days. -/
theorem collide {c : Case} (hm : c.mayor = true) (he : c.endedEarly = true) (hl : 30 < c.learned) : Collide mayorsLaw stateLaw c := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, he⟩, Norm.applies_of_no_exceptions rfl he, ?_⟩
  intro e h
  have h₁ : e.held ≤ 60 := h.1
  have h₂ : c.learned ≤ e.called := h.2.1
  have h₃ : e.called + 30 ≤ e.held := h.2.2.1
  omega

/-- The Commission learns of the end of the term on day 40. -/
def witness : Case := { mayor := true, endedEarly := true, learned := 40 }

/-- Each law alone can be kept in the witness: the state law by a call on day 40 and an election on day 70, the FBiH law by an election on day 60. -/
theorem each_alone_possible :
    (∃ e : Election, witness.learned ≤ e.called ∧ e.called + 30 ≤ e.held ∧ e.held ≤ e.called + 90 ∧ e.held ≤ 90) ∧
      ∃ e : Election, witness.learned ≤ e.called ∧ e.held ≤ 60 :=
  ⟨⟨⟨40, 70⟩, by decide⟩, ⟨⟨40, 60⟩, by decide⟩⟩

/-- The witness in words: a mayor's term ends on the day a judgment becomes final; the Commission learns of the judgment 40 days later. The FBiH
law wants the election by day 60. A call on day 40 at the earliest allows no polling day before day 70 under the state law. -/
theorem conflict : GenuineConflict mayorsLaw stateLaw :=
  ⟨witness, collide rfl rfl (by decide), unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: when the Commission knows by day 30, one election keeps both laws, so the 60 and the 90 days do not collide as such. -/
theorem no_collision_if_known_in_time {c : Case} (hl : c.learned ≤ 30) : ¬ Collide mayorsLaw stateLaw c :=
  fun hc => hc.2.2 ⟨30, 60⟩ ⟨Nat.le_refl 60, hl, by decide, by decide, by decide⟩

/-- The reading not taken: čl. 9 makes čl. 8 give way to the Izborni zakon. -/
def mayorsLawYielding : Norm Case Election :=
  { mayorsLaw with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" }

/-- On that reading the state law prevails by an express clause and there is no defect. -/
theorem settled_if_article_9_yields : Settled stateLaw mayorsLawYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2295
