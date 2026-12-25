import BihLaw.Defeasible

/-!
# BIH-1842, second formalization (MH-1700): a parent's datum wrongly copied into the child's entry of birth

Written without sight of the first module. Texts read in `corpus/`: Zakon o matičnim knjigama (37/12, 80/14);
Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) tač. 1–5, 8, 14–28, 37–71, 82–85, 194–199.

* **Law**, čl. 47 st. 1: "Ispravka podataka u matičnim knjigama nakon zaključenja osnovnog upisa u matičnoj knjizi obavlja se u
  sljedećim slučajevima: … 3) kada je podatak pogrešno prepisan u matičnu knjigu iz druge matične knjige ili vjerske knjige, na
  osnovu kojih je obavljen upis tog podatka u matičnu knjigu." St. 2 tač. 1): "za podatke iz tač. 1) i 3) stava 1. ovog člana
  ispravka se obavlja na osnovu rješenja koje donosi nadležna općinska, odnosno gradska služba za matične knjige". St. 5: "…
  na osnovu pismenog zahtjeva stranke."
* **Instruction**, tač. 84: "Podaci o ocu i majci djeteta upisani u matičnu knjigu rođenih djeteta mogu se mijenjati samo putem
  ispravke kada se radi o utvrđivanju identiteta prema tački 54. ovog uputstva, ili osporavanjem ili utvrđivanjem očinstva ili
  materinstva na osnovu odluke suda, ili promjenom ličnog imena na osnovu rješenja kantonalnog ministarstva, što se upisuje u
  rubriku "Naknadni upisi i zabilješke"."

**Parents' data are copied from other registers.** Tač. 82 has the registrar use 'podaci iz matične knjige rođenih, matične
knjige državljana i matične knjige vjenčanih' for them, so a wrong copy falls under čl. 47 st. 1 tač. 3).

**Is a correction a change ('mijenjati')?** Tač. 84 says so itself: 'mijenjati samo putem ispravke kada …'. Tač. 63 st. 2 has
data other than a name, sex and the like 'mijenjaju … putem ispravke'. 'Samo' closes the list, and tač. 54 is about personal
names only, so a wrong date or place of birth of a parent has no way in tač. 84. The reading not adopted, that tač. 84 is only
about changes other than corrections of copying errors, is `no_collision_if_copying_errors_outside`.

**The instruction's other points** (tač. 49, 50, 56 st. 4) follow the law for all registers. Tač. 84, on the parents' data,
is the special rule among them, so they do not take the case out of it with certainty; the clash of tač. 84 with the law stays.

**No clause gives way.** Tač. 4 says the law and the instruction 'međusobno dopunjuju'.
-/

namespace BihLaw.Findings.Bih1842CrossCheck

/-- Where the datum was copied from. -/
inductive CopiedFrom where
  | registerOfBirths
  | otherRegister
  | religiousRegister
  /-- a court decision or an authority's decision (čl. 47 st. 1 tač. 2: another rule) -/
  | authorityAct
  deriving DecidableEq

/-- A datum in a register that someone wants put right. -/
structure Datum where
  /-- it is in a child's entry in the register of births -/
  inChildsBirthEntry : Bool
  /-- it is one of the data on the child's father or mother (čl. 12 st. 1 tač. 2) -/
  aboutParent : Bool
  /-- it is a personal name ('lično ime') -/
  personalName : Bool
  copiedFrom : CopiedFrom
  /-- it differs from the source it was copied from -/
  wronglyCopied : Bool
  /-- the basic entry is closed -/
  closed : Bool
  /-- the party asked for the correction in writing -/
  writtenRequest : Bool

/-- What is done with the datum. -/
inductive Step where
  | unchanged
  /-- corrected by a decision of the municipal or city registry service -/
  | correctedByRegistryDecision
  /-- established by the cantonal ministry with the person's identity (tač. 54, čl. 50a) -/
  | identityEstablished
  /-- maternity or paternity contested or established by a court -/
  | courtOnParentage
  /-- name changed by a decision of the cantonal ministry -/
  | nameChanged
  deriving DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14"
    article := article }

/-- Čl. 47 st. 4: "Lično ime koje je upisano u matičnu knjigu rođenih ne može se mijenjati putem ispravke prema stavu 1. ovog
člana, …, osim u slučajevima kada se radi o pogrešnom prepisu ličnog imena iz akta nadležnog organa … ili vjerske knjige ili
druge matične knjige rođenih …, o čemu odlučuje općinska i gradska služba za matične knjige prema stavu 2. ovog člana." Within
st. 1 tač. 3) it takes out a name copied from a register other than of births. -/
def namesFromOtherRegisters : Exception Datum :=
  { source := lawSource "čl. 47 st. 4"
    holds := fun s => s.inChildsBirthEntry = true ∧ s.personalName = true ∧ s.copiedFrom = .otherRegister }

/-- Čl. 47 st. 1 tač. 3) with st. 2 tač. 1) and st. 5.

Conditions: the basic entry is closed; the datum was wrongly copied from another register or a religious one; the party asked
in writing. Exception: st. 4. It allows the correction by a decision of the registry service. That the facts are proved
(st. 3) is in `wronglyCopied`. -/
def registryCorrects : Norm Datum Step :=
  { source := lawSource "čl. 47 st. 1 tač. 3; st. 2 tač. 1; st. 5"
    enacted := 20141002
    scope := fun s => s.closed = true ∧ s.wronglyCopied = true ∧ s.copiedFrom ≠ .authorityAct ∧ s.writtenRequest = true
    exceptions := [namesFromOtherRegisters]
    deontic := .permission fun _ c => c = .correctedByRegistryDecision }

/-- Tač. 84 st. 1. Conditions: data on the father or mother in the child's entry of birth; the basic entry is closed (the
change goes into the column 'Naknadni upisi i zabilješke'). Compliance: unchanged, or changed in one of the three ways
listed; tač. 54 serves only a personal name, and so does a change of name. -/
def onlyThreeWays : Norm Datum Step :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Uputstvo o načinu vođenja matičnih knjiga"
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
        article := "čl. 84 st. 1" }
    enacted := 20130704
    scope := fun s => s.inChildsBirthEntry = true ∧ s.aboutParent = true ∧ s.closed = true
    deontic := .duty fun s c => c = .unchanged ∨ c = .courtOnParentage ∨
      (s.personalName = true ∧ (c = .identityEstablished ∨ c = .nameChanged)) }

/-- Neither text gives way, and the ranks differ. -/
theorem unsettled : ¬ Settled registryCorrects onlyThreeWays ∧ ¬ Settled onlyThreeWays registryCorrects :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both apply, the law allows a correction the instruction excludes. -/
theorem conflict_everywhere (s : Datum) (ha : registryCorrects.applies s) (hb : onlyThreeWays.scope s) :
    GenuineConflictAt registryCorrects onlyThreeWays s := by
  refine ⟨⟨ha, Norm.applies_of_no_exceptions rfl hb, .correctedByRegistryDecision, rfl, ?_⟩, unsettled⟩
  intro h
  rcases h with h | h | ⟨_, h | h⟩ <;> cases h

/-- The mother's date of birth, copied with a wrong day from her own entry of birth into the child's. The child's entry is
closed, and a party asks in writing for the correction. -/
def witness : Datum :=
  { inChildsBirthEntry := true, aboutParent := true, personalName := false, copiedFrom := .registerOfBirths
    wronglyCopied := true, closed := true, writtenRequest := true }

/-- **Čl. 47 of the law against tač. 84 of the instruction.** In the witness the mother's date of birth was wrongly copied from
another register, so the registry service may correct it by its decision. For tač. 84 it is a datum on the mother in the
child's entry, and none of the three ways listed there is that correction. -/
theorem conflict : GenuineConflict registryCorrects onlyThreeWays := by
  refine ⟨witness, conflict_everywhere witness ⟨⟨rfl, rfl, by decide, rfl⟩, ?_⟩ ⟨rfl, rfl, rfl⟩⟩
  intro e he
  simp only [registryCorrects, List.mem_singleton] at he
  subst he
  exact fun h => by cases h.2.1

/-- The same with the mother's name, copied from her entry in a register of births (čl. 47 st. 4). -/
theorem conflict_name : GenuineConflict registryCorrects onlyThreeWays := by
  refine ⟨{ witness with personalName := true },
    conflict_everywhere _ ⟨⟨rfl, rfl, by decide, rfl⟩, ?_⟩ ⟨rfl, rfl, rfl⟩⟩
  intro e he
  simp only [registryCorrects, List.mem_singleton] at he
  subst he
  exact fun h => by cases h.2.2

/-! ## Controls -/

/-- A name copied from a register other than of births is outside čl. 47 (st. 4): no collision. -/
theorem no_collision_name_from_other_register (s : Datum) (hc : s.inChildsBirthEntry = true) (hn : s.personalName = true)
    (ho : s.copiedFrom = .otherRegister) : ¬ Collide registryCorrects onlyThreeWays s :=
  not_collide_of_defeated_left ⟨namesFromOtherRegisters, .head _, hc, hn, ho⟩

/-- The reading not adopted: tač. 84 leaves errors of copying to tač. 49 to 56 of the instruction. -/
theorem no_collision_if_copying_errors_outside (s : Datum) :
    ¬ Collide registryCorrects
      { onlyThreeWays with scope := fun s => onlyThreeWays.scope s ∧ s.wronglyCopied = false } s :=
  fun h => absurd (Eq.trans (Eq.symm h.1.1.2.1) h.2.1.1.2) (by decide)

end BihLaw.Findings.Bih1842CrossCheck
