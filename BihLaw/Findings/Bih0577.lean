import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0577: recognising in full a vježbenički staž done abroad whose programme does not substantially depart from the Posavski one: the minister may (Županija Posavska, Zakon o zdravstvenoj zaštiti čl. 77a st. 1) vs the worker must always renew the general part (Pravilnik 9/13 čl. 7 st. 1 and 3)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). čl. 77a was inserted by 1/13 čl. 8 (in force
in February 2013); neither 13/19 nor 7/26 changes it. The minister's Pravilnik o uvjetima i načinu priznavanja
vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je
obavljen i položen u inozemstvu (Narodne novine Županije Posavske 9/13, issue of 20 November 2013; adopted 'Na temelju
članka 77a.', i.e. its st. 5; in force on the eighth day after publication, čl. 12; no amending act to 14/26). Both govern
together since the rulebook entered into force. Formalized in MH-628; the appeal against the same recognition is
BIH-0465.

Law čl. 77a st. 1: 'Županijski ministar zdravstva može vježbenički staž obavljen u inozemstvu priznati u cijelosti ili
djelomice, ako program vježbeničkog staža proveden u inozemstvu bitno ne odstupa od programa koji je važeći na
teritoriju Županije Posavske.' St. 3 (the professional exam): '… može priznati i položen stručni ispit u inozemstvu,
izuzev osnova ustavnoga sustava Bosne i Hercegovine i Federacije, kao i organizacije zdravstvene zaštite i zdravstvenoga
osiguranja u Federaciji, …'. St. 5: 'Županijski će ministar zdravstva pravilnikom urediti uvjete i način priznavanja
vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je
obavljen i položen u inozemstvu.'
Rulebook čl. 7 st. 1: 'Zdravstvenom djelatniku može biti priznat cijeli, odnosno dio vježbeničkog staža iz stručnog
dijela obavljenog u inozemstvu, pod uvjetima i na način propisan odredbama članka 5. i 6. ovog Pravilnika.' St. 3:
'Zdravstveni djelatnik koji je vježbenički staž obavio u inozemstvu, a plan i program obavljenog vježbeničkog staža bitno
ne odstupa od plana i programa iz člana 4. Pravilnika, u obavezi je obnoviti samo opći dio staža koji se odnosi na
"Osnove ustavnog sustava Bosne i Hercegovine i Federacije Bosne i Hercegovine, kao i organizacije zdravstvene zaštite i
zdravstvenog osiguranja u Federaciji Bosne i Hercegovine".' čl. 10: requests made before the rulebook entered into force
are decided under the earlier rules.

Modelling choices.
* Situation: a request to the cantonal minister to recognise a vježbenički staž done abroad by a health worker of
  higher or secondary education (rulebook čl. 1, čl. 5 st. 1; law čl. 77a st. 5); whether its programme does not
  substantially depart from the one in force in the Županija (law st. 1; rulebook čl. 4, čl. 7 st. 3: the same test);
  whether the request was made before the rulebook entered into force (rulebook čl. 10, an exception to it). Conduct:
  whether the staž is recognised in full, its general part included, so that nothing of it is left to renew.
* Reading: 'u cijelosti' in law st. 1 is the whole staž, general part included. The law carves the constitutional and
  organisational subjects out of the recognition of the exam (st. 3, 'izuzev osnova ustavnoga sustava …') and not out of
  the recognition of the staž (st. 1).
* Rulebook čl. 7 st. 3 obliges exactly the worker whose programme does not substantially depart to renew the general
  part; read with st. 1 ('cijeli, odnosno dio vježbeničkog staža iz stručnog dijela': only the professional part is
  recognised). Encoded as a duty on the recognition: the general part is not recognised. Rulebook čl. 9 st. 2 ('priznat
  cijeli vježbenički staž i stručni ispit') speaks of the whole exam too, which law st. 3 never allows to be recognised
  whole; it is read as the whole professional part, as čl. 7 st. 1 words it.
* Law st. 1 is a permission to the minister ('može … priznati u cijelosti'). Cantonal bylaw against cantonal law,
  neither yields: `unsettled_of_rank_ne`. Whether st. 5's 'uvjete i način' lets the rulebook remove one of the two
  outcomes st. 1 names is the question the finding answers no to (see the finding's `explanation`).
-/

namespace BihLaw.Findings.Bih0577

/-- A request to recognise a vježbenički staž done abroad. -/
structure Request where
  /-- The request concerns a vježbenički staž done abroad (law čl. 77a st. 1; rulebook čl. 1, čl. 5). -/
  stazAbroad : Bool
  /-- The health worker has completed higher or secondary (not university) education (rulebook čl. 1, čl. 5 st. 1). -/
  higherOrSecondary : Bool
  /-- The programme of the staž done abroad does not substantially depart from the one in force in the Županija (law
  čl. 77a st. 1; rulebook čl. 4, čl. 7 st. 3). -/
  programmeMatches : Bool
  /-- The request was made before the rulebook entered into force (rulebook čl. 10). -/
  requestBeforeRulebook : Bool
  deriving Repr

/-- What the recognition decides. -/
structure Conduct where
  /-- The staž is recognised in full, its general part included: nothing is left to renew. -/
  recognisedInFull : Bool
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
def earlierRequest : Exception Request :=
  { source := rulebookSrc "čl. 10", holds := fun r => r.requestBeforeRulebook = true }

/-- Law čl. 77a st. 1: "Županijski ministar zdravstva može vježbenički staž obavljen u inozemstvu priznati u cijelosti
ili djelomice, ako program vježbeničkog staža proveden u inozemstvu bitno ne odstupa od programa koji je važeći na
teritoriju Županije Posavske."

Conditions encoded: a staž done abroad whose programme does not substantially depart. Allowed: recognition in full. -/
def mayRecogniseInFull : Norm Request Conduct :=
  { source := lawSrc "čl. 77a st. 1"
    scope := fun r => r.stazAbroad = true ∧ r.programmeMatches = true
    deontic := .permission fun _ c => c.recognisedInFull = true }

/-- Rulebook čl. 7 st. 3: "Zdravstveni djelatnik koji je vježbenički staž obavio u inozemstvu, a plan i program
obavljenog vježbeničkog staža bitno ne odstupa od plana i programa iz člana 4. Pravilnika, u obavezi je obnoviti samo
opći dio staža …", with st. 1: "Zdravstvenom djelatniku može biti priznat cijeli, odnosno dio vježbeničkog staža iz
stručnog dijela obavljenog u inozemstvu …".

Conditions encoded: a staž done abroad by a health worker of higher or secondary education whose programme does not
substantially depart. Exception: a request made before the rulebook (čl. 10). Compliant: the general part is not
recognised (the worker renews it), so the staž is not recognised in full. -/
def mustRenewGeneralPart : Norm Request Conduct :=
  { source := rulebookSrc "čl. 7 st. 1 and 3"
    scope := fun r => r.stazAbroad = true ∧ r.higherOrSecondary = true ∧ r.programmeMatches = true
    exceptions := [earlierRequest]
    deontic := .duty fun _ c => c.recognisedInFull = false }

/-- Witness: a nurse with a recognised Croatian secondary-school certificate did the internship in Croatia under a
programme that does not substantially depart from the Posavski one, and asks the minister in 2026 to recognise it. -/
def witness : Request :=
  { stazAbroad := true, higherOrSecondary := true, programmeMatches := true, requestBeforeRulebook := false }

theorem renew_applies : mustRenewGeneralPart.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [mustRenewGeneralPart, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact Bool.noConfusion h

theorem collide : Collide mayRecogniseInFull mustRenewGeneralPart witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, renew_applies, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a nurse whose internship in Croatia followed a programme that does not substantially depart
from the Posavski one asks the minister to recognise it. Law čl. 77a st. 1 lets the minister recognise it in full; the
rulebook made under st. 5 lets only the professional part be recognised and obliges exactly this worker to renew the
general part (čl. 7 st. 1 and 3). The rulebook forbids the full recognition the law allows. It is a bylaw of the law of
the same canton and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict mayRecogniseInFull mustRenewGeneralPart :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a partial recognition (the professional part) honours both; the law allows it too ('ili djelomice'). -/
theorem partial_lawful : mustRenewGeneralPart.deontic = .duty (fun _ c => c.recognisedInFull = false) ∧
    (⟨false⟩ : Conduct).recognisedInFull = false := ⟨rfl, rfl⟩

/-- Control: a request made before the rulebook entered into force is decided under the earlier rules (rulebook
čl. 10); nothing collides. -/
theorem no_collision_earlier_request (r : Request) (h : r.requestBeforeRulebook = true) :
    ¬ Collide mayRecogniseInFull mustRenewGeneralPart r :=
  not_collide_of_defeated_right ⟨earlierRequest, by simp [mustRenewGeneralPart], h⟩

/-- Control: a programme that departs substantially: the law allows no recognition under st. 1 and the rulebook's
duty does not govern; nothing collides. -/
theorem no_collision_departing (r : Request) (h : r.programmeMatches = false) :
    ¬ Collide mayRecogniseInFull mustRenewGeneralPart r := by
  intro ⟨⟨⟨_, hp⟩, _⟩, _, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

end BihLaw.Findings.Bih0577
