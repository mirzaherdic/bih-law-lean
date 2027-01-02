import BihLaw.Defects

/-!
# BIH-4441: the certificate of schooling in the canton for a child at a special school outside it (child allowance of Kanton 10)

Kanton 10, Odluka o dječjem doplatku (10/26), "OD". Formalized in MH-3765.

* Čl. 4 st. 3: 'Pravo na dječji doplatak ostvaruje i korisnik za dijete koje se nalazi na specijalnom školovanju izvan mjesta prebivališta ukoliko u ustanovi
  provodi samo tijekom radnog tjedna.'
* Čl. 7 st. 4: 'Osnovnom dokumentacijom, koja se obvezno prilaže uz zahtjev …: h) Potvrdu: … za dijete školskog uzrasta - o redovitom školovanju na području
  Hercegbosanske županije'. Čl. 8 st. 5 asks for the same paper every year, čl. 14 st. 1 once from everyone who already had the right.
* Čl. 8 st. 1: the right lasts until the child is 15.

**Which certificate can exist.** A school certifies facts of its own work ('o činjenicama u vezi sa poslovima koje … obavljaju'), and a certificate from an
official record must agree with the record (FBiH Zakon o upravnom postupku čl. 169 st. 2, 3). In the canton the school enters an enrolled pupil in its
register ('Nakon upisa škola je dužna učenika unijeti u Registar i upisati u Matičnu knjigu učenika') and removes one who enrols elsewhere (Zakon o osnovnom
školstvu čl. 42 st. 6, 44 st. 2). So the paper comes from the school the child attends and names schooling where that school is.

**Readings.** The letter: the certificate is owed for every child of school age. The text has signs that the basic list was meant for these children too: item i
of the same list asks the social service to note 'je li dijete smješteno kontinuirano ili samo tijekom radnog tjedna', the very condition of čl. 4 st. 3, and the
additional papers for special cases (st. 5) have none for special schooling. Three readings remove the defect; no words decide for any of them:
1. čl. 4 st. 3 is an exception from item h (`no_defect_if_exception`);
2. item h is a condition of the right, schooling in the canton, which čl. 4 st. 1 takes in with 'i ispunjava uvjete propisane Odlukom': who does not meet it has
   no right, and no paper is owed to prove what is not so (`no_defect_if_condition`). Čl. 4 st. 3 then covers only schools within the canton;
3. 'izvan mjesta prebivališta' means another place in the canton (`no_defect_within_canton`). The words have no such limit, and čl. 4 st. 1 writes 'na području
   Hercegbosanske županije' where it means the canton.
-/

namespace BihLaw.Findings.Bih4441

open BihLaw

/-- A request for the allowance for one child. -/
structure Request where
  /-- The child is of school age and under 15. -/
  schoolAge : Bool
  /-- The child is at special schooling outside the place of residence. -/
  specialSchooling : Bool
  /-- The child stays in the institution during the working week only. -/
  workingWeekOnly : Bool
  /-- The school the child attends is in the canton. -/
  schoolInCanton : Bool
  deriving Repr

/-- A certificate of regular schooling. -/
structure Certificate where
  /-- It comes from the school the child attends. -/
  fromChildsSchool : Bool
  /-- It says that the schooling is in the canton. -/
  saysInCanton : Bool
  deriving Repr

/-- The certificates that can exist for this child: from the school attended, and true about where it is (ZUP čl. 169 st. 2, 3; school law čl. 42 st. 6, 44). -/
def CanExist (r : Request) (c : Certificate) : Prop :=
  c.fromChildsSchool = true ∧ c.saysInCanton = r.schoolInCanton

/-- OD čl. 4 st. 3 (quoted above): the children for whom the right is given although they are at special schooling elsewhere. -/
def RightGiven (r : Request) : Prop :=
  r.specialSchooling = true ∧ r.workingWeekOnly = true

def source : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Odluka o dječjem doplatku"
    gazette := "Narodne novine Hercegbosanske županije 10/26", article := "čl. 7 st. 4 tač. h" }

/-- OD čl. 7 st. 4 h (quoted above). Condition: the child is of school age. Compliant: a certificate that can exist and says that the child is regularly
schooled in the canton is enclosed. -/
def certificate : Norm Request Certificate :=
  { source := source
    enacted := 20260818
    scope := fun r => r.schoolAge = true
    deontic := .duty fun r c => CanExist r c ∧ c.saysInCanton = true }

/-- A child of ten from Livno attends a special school in Mostar from Monday to Friday and is at home at weekends. -/
def witness : Request :=
  { schoolAge := true, specialSchooling := true, workingWeekOnly := true, schoolInCanton := false }

/-- The right is given for the child of the witness. -/
theorem witness_right : RightGiven witness := ⟨rfl, rfl⟩

/-- For every child of school age schooled outside the canton the certificate cannot be had. -/
theorem impossible_at {r : Request} (ha : r.schoolAge = true) (hs : r.schoolInCanton = false) : ImpossibleDutyAt certificate r :=
  ⟨Norm.applies_of_no_exceptions rfl ha, fun _ h => Bool.noConfusion (h.2.symm.trans (h.1.2.trans hs))⟩

/-- The parent of the child in the witness has the right by čl. 4 st. 3 and must enclose a certificate that the child is schooled in the canton; the school in
Mostar can only certify schooling in Mostar. -/
theorem defect : ImpossibleDuty certificate :=
  ⟨witness, impossible_at rfl rfl⟩

/-! ## Readings not taken -/

/-- Item h with čl. 4 st. 3 as an exception from it. -/
def certificateWithException : Norm Request Certificate :=
  { certificate with exceptions := [{ source := { source with article := "čl. 4 st. 3" }, holds := RightGiven }] }

/-- Then nothing is asked for a child of čl. 4 st. 3. -/
theorem no_defect_if_exception {r : Request} (h : RightGiven r) : ¬ ImpossibleDutyAt certificateWithException r :=
  not_impossibleDutyAt_of_defeated ⟨_, List.Mem.head _, h⟩

/-- Item h as the proof of a condition of the right: owed only by who claims for a child schooled in the canton. -/
def certificateOfCondition : Norm Request Certificate :=
  { certificate with scope := fun r => r.schoolAge = true ∧ r.schoolInCanton = true }

/-- Then the certificate can always be had. -/
theorem no_defect_if_condition : ¬ ImpossibleDuty certificateOfCondition :=
  not_impossibleDuty_of_meetable rfl fun _ h => ⟨⟨true, true⟩, ⟨rfl, h.1.2.symm⟩, rfl⟩

/-- A special school elsewhere in the canton can give the certificate. -/
theorem no_defect_within_canton {r : Request} (h : r.schoolInCanton = true) : ¬ ImpossibleDutyAt certificate r :=
  fun hi => hi.2 ⟨true, true⟩ ⟨⟨rfl, h.symm⟩, rfl⟩

end BihLaw.Findings.Bih4441
