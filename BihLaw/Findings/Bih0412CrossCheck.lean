import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0412, cross-check (MH-632)

Second formalization, written without reading `BihLaw.Findings.Bih0412` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-632 and the texts in `corpus/`.

**The texts.**

* USK Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik USK 21/17, 24/20), čl. 1: the conditions
  "koje treba ispunjavati kantonalna bolnica". čl. 22 st. 1: "Bolnički odjel mora raspolagati sa slijedećim
  prostorijama:" eight bullets, the third "prostoriju za pripremu i obradu i manje zahvate u skladu sa djelatnošću
  kojom se odjel bavi", the fourth "prostor za specifičnu dijagnostiku odjela". čl. 36: "Odjel za hirurgiju treba
  raspolagati prostorom površine minimalno 665 m², sa prostorijama propisanim članom 22. ovog pravilnika izuzev
  prostorija iz tačke c) i d) člana 22. ovog pravilnika."
* FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra … (Službene novine Federacije BiH 5/20; 1/26 did not
  change the articles read here), čl. 144 st. 1: "Bolnički odjel mora imati: … c) prostoriju za pripremu i obradu i
  manje zahvate u skladu sa djelatnosti kojom se odjel bavi, d) prostoriju/e za specifičnu dijagnostiku odjela, …".
  čl. 150 tač. a: a general hospital meets "opće uvjete za bolnicu iz čl. 136.-148." and "Odjel hirurških djelatnosti
  mora osigurati i:" an operating theatre and the other rooms listed: 'i' (also), so the rooms of čl. 144 stay.
* FBiH Zakon o zdravstvenoj zaštiti (46/10, 75/13), čl. 100 st. 1: a cantonal hospital meets, "pored uslova
  predviđenih za opštu i specijalnu bolnicu", the conditions of the cantonal law.

**Readings.**

* čl. 22 st. 1 of the USK rulebook marks its items with bullets, not letters. "tačke c) i d)" of čl. 36 are read as
  the third and fourth bullet: the rulebook copies the list of FBiH čl. 144 st. 1, where c) and d) are those two
  rooms, in the same order; the claim reads it so.
* 'izuzev' takes the two rooms out of the rooms the surgery department must have; read with čl. 1 (the rulebook states
  the conditions the hospital must meet), the cantonal rulebook allows the surgery department to work without them.
* FBiH rulebook čl. 137 st. 2 (cantonal hospital conditions "uređuju se kantonalnim propisom na osnovu člana 100.")
  is read with ZZZ čl. 100 st. 1 ('pored uslova predviđenih za opštu … bolnicu') and USK Zakon o uvjetima za rad
  Kantonalne bolnice čl. 5 st. 1 and čl. 6: the canton governs conditions above the general-hospital level, the
  general-hospital conditions still bind. On the other reading there is no collision (`no_collision_if_137_excludes`).

**The collision.** The surgery department of the USK Cantonal Hospital without a room for preparation, treatment and
minor procedures and without a room for specific diagnostics: allowed by čl. 36 of the cantonal rulebook; required by
FBiH čl. 144 st. 1 tač. c and d (every hospital department), which bind the cantonal hospital through ZZZ čl. 100.

**Priority.** Different legal orders, neither norm yields: `unsettled_of_order_ne`. (Inside the cantonal rulebook,
čl. 36 is the special rule over čl. 22 for the surgery department; that is not the collision claimed.)
-/

namespace BihLaw.Findings.Bih0412CrossCheck

open BihLaw

/-- A hospital department. -/
structure Situation where
  /-- the hospital is a general hospital ('opća bolnica', ZZZ čl. 98) -/
  generalHospital : Bool
  /-- the hospital is the USK Cantonal Hospital -/
  cantonalHospital : Bool
  /-- a hospital (bed) department ('bolnički odjel') -/
  hospitalDepartment : Bool
  /-- the surgery department ('Odjel za hirurgiju'; FBiH: 'Odjel hirurških djelatnosti') -/
  surgeryDepartment : Bool
  deriving Repr, DecidableEq

/-- How the department is fitted. -/
structure Conduct where
  /-- a room for preparation, treatment and minor procedures (FBiH čl. 144 st. 1 tač. c; USK čl. 22 third bullet) -/
  preparationRoom : Bool
  /-- a room for the department's specific diagnostics (tač. d; fourth bullet) -/
  diagnosticsRoom : Bool
  deriving Repr, DecidableEq

def uskPravilnik (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

def fbihPravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- The general-hospital conditions bind the hospital (FBiH čl. 150 lead-in; ZZZ čl. 100 st. 1). -/
def generalConditionsBind (s : Situation) : Prop :=
  s.generalHospital = true ∨ s.cantonalHospital = true

/-- USK Pravilnik čl. 36 (with čl. 22 st. 1). Conditions: the "Odjel za hirurgiju" of the cantonal hospital, a
hospital department. Permission: its rooms are those of čl. 22 "izuzev prostorija iz tačke c) i d)", so it may work
without those two rooms. -/
def roomsExcepted : Norm Situation Conduct :=
  { source := uskPravilnik "čl. 36"
    scope := fun s => s.cantonalHospital = true ∧ s.hospitalDepartment = true ∧ s.surgeryDepartment = true
    deontic := .permission fun _ _ => True }

/-- FBiH Pravilnik čl. 144 st. 1 tač. c, d (with ZZZ čl. 100 st. 1). Conditions: a "Bolnički odjel" of a hospital
the general-hospital conditions bind. Duty: it "mora imati" both rooms. -/
def roomsRequired : Norm Situation Conduct :=
  { source := fbihPravilnik "čl. 144 st. 1 tač. c, d"
    scope := fun s => generalConditionsBind s ∧ s.hospitalDepartment = true
    deontic := .duty fun _ c => c.preparationRoom = true ∧ c.diagnosticsRoom = true }

/-- The surgery department of the USK Cantonal Hospital. -/
def witness : Situation :=
  { generalHospital := false, cantonalHospital := true, hospitalDepartment := true, surgeryDepartment := true }

theorem collide : Collide roomsExcepted roomsRequired witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩,
    ⟨false, false⟩, trivial, by decide⟩

theorem unsettled : ¬ Settled roomsExcepted roomsRequired ∧ ¬ Settled roomsRequired roomsExcepted :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Lacking only one of the two rooms already collides: the duty needs both. -/
theorem collide_one_room : Deontic.Clash roomsExcepted.deontic roomsRequired.deontic witness :=
  ⟨⟨true, false⟩, trivial, by decide⟩

/-- The surgery department of the USK Cantonal Hospital without the room for preparation, treatment and minor
procedures and the room for specific diagnostics: the cantonal rulebook excepts both from its rooms (čl. 36); the
federal rulebook, whose general-hospital conditions bind the cantonal hospital (ZZZ čl. 100 st. 1), requires both of
every hospital department (čl. 144 st. 1 tač. c, d). Two legal orders, neither norm yields. -/
theorem conflict : GenuineConflict roomsExcepted roomsRequired :=
  ⟨witness, collide, unsettled⟩

/-- The other reading of FBiH Pravilnik čl. 137 st. 2: cantonal hospitals taken out of the federal rulebook. -/
def cantonalLeftToCanton : Exception Situation :=
  { source := fbihPravilnik "čl. 137 st. 2", holds := fun s => s.cantonalHospital = true }

theorem no_collision_if_137_excludes (s : Situation) :
    ¬ Collide roomsExcepted { roomsRequired with exceptions := [cantonalLeftToCanton] } s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 cantonalLeftToCanton (by simp) ha.1.1

end BihLaw.Findings.Bih0412CrossCheck
