import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0285, cross-check (MH-645)

Second formalization, written without reading `BihLaw.Findings.Bih0285` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-645 and the texts in
`corpus/canton-unsko-sanski/zakon-o-osnovnom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona 19/23,
20/24, 5/26) and `corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-osnovno-obrazovanje/` (20/24).

**The law** (Zakon o osnovnom odgoju i obrazovanju USK; published 18. 9. 2023, in force on the eighth day, 26. 9. 2023,
čl. 170; the amendments 20/24 and 5/26 leave čl. 148 and 167 unchanged).

* čl. 148 st. 1: the primary school has a secretary "čiji su profil i stručna sprema propisani Pedagoškim standardima
  i normativima". A delegation of the qualification to the standards; it is no clause by which the transitional
  rule of čl. 167 gives way to them ('ako … nije drugačije određeno'), so `yields` is left empty.
* čl. 167 st. 3: "Lica zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja na
  dan stupanja na snagu ovog Zakona imaju najmanje 30 godina radnog iskustva na ovim poslovima, mogu ostati na ovim
  poslovima."
* čl. 167 st. 4: "Lica zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja na
  dan stupanja na snagu ovog Zakona nemaju 30 godina radnog iskustva na ovim poslovima dužna su u roku od 5 godina
  steći propisanu stručnu spremu." A duty: acquire the prescribed qualification by 26. 9. 2028.

**The bylaw** (Pedagoški standardi i normativi za osnovno obrazovanje, Government of the Canton, 20/24; adopted
under čl. 38 st. 2 of the law, in force on adoption, 19. 6. 2024, its čl. 83).

* čl. 41 st. 4 tač. a: "Za obavljanje poslova sekretara škole potreban je VI ili VII stepen stručne spreme (pravni ili
  ekonomski). Sekretar zatečen na poslovima i zadacima sekretara škole sa IV stepenom stručne spreme sa preko 25
  godina radnog iskustva ima pravo zadržati poziciju."
* tač. b: "Sekretar iz prethodnog stava s manje od 25 godina radnog iskustva obavezan je u roku od četiri godine steći
  kvalifikaciju u skladu s ovim pedagoškim standardima." Against tač. b, tač. a's right to keep the post carries no
  duty to acquire the qualification: the permission is to stay as secretary without the VI or VII level.

**Reading.** The bylaw names no day for the experience; it is read on its entry into force (19. 6. 2024), when the
secretary is "zatečen". It counts all work experience ("radnog iskustva"); the law counts experience "na ovim
poslovima" on 26. 9. 2023. The witness's experience is all as school secretary, so both readings of the bylaw's
experience agree on it.

**The collision.** A secretary of a primary school in the canton with the IV level, in the post on both days, with 27
years of experience as secretary on 26. 9. 2023 (27 years and about 9 months on 19. 6. 2024): more than 25 years, less
than 30. The law requires the VI or VII level by 26. 9. 2028; the bylaw lets the secretary keep the post without it.

**Priority.** A law and a bylaw of the canton: specialis and posterior do not reach across ranks, neither text yields
(`unsettled_of_rank_ne`). The law prevails (*superior*), which does not reconcile: the bylaw is unlawful where it
collides.

Experience is counted in whole months.
-/

namespace BihLaw.Findings.Bih0285CrossCheck

open BihLaw

/-- A person working as secretary of a primary school of the Una-Sana Canton. -/
structure Situation where
  /-- a primary school under the law (čl. 1) -/
  primarySchool : Bool
  /-- in the post of school secretary on 26. 9. 2023, when the law entered into force ('zatečena') -/
  inPostAtLaw : Bool
  /-- in the post of school secretary on 19. 6. 2024, when the standards entered into force ('zatečen') -/
  inPostAtStandards : Bool
  /-- the level ('stepen') of the qualification held -/
  level : Nat
  /-- months of experience on secretary work on 26. 9. 2023 ('na ovim poslovima') -/
  secretaryMonthsAtLaw : Nat
  /-- months of work experience on 19. 6. 2024 ('radnog iskustva') -/
  workMonthsAtStandards : Nat
  deriving Repr, DecidableEq

/-- What the secretary does: acquires the VI or VII level by 26. 9. 2028, and stays in the post. -/
structure Conduct where
  acquiresQualification : Bool
  keepsPost : Bool
  deriving Repr, DecidableEq

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

def standards (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- čl. 41 st. 4 tač. a of the standards. Conditions: a "[s]ekretar zatečen na poslovima i zadacima sekretara škole sa
IV stepenom stručne spreme sa preko 25 godina radnog iskustva" (over 300 months). Permission: "ima pravo zadržati
poziciju", with no duty to acquire the qualification (contrast tač. b). -/
def keepPost : Norm Situation Conduct :=
  { source := standards "čl. 41 st. 4 tač. a"
    scope := fun s => s.primarySchool = true ∧ s.inPostAtStandards = true ∧ s.level = 4 ∧
      300 < s.workMonthsAtStandards
    deontic := .permission fun _ c => c.keepsPost = true }

/-- čl. 167 st. 4 of the law. Conditions: "[l]ica zatečena na poslovima sekretara škole sa završenim IV stepenom
propisane stručne spreme, koja na dan stupanja na snagu ovog Zakona nemaju 30 godina radnog iskustva na ovim
poslovima" (under 360 months). Duty: "dužna su u roku od 5 godina steći propisanu stručnu spremu". -/
def acquire : Norm Situation Conduct :=
  { source := zoo "čl. 167 st. 4"
    scope := fun s => s.primarySchool = true ∧ s.inPostAtLaw = true ∧ s.level = 4 ∧ s.secretaryMonthsAtLaw < 360
    deontic := .duty fun _ c => c.acquiresQualification = true }

/-- The witness: a secretary with the IV level, in the post since well before 2023, with 27 years (324 months) of
secretary work on 26. 9. 2023 and 333 months of work experience on 19. 6. 2024. -/
def witness : Situation :=
  { primarySchool := true, inPostAtLaw := true, inPostAtStandards := true, level := 4,
    secretaryMonthsAtLaw := 324, workMonthsAtStandards := 333 }

theorem collide : Collide keepPost acquire witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, ⟨false, true⟩, rfl, ?_⟩
  intro h
  cases h

/-- In the case of the claim a primary-school secretary with the IV level has 27 years of experience as secretary
when the law enters into force, and more than 25 years when the standards do. čl. 167 st. 4 of the law obliges the
secretary to acquire the prescribed (VI or VII) level within five years; čl. 41 st. 4 tač. a of the standards gives
the secretary the right to keep the post without it. A bylaw against its law, neither yielding: the conflict is
genuine. -/
theorem conflict : GenuineConflict keepPost acquire :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0285CrossCheck
