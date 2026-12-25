import BihLaw.Defeasible

/-!
# BIH-1978: a registrar without the special exam: works on under the authorisation of the posting (FBiH Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara čl. 16, čl. 2 st. 3) vs only an official with the special authorisation, given after the exam, keeps the registers (FBiH Zakon o matičnim knjigama čl. 9, čl. 10 st. 1)

Formalized in MH-1422. The rulebook (Službene novine Federacije BiH 83/14, published 10. 10. 2014, in force on the eighth day; 101/14 and 32/17
did not change these provisions) is issued under čl. 10 st. 4 of the law (ZMK; 37/12, in force 11. 5. 2012; 80/14).

* Rulebook čl. 2 st. 3: the exam may be taken before employment 'ili nakon zasnivanja radnog odnosa i raspoređivanja i postavljenja na radno
  mjesto matičara, s tim što se u ovom slučaju ispit mora položiti u roku od šest mjeseci od dana postavljenja na radno mjesto matičara.'
* Rulebook čl. 16: 'Posebno ovlaštenje za obavljanje poslova vođenja matičnih knjiga kandidat stiče kada položi poseban stručni ispit za
  matičara … i općinski načelnik, odnosno gradonačelnik donese rješenje u skladu sa članom 9. stav 2. Zakona, a do tada važi ovlaštenje za
  obavljanje poslova matičara koje je matičar (kandidat) imao na osnovu rješenja o rasporedu na radno mjesto.'
* ZMK čl. 9 st. 1: 'Poslove neposrednog vođenja matičnih knjiga … obavljaju službena lica sa posebnim ovlaštenjem - matičar …'; st. 2: the
  authorisation is given by a decision 'nakon što matičar položi poseban stručni ispit za matičara'; st. 3: 'Posebno ovlaštenje odnosi se na
  upisivanje podataka u matične knjige i potpisivanje akata za koje je matičar ovlašten ovim zakonom.'
* ZMK čl. 10 st. 1: 'Matičar, u smislu ovog zakona, može biti lice koje … 2) ima položen posebni stručni ispit za matičara …'
* ZMK čl. 80: those in post on the day the law entered into force 'nastavljaju obavljati te poslove …, s tim što su dužni položiti poseban
  stručni ispit … u roku od dvije godine od dana stupanja na snagu ovog zakona.'

**The conduct** is entering data in the registers (or signing), which ZMK čl. 9 st. 3 ties to the special authorisation. So the clash does
not depend on whether somebody may hold the post before the exam, which čl. 9 st. 2 ('nakon što matičar položi') may be read to accept.

**ZMK čl. 80** is the law's only exception. Its two years ended on 11. 5. 2014, before the rulebook entered into force (`art80_spent`). If čl. 16
of the rulebook served only the persons of čl. 80, it would still let them work after the law's time limit (`conflict_if_only_art80_persons`).

**Priority.** A bylaw against its law: not settled. ZMK čl. 10 st. 4 lets the minister prescribe the procedure and content of the exam, not who
may work without it, so it is no clause by which the law gives way.
-/

namespace BihLaw.Findings.Bih1978

open BihLaw

/-- A person posted as registrar, on a given day. -/
structure Registrar where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- assigned and appointed to the post of registrar by a decision -/
  posted : Bool
  /-- months since the appointment -/
  monthsInPost : Nat
  examPassed : Bool
  /-- on the work of keeping the registers on 11. 5. 2012 (ZMK čl. 80) -/
  inPostIn2012 : Bool
  deriving Repr

/-- What the person does. -/
structure Conduct where
  /-- enters data in the registers or signs the acts of a registrar (ZMK čl. 9 st. 3) -/
  entersData : Bool
  deriving Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara",
    gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17", article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Rulebook čl. 16 with čl. 2 st. 3 (quoted above). Conditions encoded: the rulebook is in force; posted by a decision; the exam not passed;
within the six months of čl. 2 st. 3 (čl. 16 itself sets no end but the exam). Allowed: a registrar's work, entries included. -/
def worksOn : Norm Registrar Conduct :=
  { source := rulebookSrc "čl. 16"
    enacted := 20141018
    scope := fun r => 20141018 ≤ r.day ∧ r.posted = true ∧ r.examPassed = false ∧ r.monthsInPost ≤ 6
    deontic := .permission fun _ c => c.entersData = true }

/-- ZMK čl. 80 (quoted above): in post when the law entered into force, for two years from that day. -/
def art80 : Exception Registrar :=
  { source := lawSrc "čl. 80", holds := fun r => r.inPostIn2012 = true ∧ r.day ≤ 20140511 }

/-- ZMK čl. 9 st. 1–3 with čl. 10 st. 1 tač. 2 (quoted above). Conditions encoded: the law is in force; the exam is not passed, so there is no
special authorisation. Exception: čl. 80. Compliant: the person enters nothing in the registers and signs nothing. -/
def onlyAuthorised : Norm Registrar Conduct :=
  { source := lawSrc "čl. 9 st. 2"
    enacted := 20120511
    scope := fun r => 20120511 ≤ r.day ∧ r.examPassed = false
    exceptions := [art80]
    deontic := .duty fun _ c => c.entersData = false }

/-- Where the rulebook is in force, the law's exception no longer holds for anybody. -/
theorem art80_spent (r : Registrar) (h : 20141018 ≤ r.day) : ¬ art80.holds r := by
  intro ⟨_, h2⟩
  omega

theorem law_governs (r : Registrar) (h : 20141018 ≤ r.day) (he : r.examPassed = false) : onlyAuthorised.applies r := by
  refine ⟨⟨by omega, he⟩, fun e hm => ?_⟩
  cases List.mem_singleton.1 hm
  exact art80_spent r h

/-- Wherever the rulebook lets the registrar work on, the law forbids it. -/
theorem collide_always (r : Registrar) (h : worksOn.scope r) : Collide worksOn onlyAuthorised r :=
  ⟨Norm.applies_of_no_exceptions rfl h, law_governs r h.1 h.2.2.1, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Appointed registrar on 1 September 2026, two months in post on 2 November, no exam. -/
def witness : Registrar := { day := 20261102, posted := true, monthsInPost := 2, examPassed := false, inPostIn2012 := false }

/-- The witness in words: a municipality appoints a new registrar who has not passed the exam. Two months later the registrar enters a birth.
The rulebook gives six months for the exam and keeps the authorisation of the posting until then; the law gives the authorisation to enter data
only after the exam. A bylaw against its law is not settled by any reconciling rule. -/
theorem conflict : GenuineConflict worksOn onlyAuthorised :=
  ⟨witness, collide_always witness ⟨by decide, rfl, rfl, by decide⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Rulebook čl. 16 under a reading **not** taken: it serves only those in post when the law entered into force (ZMK čl. 80, rulebook čl. 2
st. 4). -/
def worksOnArt80Persons : Norm Registrar Conduct :=
  { worksOn with scope := fun r => 20141018 ≤ r.day ∧ r.posted = true ∧ r.examPassed = false ∧ r.inPostIn2012 = true }

/-- On that reading the clash stays, for a registrar in post since before 2012: the law's two years had ended before the rulebook began. -/
theorem conflict_if_only_art80_persons : GenuineConflict worksOnArt80Persons onlyAuthorised :=
  ⟨{ day := 20141201, posted := true, monthsInPost := 60, examPassed := false, inPostIn2012 := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, law_governs _ (by decide) rfl,
      ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Rulebook čl. 16 under a second reading **not** taken: the authorisation of the posting covers only work that is no entry and no signature. -/
def worksOnWithoutEntries : Norm Registrar Conduct :=
  { worksOn with deontic := .permission fun _ c => c.entersData = false }

theorem apart_if_without_entries (r : Registrar) : ¬ Collide worksOnWithoutEntries onlyAuthorised r :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha

/-- Control: once the exam is passed nothing collides. -/
theorem apart_after_exam (r : Registrar) (h : r.examPassed = true) : ¬ Collide worksOn onlyAuthorised r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1978
