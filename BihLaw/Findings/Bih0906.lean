import BihLaw.Findings.Bih0903

/-!
# BIH-0906: the craftsman's decision on entry in the court register (Tuzlanski kanton)

Tuzlanski kanton, Zakon o prostornom uređenju i građenju (Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17,
22/22, 20/23, 7/26), čl. 127, first indent.
The registers, the decisions each person can obtain, the readings of 'sudski registar' and the federal provisions they come from
are in `BihLaw/Findings/Bih0903.lean`. Formalized in MH-846; the finding rests on the literal reading (`Reading.literal`).
-/

namespace BihLaw.Findings.Bih0906

open BihLaw
open BihLaw.Findings.Bih0903 (Situation Decision Reading Status Contractor Keeps craftsmanBuilding craftsman_cannot_keep
  registered_can_keep)

def src : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article := "čl. 127" }

/-- čl. 94 st. 3: 'Građenjem građevina mogu se baviti fizičke osobe registrirane za obavljanje te djelatnosti i to za individualne
stambene i stambeno - poslovne objekte korisne površine do 300m2 ili pomoćne objekte korisne površine do 150m2.' -/
def naturalMay (s : Situation) : Prop :=
  (s.works = .residential ∧ s.usefulArea ≤ 300) ∨ (s.works = .auxiliary ∧ s.usefulArea ≤ 150)

/-- čl. 127: 'Izvođač na gradilištu mora imati sljedeću dokumentaciju: - rješenje o upisu u sudski registar, …'.

Conditions encoded: the 'izvođač' of čl. 94 st. 1 ('pravna i fizička osoba registrirana za obavljanje te djelatnosti'), a natural
person within čl. 94 st. 3. No exception is written. The condition of čl. 94 st. 2 on legal persons (staff employed) is not modelled:
it does not touch natural persons. -/
def siteDocument (r : Reading) : Norm Situation (List Decision) :=
  { source := src
    scope := Contractor naturalMay
    deontic := .duty (Keeps r) }

/-- The duty governs a craftsman building an individual dwelling of 200 m2 useful area in Gradačac for a client (čl. 94 st. 1 and 3),
and nothing the craftsman can keep on site meets it: the court makes no decision on the entry of a craftsman. -/
theorem defect : ImpossibleDuty (siteDocument .literal) := by
  refine (impossibleDuty_iff (n := siteDocument .literal) rfl).2 ⟨craftsmanBuilding 200, ⟨?_, ?_⟩, ?_⟩
  · exact ⟨.inr .craftsman, rfl, fun _ => .inl ⟨rfl, by decide⟩⟩
  · intro e he
    cases he
  · exact craftsman_cannot_keep rfl

/-- Control: on either looser reading every contractor the duty governs can meet it. -/
theorem meetable {r : Reading} (hr : r ≠ .literal) : ¬ ImpossibleDuty (siteDocument r) :=
  not_impossibleDuty_of_meetable (n := siteDocument r) rfl fun _ h => registered_can_keep hr h.1.1

end BihLaw.Findings.Bih0906
