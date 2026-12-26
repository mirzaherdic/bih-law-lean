import BihLaw.Defeasible

/-!
# BIH-2553 (rejected): the tax office for an employee of an RS or Brčko employer, by the unit in the Federation (čl. 9 st. 3) or by residence (čl. 9 st. 4)

FBiH rulebook on applications for entry in the unified system of contributions (73/09 to 86/26; paragraphs by position). Formalized in MH-1897.

* Čl. 9 st. 3 (25/17): 'Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije
  sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao
  i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji.'
* Čl. 9 st. 4 (25/17): 'Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske i Brčko Distrikta za zaposlenike koji imaju
  prebivalište u Federaciji podnose prijavu prema prebivalištu zaposlenika.'

**Why it is no defect.** St. 3 lists its cases: three kinds of employers, two kinds of employees. They are different facts and are compared one by
one (`docs/method/conflicts.md`, "Two fine ranges for one act", MH-1247). One of them is the case of st. 4 with one condition more, the unit in the
Federation: an employer of Republika Srpska or the District, an employee resident in the Federation. For that case st. 3 is strictly narrower and
prevails (`settled`). It must: otherwise its words 'za zaposlenike sa prebivalištem u Federaciji', written on the same day as st. 4, would
do nothing for these employers. St. 4 keeps the employees who do not work in such a unit.

'A poslovnice imaju' cannot belong to the foreign employers only: the duty of st. 3 is to file 'prema sjedištu te poslovne jedinice', so
without a unit it has no object.

Control: `genuine_if_compared_whole`. With the whole of st. 3 as one condition the scopes cross.
-/

namespace BihLaw.Findings.Bih2553

open BihLaw

inductive Seat where
  | rs | brcko | abroad
  deriving DecidableEq

/-- The application for one employee of an employer seated outside the Federation. -/
structure Filing where
  seat : Seat
  /-- the employee works in the employer's business unit in the Federation -/
  inUnit : Bool
  /-- the employee resides in the Federation -/
  residentFed : Bool
  /-- the tax office of the employee's residence -/
  homeOffice : Nat
  /-- the tax office of the unit's seat -/
  unitOffice : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- Čl. 9 st. 3 (quoted above), the case it shares with st. 4. Conditions encoded: seat in Republika Srpska or the District, employee of a unit in
the Federation, resident in the Federation. -/
def byUnit : Norm Filing Nat :=
  { source := src "čl. 9 st. 3",
    scope := fun s => (s.seat = .rs ∨ s.seat = .brcko) ∧ s.inUnit = true ∧ s.residentFed = true,
    deontic := .duty fun s c => c = s.unitOffice }

/-- Čl. 9 st. 4 (quoted above). Conditions encoded: seat in Republika Srpska or the District, employee resident in the Federation. -/
def byResidence : Norm Filing Nat :=
  { source := src "čl. 9 st. 4",
    scope := fun s => (s.seat = .rs ∨ s.seat = .brcko) ∧ s.residentFed = true,
    deontic := .duty fun s c => c = s.homeOffice }

/-- A firm seated in Banja Luka with a unit in Sarajevo (office 1); its employee lives in Zenica (office 2). -/
def zenica : Filing := { seat := .rs, inUnit := true, residentFed := true, homeOffice := 2, unitOffice := 1 }

/-- The raw collision. -/
theorem collide : Collide byUnit byResidence zenica :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩

theorem more_specific : MoreSpecific byUnit byResidence :=
  ⟨fun _ h => ⟨h.1, h.2.2⟩, { zenica with inUnit := false }, ⟨Or.inl rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

/-- *Lex specialis* within one act: st. 3 for the employees of the unit. -/
theorem settled : Settled byUnit byResidence :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict byUnit byResidence :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The comparison not taken: all employers and employees of st. 3 as one condition. -/
def byUnitWhole : Norm Filing Nat := { byUnit with scope := fun s => s.inUnit = true }

theorem genuine_if_compared_whole : GenuineConflict byUnitWhole byResidence :=
  ⟨zenica, ⟨Norm.applies_of_no_exceptions rfl rfl, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { zenica with residentFed := false }) rfl (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { zenica with inUnit := false }) ⟨Or.inl rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2553
