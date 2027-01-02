import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0872 (rejected): content of public documents other than the diploma: rule adopted by the higher education institution (Kanton 10 Zakon o visokom obrazovanju čl. 43 st. 2) vs by the Ministry or the minister (čl. 158 tač. c)

Formalized in MH-3029. The collision is settled by *lex specialis*: `settled`, `not_genuine`.

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09, no amendment found):
* čl. 43 st. 2: 'Bliži propis o sadržaju javnih isprava, osim diplome i dodatka diplomi donosi visokoškolska ustanova.'
* čl. 43 st. 3: 'Bliži propis o sadržaju diplome i dodatka diplomi donosi nadležno državno tijelo.'
* čl. 158: 'Nadležno ministarstvo odnosno ministar će u roku od godinu dana od dana stupanja na snagu ovog zakona donijeti
  bliže propise o: … c) sadržaju javnih isprava iz članka 43. ovog Zakona,'

Modelling choices.
* Situation: the detailed rule on the content of a kind of public document of čl. 43 is adopted. Conduct: who adopts it.
* Čl. 158 tač. c names the 'javne isprave iz članka 43.' without a restriction: all of them. Čl. 43 st. 2 takes only those
  other than the diploma and its supplement, st. 3 only these two. Each is strictly narrower than tač. c, in the same act.
* The same words as in ŽZH (BIH-0795, rejected). This is where the case differs from BIH-0267, whose two provisions name the same act with the same title, so that neither
  is narrower. As there, the one-year limit of čl. 158 is not made a condition of that norm alone: it says when the rule is
  to be adopted, not which rules it concerns.
* No clause of either article gives way or overrides.

What the rejection rests on. St. 2 and st. 3 together cover every document of čl. 43 (`article43_exhausts`), so if the
'nadležno državno tijelo' of st. 3 is not the Ministry (framework law čl. 50 gives the diploma's form and content to the
Agency), the special rules leave tač. c nothing. Read as one norm with the scope of tač. c, čl. 43 is not special, and the
collision is not settled (`unsettled_if_article_read_as_one`). That merges two paragraphs that each have their own subject
and their own addressee, and is not the reading taken: a surplus item in a transitional list is a drafting slip that the
special rule corrects.
-/

namespace BihLaw.Findings.Bih0872

/-- The detailed rule on the content of a kind of public document of čl. 43 is adopted. -/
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
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

/-- Čl. 43 st. 2: 'Bliži propis o sadržaju javnih isprava, osim diplome i dodatka diplomi donosi visokoškolska ustanova.'

Conditions encoded: a document other than the diploma and its supplement. Compliant: the institution adopts. -/
def byInstitution : Norm Rule Adopter :=
  { source := src "čl. 43 st. 2"
    enacted := 20091128
    scope := fun s => s.diploma = false
    deontic := .duty fun _ c => c = .institution }

/-- Čl. 43 st. 3: 'Bliži propis o sadržaju diplome i dodatka diplomi donosi nadležno državno tijelo.'

Conditions encoded: the diploma or its supplement. Compliant: the State body adopts. -/
def byStateBody : Norm Rule Adopter :=
  { source := src "čl. 43 st. 3"
    enacted := 20091128
    scope := fun s => s.diploma = true
    deontic := .duty fun _ c => c = .stateBody }

/-- Čl. 158 tač. c: 'Nadležno ministarstvo odnosno ministar će … donijeti bliže propise o: … c) sadržaju javnih isprava iz
članka 43. ovog Zakona,'.

Conditions encoded: none, every public document of čl. 43. Compliant: the Ministry or the minister adopts. -/
def byMinistry : Norm Rule Adopter :=
  { source := src "čl. 158 tač. c"
    enacted := 20091128
    scope := fun _ => True
    deontic := .duty fun _ c => c = .ministry }

/-- The rule on the content of the document on a completed part of a programme (čl. 44 st. 2). -/
def certificate : Rule := { diploma := false }

/-- The rule on the content of the diploma. -/
def diplomaRule : Rule := { diploma := true }

/-- The two do collide on who adopts the rule for a document other than the diploma … -/
theorem collide : Collide byInstitution byMinistry certificate :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => Adopter.noConfusion (h.1.symm.trans h.2)⟩

/-- … but čl. 43 st. 2 is the special rule of the same act, and prevails. -/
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

/-- St. 2 and st. 3 together cover every document of čl. 43. -/
theorem article43_exhausts (s : Rule) : byInstitution.scope s ∨ byStateBody.scope s := by
  cases s with
  | mk d => cases d <;> simp [byInstitution, byStateBody]

/-- Čl. 43 st. 2 and 3 merged into one norm, the reading not taken. -/
def article43 : Norm Rule Adopter :=
  { source := src "čl. 43 st. 2–3"
    enacted := 20091128
    scope := fun _ => True
    deontic := .duty fun s c => c = if s.diploma then .stateBody else .institution }

/-- On that reading neither side is special and no rule decides. -/
theorem unsettled_if_article_read_as_one : ¬ Settled article43 byMinistry ∧ ¬ Settled byMinistry article43 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0872
