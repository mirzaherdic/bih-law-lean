import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0451: an appeal against a cantonal inspector's decision applying a federal law goes to the competent federal inspector (Zakon o organizaciji organa uprave čl. 126 st. 2 tač. 2) vs the director of the Federal Administration for Inspection Affairs decides it (Zakon o inspekcijama FBiH čl. 137 st. 2, čl. 18 tač. 19)

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05,
as published) and Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14,
with the judgment U-1/15 of the Constitutional Court of FBiH, 19/17, applied). Rejected candidate, proved
here (MH-539).

The ZOOU (čl. 126 st. 2 tač. 2) sends the appeal against a cantonal inspector's decision 'a odnosi se na
primjenu federalnog zakona' to 'nadležnom federalnom inspektoru'. The Zakon o inspekcijama (ZI) gives the
same appeal to the director of the Federal Administration: 'O žalbi na rješenje i zaključak kantonalnog
inspektora koje je doneseno po federalnim ili propisima BiH rješava direktor Federalne uprave' (čl. 137
st. 2; the Administration's task list, čl. 18 tač. 19, says the same). In one case only one of them can be
the body that decides (`collide`).

The collision is settled: both are laws of the Federation; the ZI is the later act (in force 11 September
2014, čl. 180, the day after its publication in 73/14 of 10 September 2014; the ZOOU on 28 June 2005,
čl. 156), so *lex posterior* decides for it, and nothing points back to the ZOOU (`settled`). The ZI also
repeals 'svi federalni zakoni u dijelu koji regulira jedinstveni postupak i procesne radnje inspekcijskog
nadzora' (čl. 178 st. 3), which reaches the ZOOU's appeal rule for inspection; that clause is a repeal by
the later act and adds nothing the posterior rule does not already decide. The ZOOU's own deference
(čl. 117: its inspection articles apply 'samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu
drugačije uređena') is not used: for a cantonal inspection the law that organises it is a cantonal law, not
the ZI.

Modelling choices. The situation type is an appeal against a decision of a cantonal inspector applying a
federal law (the ZI also covers decisions under BiH regulations; that wider case is left out of the type,
for both norms alike). Conduct: whether the director of the Federal Administration decides the appeal
(`true`) or a federal inspector does (`false`).
-/

namespace BihLaw.Findings.Bih0451

/-- An appeal against a decision of a cantonal inspector applying a federal law. -/
structure Case where
  /-- The decision is a rješenje (both articles cover it; the ZI also covers a zaključak). -/
  rjesenje : Bool
  deriving Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- ZOOU čl. 126 st. 2 tač. 2: "Na rješenje iz stava 1. ovog člana odgovorno lice kod kojeg je izvršen
inspekcijski nadzor ima pravo izjaviti žalbu nadležnom organu … Žalba se izjavljuje sljedećim organima i
to: … 2) ako je rješenje donio kantonalni inspektor, a odnosi se na primjenu federalnog zakona žalba se
izjavljuje nadležnom federalnom inspektoru, …"

Conditions encoded: a cantonal inspector's decision applying a federal law (every `Case`). Compliant: the
competent federal inspector decides. In force on 28 June 2005 (čl. 156). -/
def toFederalInspector : Norm Case Bool :=
  { source := zoouSource "čl. 126 st. 2 tač. 2"
    enacted := 20050628
    scope := fun _ => True
    deontic := .duty fun _ c => c = false }

/-- ZI čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po
federalnim ili propisima BiH rješava direktor Federalne uprave." (čl. 18 tač. 19: the Administration
"rješava o žalbama na rješenja kantonalnih inspektora donesenih na osnovu federalnih propisa".)

Conditions encoded: a cantonal inspector's decision under a federal regulation (every `Case`). Compliant:
the director of the Federal Administration decides. In force on 11 September 2014 (čl. 180). -/
def toDirector : Norm Case Bool :=
  { source := ziSource "čl. 137 st. 2"
    enacted := 20140911
    scope := fun _ => True
    deontic := .duty fun _ c => c = true }

/-- An appeal against a cantonal market inspector's rješenje under a federal law. -/
def witness : Case := { rjesenje := true }

/-- Only one body decides the appeal: the two articles name different ones. -/
theorem collide : Collide toFederalInspector toDirector witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; exact Bool.noConfusion h2⟩

/-- The ZI is the later law of the same legal order and rank, and nothing points to the ZOOU: the
collision is settled for the ZI. The rejection of BIH-0451, proved. -/
theorem settled : Settled toDirector toFederalInspector := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, _, hn⟩ := hp.2.2.2
    exact hn trivial
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem not_genuine : ∀ s, ¬ GenuineConflictAt toFederalInspector toDirector s :=
  fun _ => not_genuine_of_settled (.inr settled)

end BihLaw.Findings.Bih0451
