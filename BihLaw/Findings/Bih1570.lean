import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1570: whether the FBiH appointments law applies in Zapadnohercegovački kanton: it stops applying there (ŽZH appointments law čl. 18) vs it applies at all levels of government, cantons included (FBiH appointments law čl. 1 st. 2)

Formalized in MH-1085; the shape of BIH-1341 (employees law). "ZIM" is the Zakon o ministarskim, vladinim i drugim imenovanjima u
Županiji Zapadnohercegovačkoj, "ZMVI" the FBiH Zakon o ministarskim, vladinim i drugim imenovanjima.

ZIM:
* čl. 18: 'Danom stupanja na snagu ovog Zakona u Županiji Zapadnohercegovačkoj prestaje se primjenjivati Zakon o ministarskim,
  vladinim i drugim imenovanjima Federacije Bosne i Hercegovine („Službene novine Federacije Bosne i Hercegovine“; broj: 12/03 i
  34/03).' In force 8. 1. 2013 (čl. 19).
* čl. 1 st. 2: it applies in the canton 'uključujući općine i gradove'.

ZMVI:
* čl. 1 st. 2: 'Ovaj zakon primjenjuje se na svim nivoima vlasti u Federaciji Bosne i Hercegovine (…), uključujući kantone, općine i
  gradove.'
* čl. 6 st. 1: 'Odgovorni javni službenik ima konačnu odgovornost da osigura da se sva imenovanja izvrše u skladu sa odredbama ovog
  zakona, kao i da osigura da se nijedno konačno imenovanje u regulirane organe ne izvrši ukoliko nisu primijenjene odredbe ovog
  zakona.'
* čl. 2 st. 1 tač. 1.5: a 'regulirani organ' is one (i) in which the authorities have a legal interest, (ii) which 'nije obuhvaćen
  Zakonom o državnoj službi niti je izričito izuzet navedenim zakonima' and (iii) to which they have the lawful right to appoint.
* čl. 4 with čl. 3 st. 2: 'imenovanja na najviše tri mjeseca koja se ne mogu ponoviti' are exempt from the principles.

Modelling choices.
* Situation: one appointment to a body. Conduct: whether the responsible official applies the ZMVI to it.
* Čl. 1 st. 2 states the ZMVI's field; read with čl. 6 st. 1 it binds the official to apply it to a final appointment to a regulated body.
  The three points of the definition are encoded, and the short appointments of čl. 4 are its exception.
* Čl. 18 speaks to everyone in the canton who would otherwise apply the ZMVI; compliant is not applying it. It names 12/03 and 34/03;
  65/13 amended that law and made no new one, so čl. 18 is read as covering the law as amended.
* That an official can often satisfy the ZMVI's contents while following the ZIM (an adaptation of it) does not meet čl. 6 st. 1, which
  asks that its provisions be applied. The two laws also ask for different steps: ZMVI čl. 8 st. 1 has the vacancy advertised in the
  Službene novine Federacije BiH, ZIM čl. 8 st. 1 in the canton's gazette.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text yields: ZIM čl. 17 st. 1 reads the
  ZIM together with the federal laws not contrary to it, but čl. 18 shuts out the ZMVI by name; ZMVI čl. 18 st. 1 keeps the
  Federation's and the State's laws only where they are not contrary to it.
* Whether the Federation could bind the cantons in this matter is not decided by any text read; the ZMVI is taken as in force as long as
  the Constitutional Court of FBiH has not found otherwise (as in BIH-1341).
-/

namespace BihLaw.Findings.Bih1570

open BihLaw

def zimSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20", article }

def zmviSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- An appointment by a public authority. -/
structure Appointment where
  /-- Made by an authority of the canton, its cities or municipalities (ZIM čl. 1 st. 2, 18). -/
  inCanton : Bool
  /-- ZMVI čl. 2 st. 1 tač. 1.5 (i): the authorities have a legal interest in the body. -/
  legalInterest : Bool
  /-- (ii): the civil service law covers the body or expressly exempts it. -/
  civilServiceLaw : Bool
  /-- (iii): the authorities have the lawful right to appoint to it. -/
  rightToAppoint : Bool
  /-- ZMVI čl. 4: for at most three months and not repeated. -/
  short : Bool
  /-- The day of the appointment, `YYYYMMDD`. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Whether the official applies the ZMVI to the appointment. -/
structure Handling where
  appliesZmvi : Bool
  deriving DecidableEq, Repr

/-- 'Regulirani organ', ZMVI čl. 2 st. 1 tač. 1.5: (i), (ii) and (iii) together. -/
def regulated (a : Appointment) : Prop :=
  a.legalInterest = true ∧ a.civilServiceLaw = false ∧ a.rightToAppoint = true

/-- ZIM čl. 18 (quoted above). Conditions encoded: in the canton; from 8. 1. 2013. Compliant: the ZMVI is not applied. -/
def cantonal : Norm Appointment Handling :=
  { source := zimSource "čl. 18"
    enacted := 20130108
    scope := fun a => a.inCanton = true ∧ 20130108 ≤ a.day
    deontic := .duty fun _ h => h.appliesZmvi = false }

/-- ZMVI čl. 1 st. 2 with čl. 6 st. 1 (quoted above). Conditions encoded: a regulated body (tač. 1.5), at any level of government in the
Federation (so every situation here); from 26. 2. 2003 (čl. 20). Exception: short appointments (čl. 3 st. 2, 4). Compliant: the ZMVI
is applied. -/
def federal : Norm Appointment Handling :=
  { source := zmviSource "čl. 1 st. 2"
    enacted := 20030226
    scope := fun a => regulated a ∧ 20030226 ≤ a.day
    exceptions := [{ source := zmviSource "čl. 4", holds := fun a => a.short = true }]
    deontic := .duty fun _ h => h.appliesZmvi = true }

/-- Every appointment in the canton to a regulated body since 8. 1. 2013, short ones aside, is a collision. -/
theorem collide (a : Appointment) (hc : a.inCanton = true) (hr : regulated a) (hs : a.short = false)
    (hd : 20130108 ≤ a.day) : Collide cantonal federal a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hd⟩, ⟨⟨hr, Nat.le_trans (by decide) hd⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [hs]
  · intro c ⟨h₁, h₂⟩
    exact Bool.noConfusion (h₁.symm.trans h₂)

/-- Witness: on 1. 9. 2026 the Government of the canton appoints, for a full term, a member of the board of a public institution the
canton founded, a body no civil service law covers. -/
def witness : Appointment :=
  { inCanton := true, legalInterest := true, civilServiceLaw := false, rightToAppoint := true, short := false, day := 20260901 }

/-- In the witness ZIM čl. 18 tells the Government to leave the ZMVI aside, and ZMVI čl. 1 st. 2 with čl. 6 st. 1 to apply it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness rfl ⟨rfl, rfl, rfl⟩ rfl (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: before 8. 1. 2013 only the ZMVI speaks. -/
theorem no_collision_before (a : Appointment) (h : a.day < 20130108) : ¬ Collide cantonal federal a :=
  fun hc => Nat.not_le_of_lt h hc.1.1.2

/-- Control: a body the civil service law covers or exempts is no regulated body, and the ZMVI asks for nothing there. -/
theorem no_collision_civil_service (a : Appointment) (h : a.civilServiceLaw = true) : ¬ Collide cantonal federal a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1.2.1)

end BihLaw.Findings.Bih1570
