import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2625: proof of wartime sexual violence: medical records are proof (Law čl. 40 st. 2) vs the certificate of an accredited association in every minimum file (rulebook 5/24 čl. 5 st. 2)

Formalized in MH-3071.

Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 60/23; "the Law"):
* čl. 40 st. 1: 'Dokazivanje u postupku utvrđivanja statusa civilne žrtve rata u skladu sa članom 10. ovog zakona, vrši se pisanim dokaznim sredstvima, izdatim u skladu sa propisima o upravnom postupku.'
* čl. 40 st. 2: 'Pisanim dokaznim sredstvima, iz stava (1) ovog člana, smatra se medicinska dokumentacija o liječenju izdata neposredno nakon nastanka oštećenja organizma, kao i drugi odgovarajući
  dokaz izdat od strane nadležne institucije …'
* čl. 40 st. 3: 'Pisanim dokaznim sredstvima, iz stava (1) ovog člana, smatra se i dokumentacija izdata od strane udruženja građana …' (accredited by the Ministry).
* čl. 41 st. 1: 'Osim dokaza iz člana 40. st. (1), (2) i (3), status posebne kategorije civilnih žrtava rata … utvrđuje se i na osnovu stručnog mišljenja Komisije …'
* čl. 41 st. 7: 'Postupak, organizacija, način rada i donošenja odluka, … te druga pitanja važna za njen rad, bliže će se definirati Pravilnikom …'

Pravilnik o radu Komisije za davanje stručnog mišljenja … (Službene novine Federacije BiH 5/24; "the rulebook"):
* čl. 5 st. 2: 'Minimum dokumentacije koja se prilaže uz Obrazac Z1 čine dokumenti navedeni u stavu (1) tač. a), b), f) i g) ovog člana.'
* st. 1 f): 'uvjerenje o preživljenom seksualnom zlostavljanju i silovanju izdato od strane akreditovanog udruženja'; g): a copy of the statement given to that association for it.
* st. 1 c): medical documentation 'ukoliko ista postoji'; d) other papers on the event. Neither is in the minimum.
* čl. 5 st. 3: with a final judgment only items a), b) and the judgment are enclosed. Written as an exception.

Readings the proof rests on, each with the other one as a control.
* Čl. 40 st. 2 lets the survivor prove the case with medical records, without the papers of st. 3; it does not only say what kind of thing they are (`no_collision_if_only_classified`).
* The minimum is asked of everyone without a judgment, also of a survivor no association knows (`no_collision_if_only_existing`). Items c) and e) say 'ukoliko ista postoji', f) and g) do not.
* Čl. 41 st. 7 lets the minister regulate the Commission's work more closely ('bliže'); it is not read as giving way to what he lays down on proof (`settled_if_law_yields`).

Modelling choices.
* Situation: a civilian who survived sexual violence in the war and asks for the status of the special category.
* Conduct: which papers on the violence the file sent with form Z1 holds. Items a) and b) (identity card, residence) are not in dispute and are left out.
-/

namespace BihLaw.Findings.Bih2625

open BihLaw

/-- A survivor who asks for the status of the special category. -/
structure Survivor where
  /-- medical records of treatment made just after the injury exist -/
  medicalRecords : Bool
  /-- a final judgment on the crime exists -/
  finalJudgment : Bool
  /-- an accredited association has taken a statement from the survivor and certified it -/
  certified : Bool
  deriving DecidableEq, Repr

/-- The papers on the violence in the file for the Commission. -/
structure File where
  medical : Bool
  certificate : Bool
  statement : Bool
  deriving DecidableEq, Repr

def rulebookAct : String :=
  "Pravilnik o radu Komisije za davanje stručnog mišljenja radi utvrđivanja statusa posebne kategorije civilnih žrtava rata"

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := rulebookAct, gazette := "Službene novine Federacije BiH 5/24", article }

/-- The Law, čl. 40 st. 2 with st. 1 and 3 (quoted above).

Conditions: a procedure on the status under čl. 10 (the situation type); medical records of treatment made just after the injury. Allowed: a file that proves the case with them, with or without the papers of st. 3. -/
def law : Norm Survivor File :=
  { source := lawSource "čl. 40 st. 2"
    enacted := 20230817
    scope := fun s => s.medicalRecords = true
    deontic := .permission fun _ c => c.medical = true }

/-- The rulebook, čl. 5 st. 2 with st. 1 f) and g) (quoted above); st. 3 as its exception.

Conditions: a request for the status of the special category (the situation type). Compliant: the file holds the association's certificate and the copy of the statement. -/
def rulebook : Norm Survivor File :=
  { source := rulebookSource "čl. 5 st. 2"
    enacted := 20240127
    scope := fun _ => True
    exceptions := [{ source := rulebookSource "čl. 5 st. 3", holds := fun s => s.finalJudgment = true }]
    deontic := .duty fun _ c => c.certificate = true ∧ c.statement = true }

/-- The file with the medical records alone. -/
def medicalOnly : File := { medical := true, certificate := false, statement := false }

theorem collide_without_judgment (s : Survivor) (hm : s.medicalRecords = true) (hj : s.finalJudgment = false) :
    Collide law rulebook s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, ⟨trivial, ?_⟩, medicalOnly, rfl, fun h => Bool.noConfusion h.1⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion (hj.symm.trans h)

def witness : Survivor := { medicalRecords := true, finalJudgment := false, certified := false }

/-- A woman has hospital records of 1993 on the treatment of her injuries, no judgment, and never turned to an association. Under the Law those records are written proof and no paper of an association is
needed beside them; under the rulebook every file without a judgment must hold the association's certificate and her statement to it. A bylaw against its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨witness, collide_without_judgment witness rfl rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With a final judgment čl. 5 st. 3 takes the case out of the minimum. -/
theorem no_collision_with_judgment (s : Survivor) (hj : s.finalJudgment = true) : ¬ Collide law rulebook s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, hj⟩

/-- Control, the other reading of čl. 40 st. 2: it only says what counts as written proof, and the duty of st. 1 is to have some. -/
def lawOnlyClassifies : Norm Survivor File :=
  { law with deontic := .duty fun _ c => c.medical = true ∨ c.certificate = true }

theorem no_collision_if_only_classified (s : Survivor) : ¬ Collide lawOnlyClassifies rulebook s :=
  fun h => h.2.2 { medical := true, certificate := true, statement := true } ⟨Or.inl rfl, rfl, rfl⟩

/-- Control, the other reading of the minimum: items f) and g) are enclosed if there are any. -/
def rulebookIfExisting : Norm Survivor File :=
  { rulebook with deontic := .duty fun s c => s.certified = true → c.certificate = true ∧ c.statement = true }

theorem no_collision_if_only_existing (s : Survivor) (h : s.certified = false) : ¬ Collide law rulebookIfExisting s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun hc => Bool.noConfusion (h.symm.trans hc)

/-- Control, the other reading of čl. 41 st. 7: the Law gives way to what the rulebook lays down on proof before the Commission. -/
def lawYields : Norm Survivor File := { law with yields := fun src => src.act = rulebookAct }

theorem settled_if_law_yields : Settled rulebook lawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2625
