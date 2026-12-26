import BihLaw.Defeasible

/-!
# BIH-3269: term of municipal councillors in Kanton 10: two years (Zakon o lokalnoj samoupravi čl. 14 st. 2) vs four years (Constitution of the canton čl. 60)

Formalized in MH-2260 with the situation of BIH-2275 (the same čl. 14 st. 2 against the federal Constitution).

Modelling choices.
* Situation: a member of a municipal council in the canton elected at regular elections. Conduct: the length of the term, in years. One term has one
  length. Councils from early elections and a member's own term that ends early are outside the situation for both norms alike.
* The law gives the members of the first council one year; that is an exception to its two years, and spent.
* Čl. 14 st. 1 has the election held 'u skladu sa Ustavom'. St. 2 gives its own number and does not refer to the Constitution, so no `yields`. If it did,
  the pair would be settled (`settled_if_it_yields`).
* **The later Constitution did not end the earlier law.** The law of 1998 repeats čl. 60 as it then stood ('dvije godine, s tim da mandat prvih članova Općinskog vijeća
  traje jednu godinu'); Amendment II (9/04) made it four years and the law was not changed. No provision of the Constitution ends contrary laws, and *lex
  posterior* orders acts of one rank only: the higher rank names the norm to apply (`constitution_prevails`), for all dates (`conflict_any_dates`).
-/

namespace BihLaw.Findings.Bih3269

open BihLaw

/-- A member of a municipal council in the canton, elected at regular elections. -/
structure Councillor where
  /-- a member of the first council under the law -/
  firstCouncil : Bool
  deriving Repr

/-- Constitution of the canton čl. 60 (Amendment II, 9/04): "Mandat članova Općinskog vijeća je četiri godine." No condition. -/
def constitution : Norm Councillor Nat :=
  { source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
                article := "čl. 60" }
    scope := fun _ => True
    deontic := .duty fun _ years => years = 4 }

def lawSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 14 st. 2" }

/-- Law čl. 14 st. 2: "Mandat općinskih vijećnika je dvije godine s tim da mandat prvih članova općinskog vijeća traje jednu godinu." -/
def law : Norm Councillor Nat :=
  { source := lawSrc
    scope := fun _ => True
    exceptions := [⟨lawSrc, fun c => c.firstCouncil = true⟩]
    deontic := .duty fun _ years => years = 2 }

theorem law_applies {c : Councillor} (h : c.firstCouncil = false) : law.applies c := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [law, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [h]

/-- Every councillor after the first council is a collision. -/
theorem collide {c : Councillor} (h : c.firstCouncil = false) : Collide constitution law c :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, law_applies h, fun _ hy => absurd (hy.1.symm.trans hy.2) (by decide)⟩

/-- The witness in words: a councillor of a municipality in the canton elected at the regular elections of 2024. By the law the term ends after two years, in
2026; by the canton's Constitution it runs to 2028. -/
theorem conflict : GenuineConflict constitution law :=
  ⟨⟨false⟩, collide rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The pair is genuine whatever the dates of the two texts. -/
theorem conflict_any_dates (d e : Nat) :
    GenuineConflict { constitution with enacted := d } { law with enacted := e } :=
  ⟨⟨false⟩, collide rfl, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails {c : Councillor} (h : c.firstCouncil = false) : Prevails constitution law c :=
  (superior_beats_posterior (a := constitution) (b := law) (s := c) rfl (by decide) (fun h => h) (fun h => h)
    (collide h).1 (collide h).2.1).2

/-- The reading not taken: 'u skladu sa Ustavom' of st. 1 governs st. 2 too and means the canton's Constitution. -/
def lawYielding : Norm Councillor Nat :=
  { law with yields := fun src => src.act = constitution.source.act }

theorem settled_if_it_yields : Settled constitution lawYielding :=
  ⟨⟨.express, rfl, Or.inl rfl⟩,
    (superior_beats_posterior (a := constitution) (b := lawYielding) (s := ⟨false⟩) rfl (by decide) (fun h => h) (fun h => h)
      (Norm.applies_of_no_exceptions rfl trivial) (law_applies rfl)).2.2.2.2⟩

end BihLaw.Findings.Bih3269
