import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0770, cross-check (MH-1133)

Second formalization, written without reading `BihLaw.Findings.Bih0770` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in `corpus/`.

**The cantonal law** (Zakon o građenju, Službene novine Srednjobosanskog kantona 10/14, 1/25):

* čl. 45 st. 1: "Investitor kojem je rješenjem odobreno građenje može pristupiti gradnji iz člana 30. ovoga zakona samo
  nakon dobivanja odgovarajuće klauzule o pravosnažnosti rješenja."
* čl. 45 st. 2: "Za zgrade i druge građevine izgrađene bez odobrenja za građenje iz stava (1) ovoga člana može se dati
  priključak za javni vodovod i električnu mrežu, u skladu sa zakonskim propisima iz navedenih oblasti."
* čl. 30 st. 1 (a permit is needed for a new building or a reconstruction); čl. 31 st. 1 (works that need none);
  čl. 1 (buildings in the area of the canton).

**The federal law** (Zakon o prostornom planiranju i korištenju zemljišta 2/06 … 72/24):

* čl. 100 st. 2: "Odgovorno lice u pravnom licu koje odobri priključenje bespravno sagrađenog objekta (objekta izgrađenog
  bez odobrenja nadležnog organa) na javnu mrežu vodovoda, kanalizacije ili elektromrežu kaznit će se kaznom zatvora u
  trajanju od jedne do tri godine."
* čl. 116a: the cantonal assemblies must align their spatial planning laws with this law.

**Readings.**

* A penal provision forbids the conduct it punishes: the responsible person must not approve the connection.
* "može se dati priključak" permits the supplier, so also the person who decides for it, to approve the connection.
* "u skladu sa zakonskim propisima iz navedenih oblasti" sends to the laws on water supply and electricity: a condition
  of the permission (`propisiOblasti`). It does not name the law on spatial planning, so it is not read as a
  clause by which čl. 45 st. 2 yields to čl. 100. Those sectoral laws are not in the corpus.
  *Corrected after the comparison (MH-1133):* the version committed before the first module was opened had this condition as
  a plain `Bool` of the situation. It depends on laws nobody here has read, so it is now an open term, as in the first
  module, and the theorems take it as a hypothesis.
* The federal law is about land use "na nivou Federacije" (čl. 1, čl. 34 st. 2). Čl. 100 st. 2 itself has no such limit
  ("nadležnog organa", any competent body). `conflict_narrow` shows the collision stays if it is limited to buildings
  for which the Federal Ministry gives the permit (čl. 40 st. 1): those too stand in the canton.
* The building is still unlawful when the connection is approved; one legalised later (čl. 45 st. 3) is another case.
-/

namespace BihLaw.Findings.Bih0770CrossCheck

open BihLaw

inductive Mreza where
  | vodovod
  | kanalizacija
  | elektromreza
  deriving Repr, DecidableEq

/-- A request to connect a building to a public network. -/
structure Situation where
  /-- the building stands in Srednjobosanski kanton (cantonal čl. 1) -/
  uKantonu : Bool
  /-- a permit was needed for it (cantonal čl. 30, not a work of čl. 31 st. 1) -/
  potrebnoOdobrenje : Bool
  /-- the competent body has permitted the building (before or after it was built) -/
  imaOdobrenje : Bool
  /-- the permit is one the Federal Ministry gives (federal čl. 40 st. 1) -/
  nadleznostFederacije : Bool
  mreza : Mreza
  /-- the one who decides is the responsible person of a legal person (the supplier) -/
  odgovornoLiceUPravnomLicu : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | odobriPrikljucenje
  | odbijePrikljucenje
  deriving Repr, DecidableEq

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o građenju",
    gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article }

/-- "bespravno sagrađen objekat (objekat izgrađen bez odobrenja nadležnog organa)": a permit was needed and none given. -/
def Bespravan (s : Situation) : Prop := s.potrebnoOdobrenje = true ∧ s.imaOdobrenje = false

/-- čl. 45 st. 2: the connection meets the statutory rules on water supply or electricity (an open term since the
comparison, see the header). -/
def propisiOblasti : OpenTerm Situation :=
  { term := "u skladu sa zakonskim propisima iz navedenih oblasti",
    source := sbk "čl. 45 st. 2",
    decidedBy := "the legal person that runs the network, on the laws on water supply and electricity (not in corpus/)",
    why := "the conditions are those of other laws, which the provision does not name and which were not read" }

/-- Cantonal čl. 45 st. 2: a building in the canton built without the permit; the public water supply or the electricity
network (not the sewer); in accordance with the statutory rules of those fields. The connection may be given. -/
def mozeSeDatiPrikljucak : Norm Situation Conduct :=
  { source := sbk "čl. 45 st. 2",
    scope := fun s => s.uKantonu = true ∧ Bespravan s ∧ (s.mreza = .vodovod ∨ s.mreza = .elektromreza) ∧
      propisiOblasti.Holds s,
    deontic := .permission fun _ c => c = .odobriPrikljucenje }

/-- Federal čl. 100 st. 2: the responsible person of a legal person; an unlawfully built object; the public water, sewer
(both are in `Mreza`) or electricity network. The connection must not be approved. -/
def zabranaOdobravanja : Norm Situation Conduct :=
  { source := fbih "čl. 100 st. 2",
    enacted := 20060126,
    scope := fun s => s.odgovornoLiceUPravnomLicu = true ∧ Bespravan s,
    deontic := .duty fun _ c => c ≠ .odobriPrikljucenje }

/-- The narrow reading: only buildings the Federal Ministry permits. -/
def zabranaUza : Norm Situation Conduct :=
  { zabranaOdobravanja with
    scope := fun s => s.odgovornoLiceUPravnomLicu = true ∧ Bespravan s ∧ s.nadleznostFederacije = true }

/-- A house in Travnik that needed a municipal permit and has none; its owner asks the public waterworks, a legal person,
for a connection. -/
def witness : Situation := ⟨true, true, false, false, .vodovod, true⟩

/-- The director of the waterworks may approve the connection of the unpermitted house under the cantonal law and commits
a criminal offence by approving it under the federal law, if the connection meets the rules on water supply. The laws
belong to different legal orders and neither yields. -/
theorem conflict (h : Determined [propisiOblasti] witness) :
    GenuineConflict mozeSeDatiPrikljucak zabranaOdobravanja := by
  refine ⟨witness, ⟨?_, ?_, .odobriPrikljucenje, rfl, fun h => h rfl⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl, h _ (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact unsettled_of_order_ne (by simp [mozeSeDatiPrikljucak, zabranaOdobravanja, sbk, fbih])
      (fun h => h) (fun h => h)

/-- A building in the canton that needed the Federal Ministry's permit. -/
def witnessFederacija : Situation := { witness with nadleznostFederacije := true }

/-- The same on the narrow reading. -/
theorem conflict_narrow (h : Determined [propisiOblasti] witnessFederacija) :
    GenuineConflict mozeSeDatiPrikljucak zabranaUza := by
  refine ⟨witnessFederacija, ⟨?_, ?_, .odobriPrikljucenje, rfl, fun h => h rfl⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl, h _ (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, rfl⟩
  · exact unsettled_of_order_ne (by simp [mozeSeDatiPrikljucak, zabranaUza, zabranaOdobravanja, sbk, fbih])
      (fun h => h) (fun h => h)

/-- Control: a building that has its permit is outside both norms. -/
theorem lawful_outside (s : Situation) (h : s.imaOdobrenje = true) :
    ¬ mozeSeDatiPrikljucak.applies s ∧ ¬ zabranaOdobravanja.applies s :=
  ⟨fun ha => Bool.noConfusion (h.symm.trans ha.1.2.1.2),
   fun ha => Bool.noConfusion (h.symm.trans ha.1.2.2)⟩

end BihLaw.Findings.Bih0770CrossCheck
