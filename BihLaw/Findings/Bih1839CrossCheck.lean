import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1839, cross-check (MH-1701)

Second formalization, written without reading `BihLaw.Findings.Bih1839` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1701 and the text in `corpus/` of the FBiH Uputstvo o načinu vođenja
matičnih knjiga (51/13, 55/13, 82/13, 6/15, "the instruction"), the Zakon o matičnim knjigama (37/12, 80/14, "ZMK") and the
Zakon o ličnom imenu.

**One procedure, two articles of the law.** ZMK čl. 50 st. 2 and 3 and čl. 50a (added in 2014) both regulate the case of one
person entered under different names: the cantonal ministry first establishes that it is the same person, then one name, and
the others are annulled. The 2014 law left čl. 50 st. 2 as it was and built its new st. 3 and 4 on it ("Utvrđivanje identiteta
iz stava 2. ovog člana sastoji se u tome …"), so its words on the applicable rules are in force; čl. 50a has none on the names
law. The instruction itself treats the two as one whole (tač. 54 st. 1: "kao jedinstvena cjelina, jer se odnose na isto
pitanje").

**"Propisi o ličnom imenu"** cannot leave out the act that regulates "sadržaj, korištenje, određivanje i promjena ličnog imena
… i druga pitanja koja se odnose na lično ime" (Zakon o ličnom imenu čl. 1); ZMK itself uses it by name for names (čl. 16 st.
1, čl. 25 st. 4, čl. 56 st. 2). To decide in accordance with those rules is to apply that law.
-/

namespace BihLaw.Findings.Bih1839CrossCheck

open BihLaw

/-- A person whose names in the records are compared, and the request about them. -/
structure Case where
  /-- the name in the register of births differs from the name in the other registers -/
  differsFromOtherRegisters : Bool
  /-- the name in the registers differs from the name in the identity documents -/
  differsFromIdentityDocuments : Bool
  /-- a party asked in writing for one name to be established (ZMK čl. 50a st. 1; instruction tač. 54 st. 3) -/
  requested : Bool
  /-- the person has died -/
  deceased : Bool
  /-- relatives have a succession or other legal interest tied to the deceased's name (ZMK čl. 50a st. 3) -/
  relativesInterest : Bool
  /-- the difference is only a wrong copy of the name from a decision, a religious register or another register of births -/
  miscopied : Bool
  deriving DecidableEq, Repr

/-- Whether the ministry applies the Zakon o ličnom imenu in deciding the request. -/
inductive Handling where
  | namesLawApplied
  | namesLawNotApplied
  deriving DecidableEq, Repr

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uputstvo o načinu vođenja matičnih knjiga"
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

def registersLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- ZMK čl. 47 st. 4: a name is changed only by the ministry's decision "osim u slučajevima kada se radi o pogrešnom prepisu
ličnog imena …, o čemu odlučuje općinska i gradska služba za matične knjige". That case leaves the procedure, under both
rules. -/
def miscopyException : Exception Case :=
  { source := registersLaw "čl. 47 st. 4", holds := fun s => s.miscopied = true }

/-- Instruction tač. 54 st. 9: "U rješavanju zahtjeva iz ove tačke ne primjenjuje se Zakon o ličnom imenu." The requests of
the point are those of st. 2 and 3 ("Za utvrđivanje činjenica iz odredbe člana 50a. stav 1. Zakona vodi se jedinstveni upravni
postupak i donosi jedno rješenje"), that is of ZMK čl. 50a st. 1 (a name entered differently in the register of births and the
other registers, or the register of births and the identity or other documents), and of st. 5 for a deceased person, under
čl. 50a st. 3. -/
def withoutNamesLaw : Norm Case Handling :=
  { source := instruction "tač. 54 st. 9"
    scope := fun s => s.requested = true ∧
      (s.differsFromOtherRegisters = true ∨ s.differsFromIdentityDocuments = true) ∧
      (s.deceased = true → s.relativesInterest = true)
    exceptions := [miscopyException]
    deontic := .duty fun _ c => c = .namesLawNotApplied }

/-- ZMK čl. 50 st. 2: "Utvrđivanje identiteta lica za koja su lična imena različito upisana u matičnim knjigama i
identifikacionim dokumentima vrši kantonalno ministarstvo u skladu sa propisima o ličnom imenu o čemu se donosi rješenje".
St. 3: the ministry then establishes one name "u skladu sa zahtjevom stranke"; st. 4: both apply to a deceased person. Read
narrowly: the registers on one side, the identity documents on the other. -/
def underNamesLaw : Norm Case Handling :=
  { source := registersLaw "čl. 50 st. 2"
    scope := fun s => s.requested = true ∧ s.differsFromIdentityDocuments = true
    exceptions := [miscopyException]
    deontic := .duty fun _ c => c = .namesLawApplied }

/-- Every request about a living person's name that differs between the registers and the identity documents, not a mere
miscopy, falls under both. -/
theorem conflict_at {s : Case} (hr : s.requested = true) (hd : s.differsFromIdentityDocuments = true)
    (hl : s.deceased = true → s.relativesInterest = true) (hm : s.miscopied = false) :
    GenuineConflictAt withoutNamesLaw underNamesLaw s := by
  refine ⟨⟨⟨⟨hr, Or.inr hd, hl⟩, by simp [withoutNamesLaw, miscopyException, hm]⟩,
    ⟨⟨hr, hd⟩, by simp [underNamesLaw, miscopyException, hm]⟩, fun c hc => ?_⟩,
    unsettled_of_rank_ne (by simp [withoutNamesLaw, underNamesLaw, instruction, registersLaw]) id id⟩
  exact Handling.noConfusion (hc.1.symm.trans hc.2)

/-- A living person is "Mehmed" in the register of births and "Meho" in the identity card and the passport, and asks the
cantonal ministry to establish one name. -/
def witness : Case :=
  { differsFromOtherRegisters := false, differsFromIdentityDocuments := true, requested := true, deceased := false
    relativesInterest := false, miscopied := false }

/-- **The conflict.** The law has the ministry decide the request in accordance with the rules on personal names; the
instruction issued under that law forbids it to apply the law on personal names to the same request. -/
theorem conflict : GenuineConflict withoutNamesLaw underNamesLaw :=
  ⟨witness, conflict_at rfl rfl (fun h => Bool.noConfusion h) rfl⟩

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior underNamesLaw withoutNamesLaw :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: a wrong copy of the name goes to the municipal service, and the two rules do not meet. -/
theorem no_collision_on_miscopy {s : Case} (h : s.miscopied = true) :
    ¬ Collide withoutNamesLaw underNamesLaw s :=
  not_collide_of_defeated_left ⟨miscopyException, by simp [withoutNamesLaw], h⟩

/-- Control: where only the registers differ among themselves, čl. 50 st. 2 (read narrowly) does not speak. -/
theorem no_collision_within_registers {s : Case} (h : s.differsFromIdentityDocuments = false) :
    ¬ Collide withoutNamesLaw underNamesLaw s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih1839CrossCheck
