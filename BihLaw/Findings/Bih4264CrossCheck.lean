import BihLaw.Defeasible

/-!
# BIH-4264, second formalization (MH-3949)

Written from the claim and the articles alone. The Posavina law on officials' property puts the data of its čl. 8 and 17 on the web
page (čl. 20 st. 4), those of close relatives with their names among them. The state data protection law limits personal data to what
is necessary for the purpose (čl. 7 st. 1 tač. c).

Whether publishing everything with the relative's name is necessary, and whether the cantonal law is a restriction that čl. 25 st. 1
admits, are open terms: the theorem takes both as denied. Control: čl. 17 st. 3 of the cantonal law ('Svaka obrada osobnih podataka iz
Registra vrši se u skladu s važećim Zakonom o zaštiti osobnih podataka') read as making the order to publish give way.
-/

namespace BihLaw.Findings.Bih4264CrossCheck

/-- The Office (čl. 5, 6) holds in the Register a declaration on property of a person other than the office-holder. -/
structure Situation where
  /-- 'bliski srodnik': spouse or partner, child, mother, father, adoptive parent or child (čl. 4 d). -/
  closeRelative : Bool
  /-- The relative's property is separate and registered in their name, so it is declared apart and attached (čl. 8 st. 2). -/
  ownDeclaration : Bool
  /-- The controller began this processing before the state law applied (October 2025) and the two years of its čl. 116 st. 2 run. -/
  inTransition : Bool
  /-- The processing is by a 'nadležni organ' to prevent, detect or prosecute crimes, to which Part Two does not apply (čl. 5 st. 3). -/
  crimeAuthority : Bool
  deriving Repr, DecidableEq

/-- What the Office puts on the web page. The personal number is never published (čl. 17 st. 1 c) and is left out. -/
structure Conduct where
  /-- The relative's name (čl. 17 st. 1 b). -/
  name : Bool
  /-- All the declared data: property, deposits, debts, income with their sources and amounts (čl. 8 st. 1, čl. 17 st. 1 f to i). -/
  allData : Bool
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 10/26", article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25", article := article }

/-- Čl. 7 st. 1 tač. c, asked of the publication of all the declared data together with the relative's name. -/
def necessary : OpenTerm Situation :=
  { term := "ograničeni na ono što je neophodno u odnosu na svrhe za koje se obrađuju"
    source := stateSource "čl. 7 st. 1 tač. c"
    decidedBy := "the Agency for Personal Data Protection, or the court"
    why := "Necessity is weighed against the purposes of čl. 3 of the cantonal law (transparency, integrity, no unlawful enrichment)." }

/-- Čl. 25 st. 1: a special law may restrict čl. 7 if it respects the essence of the rights and is necessary and proportionate. -/
def admissibleRestriction : OpenTerm Situation :=
  { term := "ako se takvim ograničenjem poštuje suština osnovnih prava i sloboda i ako ono predstavlja neophodnu i proporcionalnu mjeru u demokratskom društvu"
    source := stateSource "čl. 25 st. 1"
    decidedBy := "the Agency for Personal Data Protection, or the court"
    why := "Essence, necessity and proportionality are judgments on the cantonal law." }

/-- Čl. 20 st. 4: "Podaci iz članaka 8. i 17. ovog Zakona biti će dostupni i objavljeni na web stranici." Čl. 8 st. 2 has the
relative's own declaration attached, čl. 17 st. 1 b its name; only the personal number is kept back. -/
def publishAll : Norm Situation Conduct :=
  { source := cantonSource "čl. 20 st. 4"
    scope := fun s => s.closeRelative = true ∧ s.ownDeclaration = true
    deontic := .duty fun _ c => c.name = true ∧ c.allData = true }

/-- Čl. 7 st. 1 tač. c: "podaci moraju biti primjereni, relevantni i ograničeni na ono što je neophodno u odnosu na svrhe za koje se
obrađuju". A relative's data with the name are personal data (čl. 4 tač. a, b), putting them on the web is processing (tač. c), and the
Office is the controller (čl. 4 tač. h; cantonal law čl. 6). The law governs every such processing, so `scope` has no condition. -/
def onlyNecessary : Norm Situation Conduct :=
  { source := stateSource "čl. 7 st. 1 tač. c"
    scope := fun _ => True
    exceptions :=
      [ { source := stateSource "čl. 25 st. 1", holds := admissibleRestriction.Holds },
        { source := stateSource "čl. 116 st. 2", holds := fun s => s.inTransition = true },
        { source := stateSource "čl. 5 st. 3", holds := fun s => s.crimeAuthority = true } ]
    deontic := .duty fun s c => c.name = true → c.allData = true → necessary.Holds s }

/-- The Office publishes in 2027 the separate declaration of an office-holder's adult child. The Register is new: the cantonal law
applies from 1 January 2027. The Office checks declarations and prosecutes no crimes (čl. 18 st. 5 sends these to the prosecutor). -/
def witness : Situation :=
  { closeRelative := true, ownDeclaration := true, inTransition := false, crimeAuthority := false }

theorem state_applies (h : ¬ admissibleRestriction.Holds witness) : onlyNecessary.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [onlyNecessary, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h
  · exact fun h => nomatch h
  · exact fun h => nomatch h

/-- **BIH-4264.** If it is not necessary to publish all the relative's data by name, and the cantonal law is no restriction that čl. 25
st. 1 admits, the Office cannot keep both. Laws of two legal orders, neither giving way in words: no rule settles the pair. -/
theorem conflict (hn : ¬ necessary.Holds witness) (hr : ¬ admissibleRestriction.Holds witness) :
    GenuineConflict publishAll onlyNecessary :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, state_applies hr, fun _ h => hn (h.2 h.1.1 h.1.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the publication is necessary, nothing collides. -/
theorem no_collision_if_necessary (s : Situation) (h : necessary.Holds s) : ¬ Collide publishAll onlyNecessary s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, fun _ _ => h⟩

/-- Control: where čl. 25 st. 1 admits the restriction, nothing collides. -/
theorem no_collision_if_restriction (s : Situation) (h : admissibleRestriction.Holds s) : ¬ Collide publishAll onlyNecessary s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: čl. 17 st. 3, "Svaka obrada osobnih podataka iz Registra vrši se u skladu s važećim Zakonom o zaštiti osobnih podataka
Bosne i Hercegovine", read as a clause by which the order to publish gives way to the state law. The pair is then settled. The words
reach every processing of the Register, and publishing is one; against it, čl. 20 st. 4 is a later and unconditional sentence. -/
def publishAllSubjectToStateLaw : Norm Situation Conduct :=
  { publishAll with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" }

theorem settled_if_data_protection_clause_governs : Settled onlyNecessary publishAllSubjectToStateLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

theorem no_conflict_if_data_protection_clause_governs :
    ¬ GenuineConflict publishAllSubjectToStateLaw onlyNecessary :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_if_data_protection_clause_governs) h

end BihLaw.Findings.Bih4264CrossCheck
