import BihLaw.Defeasible

/-!
# BIH-2275: term of municipal councillors in Kanton 10: two years (Zakon o lokalnoj samoupravi čl. 14 st. 2) vs four years (Ustav Federacije BiH čl. VI.3 st. 2; Izborni zakon BiH čl. 13.11)

Formalized in MH-1699.

Modelling choices.
* Situation: a member of a municipal council in the canton elected at regular elections. Conduct: the length of the term, in years. One term has one
  length. Councils from early elections, which serve the rest of the current term (Izborni zakon čl. 14.3 st. 4), and a member's own term
  that ends early (čl. 1.10) are outside the situation for all the norms alike.
* The cantonal law gives the members of the first council one year; that is an exception to its two years, and spent.
* Čl. 14 st. 1 has the election held 'u skladu sa Ustavom'. St. 2 gives its own number and does not refer to the Constitution, so no `yields`. If it
  did, and meant the federal one, the pair would be settled (`settled_if_it_yields`).
* No text read ended the paragraph. Čl. 58 st. 4 of 49/06 ended provisions contrary to 49/06, which does not say how long a council sits; the
  Constitution (čl. IX.11d) and the Izborni zakon (čl. 20.11, for the entities) order laws to be brought into line.
* The norms compared are of different legal orders: neither the later nor the special one prevails.
-/

namespace BihLaw.Findings.Bih2275

open BihLaw

/-- A member of a municipal council in the canton, elected at regular elections. -/
structure Councillor where
  /-- a member of the first council under the cantonal law -/
  firstCouncil : Bool
  deriving Repr

/-- Ustav FBiH čl. VI.3 st. 2: "Mandat članova općinskog vijeća i općinskog načelnika je četiri godine." `enacted` is not given; nothing here
depends on it. -/
def constitution : Norm Councillor Nat :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. VI.3 st. 2" }
    scope := fun _ => True
    deontic := .duty fun _ years => years = 4 }

/-- Izborni zakon BiH čl. 13.11: "Mandat općinskog vijeća, skupštine općine, gradskog vijeća, skupštine grada, odnosno kantonalne skupštine traje
četiri (4) godine." `enacted` is not given; nothing here depends on it. -/
def electionLaw : Norm Councillor Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
                article := "čl. 13.11" }
    scope := fun _ => True
    deontic := .duty fun _ years => years = 4 }

def canton : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 14 st. 2" }

/-- Cantonal čl. 14 st. 2: "Mandat općinskih vijećnika je dvije godine s tim da mandat prvih članova općinskog vijeća traje jednu godinu." In force
on 4. 4. 1998 (čl. 50). -/
def cantonLaw : Norm Councillor Nat :=
  { source := canton
    enacted := 19980404
    scope := fun _ => True
    exceptions := [⟨canton, fun c => c.firstCouncil = true⟩]
    deontic := .duty fun _ years => years = 2 }

theorem canton_applies {c : Councillor} (h : c.firstCouncil = false) : cantonLaw.applies c := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [cantonLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [h]

/-- Every councillor after the first council is a collision with the Constitution. -/
theorem collide {c : Councillor} (h : c.firstCouncil = false) : Collide constitution cantonLaw c :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, canton_applies h, fun _ hy => absurd (hy.1.symm.trans hy.2) (by decide)⟩

/-- The witness in words: a councillor of a municipality in the canton elected at the regular elections of 2024. By the cantonal law the term ends
after two years, in 2026; by the Constitution it runs to 2028. -/
theorem conflict : GenuineConflict constitution cantonLaw :=
  ⟨⟨false⟩, collide rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against the state Izborni zakon. -/
theorem conflict_election_law : GenuineConflict electionLaw cantonLaw :=
  ⟨⟨false⟩,
    ⟨Norm.applies_of_no_exceptions rfl trivial, canton_applies rfl, fun _ hy => absurd (hy.1.symm.trans hy.2) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: 'u skladu sa Ustavom' of st. 1 governs st. 2 too and means the federal Constitution. -/
def cantonLawYielding : Norm Councillor Nat :=
  { cantonLaw with yields := fun src => src.act = constitution.source.act }

theorem settled_if_it_yields : Settled constitution cantonLawYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2275
