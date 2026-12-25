import BihLaw.Defeasible

/-!
# BIH-2289: who elects the judges of the Council for the Protection of Vital Interests: the two Houses (FBiH law on proceedings before the Constitutional Court čl. 42 st. 2) vs the Constitutional Court (Ustav Federacije čl. IV.A.17b st. 3, Amendment CXVII)

Formalized in MH-1736. "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03; čl. 42 is that of 37/03, in force
1. 8. 2003, the day after publication). "Amendments": Odluka kojom se donose amandmani na Ustav Federacije (79/22, 80/22), in force 5. 10. 2022.

* ZPUS čl. 42 st. 2: 'Вијеће се састоји од седам чланова, два из сваког конститутивног народа и један члан из реда осталих. Судије бира
  Представнички дом и Дом народа.'
* Amendment CXVII: '(3) Vijeće za zaštitu vitalnog interesa sastoji se od sedam članova … Sudije bira Ustavni sud iz reda sudija tog suda.'
  Before it čl. IV.A.17b st. 3 read as the law does: 'Sudije bira Zastupnički dom i Dom naroda.'
* The decision enacting the amendments, 'odluka' st. 2: 'Ovi amandmani će imati prvenstvo u odnosu na bilo koje nekonzistentne odredbe zakona,
  propisa i akata. Daljnji normativni akti nisu potrebni radi osiguranja pravnog dejstva ovih amandmana. Međutim, organi vlasti u Federaciji BiH
  ostaju u obavezi da usklade takve zakone, propise i akte s Ustavom Federacije Bosne i Hercegovine.'

**The priority clause** (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law"). It stands in the higher act and says for the amendments
what *lex superior* says anyway: which norm to apply. As with čl. 113 against a bylaw, a higher rank never settles. Its third sentence treats the
contrary laws as still standing and to be aligned, so it does not repeal them. It is written as `overrides`, which has effect only within one rank;
`conflict` holds with it, and `constitution_prevails` names the norm to apply. The reading not taken, that the clause itself takes the law's sentence
out of force from 5. 10. 2022, is the control `no_conflict_if_clause_displaces`.

Modelling choice: 'bira' names who fills the seat, to the exclusion of others. Amendment CXVII put the Court in the place of the Houses in the
same sentence. If each sentence asked only for an election of its own beside another's, a double election would meet both
(`no_clash_if_elections_add_up`); neither text provides for one.
-/

namespace BihLaw.Findings.Bih2289

/-- A judge's seat to be filled. -/
structure Seat where
  /-- The seat is on the Council for the Protection of Vital Interests, not on the Constitutional Court itself. -/
  onCouncil : Bool
  /-- The day of the election, `YYYYMMDD`. -/
  day : Nat
  deriving Repr

/-- Who elects the member. -/
structure Election where
  byHouses : Bool
  byCourt : Bool
  deriving Repr

/-- ZPUS čl. 42 st. 2 (quoted above). Condition: a seat on the Council, since 1. 8. 2003. Compliant: the House of Representatives and the House of
Peoples elect, and nobody else. -/
def lawNorm : Norm Seat Election :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 6/95, 37/03", article := "čl. 42 st. 2" }
    enacted := 20030801
    scope := fun s => s.onCouncil = true ∧ 20030801 ≤ s.day
    deontic := .duty fun _ e => e.byHouses = true ∧ e.byCourt = false }

def amendmentSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 79/22 (5. 10. 2022), ispravka 80/22 (7. 10. 2022)", article := article }

/-- Amendment CXVII (quoted above). Condition: a seat on the Council, since 5. 10. 2022. Compliant: the Constitutional Court elects, and nobody
else. `overrides`: 'odluka' st. 2, first sentence. -/
def constitutionNorm : Norm Seat Election :=
  { source := amendmentSource "Amandman CXVII"
    enacted := 20221005
    scope := fun s => s.onCouncil = true ∧ 20221005 ≤ s.day
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
    deontic := .duty fun _ e => e.byCourt = true ∧ e.byHouses = false }

/-- A seat on the Council filled on 1. 3. 2023. -/
def witness : Seat := { onCouncil := true, day := 20230301 }

theorem collision : Collide lawNorm constitutionNorm witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    fun _ h => Bool.noConfusion (h.1.1.symm.trans h.2.2)⟩

/-- The witness in words: a judge of the Constitutional Court who sat on the Council leaves office and the seat is filled in March 2023. The law, in
force since 2003 and not changed, has the two Houses elect the member; the Constitution has the Constitutional Court elect one of its judges. -/
theorem conflict : GenuineConflict lawNorm constitutionNorm :=
  ⟨witness, collision, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- The Constitution is the norm to apply (*lex superior*). -/
theorem constitution_prevails : Prevails constitutionNorm lawNorm witness :=
  (superior_beats_posterior (a := constitutionNorm) (b := lawNorm) rfl (show Rank.constitution.Above .law by decide) id id
    collision.2.1 collision.1).2

/-- The law's sentence if the priority clause itself took it out of force: an exception from 5. 10. 2022. -/
def lawNormDisplaced : Norm Seat Election :=
  { lawNorm with exceptions := [{ source := amendmentSource "odluka st. 2", holds := fun s => 20221005 ≤ s.day }] }

/-- Control, the reading not taken: then nothing collides. -/
theorem no_conflict_if_clause_displaces : ¬ GenuineConflict lawNormDisplaced constitutionNorm :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1.2⟩) h

/-- Control: if each text asked only for its own election, both Houses and Court electing the same judge would meet both. -/
theorem no_clash_if_elections_add_up : ∃ e : Election, e.byHouses = true ∧ e.byCourt = true :=
  ⟨⟨true, true⟩, rfl, rfl⟩

end BihLaw.Findings.Bih2289
