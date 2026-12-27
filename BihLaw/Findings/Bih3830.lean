import BihLaw.Defeasible

/-!
# BIH-3830: an amended return the Brčko Tax Administration asks for after the first one or after the end of the year: not allowed (Zakon o Poreznoj upravi čl. 26 st. 4) and obligatory (čl. 26 st. 5)

Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 11/20. Formalized in MH-78.

* čl. 26 st. 4: "Izmijenjena porezna prijava može se podnijeti samo jednom za obračunski period na koji se prijava odnosi, a najkasnije do kraja
  godine u kojoj je rok za podnošenje porezne prijave."
* čl. 26 st. 5: "Ukoliko porezni obveznik primi obavještenje od Porezne uprave o napravljenoj greški ili propustu u ranije podnesenoj poreznoj
  prijavi, dužan je izmijenjenu poreznu prijavu podnijeti u skladu s obavještenjem."

**Two ways to write st. 4**, and *lex specialis* turns on the choice (`docs/method/formalizing.md`, "A ban on acting only for a certain reason", the
same question):
* as a ban in the cases it closes, an amended return already filed or the year over (`banned`). The conditions cross with those of st. 5, and the
  conflict is genuine (`conflict`). For it: st. 5 says who must file and why, nothing of number or time, and is met within the limits when the notice
  comes in time and no amended return was filed; the act writes 'izuzetno' where it excepts (čl. 4 st. 6, 14 st. 2, 57 st. 11), not here.
* as a limit on every amended return (`limit`). St. 5 is then the narrower rule and prevails (`settled_if_general_limit`). For it: st. 4 names the
  amended return without distinction, and st. 5 follows it with an unconditional duty.
No words of the act choose between them.
-/

namespace BihLaw.Findings.Bih3830

open BihLaw

/-- A taxpayer who has filed a return for a period. -/
structure Taxpayer where
  /-- the Tax Administration has notified the taxpayer of an error or omission in that return (st. 5) -/
  notified : Bool
  /-- amended returns already filed for the period -/
  amendedBefore : Nat
  /-- the year in which the return was due is over -/
  yearOver : Bool

/-- Whether the taxpayer now files an amended return. -/
inductive Act where
  | files
  | doesNotFile
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20", article }

/-- The cases st. 4 closes. -/
def Closed (s : Taxpayer) : Prop := 1 ≤ s.amendedBefore ∨ s.yearOver = true

/-- Čl. 26 st. 4 as a ban: an amended return was already filed for the period, or the year is over. Compliant: no further amended return. -/
def banned : Norm Taxpayer Act :=
  { source := src "čl. 26 st. 4", scope := Closed, deontic := .duty fun _ a => a = .doesNotFile }

/-- Čl. 26 st. 4 as a limit on every amended return: whoever files one files the first, within the year. -/
def limit : Norm Taxpayer Act :=
  { source := src "čl. 26 st. 4", scope := fun _ => True, deontic := .duty fun s a => a = .files → ¬ Closed s }

/-- Čl. 26 st. 5. Condition: a notice of an error or omission in the return filed. Compliant: an amended return is filed. -/
def mustFile : Norm Taxpayer Act :=
  { source := src "čl. 26 st. 5", scope := fun s => s.notified = true, deontic := .duty fun _ a => a = .files }

theorem unsettled : ¬ Settled banned mustFile ∧ ¬ Settled mustFile banned :=
  unsettled_within_act_of_incomparable rfl
    -- a second amended return on the taxpayer's own motion
    (not_moreSpecific_of (t := ⟨false, 1, false⟩) (Or.inl (Nat.le_refl 1)) Bool.noConfusion)
    -- a notice within the year, no amended return yet
    (not_moreSpecific_of (t := ⟨true, 0, false⟩) rfl (fun h => h.elim (fun h => absurd h (by decide)) Bool.noConfusion))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a taxpayer corrected the return for 2024 in May 2025. In February 2026 the Tax Administration notifies the taxpayer of
another error in it. St. 5 obliges the taxpayer to file an amended return; st. 4 allows only one, and only until 31 December 2025. -/
theorem conflict : GenuineConflict banned mustFile :=
  ⟨⟨true, 1, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl (Nat.le_refl 1)), Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Act.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled⟩

/-- Either limit is enough: a first amended return asked for after the year is over collides too. -/
theorem collide_after_year (n : Nat) : Collide banned mustFile ⟨true, n, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Act.noConfusion (h.1.symm.trans h.2)⟩

/-- The other way to write st. 4: st. 5 is the special rule and prevails. -/
theorem settled_if_general_limit : Settled mustFile limit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, 0, false⟩, trivial, Bool.noConfusion⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a notice within the year, with no amended return filed before, can be obeyed on either way of writing st. 4. -/
theorem apart_in_time (s : Taxpayer) (h : ¬ Closed s) : ¬ Collide banned mustFile s ∧ ¬ Collide limit mustFile s :=
  ⟨fun hc => h hc.1.1, fun hc => hc.2.2 .files ⟨fun _ => h, rfl⟩⟩

end BihLaw.Findings.Bih3830
