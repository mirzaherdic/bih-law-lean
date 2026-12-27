import BihLaw.Findings.Bih3405

/-!
# BIH-3411: warehouse keeper who removes goods from customs supervision: 1.000 to 20.000 KM (state Zakon o carinskim prekršajima čl. 15 st. 1 tač. e) vs 500 to 7.000 KM (čl. 18 st. 1 tač. a)

Formalized in MH-2418. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 15 st. 1 tač. e: 'Novčanom kaznom u iznosu od 1.000,00 KM do 20.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: … robu smještenu u carinsko skladište izuzme
  ispod carinskog nadzora (čl. 118, 119, 126. i 127. ZCPBiH)'.
* čl. 18 st. 1 tač. a: 'Novčanom kaznom u iznosu od 500,00 KM do 7.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: a) ne ispunjava obaveze držaoca carinskog
  skladišta (čl. 118. i 126. ZCPBiH)'.

Zakon o carinskoj politici u Bosni i Hercegovini ("ZCPBiH"), Službeni glasnik BiH 58/15.
* čl. 118: 'Držalac carinskog skladišta odgovoran je: a) da se roba smještena u carinskom skladištu ne izuzima ispod carinskog nadzora dok se nalazi u carinskom skladištu, b) za
  ispunjenje obaveza koje proizlaze iz skladištenja robe koja je obuhvaćena postupkom carinskog skladištenja i c) za ispunjenje posebnih uslova sadržanih u odobrenju za držanje
  carinskog skladišta.'
* čl. 119 st. 1: 'Izuzetno od člana 118. ovog zakona, u odobrenju za držanje javnog carinskog skladišta može se odrediti da je za obaveze iz člana 118. tačka a) i/ili tačka b) ovog
  zakona odgovoran isključivo korisnik carinskog skladišta.' An exception of čl. 18 st. 1 tač. a (`dutyOnUser`).

**One misdemeanour.** The keeper takes the goods out itself. Both points cite čl. 118, whose tač. a is the duty broken: one rule, one act, one offender. Otherwise `no_collision_if_two`.

**Specialis.** Čl. 15 reaches whoever removes the goods (it also cites čl. 119, the user), čl. 18 every duty of the keeper: the conditions cross. 'Obaveze držaoca' is a class and is compared
whole. Divided otherwise the answer changes, and not in one direction: removal by the keeper as a rule of its own is narrower than čl. 15 (`settled_if_duties_one_by_one`, čl. 18
prevails); čl. 15 for keepers alone is narrower than čl. 18 (`settled_if_offenders_one_by_one`, čl. 15 prevails).
-/

namespace BihLaw.Findings.Bih3411

open BihLaw BihLaw.Findings.Bih3405

/-- What someone does or omits about a customs warehouse. -/
structure Case where
  /-- The offender is a legal person or 'drugo lice'. -/
  legalOrOther : Bool
  /-- The offender keeps the warehouse (čl. 116 st. 4 ZCPBiH). -/
  keeper : Bool
  /-- The offender takes goods placed in the warehouse out of customs supervision. -/
  removes : Bool
  /-- A duty of čl. 118 tač. b or c, or a condition of čl. 126, is not met. -/
  otherDutyUnmet : Bool
  /-- The permit for a public warehouse makes the user alone answer for the duty of čl. 118 tač. a (čl. 119 st. 1). -/
  dutyOnUser : Bool
  deriving Repr

/-- Čl. 15 st. 1 tač. e (quoted above). -/
def scope15 (c : Case) : Prop := c.legalOrOther = true ∧ c.removes = true
/-- Čl. 18 st. 1 tač. a (quoted above). -/
def scope18 (c : Case) : Prop := c.legalOrOther = true ∧ c.keeper = true ∧ (c.removes = true ∨ c.otherDutyUnmet = true)

/-- Čl. 119 st. 1 ZCPBiH (quoted above): the removal is no breach of the keeper's duty. -/
def userAlone : Exception Case :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o carinskoj politici u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 58/15", article := "čl. 119 st. 1" }
    holds := fun c => c.dutyOnUser = true ∧ c.otherDutyUnmet = false }

def may15 : Norm Case FineKM := mayFine "čl. 15 st. 1 tač. e" scope15 1000 20000
def must15 : Norm Case FineKM := mustFine "čl. 15 st. 1 tač. e" scope15 1000 20000
def may18 : Norm Case FineKM := { mayFine "čl. 18 st. 1 tač. a" scope18 500 7000 with exceptions := [userAlone] }
def must18 : Norm Case FineKM := { mustFine "čl. 18 st. 1 tač. a" scope18 500 7000 with exceptions := [userAlone] }

def witness : Case := { legalOrOther := true, keeper := true, removes := true, otherDutyUnmet := false, dutyOnUser := false }

theorem not_excepted : ∀ e ∈ [userAlone], ¬ e.holds witness := by
  intro e he h
  cases List.mem_singleton.mp he
  exact Bool.noConfusion h.1

theorem collide : Collide may15 must18 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl, Or.inl rfl⟩, not_excepted⟩,
    15000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: the firm that keeps a customs warehouse, answering itself for the goods, takes stored goods out without approval. Čl. 15 allows 15.000 KM, čl. 18 no more
than 7.000 KM. -/
theorem conflict : GenuineConflict may15 must18 :=
  genuine_of_crossing (t := { witness with keeper := false }) (u := { witness with removes := false, otherDutyUnmet := true }) collide rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The other direction: čl. 18 allows 600 KM, čl. 15 no less than 1.000 KM (no mitigating circumstances supposed). -/
theorem conflict_lower : GenuineConflict may18 must15 :=
  genuine_of_crossing (s := witness) (t := { witness with removes := false, otherDutyUnmet := true }) (u := { witness with keeper := false })
    ⟨⟨⟨rfl, rfl, Or.inl rfl⟩, not_excepted⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      600, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩ rfl
    ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict may15 (underGravestRule may15 must18) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 15 st. 1 tač. e" scope15 true 1000 20000) (mustFineIfTwo "čl. 18 st. 1 tač. a" scope18 false 500 7000) c :=
  permission_if_two c

/-- Čl. 18 st. 1 tač. a for the duty of čl. 118 tač. a alone. -/
def must18Removal : Norm Case FineKM :=
  mustFine "čl. 18 st. 1 tač. a" (fun c => c.legalOrOther = true ∧ c.keeper = true ∧ c.removes = true) 500 7000

/-- Reading not taken: the keeper's duties compared one by one. Čl. 18 is then strictly narrower and prevails. -/
theorem settled_if_duties_one_by_one : Settled must18Removal may15 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2⟩, { witness with keeper := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 15 st. 1 tač. e for keepers alone. -/
def may15Keeper : Norm Case FineKM :=
  mayFine "čl. 15 st. 1 tač. e" (fun c => c.legalOrOther = true ∧ c.keeper = true ∧ c.removes = true) 1000 20000

/-- Reading not taken: the offenders of čl. 15 compared one by one. Čl. 15 is then strictly narrower and prevails. -/
theorem settled_if_offenders_one_by_one : Settled may15Keeper must18 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inl h.2.2⟩, { witness with removes := false, otherDutyUnmet := true }, ⟨rfl, rfl, Or.inr rfl⟩,
      fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3411
