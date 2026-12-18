import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0465: the cantonal minister's rješenje recognising a vježbenički staž done abroad: final in the administrative procedure, only an administrative dispute lies (Županija Posavska, Zakon o zdravstvenoj zaštiti čl. 77a st. 2) vs an appeal to the Drugostupanjska upravna komisija within 15 days (Pravilnik 9/13 on recognising staž and exam done abroad, čl. 6 st. 2)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). čl. 77a was inserted by 1/13 čl. 8 (issue of
7 February 2013, in force on the eighth day after publication, 1/13 čl. 10); neither 13/19 nor 7/26 changes it (the edit
list in `scripts/corpus/amendments/` has no other entry for it). The minister's Pravilnik o uvjetima i načinu
priznavanja vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom
koji je obavljen i položen u inozemstvu (Narodne novine Županije Posavske 9/13, issue of 20 November 2013; adopted 'Na
temelju članka 77a.' of the law, i.e. its st. 5; in force on the eighth day after publication, čl. 12; no amending act
to 14/26, MH-522). Both texts govern together from the rulebook's entry into force in 2013 to this day. The Zakon o
upravnom postupku of the Federation (Službene novine Federacije BiH 2/98, 48/99, 61/22) binds the cantonal bodies
(čl. 1 st. 1). Formalized in MH-577.

Law čl. 77a st. 1: 'Županijski ministar zdravstva može vježbenički staž obavljen u inozemstvu priznati u cijelosti ili
djelomice, ako program vježbeničkog staža proveden u inozemstvu bitno ne odstupa od programa koji je važeći na
teritoriju Županije Posavske.' St. 2: 'Županijski ministar zdravstva utvrđuje rješenjem priznavanje vježbeničkog staža
iz stavka 1. ovoga članka koje je konačno u upravnom postupku i protiv kojeg se može pokrenuti upravni spor.' St. 5:
'Županijski će ministar zdravstva pravilnikom urediti uvjete i način priznavanja vježbeničkog staža i stručnog ispita
zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu.'
Rulebook čl. 5 st. 1: the Minister recognises the vježbenički staž of health workers with higher and secondary
education; čl. 6 st. 1: 'U roku od 30 dana od dana podnošenja uredno dokumentiranog zahtjeva iz članka 5. ovog
Pravilnika, Ministar donosi rješenje o priznavanju vježbeničkog staža.' St. 2: 'Protiv Rješenja iz stava 1. ovog članka
može se izjaviti žalba Drugostupanjskoj upravnoj komisiji Županije Posavske u roku od 15 dana od dana prijema.' čl. 7
st. 1: the whole or a part of the staž may be recognised. čl. 10: requests made before the rulebook entered into force
are decided under the earlier rules.
Zakon o upravnom postupku čl. 12: 'Rješenje protiv kojeg se ne može izjaviti redovno pravno sredstvo (žalba) u upravnom
postupku (konačno u upravnom postupku) …'; čl. 11 st. 1: 'Samo zakonom može se propisati da u pojedinim upravnim
stvarima žalba nije dopuštena, i to ako se na drugi način osigura zaštita prava i zakonitosti.'

Modelling choices.
* Situation: a rješenje of the cantonal minister of health on recognising a vježbenički staž done abroad (law čl. 77a
  st. 1–2; rulebook čl. 5–6); whether the health worker has higher or secondary (not university) education, the
  rulebook's scope (čl. 1, čl. 5 st. 1, and law čl. 77a st. 5); whether the request was made before the rulebook entered
  into force (rulebook čl. 10, an exception to it). Conduct: whether the health worker lodges an appeal against the
  rješenje to the Drugostupanjska upravna komisija as an ordinary legal remedy.
* Law čl. 77a st. 2 is read, with the definition in Zakon o upravnom postupku čl. 12, as excluding the appeal: a
  rješenje 'konačno u upravnom postupku' is one against which no appeal lies, and the law names the administrative
  dispute as the remedy. The law excludes it as čl. 11 st. 1 of that act allows ('Samo zakonom'). Encoded as a duty not
  to lodge an appeal (no appeal lies).
* Rulebook čl. 6 st. 2 is a permission: 'može se izjaviti žalba'.
* The rješenje of the rulebook is the law's: both are the minister's decision on recognising the staž done abroad, the
  rulebook made under čl. 77a st. 5 to regulate that very recognition. The witness is a partial recognition, which both
  texts name (law 'u cijelosti ili djelomice', rulebook čl. 7 'cijeli, odnosno dio'), so no reading of a refusal is
  needed.
* The rulebook's appeal against the minister's later rješenje on admission to the professional exam (čl. 8 st. 4) is
  not the law's recognition of an exam passed abroad (čl. 77a st. 3–4) and is not part of this claim.
* Cantonal bylaw against cantonal law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0465

/-- A rješenje of the cantonal minister on recognising a vježbenički staž done abroad. -/
structure Decision where
  /-- The rješenje decides on recognising a vježbenički staž done abroad (law čl. 77a st. 1–2; rulebook čl. 5–6). -/
  recognitionOfStazAbroad : Bool
  /-- The health worker has completed higher or secondary (not university) education (rulebook čl. 1, čl. 5 st. 1). -/
  higherOrSecondary : Bool
  /-- The request was made before the rulebook entered into force (rulebook čl. 10). -/
  requestBeforeRulebook : Bool
  deriving Repr

/-- What the health worker does. -/
structure Conduct where
  /-- They lodge an appeal against the rješenje to the Drugostupanjska upravna komisija as an ordinary legal remedy. -/
  appeals : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu",
    gazette := "Narodne novine Županije Posavske 9/13", article }

/-- Rulebook čl. 10: "Zahtjevi podnijeti za priznavanje vježbeničkog staža,odnosno stručnog ispita, prije stupanja na
snagu ovog Pravilnika, riješit će se suglasno ranijim propisima …" -/
def earlierRequest : Exception Decision :=
  { source := rulebookSrc "čl. 10", holds := fun d => d.requestBeforeRulebook = true }

/-- Law čl. 77a st. 2: "Županijski ministar zdravstva utvrđuje rješenjem priznavanje vježbeničkog staža iz stavka 1.
ovoga članka koje je konačno u upravnom postupku i protiv kojeg se može pokrenuti upravni spor.", read with Zakon o
upravnom postupku čl. 12 ("Rješenje protiv kojeg se ne može izjaviti redovno pravno sredstvo (žalba) u upravnom
postupku (konačno u upravnom postupku)").

Conditions encoded: a rješenje on recognising a vježbenički staž done abroad. Compliant: no appeal is lodged (none
lies; the remedy is the administrative dispute). -/
def finalDecision : Norm Decision Conduct :=
  { source := lawSrc "čl. 77a st. 2"
    scope := fun d => d.recognitionOfStazAbroad = true
    deontic := .duty fun _ c => c.appeals = false }

/-- Rulebook čl. 6 st. 2: "Protiv Rješenja iz stava 1. ovog članka može se izjaviti žalba Drugostupanjskoj upravnoj
komisiji Županije Posavske u roku od 15 dana od dana prijema."

Conditions encoded: the minister's rješenje on recognising a vježbenički staž done abroad (st. 1) of a health worker
with higher or secondary education. Exception: a request made before the rulebook (čl. 10). Allowed: an appeal. -/
def appealAllowed : Norm Decision Conduct :=
  { source := rulebookSrc "čl. 6 st. 2"
    scope := fun d => d.recognitionOfStazAbroad = true ∧ d.higherOrSecondary = true
    exceptions := [earlierRequest]
    deontic := .permission fun _ c => c.appeals = true }

/-- Witness: a nurse with secondary nursing school, whose internship in Croatia the minister recognised only in part in
2026. -/
def witness : Decision := { recognitionOfStazAbroad := true, higherOrSecondary := true, requestBeforeRulebook := false }

theorem appeal_applies : appealAllowed.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [appealAllowed, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact Bool.noConfusion h

theorem collide : Collide appealAllowed finalDecision witness :=
  ⟨appeal_applies, Norm.applies_of_no_exceptions rfl rfl, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a nurse who finished secondary nursing school in Croatia (diploma recognised) and did the
internship there asks the minister of health of the Županija Posavska in 2026 to recognise it. The minister recognises
only part of it (law čl. 77a st. 1, rulebook čl. 7 st. 1). Under law čl. 77a st. 2 that rješenje is final in the
administrative procedure: no appeal lies, only an administrative dispute. Under rulebook čl. 6 st. 2 the nurse may appeal to
the Drugostupanjska upravna komisija within 15 days of receipt. The rulebook allows what the law forbids. It is a bylaw
of the law of the same canton and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict appealAllowed finalDecision :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: for a health worker with university education the rulebook does not govern (the law alone does); nothing
collides. -/
theorem no_collision_university (d : Decision) (h : d.higherOrSecondary = false) :
    ¬ Collide appealAllowed finalDecision d := by
  intro ⟨⟨⟨_, hs⟩, _⟩, _, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

/-- Control: a request made before the rulebook entered into force is decided under the earlier rules (rulebook
čl. 10); nothing collides. -/
theorem no_collision_earlier_request (d : Decision) (h : d.requestBeforeRulebook = true) :
    ¬ Collide appealAllowed finalDecision d :=
  not_collide_of_defeated_left ⟨earlierRequest, by simp [appealAllowed], h⟩

end BihLaw.Findings.Bih0465
