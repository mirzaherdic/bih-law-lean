import BihLaw.Findings.Bih0903

/-!
# BIH-0905: the craftsman's decision on entry in the court register (Županija Zapadnohercegovačka)

Županija Zapadnohercegovačka, Zakon o građenju (Narodne novine Županije Zapadnohercegovačke 7/24, 23/25), čl. 62 st. 1 tač. a.
The registers, the decisions each person can obtain, the readings of 'sudski registar' and the federal provisions they come from
are in `BihLaw/Findings/Bih0903.lean`. Formalized in MH-846; the finding rests on the literal reading (`Reading.literal`).
The act names the craftsman in the definition of the contractor ('pravna ili fizička osoba (obrtnik)', čl. 24 st. 1), and uses
'sudski registar' for the register of an institution in čl. 26 st. 3 ('ustanova … ako je registrirana u sudskom registru').
-/

namespace BihLaw.Findings.Bih0905

open BihLaw
open BihLaw.Findings.Bih0903 (Situation Decision Reading Status Contractor Keeps craftsmanBuilding craftsman_cannot_keep
  registered_can_keep)

def src : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article := "čl. 62 st. 1 tač. a" }

/-- čl. 24 st. 1 and 3: the natural person is an 'obrtnik' and may build 'stambenih i stambeno-poslovnih objekata bruto razvijene
površine do 300 m2, pomoćnih objekata bruto razvijene površine do 150 m2', do 'zanatskih radova kao podizvođačkih radova izvođača reguliranih ugovorom'
and 'zahvata u prostoru u skladu sa odredbama u članku 44. ovog Zakona'. -/
def naturalMay (s : Situation) : Prop :=
  s.contractor.status = .craftsman ∧
    ((s.works = .residential ∧ s.grossArea ≤ 300) ∨ (s.works = .auxiliary ∧ s.grossArea ≤ 150) ∨
      s.works = .craftSubcontract ∨ s.works = .listedWithoutPermit)

/-- čl. 24 st. 4: 'kada je investitor fizička osoba koja gradi za svoje potrebe stambeni objekt do 150 m2 korisne površine, može
graditi sam ukoliko ima najmanje srednju stručnu spremu tehničke struke, tri godine radnog iskustva i položeni stručni ispit'. -/
def SelfBuilder (s : Situation) : Prop :=
  s.contractor.status.Natural ∧ s.ownNeeds = true ∧ s.works = .residential ∧ s.usefulArea ≤ 150 ∧ s.qualified = true

/-- čl. 62 st. 1: 'Izvođač na gradilištu mora imati: a) rješenje o upisu u sudski registar sa popisom djelatnosti za koje je
izvođač registriran, …'.

Conditions encoded: the 'izvođač' of čl. 24 st. 1 ('pravna ili fizička osoba (obrtnik) registrirana za obavljanje te djelatnosti'), a
natural person within čl. 24 st. 3, or the self-builder of čl. 24 st. 4, whom čl. 62 st. 2 calls 'izvođač' too. Exceptions: čl. 62
st. 2 ('Izuzetno od stavka (1) ovog članka, izvođač iz članka 24. stavak (4) …') gives the self-builder a list without the decision;
st. 4 applies the documentation 'na odgovarajući način' to the objects of čl. 44, taken here as leaving them outside st. 1. That the
decision must carry the list of activities is not modelled: it only asks more. The condition of čl. 24 st. 2 on legal persons (an
engineer employed) is not modelled: it does not touch natural persons. -/
def siteDocument (r : Reading) : Norm Situation (List Decision) :=
  { source := src
    scope := fun s => Contractor naturalMay s ∨ SelfBuilder s
    exceptions := [{ source := { src with article := "čl. 62 st. 2" }, holds := SelfBuilder },
      { source := { src with article := "čl. 62 st. 4" }, holds := fun s => s.works = .listedWithoutPermit }]
    deontic := .duty (Keeps r) }

/-- The duty governs a craftsman building a house of 250 m2 in Široki Brijeg for a client (čl. 24 st. 1 and 3; no self-builder, no
object of čl. 44), and nothing the craftsman can keep on site meets it: the court makes no decision on the entry of a craftsman. -/
theorem defect : ImpossibleDuty (siteDocument .literal) := by
  refine (impossibleDuty_iff (n := siteDocument .literal) rfl).2 ⟨craftsmanBuilding 250, ⟨?_, ?_⟩, ?_⟩
  · exact .inl ⟨.inr .craftsman, rfl, fun _ => ⟨rfl, .inl ⟨rfl, by decide⟩⟩⟩
  · intro e he hh
    simp only [siteDocument, List.mem_cons, List.not_mem_nil, or_false] at he
    cases he with
    | inl h => subst h; exact absurd hh.2.1 (by decide)
    | inr h => subst h; exact absurd hh (by decide)
  · exact craftsman_cannot_keep rfl

/-- Control: on either looser reading every contractor the duty governs can meet it. -/
theorem meetable {r : Reading} (hr : r ≠ .literal) : ¬ ImpossibleDuty (siteDocument r) :=
  not_impossibleDuty_of_meetable (n := siteDocument r) rfl fun _ h => by
    cases h.1 with
    | inl hc => exact registered_can_keep hr hc.1
    | inr hb => exact absurd hb (h.2 _ (List.Mem.head _))

end BihLaw.Findings.Bih0905
