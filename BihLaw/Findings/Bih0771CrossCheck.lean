import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0771, cross-check (MH-1133)

Second formalization, written without reading `BihLaw.Findings.Bih0771` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in `corpus/`.

**The cantonal law** (Zakon o prostornom uređenju, Službene novine Srednjobosanskog kantona 11/14, 1/25), čl. 113:
"Usvajanjem prostornoga plana Kantona (član 20. ovoga zakona) prestaje se primjenjivati Prostorni plan Bosne i Hercegovine
za period od 1981. do 2000. godine (…), u dijelu koji se odnosi na područje Kantona."

**The federal law** (Zakon o prostornom planiranju i korištenju zemljišta 2/06 … 72/24):

* čl. 115 st. 1: "Do donošenja Prostornog plana Federacije primjenjuje se Prostorni plan Bosne i Hercegovine za period od
  1981. do 2000. godine u dijelu koji nije u suprotnosti sa Ustavom Federacije."
* čl. 28 st. 1: "Planski dokument užeg područja usaglašava se sa planskim dokumentom šireg područja, a u slučaju njihove
  neusaglašenosti primjenjuje se planski dokument šireg područja."; st. 2: exceptionally the narrower document applies if
  it does not change the basic concept of the wider one, with the opinion of the ministry competent for the wider one.
* čl. 116a: the cantonal assemblies must align their spatial planning laws with this law.

**Readings.**

* The two articles set the end of the old plan's application by different events: the adoption of the cantonal plan, and
  the adoption of the Federation's plan. Between them one says the plan is applied, the other that it is not.
* čl. 115 st. 1 names no territory, so it holds for the whole Federation, the canton included, and its event is the only
  end it knows. čl. 28 does not end the wider plan's application when a narrower plan is adopted: it presupposes that both
  are in force, so it does not reconcile the two.
* "primjenjuje se" and "prestaje se primjenjivati" both address the body that decides on the use of space.
* The collision needs a part of the plan that is not contrary to the Constitution of the Federation (`collide_iff`).
  *Corrected after the comparison (MH-1133):* the version committed before the first module was opened had this as a plain
  `Bool` of the situation. The act does not say which parts are contrary to it, so it is now an open term (`saglasan`), as
  in the first module, and the theorems take it as a hypothesis.
* The federal law is about planning "na nivou Federacije" (čl. 1). The cantonal article ends the plan's application for
  the canton's area without excepting federal matters, so the collision also exists if čl. 115 st. 1 is limited to matters
  in the Federation's competence (`conflict_narrow`).
-/

namespace BihLaw.Findings.Bih0771CrossCheck

open BihLaw

/-- A decision on the use of space to which a part of the Prostorni plan BiH 1981–2000 would be relevant. -/
structure Situation where
  /-- the part of the plan concerns the area of Srednjobosanski kanton -/
  dioZaPodrucjeKantona : Bool
  /-- the spatial plan of the canton (cantonal čl. 20) has been adopted -/
  planKantonaUsvojen : Bool
  /-- the Prostorni plan Federacije has been adopted -/
  planFederacijeDonesen : Bool
  /-- the matter is in the Federation's competence (federal čl. 1, čl. 34 st. 2) -/
  nadleznostFederacije : Bool
  deriving Repr, DecidableEq

/-- Whether the deciding body applies that part of the plan. -/
inductive Conduct where
  | primijeniPlanBiH
  | nePrimijeniPlanBiH
  deriving Repr, DecidableEq

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article }

/-- čl. 115 st. 1: that part of the plan is not contrary to the Constitution of the Federation (an open term since the
comparison, see the header). -/
def saglasan : OpenTerm Situation :=
  { term := "u dijelu koji nije u suprotnosti sa Ustavom Federacije",
    source := fbih "čl. 115 st. 1",
    decidedBy := "the body applying the plan, under court review",
    why := "the act does not list the parts of the plan that are contrary to the Constitution" }

/-- Cantonal čl. 113: the cantonal plan is adopted; the part of the old plan that concerns the canton's area. It is no
longer applied. -/
def prestajePrimjena : Norm Situation Conduct :=
  { source := sbk "čl. 113",
    scope := fun s => s.planKantonaUsvojen = true ∧ s.dioZaPodrucjeKantona = true,
    deontic := .duty fun _ c => c = .nePrimijeniPlanBiH }

/-- Federal čl. 115 st. 1: the Prostorni plan Federacije is not yet adopted; the part of the old plan is not contrary to
the Constitution of the Federation. It is applied. -/
def primjenjujeSe : Norm Situation Conduct :=
  { source := fbih "čl. 115 st. 1",
    enacted := 20060126,
    scope := fun s => s.planFederacijeDonesen = false ∧ saglasan.Holds s,
    deontic := .duty fun _ c => c = .primijeniPlanBiH }

/-- The narrow reading: only in matters of the Federation's competence. -/
def primjenjujeSeUze : Norm Situation Conduct :=
  { primjenjujeSe with
    scope := fun s => s.planFederacijeDonesen = false ∧ saglasan.Holds s ∧
      s.nadleznostFederacije = true }

/-- The norms collide exactly between the two adoptions, for a part of the plan on the canton's area that is not contrary
to the Constitution of the Federation. -/
theorem collide_iff (s : Situation) : Collide prestajePrimjena primjenjujeSe s ↔
    (s.planKantonaUsvojen = true ∧ s.dioZaPodrucjeKantona = true) ∧
      s.planFederacijeDonesen = false ∧ saglasan.Holds s :=
  ⟨fun h => ⟨h.1.1, h.2.1.1⟩, fun h =>
    ⟨Norm.applies_of_no_exceptions rfl h.1, Norm.applies_of_no_exceptions rfl h.2,
      fun _ hc => Conduct.noConfusion (hc.1.symm.trans hc.2)⟩⟩

/-- The canton has adopted its plan, the Federation has not; a part of the old plan on the canton's area bears on a
matter of the Federation's competence. -/
def witness : Situation := ⟨true, true, false, true⟩

/-- After the cantonal plan and before the Federation's plan, the cantonal law says the old plan is no longer applied to
the canton's area and the federal law says it is applied, if the part is not contrary to the Constitution of the
Federation. Different legal orders, and neither article yields. -/
theorem conflict (h : Determined [saglasan] witness) : GenuineConflict prestajePrimjena primjenjujeSe :=
  ⟨witness, (collide_iff witness).2 ⟨⟨rfl, rfl⟩, rfl, h _ (List.mem_singleton.2 rfl)⟩,
    unsettled_of_order_ne (by simp [prestajePrimjena, primjenjujeSe, sbk, fbih]) (fun h => h) (fun h => h)⟩

/-- The same on the narrow reading. -/
theorem conflict_narrow (h : Determined [saglasan] witness) : GenuineConflict prestajePrimjena primjenjujeSeUze :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl), rfl⟩,
      fun _ hc => Conduct.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by simp [prestajePrimjena, primjenjujeSeUze, primjenjujeSe, sbk, fbih])
      (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0771CrossCheck
