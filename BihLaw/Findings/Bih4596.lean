import BihLaw.Defeasible

/-!
# BIH-4596: the closing of a plant with dangerous substances, not reported: the responsible person is fined 5.000 to 15.000 KM (čl. 141 st. 5) or 1.000 to 1.500 KM (čl. 142 st. 3)

FBiH Zakon o zaštiti okoliša (15/21).

* Čl. 141 st. 5: 'Posebno će se za prekršaj kazniti odgovorno lice kaznom od 5.000,00 KM do 15.000,00 KM ukoliko ne obavijesti Federalno ministarstvo o prestanku rada
  postrojenja (član 95.).' The duty to report that a plant stops is in čl. 96 st. 1, not 95: 'Kada pogon i postrojenje koje posjeduje okolinsku dozvolu prestane sa radom,
  operater je dužan da o tome obavijesti nadležno ministarstvo u pisanoj formi.' The number is read as a slip for 96, since the item names the duty in words.
* Čl. 142 st. 3: 'Za prekršaje iz stava (1) ovoga člana kaznit će se i odgovorno lice u pravnom licu novčanom kaznom od 1.000,00 KM do 1.500,00 KM.' St. 1 tač. b: who 'ne
  postupi u skladu sa odredbom člana 104. stav (3)'. Čl. 104 st. 3: 'U slučaju … trajnog zatvaranja postrojenja, operater obavještava Federalno ministarstvo o promjeni stanja.'

**One misdemeanour.** Both duties arise when the plant stops, for the same operator, towards the same ministry, about the same fact: one rule stated twice
(`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges for one act'). That differs from the notice of a planned change beside that of the changed state (BIH-2734).
An inference; as two misdemeanours each range would bound its own fine (`no_collision_if_two`).

**'Trajnog zatvaranja'** is read as a case of its own in the list of čl. 104 st. 3. The sentence can also be read as 'promjene … koja bi mogla znatno uticati na opasnost od …
trajnog zatvaranja'; then a closing that has happened is no case of it (`apart_if_only_danger_of_closing`).

**The conditions cross.** Čl. 96 needs a permit and covers every stop; čl. 104 st. 3 needs dangerous substances above the quantities and a permanent closing, and covers
stores ('skladišta', čl. 104 st. 1) and plants without a permit. If čl. 141 st. 5 is taken on its words alone, without the permit of čl. 96, čl. 142 is the narrower rule and the
lighter range applies (`settled_if_permit_not_needed`).
-/

namespace BihLaw.Findings.Bih4596

/-- A plant of a legal person, for which the Federal Ministry is competent, that has stopped working. -/
structure Stop where
  /-- It has an environmental permit (čl. 96 st. 1). -/
  permit : Bool
  /-- Dangerous substances above the quantities of the bylaw (čl. 102 st. 1, čl. 104 st. 1). -/
  overThreshold : Bool
  /-- It is closed for good (čl. 104 st. 3). -/
  permanent : Bool
  /-- The Federal Ministry was told. -/
  reported : Bool
  /-- The court mitigates the fine (Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti okoliša", gazette := "Službene novine Federacije BiH 15/21", article }

/-- A fine within a range, or a mitigated one from 50 KM, the least for a responsible person (Zakon o prekršajima čl. 19, čl. 22 st. 4). -/
def Within (lo hi : Nat) (s : Stop) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigated = true ∧ 50 ≤ c)) ∧ c ≤ hi

/-- Čl. 141 st. 5 with čl. 96 st. 1: a plant with a permit has stopped and the ministry was not told. The fine of the responsible person, in KM. -/
def stopFine : Norm Stop Nat :=
  { source := src "čl. 141 st. 5, čl. 96 st. 1", scope := fun s => s.permit = true ∧ s.reported = false
    deontic := .duty fun s c => Within 5000 15000 s c }

/-- Čl. 142 st. 3 with st. 1 tač. b and čl. 104 st. 3: a plant or store above the quantities is closed for good and the ministry was not told. -/
def closingFine : Norm Stop Nat :=
  { source := src "čl. 142 st. 3, st. 1 tač. b, čl. 104 st. 3"
    scope := fun s => s.overThreshold = true ∧ s.permanent = true ∧ s.reported = false
    deontic := .duty fun s c => Within 1000 1500 s c }

def witness : Stop := { permit := true, overThreshold := true, permanent := true, reported := false, mitigated := false }

theorem collide : Collide stopFine closingFine witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun c ⟨h1, h2⟩ => by
    rcases h1.1 with h | h
    · exact absurd (Nat.le_trans h h2.2) (by decide)
    · exact Bool.noConfusion h.1⟩

/-- The witness in words: a chemical plant with a federal permit and dangerous substances above the quantities is closed for good, and nobody tells the Federal Ministry.
Its responsible person is fined at least 5.000 KM by čl. 141 st. 5 and at most 1.500 KM by čl. 142 st. 3. A plant without such substances falls under the first
only, a closed store without a permit under the second only. -/
theorem conflict : GenuineConflict stopFine closingFine :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with overThreshold := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := { witness with permit := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 141 st. 5 on its words alone, for every plant that stopped. -/
def stopFineAnyPlant : Norm Stop Nat := { stopFine with scope := fun s => s.reported = false }

theorem settled_if_permit_not_needed : Settled closingFine stopFineAnyPlant :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, { witness with overThreshold := false }, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 104 st. 3 if it spoke only of a change that may lead to a closing: no case of a plant already closed. -/
def dangerOnly : Norm Stop Nat := { closingFine with scope := fun s => closingFine.scope s ∧ s.permanent = false }

theorem apart_if_only_danger_of_closing (s : Stop) : ¬ Collide stopFine dangerOnly s :=
  fun h => Bool.noConfusion (h.2.1.1.1.2.1.symm.trans h.2.1.1.2)

/-- Two misdemeanours, a fine for each (Zakon o prekršajima čl. 24 st. 1). -/
def stopFineOwn : Norm Stop (Nat × Nat) := { source := stopFine.source, scope := stopFine.scope, deontic := .duty fun s f => Within 5000 15000 s f.1 }

def closingFineOwn : Norm Stop (Nat × Nat) :=
  { source := closingFine.source, scope := closingFine.scope, deontic := .duty fun s f => Within 1000 1500 s f.2 }

theorem no_collision_if_two (s : Stop) : ¬ Collide stopFineOwn closingFineOwn s :=
  fun h => h.2.2 (5000, 1000) ⟨⟨Or.inl (by decide), by decide⟩, Or.inl (by decide), by decide⟩

end BihLaw.Findings.Bih4596
