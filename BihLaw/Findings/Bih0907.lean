import BihLaw.Findings.Bih0903

/-!
# BIH-0907: the craftsman's decision on entry in the court register (Hercegovačko-neretvanska županija)

Hercegovačko-neretvanska županija, Zakon o gradnji (Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25), čl. 48 tač. a.
The registers, the decisions each person can obtain, the readings of 'sudski registar' and the federal provisions they come from
are in `BihLaw/Findings/Bih0903.lean`. Formalized in MH-846; the finding rests on the literal reading (`Reading.literal`).
The act uses 'sudski registar' for the register of legal persons: the inspector asks the court for the 'brisanje pravne osobe iz
sudskog registra' (čl. 74 st. 5).
-/

namespace BihLaw.Findings.Bih0907

open BihLaw
open BihLaw.Findings.Bih0903 (Situation Decision Reading Status Contractor Keeps craftsmanBuilding craftsman_cannot_keep
  registered_can_keep)

def src : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article := "čl. 48 tač. a" }

/-- čl. 19 sets no limit on the works of a natural person. -/
def naturalMay (_ : Situation) : Prop :=
  True

/-- čl. 48: 'Izvođač na gradilištu mora imati: a) rješenje o upisu u sudski registar, …'.

Conditions encoded: the 'izvođač' of čl. 19 st. 1 ('pravna ili fizička osoba registrirana za obavljanje te djelatnosti'). No exception
is written. The licence a later regulation is to define (čl. 19 st. 8) is not modelled: it is a further condition for some works, for
legal and natural persons alike, and no register entry. -/
def siteDocument (r : Reading) : Norm Situation (List Decision) :=
  { source := src
    scope := Contractor naturalMay
    deontic := .duty (Keeps r) }

/-- The duty governs a craftsman building a dwelling house in Čapljina for a client (čl. 19 st. 1), and nothing the craftsman can keep
on site meets it: the court makes no decision on the entry of a craftsman. -/
theorem defect : ImpossibleDuty (siteDocument .literal) := by
  refine (impossibleDuty_iff (n := siteDocument .literal) rfl).2 ⟨craftsmanBuilding 200, ⟨?_, ?_⟩, ?_⟩
  · exact ⟨.inr .craftsman, rfl, fun _ => trivial⟩
  · intro e he
    cases he
  · exact craftsman_cannot_keep rfl

/-- Control: on either looser reading every contractor the duty governs can meet it. -/
theorem meetable {r : Reading} (hr : r ≠ .literal) : ¬ ImpossibleDuty (siteDocument r) :=
  not_impossibleDuty_of_meetable (n := siteDocument r) rfl fun _ h => registered_can_keep hr h.1.1

end BihLaw.Findings.Bih0907
