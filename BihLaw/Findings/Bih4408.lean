import BihLaw.Definitions

/-!
# BIH-4408: 'demobilizirani branioc' in the Kanton Sarajevo law on supplementary rights (čl. 2 st. 1 tač. e and čl. 2 st. 5)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-3755. Text: Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (31/22 with 8/24 and 13/25, consolidated by the project; čl. 2 is of 31/22). Same pattern as BIH-4254.

* Čl. 2 st. 1: 'Pod pojmom: … b) branilac, … e) demobilizirani branioc, … smatraju se lica koja su definirana čl. 2, 3. i 4. Zakona o pravima branilaca i članova njihovih porodica.'
  That law (33/04 to 6/26) čl. 2 st. 1: members of the armed forces 'koji su učestvovali u odbrani …, od 18.09.1991. do 23.12.1996. godine, odnosno do prestanka neposredne ratne opasnosti i koji su demobilizirani rješenjem nadležnog vojnog organa, kao i
  lice koje je učestvovalo u pripremi za odbranu i u odbrani'. Of its definitions only this one speaks of demobilisation.
* Čl. 2 st. 5: 'Pod pojmom demobilizirani branioc i članovi porodice demobiliziranog branioca smatraju se lica definirana čl. 2. i 3. Zakona o pravima demobiliziranih branilaca i članova njihovih porodica.'
  That law (54/19 to 59/26) čl. 2 st. 1: a member of the armed forces 'koji je učestvovao u pripremama za odbranu ili u odbrani … u periodu od 18.09.1991. do 22.04.1996. godine minimalno godinu dana, pod uslovom da ne postoje okolnosti iz člana 36.'; st. 2:
  'i lice koje je kao maloljetno dobrovoljno stupilo u Oružane snage u periodu iz stava (1)', under the name 'demobilizirani branilac dobrovoljac'.

**Why it matters.** The subsistence allowance (čl. 57 st. 2) is for a 'demobilizirani branioc' who was in the armed forces for at least a year, with no end date; čl. 9 and 14 use the term too.

**The reading** (`Reading`): the theorem rests on both paragraphs as full definitions for the whole law, since both say 'pod pojmom … smatraju se'. If tač. e only names the category and st. 5 defines it, one meaning is left (`paragraph5_determined`); likewise if
st. 5 only serves the rights taken from the law of 2019 (`item_e_determined`). Signs point both ways. For st. 5: the law named in st. 1 has no definition under this name, and st. 5 names the law that has one. For st. 1: čl. 57 st. 2 asks for a year of
service and for no circumstance of čl. 36, which st. 5 already contains; but 54/19 čl. 19 repeats the year beside its own definition too.
-/

namespace BihLaw.Findings.Bih4408

open BihLaw BihLaw.Definitions

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine"
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

inductive Term where
  | demobiliziraniBranioc
  deriving DecidableEq, Repr

/-- A person's part in the defence in the armed forces (Army, HVO, police), by the facts the two federal definitions ask for. -/
structure Service where
  /-- days from 18. 9. 1991 to 22. 4. 1996 -/
  daysTo22April96 : Nat
  /-- days from 23. 4. 1996 to 23. 12. 1996 -/
  daysAfter : Nat
  /-- 'demobilizirani rješenjem nadležnog vojnog organa' -/
  byRuling : Bool
  /-- took part both in the preparation of the defence and in the defence -/
  preparation : Bool
  /-- entered voluntarily as a minor in the period to 22. 4. 1996 -/
  minorVolunteer : Bool
  /-- a circumstance of čl. 36 of the law on veterans' rights (desertion, self-inflicted wound, conviction) -/
  art36 : Bool
  deriving DecidableEq, Repr

/-- How the two paragraphs stand to each other. -/
inductive Reading where
  /-- both are full definitions for the whole law (the finding's reading) -/
  | full
  /-- st. 1 tač. e names the category; st. 5 defines it -/
  | paragraph5
  /-- st. 1 tač. e defines the term; st. 5 serves only the rights taken from the law of 2019 -/
  | itemE
  deriving DecidableEq, Repr

/-- Čl. 2 st. 1 of the law on veterans' rights. Čl. 36 there bars from rights and is no part of the definition. -/
def words1 (x : Service) : Bool :=
  (decide (0 < x.daysTo22April96 + x.daysAfter) && x.byRuling) || x.preparation

/-- Čl. 2 of the law on demobilised veterans; a year is 365 days. -/
def words5 (x : Service) : Bool :=
  (decide (365 ≤ x.daysTo22April96) && !x.art36) || x.minorVolunteer

def def1 (r : Reading) : Definition Term Service :=
  { term := .demobiliziraniBranioc, source := ks "čl. 2 st. 1 tač. e", scope := "the whole law: čl. 2 '(Definiranje pojmova)'",
    quote := "Pod pojmom: … e) demobilizirani branioc, … smatraju se lica koja su definirana čl. 2, 3. i 4. Zakona o pravima branilaca i članova njihovih porodica.",
    meaning := fun m x => match r with
      | .paragraph5 => m .demobiliziraniBranioc x
      | _ => words1 x }

def def5 (r : Reading) : Definition Term Service :=
  { term := .demobiliziraniBranioc, source := ks "čl. 2 st. 5", scope := "the whole law: čl. 2 '(Definiranje pojmova)'",
    quote := "Pod pojmom demobilizirani branioc i članovi porodice demobiliziranog branioca smatraju se lica definirana čl. 2. i 3. Zakona o pravima demobiliziranih branilaca i članova njihovih porodica.",
    meaning := fun m x => match r with
      | .itemE => m .demobiliziraniBranioc x
      | _ => words5 x }

def branioc (r : Reading) : DefinitionSet Term Service :=
  { defs := [def1 r, def5 r],
    defined := by intro t; cases t; exact ⟨def1 r, by simp, rfl⟩,
    readings := [
      { words := "Pod pojmom … smatraju se",
        source := ks "čl. 2 st. 1 i 5",
        taken := match r with
          | .full => "two full definitions for the whole law"
          | .paragraph5 => "st. 5 defines, st. 1 tač. e only names the category"
          | .itemE => "st. 1 tač. e defines, st. 5 only serves the rights taken from the law of 2019",
        why := "both paragraphs use the same words, stand in the article on terms and do not refer to each other" },
      { words := "lica koja su definirana čl. 2, 3. i 4. Zakona o pravima branilaca",
        source := ks "čl. 2 st. 1",
        taken := "for tač. e the definition of čl. 2 st. 1 of that law",
        why := "it is the only one there that speaks of demobilisation by ruling; st. 2 to 4 define a volunteer, an organiser and a 'veteran', which st. 1 lists apart" },
      { words := "Demobiliziranim braniocem dobrovoljcem smatra se i lice koje je kao maloljetno dobrovoljno stupilo",
        source := { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica",
                    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := "čl. 2 st. 2" },
        taken := "a second way to be a demobilised veteran",
        why := "the word 'i'; the result does not depend on it, since the witness was of age" }] }

/-- Entered on 1 November 1995 as an adult, demobilised by ruling on 15 December 1996: 174 days to 22 April and 237 after it. -/
def witness : Service := { daysTo22April96 := 174, daysAfter := 237, byRuling := true, preparation := false, minorVolunteer := false, art36 := false }

/-- The set fails on every person on whom the two laws differ. -/
theorem fails_on (x : Service) (h : words1 x ≠ words5 x) (m : Term → Service → Bool) : ¬ (branioc .full).Satisfied m := by
  intro hm
  have h1 := congrFun (hm (def1 .full) (by simp [branioc])) x
  have h5 := congrFun (hm (def5 .full) (by simp [branioc])) x
  exact h (h1.symm.trans h5)

/-- **The defect.** The witness is a demobilised veteran by st. 1 tač. e and is none by st. 5, so no meaning of the term satisfies both. -/
theorem defect : DefinitionUnsatisfiable (branioc .full) :=
  unsatisfiable_of (fun m hm => fails_on witness (by decide) m hm)

/-- The witness has the year of service čl. 4 st. 1 and 57 st. 2 ask for, so the meaning of the term decides the right. -/
theorem witness_has_a_year : 365 ≤ witness.daysTo22April96 + witness.daysAfter := by decide

/-! ## Controls: the other readings -/

theorem paragraph5_satisfiable : ¬ DefinitionUnsatisfiable (branioc .paragraph5) :=
  not_unsatisfiable_of_satisfied (m := fun _ => words5) (by
    intro d hd
    simp only [branioc, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem paragraph5_determined : (branioc .paragraph5).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  have o₁ := h₁ (def5 .paragraph5) (by simp [branioc])
  have o₂ := h₂ (def5 .paragraph5) (by simp [branioc])
  cases t
  exact o₁.trans o₂.symm

theorem item_e_satisfiable : ¬ DefinitionUnsatisfiable (branioc .itemE) :=
  not_unsatisfiable_of_satisfied (m := fun _ => words1) (by
    intro d hd
    simp only [branioc, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem item_e_determined : (branioc .itemE).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  have o₁ := h₁ (def1 .itemE) (by simp [branioc])
  have o₂ := h₂ (def1 .itemE) (by simp [branioc])
  cases t
  exact o₁.trans o₂.symm

end BihLaw.Findings.Bih4408
