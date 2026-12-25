import BihLaw.Defeasible

/-!
# BIH-2160 (rejected): finishing school in an educational institution past 23: may be allowed (FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 163 st. 3) vs stay only until 23 (čl. 164 st. 6), čl. 163 st. 4 naming čl. 164 st. 4

Službene novine Federacije BiH 7/14, 74/20. Formalized in MH-1607.

* Čl. 163 st. 3: "Kada se maloljetnik nalazi u završnom razredu škole ili pri kraju stručnog usavršavanja, a otpuštanjem iz ustanove u kojoj se mjera
  izvršava onemogućio bi se završetak školovanja ili stručnog osposobljavanja, ustanova može, na molbu maloljetnika, omogućiti završetak školovanja
  ili stručnog osposobljavanja."
* Čl. 163 st. 4: "U slučaju iz stava (3) ovog člana na maloljetnika se ne primjenjuju odredbe člana 164. stav (4) i člana 169. stav (4) ovog zakona."
* Čl. 164 st. 4: "Maloljetnik kojem je izrečena ova odgojna mjera ima ista prava i obaveze kao i ostali maloljetnici u odgojnoj ustanovi, …"
* Čl. 164 st. 6: "Osoba kojoj je izrečena zavodska mjera upućivanje u odgojnu ustanovu može u njoj ostati do navršene 23. godine."
* Čl. 169 st. 4: "Osoba kojoj je izrečena zavodska mjera upućivanje u odgojno-popravni dom u njemu može ostati do navršene 23. godine."

**Why it is no defect of substance.** 'stav (4)' in the first reference is a slip for st. 6, and the act itself shows it: the second provision
the sentence names, čl. 169 st. 4, is the age limit of the home, word for word the rule of čl. 164 st. 6 for the institution; and lifting the equal rights of
čl. 164 st. 4 has nothing to do with staying on to finish school. Read so, st. 4 is an exception to the age limit in every case of st. 3
(`not_genuine`). It was decided in the same way for a wrong paragraph number in BIH-1086.

**The other readings.**
* The number is meant as printed. Then the legislator chose which limits fall away and kept čl. 164 st. 6, so st. 3 lets a person of the
  educational institution finish school only up to 23 (`not_genuine_if_meant`).
* A conflict appears only if the number is taken as printed and st. 3 is still read as reaching past 23 in the institution (`conflict_if_both`).
  But only st. 4 shows that st. 3 reaches past 23 at all, so this uses the paragraph for one half and disregards it for the other. Not taken.
-/

namespace BihLaw.Findings.Bih2160

open BihLaw

inductive Institution where
  /-- 'odgojna ustanova' (čl. 41, 164) -/
  | educational
  /-- 'odgojno-popravni dom' (čl. 42, 169) -/
  | correctionalHome
  deriving DecidableEq, Repr

/-- A person whose institutional measure is being executed. -/
structure Resident where
  place : Institution
  /-- completed years -/
  age : Nat
  /-- in the last year of school or at the end of training -/
  lastYear : Bool
  /-- release would prevent finishing it -/
  releasePrevents : Bool
  /-- the person asked to finish -/
  asked : Bool
  deriving Repr

/-- The case of čl. 163 st. 3. -/
def Finishing (p : Resident) : Prop := p.lastYear = true ∧ p.releasePrevents = true ∧ p.asked = true

inductive Decision where
  | stay
  | release
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- Čl. 163 st. 3 (quoted above). Conditions encoded: last year of school or end of training; release would prevent finishing; the request. Allowed:
letting the person stay. -/
def finishSchool : Norm Resident Decision :=
  { source := src "čl. 163 st. 3"
    scope := Finishing
    deontic := .permission fun _ d => d = .stay }

/-- Čl. 164 st. 6 (quoted above), without the exception. Condition encoded: the educational institution. Compliant: no stay from 23 on. -/
def ageLimitPrinted : Norm Resident Decision :=
  { source := src "čl. 164 st. 6"
    scope := fun p => p.place = .educational
    deontic := .duty fun p d => d = .stay → p.age < 23 }

/-- Čl. 164 st. 6 with the exception of čl. 163 st. 4, its reference read as corrected. -/
def ageLimit : Norm Resident Decision :=
  { ageLimitPrinted with exceptions := [{ source := src "čl. 163 st. 4", holds := Finishing }] }

/-- The rejection: wherever čl. 163 st. 3 applies, its st. 4 takes the person out of the age limit. -/
theorem not_genuine : ¬ GenuineConflict finishSchool ageLimit := by
  intro ⟨p, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨{ source := src "čl. 163 st. 4", holds := Finishing }, by simp [ageLimit], h.1.1.1⟩) h

/-- Čl. 163 st. 3 if st. 4 names on purpose which limits fall away: the age limit of the educational institution stays. -/
def finishSchoolWithin : Norm Resident Decision :=
  { finishSchool with deontic := .permission fun p d => d = .stay ∧ (p.place = .educational → p.age < 23) }

/-- With the printed number meant, nothing collides either. -/
theorem not_genuine_if_meant : ¬ GenuineConflict finishSchoolWithin ageLimitPrinted :=
  fun ⟨_, ⟨_, ha, _, hp, hn⟩, _⟩ => hn fun _ => hp.2 ha.1

/-- In the last year of school in an educational institution, just 23. -/
def witness : Resident := { place := .educational, age := 23, lastYear := true, releasePrevents := true, asked := true }

/-- Control: only a reading that lets st. 3 reach past 23 and also keeps the printed number gives a conflict. -/
theorem conflict_if_both : GenuineConflict finishSchool ageLimitPrinted :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .stay, rfl,
      fun h => absurd (h rfl) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with place := .correctionalHome }) ⟨rfl, rfl, rfl⟩ (fun h => Institution.noConfusion h))
      (not_moreSpecific_of (t := { witness with lastYear := false }) rfl (fun h => Bool.noConfusion h.1))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

end BihLaw.Findings.Bih2160
