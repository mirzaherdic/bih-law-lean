import BihLaw.Defeasible

/-!
# BIH-2272: election of the municipal mayor in Kanton 10: by the council (Zakon o lokalnoj samoupravi čl. 21 st. 2) vs by the voters (Ustav Federacije BiH čl. VI.3 st. 3; FBiH law 19/08 čl. 4 st. 1)

Formalized in MH-1699.

Modelling choices.
* Situation: a municipality in the canton whose mayor is to be elected, because the term ends or because the office is vacant. Conduct: who elects.
  One office is filled by one election, so one body of electors elects.
* 'Na način utvrđen zakonom' (čl. VI.3 st. 3) leaves the manner of the election to the law, not the electors: the same sentence names them
  ('birači na neposrednim i tajnim izborima'). The reading not taken, that a law may choose the electors too, is `no_collision_if_law_chooses`.
* The Izborni zakon BiH (čl. 13.7 st. 1) refers to the constitutions, entity laws and municipal statutes; its st. 2 speaks of the case that the mayor
  is elected directly. It chooses no electors itself.
* 19/08 čl. 7 st. 2 has the council elect a person who performs the mayor's duty until the election. That person is not the mayor, so the case is
  outside the situation.
* No text read ended the cantonal paragraph. Čl. 58 st. 4 of 49/06 ended provisions contrary to 49/06, which does not say who elects the
  mayor. The Constitution (čl. IX.11d) orders cantonal laws to be brought into line, 19/08 (čl. 10) the municipal statutes; neither ends a cantonal provision.
* A federal and a cantonal act: neither the later nor the special one prevails.
-/

namespace BihLaw.Findings.Bih2272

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

/-- Ustav FBiH čl. VI.3 st. 3: "Općinske vijećnike i općinskog načelnika biraju, demokratskim putem, birači na neposrednim i tajnim izborima na
cijelom području općine na način utvrđen zakonom." No condition. `enacted` is not given; nothing here depends on it. -/
def constitution : Norm Occasion Electors :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. VI.3 st. 3" }
    scope := fun _ => True
    deontic := .duty fun _ e => e = .voters }

/-- 19/08 čl. 4 st. 1: "Načelnik se bira direktnim izborom od birača upisanih u Centralni birački spisak u toj općini." Also for early elections
(čl. 4 st. 4, čl. 8). In force on 17. 4. 2008 (čl. 13). -/
def mayorsLaw : Norm Occasion Electors :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 19/08", article := "čl. 4 st. 1" }
    enacted := 20080417
    scope := fun _ => True
    deontic := .duty fun _ e => e = .voters }

/-- Cantonal čl. 21 st. 2: "Općinskog načelnika bira općinsko vijeće dvotrećinskom većinom glasova izabranih općinskih vijećnika, na način i po
postupku utvrđenom poslovnikom vijeća u skladu sa statutom općine." St. 4, for a vacancy: "općinsko vijeće izabrat će novog općinskog načelnika
u roku od 30 dana." In force on 4. 4. 1998 (čl. 50). -/
def cantonLaw : Norm Occasion Electors :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 21 st. 2, 4" }
    enacted := 19980404
    scope := fun _ => True
    deontic := .duty fun _ e => e = .council }

/-- Every election of a mayor is a collision with the Constitution. -/
theorem collide (o : Occasion) : Collide constitution cantonLaw o :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ he => Electors.noConfusion (he.1.symm.trans he.2)⟩

/-- The witness in words: the four-year term of the mayor of a municipality in the canton ends and the next mayor is to be elected. The cantonal
law has the council elect the mayor, the Constitution the voters. -/
theorem conflict : GenuineConflict constitution cantonLaw :=
  ⟨.termEnds, collide _,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against 19/08, which carries the Constitution out. -/
theorem conflict_mayors_law : GenuineConflict mayorsLaw cantonLaw :=
  ⟨.termEnds,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ he => Electors.noConfusion (he.1.symm.trans he.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: 'na način utvrđen zakonom' lets a law choose the electors too. -/
def constitutionLawChooses : Norm Occasion Electors :=
  { constitution with deontic := .duty fun _ _ => True }

theorem no_collision_if_law_chooses (o : Occasion) : ¬ Collide constitutionLawChooses cantonLaw o :=
  fun hc => hc.2.2 .council ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2272
