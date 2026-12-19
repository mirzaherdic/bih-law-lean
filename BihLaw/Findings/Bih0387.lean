import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0387 (rejected): the Cantonal Hospital's information system "u skladu sa finansijskim mogućnostima" (čl. 13) and without qualification (čl. 66)

Unsko-sanski kanton, Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona
21/17, 24/20):

* čl. 13: "Bolnica, mora osigurati telekomunikacijske uređaje, te prema potrebi, zvučne i svjetlosne signalne
  uređaje kao i informacioni sistem u skladu sa finansijskim mogućnostima."
* čl. 66: "Kantonalna bolnica mora imati osigurane telekomunikacijske uređaje i informacioni sistem."

**The reading taken.** Both articles state duties ("mora osigurati", "mora imati osigurane"). "U skladu sa
finansijskim mogućnostima" bounds how far čl. 13's duty to provide an information system reaches; it does not grant
a permission to go without one. Nothing in čl. 13 says the hospital may lack an information system (as čl. 20 st. 4
says "može imati i" of spaces that are not required); that would be an *a contrario* argument from a qualified duty,
which the text does not support. Two duties collide only where no conduct meets both, and a hospital that provides
telecommunication devices and an information system meets both in every situation, however its means are judged
(`no_collision`, `not_genuine`). Čl. 66 is the stricter duty; it is not in conflict with the looser one.

The financial means are an open term (`finMeans`): the rejection does not depend on how it is determined. The
signalling devices "prema potrebi" of čl. 13 are not modelled (čl. 66 does not name them).
-/

namespace BihLaw.Findings.Bih0387

open BihLaw

/-- The cantonal hospital (čl. 1). Its financial means are judged by the open term below, not by a field. -/
structure Hospital where

/-- What the hospital provides. -/
structure Equipment where
  /-- "telekomunikacijske uređaje" -/
  telecom : Bool
  /-- "informacioni sistem" -/
  infoSystem : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

/-- čl. 13 "u skladu sa finansijskim mogućnostima": whether the hospital's means allow an information system. -/
def finMeans : OpenTerm Hospital :=
  { term := "u skladu sa finansijskim mogućnostima",
    source := src "čl. 13",
    decidedBy := "the hospital, and in the verification procedure the minister on the expert commission's record (čl. 92-93)",
    why := "the rulebook gives no criterion for the financial means" }

/-- čl. 13: "Bolnica, mora osigurati telekomunikacijske uređaje, … kao i informacioni sistem u skladu sa
finansijskim mogućnostima."

Conditions encoded: none beyond the hospital. Compliant: telecommunication devices, and an information system as
far as the means allow. -/
def qualified : Norm Hospital Equipment :=
  { source := src "čl. 13",
    scope := fun _ => True,
    deontic := .duty fun s c => c.telecom = true ∧ (finMeans.Holds s → c.infoSystem = true) }

/-- čl. 66: "Kantonalna bolnica mora imati osigurane telekomunikacijske uređaje i informacioni sistem."

Conditions encoded: none beyond the hospital. Compliant: telecommunication devices and an information system. -/
def unqualified : Norm Hospital Equipment :=
  { source := src "čl. 66",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.telecom = true ∧ c.infoSystem = true }

/-- Providing both meets both duties, whatever the means: the two never collide. -/
theorem no_collision (s : Hospital) : ¬ Collide qualified unqualified s := by
  intro ⟨_, _, h⟩
  exact h { telecom := true, infoSystem := true } ⟨⟨rfl, fun _ => rfl⟩, rfl, rfl⟩

/-- The rejection: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict qualified unqualified :=
  fun ⟨s, h, _⟩ => no_collision s h

end BihLaw.Findings.Bih0387
