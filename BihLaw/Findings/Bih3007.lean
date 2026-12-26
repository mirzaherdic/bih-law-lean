import BihLaw.Defeasible

/-!
# BIH-3007: election of the municipal mayor in Kanton Sarajevo: by the council (Zakon o lokalnoj samoupravi čl. 28 st. 1) vs by the voters (Ustav Kantona Sarajevo čl. 37 st. 3)

Formalized in MH-2088. BIH-1973 compares the same čl. 28 st. 1 with the federal Constitution.

Modelling choices.
* Situation: a municipality in the canton whose mayor is to be elected, because the term ends or because the office is vacant. Conduct: who elects.
  One office is filled by one election, so one body of electors elects.
* 'Na način utvrđen zakonom' (čl. 37 st. 3) leaves the manner of the election to the law, not the electors: the same sentence names them. So it is not
  encoded as `yields`. The reading not taken, that a law may choose the electors too, is `no_collision_if_law_chooses`.
* The mayor of the City of Sarajevo is outside the situation: both paragraphs speak of the mayor of a municipality.
* **Did the later Constitution end the earlier law?** The wording of čl. 37 is of 2004 (Amendment XXXVII, 28/04), the law of 1997 (consolidated text 22/00). No
  provision of the Constitution ends contrary laws: čl. 51 keeps only 'Statut grada Sarajeva i drugi gradski propisi' in force so far as they are not
  contrary, and čl. 52 st. 1 (31/17) has the Assembly bring 'kantonalne zakone kojima je uređena lokalna samouprava' into line with the amendments, which treats those laws as
  standing. *Lex posterior* orders acts of one rank only. So the higher rank names the norm to apply (`constitution_prevails`) and the pair is not
  settled, whatever the dates (`conflict_any_dates`).
-/

namespace BihLaw.Findings.Bih3007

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

/-- Ustav KS čl. 37 st. 3: "Općinske vijećnike i općinskog načelnika biraju, demokratskim putem, birači na neposrednim i tajnim izborima na cijelom
području općine, na način utvrđen zakonom." No condition. -/
def constitution : Norm Occasion Electors :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
                article := "čl. 37 st. 3" }
    scope := fun _ => True
    deontic := .duty fun _ e => e = .voters }

/-- Zakon o lokalnoj samoupravi čl. 28 st. 1: "Općinskog načelnika bira Općinsko vijeće većinom glasova izabranih općinskih vijećnika, na način i po
postupku utvrđenom poslovnikom vijeća, u skladu sa statutom općine." Čl. 33 st. 1, for a vacancy: "Ukoliko mjesto općinskog načelnika ostane upražnjeno,
Općinsko vijeće izabrat će novog općinskog načelnika u roku od 30 dana." Čl. 29 item 5 repeats the power. No condition beyond the occasion. -/
def law : Norm Occasion Electors :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)", article := "čl. 28 st. 1, čl. 33 st. 1" }
    scope := fun _ => True
    deontic := .duty fun _ e => e = .council }

/-- Every election of a mayor is a collision. -/
theorem collide (o : Occasion) : Collide constitution law o :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ he => Electors.noConfusion (he.1.symm.trans he.2)⟩

/-- The witness in words: the four-year term of the mayor of a municipality in the canton ends (čl. 37 st. 2) and the next mayor is to be elected. The law
has the council elect the mayor, the canton's Constitution the voters. -/
theorem conflict : GenuineConflict constitution law :=
  ⟨.termEnds, collide _, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The later date of the Constitution's wording settles nothing: the pair is genuine for all dates. -/
theorem conflict_any_dates (d e : Nat) :
    GenuineConflict { constitution with enacted := d } { law with enacted := e } :=
  ⟨.termEnds,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ he => Electors.noConfusion (he.1.symm.trans he.2)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails (o : Occasion) : Prevails constitution law o :=
  (superior_beats_posterior (a := constitution) (b := law) (s := o) rfl (by decide) (fun h => h) (fun h => h)
    (collide o).1 (collide o).2.1).2

/-- The reading not taken: 'na način utvrđen zakonom' lets a law choose the electors too. -/
def constitutionLawChooses : Norm Occasion Electors :=
  { constitution with deontic := .duty fun _ _ => True }

theorem no_collision_if_law_chooses (o : Occasion) : ¬ Collide constitutionLawChooses law o :=
  fun hc => hc.2.2 .council ⟨trivial, rfl⟩

end BihLaw.Findings.Bih3007
