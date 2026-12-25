import BihLaw.Defeasible

/-!
# BIH-1842: parent's data wrongly copied into the child's entry: may be changed only on establishment of identity, a court decision or a change of name (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 84) vs corrected by a decision of the registry service (FBiH Zakon o matičnim knjigama čl. 47)

Formalized in MH-1344. The instruction (51/13, in force 4. 7. 2013; tač. 84 as published) is a bylaw under čl. 79 st. 1 tač. 1) of the law (37/12;
čl. 47 as written by 80/14, in force 2. 10. 2014).

* Instruction tač. 84: 'Podaci o ocu i majci djeteta upisani u matičnu knjigu rođenih djeteta mogu se mijenjati samo putem ispravke kada se radi o
  utvrđivanju identiteta prema tački 54. ovog uputstva, ili osporavanjem ili utvrđivanjem očinstva ili materinstva na osnovu odluke suda, ili
  promjenom ličnog imena na osnovu rješenja kantonalnog ministarstva …' (tač. 54: the cantonal ministry decides too).
* Law čl. 47 st. 1 tač. 3): a datum is corrected after the closing 'kada je podatak pogrešno prepisan u matičnu knjigu iz druge matične knjige ili
  vjerske knjige'; st. 2 tač. 1): 'ispravka se obavlja na osnovu rješenja koje donosi nadležna općinska, odnosno gradska služba za matične knjige';
  st. 5: on the party's written request.
* Law čl. 47 st. 4: a personal name in the register of births is not changed by correction, 'osim u slučajevima kada se radi o pogrešnom prepisu
  ličnog imena iz … druge matične knjige rođenih …, o čemu odlučuje općinska i gradska služba za matične knjige prema stavu 2. ovog člana'.

**Which data.** Law čl. 12 st. 1 tač. 2) lists the 'podaci o roditeljima djeteta': name, number, date and place of birth, citizenship and residence.
Tač. 84 says 'podaci o ocu i majci' without limit. It may be meant only for who the parents are and what they are called, since its three ways
concern nothing else. That does not remove the collision: a parent's **name** miscopied from their own entry is for the registry service under
čl. 47 st. 4 and for the ministry or a court under tač. 84 (`conflict_names_only`).

**'Mijenjati' includes correcting.** The point calls its first way 'putem ispravke', and tač. 63 st. 2 says other data 'mijenjaju se putem ispravke'.
On the reading that a correction is no change nothing collides (`apart_if_correction_no_change`).

**The instruction's own rules on corrections.** Tač. 49 (corrections of 'svake činjenice') and tač. 56 st. 4 (wrong copies from other registers)
repeat čl. 47. Neither says that tač. 84 gives way to them, and tač. 84 says 'samo'. Read as exceptions to tač. 84 they would remove the
collision (`apart_if_miscopies_excepted`): the instruction would then say two things of the same case and be applied as the law is.

**The law as a permission.** The least čl. 47 says is that the registry service may decide the correction of a miscopied datum; that is enough.

Modelling choice. A situation is one datum on a parent in the child's closed entry, with the party's written request (čl. 47 st. 5) or without.

**Changed after the cross-check** (MH-1700). Čl. 47 st. 4 leaves a name to the registry service only if it was miscopied from an act of an authority, a
religious register or another register **of births**. The module took every other register, also that of marriages, from which tač. 83 st. 1 has the
father's data entered. The condition is now encoded (`fromBirthsOrReligious`); both conflicts stay, and a name from the register of marriages is
outside (`apart_if_name_from_marriages`).
-/

namespace BihLaw.Findings.Bih1842

open BihLaw

/-- Kinds of data on a parent (law čl. 12 st. 1 tač. 2). -/
inductive Datum where
  /-- name and surname -/
  | name
  /-- number, date and place of birth, citizenship, residence -/
  | other
  deriving DecidableEq, Repr

/-- A datum on a parent in the child's birth entry, after the closing of the basic entry. -/
structure ParentDatum where
  datum : Datum
  /-- wrongly copied from another register, such as the parent's own entry of birth -/
  miscopied : Bool
  /-- the register it was copied from is one of births or a religious one, not one of marriages or citizens -/
  fromBirthsOrReligious : Bool
  /-- the party asks for the correction in writing -/
  requested : Bool
  deriving DecidableEq, Repr

/-- The act on which the datum is changed. -/
inductive Basis where
  /-- a correction decided by the municipal or city registry service -/
  | registryDecision
  /-- establishment of identity, decided by the cantonal ministry (tač. 54) -/
  | identity
  /-- a court decision on paternity or maternity -/
  | court
  /-- a change of name decided by the cantonal ministry -/
  | nameChange
  /-- the datum is left as it is -/
  | unchanged
  deriving DecidableEq, Repr

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Law čl. 47 st. 1 tač. 3, st. 2 tač. 1, st. 4 and 5 (quoted above). Conditions encoded: the datum was wrongly copied from another register, a
name from one of births or a religious one (st. 4); the party asks in writing. Allows: the correction by a decision of the registry service. -/
def registryCorrects : Norm ParentDatum Basis :=
  { source := law "čl. 47 st. 2 tač. 1"
    enacted := 20141002
    scope := fun p => p.miscopied = true ∧ p.requested = true ∧ (p.datum = .name → p.fromBirthsOrReligious = true)
    deontic := .permission fun _ b => b = .registryDecision }

/-- Instruction tač. 84 (quoted above). Condition: a datum on the father or the mother in the child's entry (every situation). Compliant: it is
changed in one of the three ways or not at all. -/
def onlyThreeWays : Norm ParentDatum Basis :=
  { source := instruction "čl. 84 st. 1"
    enacted := 20130704
    scope := fun _ => True
    deontic := .duty fun _ b => b ≠ .registryDecision }

/-- The mother's date of birth, miscopied from her own entry; she asks for the correction. -/
def miscopiedBirthDate : ParentDatum := { datum := .other, miscopied := true, fromBirthsOrReligious := true, requested := true }

/-- The witness in words: the mother's date of birth was miscopied from her own entry into her child's, and she asks in writing that it be
corrected. The law has the registry service decide the correction; the instruction lets a parent's data be changed only by establishment of
identity, a court decision or a change of name. A bylaw against its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict registryCorrects onlyThreeWays :=
  ⟨miscopiedBirthDate,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      .registryDecision, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Tač. 84 read narrowly: only the parents' names. -/
def onlyThreeWaysNames : Norm ParentDatum Basis :=
  { onlyThreeWays with scope := fun p => p.datum = .name }

/-- The narrow reading collides too: the mother's surname, miscopied from her own entry of birth. -/
theorem conflict_names_only : GenuineConflict registryCorrects onlyThreeWaysNames :=
  ⟨⟨.name, true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .registryDecision, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is to be applied. -/
theorem law_prevails : Prevails registryCorrects onlyThreeWays miscopiedBirthDate :=
  (superior_beats_posterior (a := registryCorrects) (b := onlyThreeWays) (s := miscopiedBirthDate) rfl (by unfold Rank.Above; decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩) (Norm.applies_of_no_exceptions rfl trivial)).2

/-- Tač. 84 under a reading **not** taken: correcting a miscopied datum is no 'change'. -/
def onlyRealChanges : Norm ParentDatum Basis :=
  { onlyThreeWays with scope := fun p => p.miscopied = false }

theorem apart_if_correction_no_change (p : ParentDatum) : ¬ Collide registryCorrects onlyRealChanges p :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.1.symm.trans hb.1)

/-- Tač. 84 under a reading **not** taken: tač. 56 st. 4 is an exception to it. -/
def exceptMiscopies : Norm ParentDatum Basis :=
  { onlyThreeWays with
    exceptions := [{ source := instruction "čl. 56 st. 4", holds := fun p => p.miscopied = true }] }

theorem apart_if_miscopies_excepted (p : ParentDatum) : ¬ Collide registryCorrects exceptMiscopies p :=
  fun h => not_collide_of_defeated_right ⟨_, List.Mem.head _, h.1.1.1⟩ h

/-- Control: a datum that was copied correctly is not for the registry service under čl. 47 st. 1 tač. 3. -/
theorem apart_if_not_miscopied (p : ParentDatum) (h : p.miscopied = false) : ¬ Collide registryCorrects onlyThreeWays p :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (ha.1.1.symm.trans h)

/-- Control: a name miscopied from the register of marriages is not for the registry service (čl. 47 st. 4). -/
theorem apart_if_name_from_marriages (p : ParentDatum) (hn : p.datum = .name) (hb : p.fromBirthsOrReligious = false) :
    ¬ Collide registryCorrects onlyThreeWays p :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion ((ha.1.2.2 hn).symm.trans hb)

end BihLaw.Findings.Bih1842
