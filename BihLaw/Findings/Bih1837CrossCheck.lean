import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1837, cross-check (MH-1701)

Second formalization, written without reading `BihLaw.Findings.Bih1837` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1701 and the text in `corpus/` of the FBiH Uputstvo o načinu vođenja
matičnih knjiga (51/13, 55/13, 82/13, 6/15, "the instruction"), the Zakon o matičnim knjigama (37/12, 80/14, "ZMK") and the
Porodični zakon FBiH (35/05, 31/14, "PZ").

**What is regulated.** How the proof of the facts of birth gets into the file of a marriage application: the party brings the
extract, or the body gets the proof from the body that keeps the register. "Pribaviti po službenoj dužnosti" gives the task
to the deciding body, so it leaves no room for a duty of the party to bring the same proof. The FBiH Zakon o upravnom
postupku, which ZMK čl. 6 st. 1 applies, says so in words (čl. 158 st. 4): "ne smije se od stranaka zahtijevati da pribavljaju
uvjerenja i druge javne isprave o činjenicama o kojima organi uprave … vode službene evidencije. Podaci o tim činjenicama
pribavljaju se po službenoj dužnosti."

**The Family Law behind the instruction.** Tač. 26 st. 5 refers to PZ čl. 17, whose st. 2 says "Uz prijavu … prilažu se izvodi
iz matične knjige rođenih". That law does not settle the matter for the instruction: it is the earlier (2005) special law and
ZMK čl. 6 st. 3 the later (2012) general one, neither names the other, so the rules of priority point opposite ways
(`conflict_family_law`).
-/

namespace BihLaw.Findings.Bih1837CrossCheck

open BihLaw

/-- A matter before a body for which a fact of birth has to be proved. -/
structure Matter where
  /-- an application to conclude a marriage, filed with the registrar (instruction tač. 26 st. 5; PZ čl. 17 st. 1) -/
  marriageApplication : Bool
  /-- a body of administration, another body or a legal person decides, on request or ex officio, on rights and duties of
  citizens (ZMK čl. 6 st. 3) -/
  decidesOnRights : Bool
  /-- facts or data from the registers are needed for the decision (ZMK čl. 6 st. 3) -/
  registerDataNeeded : Bool
  /-- the birth is entered in a register kept by a municipality or city of the Federation, the body ZMK čl. 6 st. 3 names -/
  enteredInFederation : Bool
  deriving DecidableEq, Repr

/-- Marriage applications are always matters in which the registrar decides on a right (to marry: PZ čl. 18 st. 1, "provjeriti
jesu li ispunjeni uvjeti"; st. 3, "donijeti rješenje") and needs the data of birth (ZMK čl. 23 st. 1 tač. 1). -/
def Matter.WellFormed (m : Matter) : Prop :=
  m.marriageApplication = true → m.decidesOnRights = true ∧ m.registerDataNeeded = true

/-- The matters the law knows. -/
abbrev Case := { m : Matter // m.WellFormed }

/-- Who has to bring the proof of the birth into the file. -/
inductive Supplier where
  | party
  | body
  deriving DecidableEq, Repr

def instruction : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uputstvo o načinu vođenja matičnih knjiga"
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
    article := "tač. 26 st. 5" }

def registersLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14"
    article := "čl. 6 st. 3" }

def familyLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 31/14"
    article := "čl. 17 st. 2" }

/-- Instruction tač. 26 st. 5: "Izuzetno od odredbe stava 1. ove tačke, kada se podnosi prijava za sklapanje braka, stranka
je dužna uz zahtjev priložiti izvod iz matične knjige rođenih, kako je utvrđeno u članu 17. Porodičnog zakona". The exception
is to st. 1 of the same point, not to the law. -/
def partyEncloses : Norm Case Supplier :=
  { source := instruction
    scope := fun m => m.1.marriageApplication = true
    deontic := .duty fun _ c => c = .party }

/-- ZMK čl. 6 st. 3: "Kada organi uprave i drugi organi ili pravna lica rješavaju po zahtjevu građana ili po službenoj
dužnosti o određenim pravima i dužnostima građana, a za rješavanje tih zahtjeva potrebne su činjenice ili podaci iz matičnih
knjiga, dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave općine i grada nadležnog
za matične knjige". The paragraph has no exception. In force 11. 5. 2012 (čl. 85). -/
def bodyObtains : Norm Case Supplier :=
  { source := registersLaw
    enacted := 20120511
    scope := fun m => m.1.decidesOnRights = true ∧ m.1.registerDataNeeded = true ∧ m.1.enteredInFederation = true
    deontic := .duty fun _ c => c = .body }

/-- PZ čl. 17 st. 2: "Uz prijavu iz stava 1. ovog člana prilažu se izvodi iz matične knjige rođenih, a kada je to potrebno i
druge isprave." In force on the eighth day after 20. 6. 2005 (čl. 388). -/
def familyLawEncloses : Norm Case Supplier :=
  { source := familyLaw
    enacted := 20050628
    scope := fun m => m.1.marriageApplication = true
    deontic := .duty fun _ c => c = .party }

/-- Every marriage application of a person entered in a register of the Federation falls under both rules. -/
theorem conflict_at {m : Case} (h : m.1.marriageApplication = true) (he : m.1.enteredInFederation = true) :
    GenuineConflictAt partyEncloses bodyObtains m := by
  have hw := m.2 h
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨hw.1, hw.2, he⟩, fun c hc => ?_⟩,
    unsettled_of_rank_ne (by simp [partyEncloses, bodyObtains, instruction, registersLaw]) id id⟩
  exact Supplier.noConfusion (hc.1.symm.trans hc.2)

/-- Two persons born and entered in Zenica apply to the registrar in Tuzla to marry. -/
def witness : Case :=
  ⟨{ marriageApplication := true, decidesOnRights := true, registerDataNeeded := true, enteredInFederation := true },
    fun _ => ⟨rfl, rfl⟩⟩

/-- **The conflict.** The instruction makes the couple bring the extracts from the register of births; the law it was issued
under makes the registrar obtain the same proof ex officio from the body that keeps that register. -/
theorem conflict : GenuineConflict partyEncloses bodyObtains :=
  ⟨witness, conflict_at rfl rfl⟩

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior bodyObtains partyEncloses :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- The Family Law, which the instruction repeats, collides with the registers law in the same case and neither is settled
over the other when both persons are entered in the Federation: with that restriction on both sides the Family Law's rule
is the narrower, and the registers law the later. -/
def familyLawInFederation : Norm Case Supplier :=
  { familyLawEncloses with scope := fun m => m.1.marriageApplication = true ∧ m.1.enteredInFederation = true }

theorem conflict_family_law : GenuineConflict familyLawInFederation bodyObtains := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun c hc => Supplier.noConfusion (hc.1.symm.trans hc.2)⟩, ?_⟩
  refine unsettled_specialis_posterior ⟨rfl, rfl, fun m h => ⟨(m.2 h.1).1, (m.2 h.1).2, h.2⟩, ?_⟩
    ⟨rfl, rfl, by simp [bodyObtains, familyLawInFederation, familyLawEncloses, registersLaw, familyLaw], by decide, by decide⟩
  exact ⟨⟨{ marriageApplication := false, decidesOnRights := true, registerDataNeeded := true, enteredInFederation := true },
    fun h => Bool.noConfusion h⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- Control: for a person entered in no register of the Federation (born abroad, in RS), čl. 6 st. 3 names no body to obtain
the proof from, and nothing collides. -/
theorem no_collision_outside_federation {m : Case} (h : m.1.enteredInFederation = false) :
    ¬ Collide partyEncloses bodyObtains m :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2)

end BihLaw.Findings.Bih1837CrossCheck
