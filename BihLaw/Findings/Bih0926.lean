import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0926: the urban plan of a settlement ordered by the plan of a special-features area: adopted by the municipality's representative body (čl. 20 st. 3) and by the cantonal Assembly (čl. 20 st. 4)

Hercegovačko-neretvanski kanton, Zakon o prostornom uređenju (Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25;
the amending laws applied in `corpus/`, no official consolidation; čl. 9, 14 and 20 are text of 4/04). Formalized in MH-893; found by
the schedule `BihLaw.Discovery.HnkZpu20`. The shape of BIH-0547 and BIH-0817.

* čl. 20 st. 3: 'Urbanistički plan iz članka 9., stavka 1., alineja 6. donosi predstavničko tijelo jedinice lokalne samouprave
  nakon pribavljene suglasnosti Ministarstva o njegovoj usklađenosti s Prostornim planom Županije.'
* čl. 9, sixth indent: 'za naselja gradskog tipa, za naselja od posebnog značenja za Županiju i za naselja čija je izgradnja
  predviđena dokumentom prostornog uređenja šireg područja - urbanistički plan'.
* čl. 20 st. 4: 'Urbanistički plan i detaljni plan uređenja prostora iz članka 14., stavak 3. ovog Zakona čija je obveza donošenja
  utvrđena prostornim planom područja posebnih obilježja za Županiju donosi Skupština.'
* čl. 14 st. 3: the special-features plan 'po potrebi, utvrđuje obvezu izrade urbanističkih i detaljnih planova uređenja prostora za
  uža područja unutar obuhvata prostornog plana područja posebnih obilježja'.

**The indents.** čl. 20 counts the misprinted separate indent 'prostorni planovi općina' of čl. 9 with the one before it, so the
fifth is the urban area with the canton's seat (st. 2, the Assembly) and the sixth the settlements (corpus/notes).

**The collision.** A special-features plan provides for the building of a settlement inside its area and orders an urban plan for
it. The settlement is one of the sixth indent in its third case, since the special-features plan is a planning document of a wider
area (čl. 19 st. 1 lists it: 'dokumenta prostornog uređenja šireg područja (Prostorni plan Županije, prostorni plan područja posebnih
obilježja, …)'). St. 3 has the municipality adopt the plan, st. 4 the Assembly.

**Each paragraph names the one body that adopts.** That is why compliance is 'this body and not the other'. st. 5 pays for the plans
of st. 4 from the cantonal and for those of st. 3 from the municipal budget, čl. 24 st. 2–3 gives the preparation to the Ministry or
to the municipal service by the body competent to adopt, and čl. 23 st. 1 has the one or the other ('odnosno') decide on the start.
čl. 24 st. 4 ('Kada su za donošenje dokumenta prostornog uređenja nadležna dva ili više tijela', they agree on who prepares it) foresees
documents of several bodies, but does not say which; neither paragraph of čl. 20
says that the two adopt together. If adoption by both met both paragraphs, nothing would collide (`apart_if_adopted_by_both`).

**Priority.** One act; crossing conditions: a settlement of urban type outside any special-features area is under st. 3 only, a narrower
area that is no settlement (a lake shore, a mining zone) under st. 4 only. No clause between the two.

**The reading that st. 4 is the special rule** (`apart_if_st4_excepts`) takes its plans out of st. 3. It is probably what was meant
and what a body would do, but the text does not write it, and the same law writes it for the other plans: čl. 21 st. 4 (regulation
plan) and čl. 22 st. 5 (urban project) have 'osim u slučajevim utvrđenim člankom 14., stavak 3.'. By conditions alone st. 4 is not
narrower than st. 3 (`st4_not_narrower`), so *lex specialis* does not give that result.
-/

namespace BihLaw.Findings.Bih0926

open BihLaw

/-- An urban plan ('urbanistički plan') to be adopted in the canton, other than that of the urban area with the canton's seat. -/
structure UrbanPlan where
  /-- the area is a 'naselje gradskog tipa' (čl. 9, sixth indent, first case) -/
  urbanType : Bool
  /-- the area is a 'naselje od posebnog značenja za Županiju' (second case) -/
  specialSignificance : Bool
  /-- the area is a 'naselje čija je izgradnja predviđena dokumentom prostornog uređenja šireg područja' (third case) -/
  buildingPlanned : Bool
  /-- 'čija je obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju' (čl. 20 st. 4, čl. 14 st. 3) -/
  orderedBySpecialPlan : Bool

/-- The bodies that adopt the plan. -/
structure Adoption where
  municipality : Bool
  assembly : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article := article }

/-- čl. 20 st. 3 (quoted above). Conditions encoded: a settlement of the sixth indent of čl. 9, in any of its three cases. The
Ministry's consent is a step before the adoption, not a condition of the rule. Compliant: the representative body of the local
self-government unit adopts the plan, and not the Assembly. -/
def byMunicipality : Norm UrbanPlan Adoption :=
  { source := src "čl. 20 st. 3"
    enacted := 20040616
    scope := fun p => p.urbanType = true ∨ p.specialSignificance = true ∨ p.buildingPlanned = true
    deontic := .duty fun _ a => a.municipality = true ∧ a.assembly = false }

/-- čl. 20 st. 4 (quoted above), for urban plans. Conditions encoded: the obligation to adopt the plan is set by the spatial plan of a
special-features area for the canton. Compliant: the Assembly adopts the plan, and not the municipality. -/
def byAssembly : Norm UrbanPlan Adoption :=
  { source := src "čl. 20 st. 4"
    enacted := 20040616
    scope := fun p => p.orderedBySpecialPlan = true
    deontic := .duty fun _ a => a.assembly = true ∧ a.municipality = false }

/-- A settlement whose building the special-features plan provides for, and for which it orders an urban plan. -/
def lakeSettlement : UrbanPlan :=
  { urbanType := false, specialSignificance := false, buildingPlanned := true, orderedBySpecialPlan := true }

/-- A settlement of urban type outside any special-features area. -/
def town : UrbanPlan :=
  { urbanType := true, specialSignificance := false, buildingPlanned := false, orderedBySpecialPlan := false }

/-- A narrower area of the special-features plan that is no settlement. -/
def shore : UrbanPlan :=
  { urbanType := false, specialSignificance := false, buildingPlanned := false, orderedBySpecialPlan := true }

theorem collide : Collide byMunicipality byAssembly lakeSettlement :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr rfl)), Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.symm.trans h2.1)⟩

theorem st4_not_narrower : ¬ MoreSpecific byAssembly byMunicipality :=
  not_moreSpecific_of (t := shore) rfl
    (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))

/-- The witness in words: the spatial plan of a special-features area (a reservoir and its shores) adopted by the Assembly provides for
the building of a settlement by the lake and orders an urban plan for it. Under čl. 20 st. 3 the municipal council adopts the plan (čl. 9,
sixth indent, third case), under st. 4 the Assembly. One act, crossing conditions, no clause. -/
theorem conflict : GenuineConflict byMunicipality byAssembly :=
  ⟨lakeSettlement, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := town) (Or.inl rfl) (fun h => Bool.noConfusion h))
      st4_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: st. 4 is an exception from st. 3, as čl. 21 st. 4 and čl. 22 st. 5 write for the detailed plans. -/
def byMunicipalityExcepted : Norm UrbanPlan Adoption :=
  { byMunicipality with exceptions := [{ source := src "čl. 20 st. 4", holds := byAssembly.scope }] }

theorem apart_if_st4_excepts (p : UrbanPlan) : ¬ Collide byMunicipalityExcepted byAssembly p := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_singleton_self _) hb.1

/-- The two paragraphs on the reading that each asks only that its body adopt the plan, whoever else does. -/
def byMunicipalityAtLeast : Norm UrbanPlan Adoption :=
  { byMunicipality with deontic := .duty fun _ a => a.municipality = true }
def byAssemblyAtLeast : Norm UrbanPlan Adoption :=
  { byAssembly with deontic := .duty fun _ a => a.assembly = true }

theorem apart_if_adopted_by_both (p : UrbanPlan) : ¬ Collide byMunicipalityAtLeast byAssemblyAtLeast p :=
  fun h => h.2.2 { municipality := true, assembly := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0926
