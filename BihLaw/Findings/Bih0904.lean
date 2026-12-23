import BihLaw.Findings.Bih0903

/-!
# BIH-0904: the craftsman's decision on entry in the court register (Kanton Sarajevo)

Kanton Sarajevo, Zakon o prostornom uređenju Kantona Sarajevo (Službene novine Kantona Sarajevo 24/17, 1/18), čl. 115 st. 1 tač. a.
The registers, the decisions each person can obtain, the readings of 'sudski registar' and the federal provisions they come from
are in `BihLaw/Findings/Bih0903.lean`. Formalized in MH-846; the finding rests on the literal reading (`Reading.literal`).
čl. 115 st. 2 has an express exception for one contractor only, the self-builder, so the act did consider who owes the documents.
-/

namespace BihLaw.Findings.Bih0904

open BihLaw
open BihLaw.Findings.Bih0903 (Situation Decision Reading Status Contractor Keeps craftsmanBuilding craftsman_cannot_keep
  registered_can_keep)

def src : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article := "čl. 115 st. 1 tač. a" }

/-- čl. 109 st. 3: 'Građenjem građevina mogu se baviti fizička lica registrovana za obavljanje te djelatnosti, i to za stambene i
stambeno-poslovne objekte bruto razvijene površine do 400 m2 i za zahvate u prostoru u skladu sa odredbama u članu 69. ovog zakona.' -/
def naturalMay (s : Situation) : Prop :=
  (s.works = .residential ∧ s.grossArea ≤ 400) ∨ s.works = .listedWithoutPermit

/-- čl. 109 st. 4: 'kada je investitor fizičko lice, može sam graditi za svoje potrebe stambeni objekat bruto površine do 200 m2'. -/
def SelfBuilder (s : Situation) : Prop :=
  s.contractor.status.Natural ∧ s.ownNeeds = true ∧ s.works = .residential ∧ s.grossArea ≤ 200

/-- čl. 115 st. 1: 'Izvođač na gradilištu mora imati slijedeću dokumentaciju: a) rješenje o upisu u sudski registar; …'.

Conditions encoded: the 'izvođač' of čl. 109 st. 1 ('pravno i fizičko lice registrovano za obavljanje te djelatnosti'), a natural
person within čl. 109 st. 3, or the self-builder of čl. 109 st. 4, whom čl. 115 st. 2 calls 'izvođač' too. Exception: čl. 115 st. 2
('Izuzetno od stava (1) ovog člana, izvođač iz člana 109. stav (4) ovog zakona, na gradilištu mora imati sljedeću dokumentaciju')
gives the self-builder a list without the decision. The condition of čl. 109 st. 2 on legal persons (an engineer employed) is not
modelled: it does not touch natural persons. -/
def siteDocument (r : Reading) : Norm Situation (List Decision) :=
  { source := src
    scope := fun s => Contractor naturalMay s ∨ SelfBuilder s
    exceptions := [{ source := { src with article := "čl. 115 st. 2" }, holds := SelfBuilder }]
    deontic := .duty (Keeps r) }

/-- The duty governs a craftsman building a house of 300 m2 in Ilidža for a client (čl. 109 st. 1 and 3; no self-builder), and
nothing the craftsman can keep on site meets it: the court makes no decision on the entry of a craftsman. -/
theorem defect : ImpossibleDuty (siteDocument .literal) := by
  refine (impossibleDuty_iff (n := siteDocument .literal) rfl).2 ⟨craftsmanBuilding 300, ⟨?_, ?_⟩, ?_⟩
  · exact .inl ⟨.inr .craftsman, rfl, fun _ => .inl ⟨rfl, by decide⟩⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact absurd hh.2.1 (by decide)
  · exact craftsman_cannot_keep rfl

/-- Control: on either looser reading every contractor the duty governs can meet it. -/
theorem meetable {r : Reading} (hr : r ≠ .literal) : ¬ ImpossibleDuty (siteDocument r) :=
  not_impossibleDuty_of_meetable (n := siteDocument r) rfl fun _ h => by
    cases h.1 with
    | inl hc => exact registered_can_keep hr hc.1
    | inr hb => exact absurd hb (h.2 _ (List.Mem.head _))

end BihLaw.Findings.Bih0904
