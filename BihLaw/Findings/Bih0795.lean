import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0795 (rejected): content of public documents other than the diploma: rule adopted by the higher education institution (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 38 st. 2) vs by the Ministry or the minister (čl. 155 tač. c)

Formalized in MH-801. The collision is settled by *lex specialis*: `settled`, `not_genuine`.

Zakon o visokom obrazovanju (Narodne novine Županije Zapadnohercegovačke 10/09, no amendment found):
* čl. 38 st. 2: 'Bliži propis o sadržaju javnih isprava, osim diplome i dodatka diplomi donosi visokoškolska ustanova.'
* čl. 38 st. 3: 'Bliži propis o sadržaju diplome i dodatka diplomi donosi nadležno državno tijelo.'
* čl. 155: 'Nadležno ministarstvo odnosno ministar će u roku od godinu dana od dana stupanja na snagu ovog zakona donijeti
  bliže propise o: … c) sadržaju javnih isprava iz članka 38. ovog Zakona,'

Modelling choices.
* Situation: the detailed rule on the content of a kind of public document of čl. 38 is adopted. Conduct: who adopts it.
* Čl. 155 tač. c names the 'javne isprave iz članka 38.' without a restriction: all of them. Čl. 38 st. 2 takes only those
  other than the diploma and its supplement, st. 3 only these two. Each is strictly narrower than tač. c, in the same act.
* This is where the case differs from BIH-0267, whose two provisions name the same act with the same title, so that neither
  is narrower. As there, the one-year limit of čl. 155 is not made a condition of that norm alone: it says when the rule is
  to be adopted, not which rules it concerns.
* No clause of either article gives way or overrides.

What the rejection rests on. St. 2 and st. 3 together cover every document of čl. 38 (`article38_exhausts`), so if the
'nadležno državno tijelo' of st. 3 is not the Ministry (framework law čl. 50 gives the diploma's form and content to the
Agency), the special rules leave tač. c nothing. Read as one norm with the scope of tač. c, čl. 38 is not special, and the
collision is not settled (`unsettled_if_article_read_as_one`). That merges two paragraphs that each have their own subject
and their own addressee, and is not the reading taken: a surplus item in a transitional list is a drafting slip that the
special rule corrects.
-/

namespace BihLaw.Findings.Bih0795

/-- The detailed rule on the content of a kind of public document of čl. 38 is adopted. -/
structure Rule where
  /-- The document is the diploma or its supplement. -/
  diploma : Bool
  deriving Repr

/-- Who adopts the rule. -/
inductive Adopter where
  | institution
  | stateBody
  /-- The competent ministry or the minister. -/
  | ministry
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article }

/-- Čl. 38 st. 2: 'Bliži propis o sadržaju javnih isprava, osim diplome i dodatka diplomi donosi visokoškolska ustanova.'

Conditions encoded: a document other than the diploma and its supplement. Compliant: the institution adopts. -/
def byInstitution : Norm Rule Adopter :=
  { source := src "čl. 38 st. 2"
    enacted := 20090714
    scope := fun s => s.diploma = false
    deontic := .duty fun _ c => c = .institution }

/-- Čl. 38 st. 3: 'Bliži propis o sadržaju diplome i dodatka diplomi donosi nadležno državno tijelo.'

Conditions encoded: the diploma or its supplement. Compliant: the State body adopts. -/
def byStateBody : Norm Rule Adopter :=
  { source := src "čl. 38 st. 3"
    enacted := 20090714
    scope := fun s => s.diploma = true
    deontic := .duty fun _ c => c = .stateBody }

/-- Čl. 155 tač. c: 'Nadležno ministarstvo odnosno ministar će … donijeti bliže propise o: … c) sadržaju javnih isprava iz
članka 38. ovog Zakona,'.

Conditions encoded: none, every public document of čl. 38. Compliant: the Ministry or the minister adopts. -/
def byMinistry : Norm Rule Adopter :=
  { source := src "čl. 155 tač. c"
    enacted := 20090714
    scope := fun _ => True
    deontic := .duty fun _ c => c = .ministry }

/-- The rule on the content of the document on a completed part of a programme (čl. 39 st. 2). -/
def certificate : Rule := { diploma := false }

/-- The rule on the content of the diploma. -/
def diplomaRule : Rule := { diploma := true }

/-- The two do collide on who adopts the rule for a document other than the diploma … -/
theorem collide : Collide byInstitution byMinistry certificate :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => Adopter.noConfusion (h.1.symm.trans h.2)⟩

/-- … but čl. 38 st. 2 is the special rule of the same act, and prevails. -/
theorem settled : Settled byInstitution byMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, diplomaRule, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So does st. 3 for the diploma, if the State body is not the Ministry. -/
theorem settled_diploma : Settled byStateBody byMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, certificate, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict byInstitution byMinistry :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- St. 2 and st. 3 together cover every document of čl. 38. -/
theorem article38_exhausts (s : Rule) : byInstitution.scope s ∨ byStateBody.scope s := by
  cases s with
  | mk d => cases d <;> simp [byInstitution, byStateBody]

/-- Čl. 38 st. 2 and 3 merged into one norm, the reading not taken. -/
def article38 : Norm Rule Adopter :=
  { source := src "čl. 38 st. 2–3"
    enacted := 20090714
    scope := fun _ => True
    deontic := .duty fun s c => c = if s.diploma then .stateBody else .institution }

/-- On that reading neither side is special and no rule decides. -/
theorem unsettled_if_article_read_as_one : ¬ Settled article38 byMinistry ∧ ¬ Settled byMinistry article38 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0795
