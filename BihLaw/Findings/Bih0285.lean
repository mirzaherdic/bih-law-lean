import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0285: a primary-school secretary with a IV-level qualification and more than 25 but less than 30 years' experience: must acquire the prescribed qualification within five years (Zakon o osnovnom odgoju i obrazovanju čl. 167 st. 4) vs has the right to keep the post (Pedagoški standardi i normativi za osnovno obrazovanje čl. 41 st. 4 tač. a)

Formalized in MH-641.

Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26), čl. 167 st. 3: 'Lica
zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja na dan stupanja na snagu
ovog Zakona imaju najmanje 30 godina radnog iskustva na ovim poslovima, mogu ostati na ovim poslovima.' st. 4: 'Lica
zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja na dan stupanja na snagu
ovog Zakona nemaju 30 godina radnog iskustva na ovim poslovima dužna su u roku od 5 godina steći propisanu stručnu
spremu.' čl. 170: in force on the eighth day after publication (19/23 appeared on 18. 9. 2023). čl. 38 st. 1: the
pedagogical standards are adopted by the Government.

Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24; adopted under the
law 19/23, in force on adoption, čl. 83), čl. 41 st. 4: 'a) Za obavljanje poslova sekretara škole potreban je VI ili VII
stepen stručne spreme (pravni ili ekonomski). Sekretar zatečen na poslovima i zadacima sekretara škole sa IV stepenom
stručne spreme sa preko 25 godina radnog iskustva ima pravo zadržati poziciju. b) Sekretar iz prethodnog stava s manje
od 25 godina radnog iskustva obavezan je u roku od četiri godine steći kvalifikaciju u skladu s ovim pedagoškim
standardima.'

Modelling choices.
* Situation: a secretary of a primary school with a IV-level qualification: whether found in the post on the day the
  law entered into force and the years of experience 'na ovim poslovima' then, and whether found in the post when the
  standards entered into force and the years of work experience then. The standards count any work experience
  ('radnog iskustva'), the law experience in the secretary's work, which only widens the standards' case.
* Conduct: whether the secretary keeps the post, and whether she has acquired the prescribed VI- or VII-level
  qualification when the law's five years run out.
* **The reading of 'ima pravo zadržati poziciju'.** Read with tač. b (a secretary with less than 25 years 'obavezan je …
  steći kvalifikaciju'), the right of tač. a is to keep the post with the IV-level qualification, without acquiring the
  prescribed one; the standards set no time limit. It is modelled as allowing her to keep the post, whether or not she
  acquires the qualification. The law's st. 4 obliges her to acquire it within five years.
* Priority: the law against the Government's bylaw adopted under it: `superior` names the law as the norm to apply, but
  specialis and posterior do not reach across ranks and nothing settles the collision (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0285

/-- A secretary of a primary school in the canton with a IV-level qualification. -/
structure Secretary where
  /-- Holds the IV-level qualification ('sa završenim IV stepenom', law; 'sa IV stepenom', standards). -/
  ivLevel : Bool
  /-- Found in the post of secretary on the day the law entered into force ('zatečena … na dan stupanja na snagu'). -/
  inPostAtLaw : Bool
  /-- Whole years of experience in the secretary's work on that day ('radnog iskustva na ovim poslovima'). -/
  yearsOnJobAtLaw : Nat
  /-- Found in the post when the standards entered into force ('zatečen na poslovima i zadacima sekretara'). -/
  inPostAtStandards : Bool
  /-- Whole years of work experience then ('radnog iskustva'). -/
  yearsWorkAtStandards : Nat
  deriving Repr

/-- What the secretary does by the end of the law's five years. -/
structure Conduct where
  /-- She keeps the post of secretary. -/
  keepsPost : Bool
  /-- She has acquired the prescribed VI- or VII-level qualification (law or economics). -/
  acquired : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24",
    article := article }

/-- Law čl. 167 st. 4: 'Lica zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja
na dan stupanja na snagu ovog Zakona nemaju 30 godina radnog iskustva na ovim poslovima dužna su u roku od 5 godina
steći propisanu stručnu spremu.'

Conditions encoded: a secretary with the IV-level qualification, found in the post on the day the law entered into
force, with less than 30 years in the secretary's work then. Compliant: she has acquired the prescribed qualification
within the five years. -/
def lawDuty : Norm Secretary Conduct :=
  { source := lawSource "čl. 167 st. 4"
    scope := fun s => s.ivLevel = true ∧ s.inPostAtLaw = true ∧ s.yearsOnJobAtLaw < 30
    deontic := .duty fun _ c => c.acquired = true }

/-- Standards čl. 41 st. 4 tač. a: 'Sekretar zatečen na poslovima i zadacima sekretara škole sa IV stepenom stručne spreme
sa preko 25 godina radnog iskustva ima pravo zadržati poziciju.'

Conditions encoded: a secretary with the IV-level qualification, found in the post when the standards entered into
force, with more than 25 years of work experience. Allowed: keeping the post (with the IV-level qualification; see the
reading above). -/
def standardsRight : Norm Secretary Conduct :=
  { source := standardsSource "čl. 41 st. 4 tač. a"
    scope := fun s => s.ivLevel = true ∧ s.inPostAtStandards = true ∧ 25 < s.yearsWorkAtStandards
    deontic := .permission fun _ c => c.keepsPost = true }

/-- Witness: the secretary of a public primary school in the canton (a hypothetical case) holds a IV-level
qualification; on 26 September 2023, when the law entered into force, she had 27 years in the secretary's work (and of
work experience); she was still in the post when the standards entered into force in July 2024, with 28 years of work
experience. -/
def witness : Secretary :=
  { ivLevel := true, inPostAtLaw := true, yearsOnJobAtLaw := 27, inPostAtStandards := true, yearsWorkAtStandards := 28 }

/-- In the witness both norms govern: with 27 years in the work in 2023 she has less than 30, so the law obliges her to
acquire the VI- or VII-level qualification by 2028; with 28 years of work experience in 2024 she has more than 25, so
the standards give her the right to keep the post with the IV-level qualification. Keeping the post without acquiring
it, which the standards allow, breaches the law's duty. A law against a bylaw: genuine (the law is the one to apply). -/
theorem conflict : GenuineConflict lawDuty standardsRight :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      ⟨{ keepsPost := true, acquired := false }, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: with 30 years in the work in 2023 the law lets her stay (st. 3) and st. 4 does not reach her. -/
theorem no_collision_thirty_years :
    ¬ Collide lawDuty standardsRight { witness with yearsOnJobAtLaw := 30, yearsWorkAtStandards := 31 } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: with exactly 25 years of work experience in 2024 the standards give no right to keep the post (tač. b
obliges her too), and nothing collides. -/
theorem no_collision_twenty_five :
    ¬ Collide lawDuty standardsRight { witness with yearsOnJobAtLaw := 24, yearsWorkAtStandards := 25 } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0285
