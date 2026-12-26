import BihLaw.Defeasible

/-!
# BIH-2054, cross-check (MH-1820)

Second formalization, written without reading `BihLaw.Findings.Bih2054` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1820 and the text in `corpus/`.

**The canton** (Županija Posavska, Zakon o zdravstvenoj zaštiti čl. 84 st. 4): "Specijalizacije i subspecijalizacije mogu se obavljati samo u ovlaštenim zdravstvenim ustanovama za provedbu specijalizantskog staža." It
names no exception; čl. 83 and 84 st. 1 speak of 'zdravstveni djelatnici', and čl. 74 separates 'zdravstveni suradnici' from them.

**The Federation** (Zakon o zdravstvenoj zaštiti čl. 155 st. 1): "Specijalizacije i subspecijalizacije mogu se obavljati na
fakultetima zdravstvenog usmjerenja i ovlašćenim zdravstvenim ustanovama." St. 2: the federal minister lays down the conditions for
'zdravstvene ustanove i fakultete zdravstvenog usmjerenja' where the training is done and their verification. Pravilnik (75/20 …)
čl. 3 st. 1: the whole programme for health workers is done in health institutions and faculties that meet them; čl. 9 st. 1: the minister
approves a health institution 'odnosno' a faculty for the whole programme or part of it. For health associates čl. 4 names
health institutions only, so they are left out of the federal permission here.

**A faculty is no health institution.** Federal čl. 155 and the Pravilnik list the two side by side; federal čl. 112 lets a faculty
found inner units with health activity for teaching, without making it a health institution. The cantonal law (čl. 48 to 66)
has no faculty among its health institutions. If a faculty counted as one, nothing would collide (`no_clash_if_institution`).

**Reach of the cantonal rule.** It binds the training of the canton's health workers wherever it is done: its 'samo' speaks of the
specialisation, not of institutions in the canton. Read as a rule on places in the canton only, it still meets a verified faculty there.
-/

namespace BihLaw.Findings.Bih2054CrossCheck

open BihLaw

/-- A person in specialist or subspecialist training. -/
structure Situation where
  /-- works in the canton, which its law governs -/
  inCanton : Bool
  /-- 'zdravstveni djelatnik / radnik', not an associate -/
  healthWorker : Bool
  /-- the specialisation or subspecialisation has been approved -/
  approved : Bool
  deriving DecidableEq, Repr

inductive Kind where
  | healthInstitution
  | healthFaculty
  | other
  deriving DecidableEq, Repr

/-- The place where the training is done. -/
structure Place where
  kind : Kind
  /-- authorised for it (cantonal 'ovlaštena'; Pravilnik čl. 9 st. 1) -/
  authorised : Bool
  deriving DecidableEq, Repr

/-- The law of Županija Posavska. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26"
    article }

/-- The federal law. -/
def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13"
    article }

/-- čl. 84 st. 4: an approved training of the canton's health worker is done only in an authorised health institution.
In force 11. 12. 2003 (6/03 of 3. 12. 2003, eighth day). -/
def onlyInstitutions : Norm Situation Place where
  source := cantonLaw "čl. 84 st. 4"
  enacted := 20031211
  scope s := s.inCanton = true ∧ s.healthWorker = true ∧ s.approved = true
  deontic := .duty fun _ p => p.kind = .healthInstitution ∧ p.authorised = true

/-- Čl. 155 st. 1 with st. 2 and the Pravilnik čl. 3 and 9: the training may be done at an authorised faculty of health
sciences or health institution. In force 10. 8. 2010 (46/10 of 2. 8. 2010, eighth day). -/
def facultiesToo : Norm Situation Place where
  source := fbihLaw "čl. 155 st. 1"
  enacted := 20100810
  scope s := s.healthWorker = true ∧ s.approved = true
  deontic := .permission fun _ p =>
    (p.kind = .healthFaculty ∨ p.kind = .healthInstitution) ∧ p.authorised = true

/-- A doctor employed in a hospital in Orašje, whose specialisation has been approved. -/
def witness : Situation := ⟨true, true, true⟩

/-- The doctor does the training at a medical faculty the federal minister has authorised: čl. 155 st. 1 allows it, čl. 84 st. 4
of the cantonal law does not. Neither law gives way to the other by a clause, and the legal orders differ. -/
theorem conflict : GenuineConflict facultiesToo onlyInstitutions := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨.healthFaculty, true⟩, ⟨Or.inl rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  cases h.1

/-- The cantonal rule if a faculty counted as a health institution. -/
def institutionsWithFaculties : Norm Situation Place :=
  { onlyInstitutions with deontic := .duty fun _ p =>
      (p.kind = .healthFaculty ∨ p.kind = .healthInstitution) ∧ p.authorised = true }

/-- Control: on that reading nothing collides. -/
theorem no_clash_if_institution (s : Situation) : ¬ Collide facultiesToo institutionsWithFaculties s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih2054CrossCheck
