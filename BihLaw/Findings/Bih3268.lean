import BihLaw.Defeasible

/-!
# BIH-3268: election of the municipal mayor in Kanton 10: by the council (Zakon o lokalnoj samoupravi čl. 21 st. 2) vs by the voters (Constitution of the canton čl. 67)

Formalized in MH-2260 with the situation of BIH-2272 (the same čl. 21 st. 2 against the federal Constitution) and the priority reasoning of BIH-3007 (Kanton Sarajevo).

Modelling choices.
* Situation: a municipality in the canton whose mayor is to be elected, because the term ends or because the office is vacant. Conduct: who elects.
  One office is filled by one election, so one body of electors elects.
* 'Na način utvrđen zakonom' (čl. 67) leaves the manner of the election to the law, not the electors, whom the same sentence names. So it is no `yields`. The
  reading not taken is `no_collision_if_law_chooses`.
* **Čl. 62 tač. c of the same Constitution** still makes the council responsible for the election (BIH-3252). The law agrees with it
  (`law_agrees_with_62c`), but a law that follows one provision of the Constitution is not thereby in line with another.
* **The later Constitution did not end the earlier law.** Čl. 67 has its words from Amendment IV (9/04), the law's rule is of 1998, when čl. 67 itself said
  'Općinskog načelnika bira općinsko vijeće'. No provision of the Constitution ends contrary laws, and *lex posterior* orders acts of one rank only. The
  higher rank names the norm to apply (`constitution_prevails`) and the pair is genuine for all dates (`conflict_any_dates`).
-/

namespace BihLaw.Findings.Bih3268

open BihLaw

/-- Why a mayor is to be elected. -/
inductive Occasion where
  | termEnds
  | officeVacant
  deriving Repr, DecidableEq

/-- Who elects the mayor. -/
inductive Electors where
  | council
  | voters
  deriving Repr, DecidableEq

/-- Constitution of the canton čl. 67 (Amendment IV, 9/04): "Općinskog načelnika biraju demokratskim putem, birači na neposrednim i tajnim izborima na način
utvrđen zakonom." No condition. -/
def constitution : Norm Occasion Electors :=
  { source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
                article := "čl. 67" }
    scope := fun _ => True
    deontic := .duty fun _ e => e = .voters }

/-- Law čl. 21 st. 2: "Općinskog načelnika bira općinsko vijeće dvotrećinskom većinom glasova izabranih općinskih vijećnika, na način i po postupku utvrđenom
poslovnikom vijeća u skladu sa statutom općine." St. 4, for a vacancy: "općinsko vijeće izabrat će novog općinskog načelnika u roku od 30 dana." -/
def law : Norm Occasion Electors :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 21 st. 2, 4" }
    scope := fun _ => True
    deontic := .duty fun _ e => e = .council }

/-- Every election of a mayor is a collision. -/
theorem collide (o : Occasion) : Collide constitution law o :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ he => Electors.noConfusion (he.1.symm.trans he.2)⟩

/-- The pair is genuine whatever the dates of the two texts. -/
theorem conflict_any_dates (d e : Nat) :
    GenuineConflict { constitution with enacted := d } { law with enacted := e } :=
  ⟨.termEnds,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ he => Electors.noConfusion (he.1.symm.trans he.2)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness in words: the term of the mayor of a municipality in the canton ends and the next mayor is to be elected. The law has the council elect the mayor
by two thirds, the canton's Constitution the voters. -/
theorem conflict : GenuineConflict constitution law :=
  ⟨.termEnds, collide _, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails (o : Occasion) : Prevails constitution law o :=
  (superior_beats_posterior (a := constitution) (b := law) (s := o) rfl (by decide) (fun h => h) (fun h => h)
    (collide o).1 (collide o).2.1).2

/-- Čl. 62 tač. c: "Općinsko vijeće odgovorno je za: … c) izbor i smjenjivanje općinskog načelnika", read as in BIH-3252. -/
def constitution62c : Norm Occasion Electors :=
  { constitution with source := { constitution.source with article := "čl. 62 tač. c" }, deontic := .duty fun _ e => e = .council }

theorem law_agrees_with_62c (o : Occasion) : ¬ Collide constitution62c law o :=
  fun hc => hc.2.2 .council ⟨rfl, rfl⟩

/-- The reading not taken: 'na način utvrđen zakonom' lets a law choose the electors too. -/
def constitutionLawChooses : Norm Occasion Electors :=
  { constitution with deontic := .duty fun _ _ => True }

theorem no_collision_if_law_chooses (o : Occasion) : ¬ Collide constitutionLawChooses law o :=
  fun hc => hc.2.2 .council ⟨trivial, rfl⟩

end BihLaw.Findings.Bih3268
