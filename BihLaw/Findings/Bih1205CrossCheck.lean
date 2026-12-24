import BihLaw.Defeasible

/-!
# BIH-1205, cross-check (MH-1253)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene
novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22), čl. 1–39, 42–45, 47, 49, 51, 54–61, 63–65, 67–72; Okvirni zakon o
predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), read whole.

**Claim.** The chair of an expert group (stručni aktiv) is elected by the educators' council under the cantonal law and by
the members of the group under the state law.

## Readings

* *'Izabran na stručnom vijeću odgajatelja'* (cantonal čl. 44 st. 2) is read as elected by the council in session, as one
  is 'izabran na skupštini'. The words do not say that only the group's members vote there; if they did, the two articles
  would agree.
* *Two bodies.* The council is made up of all employees in direct educational work (cantonal čl. 43 st. 1), a group of
  those of one age group (čl. 44 st. 1). They coincide only in an institution with one group, so they can choose
  different persons. Where they choose the same one, both articles are met (`isti_izbor`): the conflict lies where their
  choices differ.
* *State čl. 35 st. 1* leaves the competences of bodies and the procedures of governing the preschool system to the
  authorities' laws. It stands in the part on 'upravljanje i rukovođenje'; the expert bodies have their own part and
  čl. 34 st. 3 its own rule, with no 'unless otherwise provided'. The norm does not yield. The canton must bring its law
  into line with the framework law (čl. 51) and apply it (čl. 3).
-/

namespace BihLaw.Findings.Bih1205CrossCheck

def zpoo (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- An employee, by number. -/
abbrev Zaposlenik := Nat

/-- A body of a preschool institution whose chair is to be chosen, and whom each electorate chose. -/
structure IzborPredsjednika where
  /-- A preschool institution, public or private, in Kanton Sarajevo. -/
  predskolskaUstanovaKS : Bool
  /-- The body is a stručni aktiv, formed of the professional staff of an age group (cantonal čl. 44 st. 1, state čl. 34
  st. 1). -/
  strucniAktiv : Bool
  /-- Whom the educators' council elects. -/
  izborVijeca : Zaposlenik
  /-- Whom the members of the group elect. -/
  izborClanova : Zaposlenik

/-- Cantonal čl. 44 st. 2: "Stručnim aktivom rukovodi predsjednik aktiva izabran na stručnom vijeću odgajatelja." The
conduct is who leads the group as its chair. -/
def biraVijece : Norm IzborPredsjednika Zaposlenik :=
  { source := zpoo "čl. 44 st. 2",
    scope := fun s => s.predskolskaUstanovaKS = true ∧ s.strucniAktiv = true,
    deontic := .duty fun s p => p = s.izborVijeca }

/-- State čl. 34 st. 3: "Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva." It holds for private
institutions too (čl. 53 st. 2) and in the cantons (čl. 3). -/
def birajuClanovi : Norm IzborPredsjednika Zaposlenik :=
  { source := okvirni "čl. 34 st. 3",
    scope := fun s => s.predskolskaUstanovaKS = true ∧ s.strucniAktiv = true,
    deontic := .duty fun s p => p = s.izborClanova }

/-- A kindergarten in Sarajevo with several age groups. The members of one group elect employee 1 as its chair; the
council, in which the other groups' educators have the majority, elects employee 2, also of that group. -/
def witness : IzborPredsjednika :=
  { predskolskaUstanovaKS := true, strucniAktiv := true, izborVijeca := 2, izborClanova := 1 }

theorem unsettled : ¬ Settled biraVijece birajuClanovi ∧ ¬ Settled birajuClanovi biraVijece :=
  unsettled_of_order_ne (by simp [biraVijece, birajuClanovi, zpoo, okvirni]) (fun h => h) (fun h => h)

/-- In `witness` both articles govern who leads the same group, and each names another person: the cantonal law the
council's choice, the state law the members'. -/
theorem conflict : GenuineConflict biraVijece birajuClanovi := by
  refine ⟨witness, ⟨⟨by simp [biraVijece, witness], by simp [biraVijece]⟩,
    ⟨by simp [birajuClanovi, witness], by simp [birajuClanovi]⟩, ?_⟩, unsettled⟩
  intro p ⟨h₁, h₂⟩
  exact absurd (h₁.symm.trans h₂) (by decide)

/-- Where both bodies choose the same person, that chair honours both articles. -/
theorem isti_izbor (s : IzborPredsjednika) (h : s.izborVijeca = s.izborClanova) :
    ∃ p, p = s.izborVijeca ∧ p = s.izborClanova :=
  ⟨s.izborVijeca, rfl, h⟩

end BihLaw.Findings.Bih1205CrossCheck
