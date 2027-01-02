import BihLaw.Defects

/-!
# BIH-4022: proof of a status for free legal aid in Županija Posavska 'od Zavoda', rejected

Zakon o pružanju besplatne pravne pomoći, Narodne novine Županije Posavske 6/20 ("L"). Decided in MH-3536.

* Čl. 11 st. 1 gives the right 'na osnovu statusa' to eight groups, among them 'e) nezaposlena osoba'.
* Čl. 12: 'Status osoba iz članka 11. stavak (1) ovog Zakona dokazuje se odgovarajućim ispravama izdanim od Zavoda kojima je utvrđen status te osobe.'
* Čl. 3 tač. f: 'Županijski zavod za pružanje pravne pomoći (u daljnjem tekstu: Zavod)'. Čl. 37: 'Zavod osigurava pružanje besplatne pravne pomoći …'.
* Čl. 15 st. 1: the application is filed with the Zavod 'uz priložene dokaze o ispunjavanju uvjeta'.

**The candidate** took 'od Zavoda' to the letter: the paper by which unemployment was established would have to come from the legal aid institute, which
establishes no such status, before the application to it is filed.

**'Zavod' stands here for the competent body.** Signs, all from texts read:
1. The act's own context: the paper is one 'kojima je utvrđen status', and the act has the institute establish only poor means (čl. 11 st. 2), not a status.
   To the letter the right of čl. 11 st. 1 could be proved by nobody. Čl. 15 st. 4 has others prove their status by papers 'nadležnog tijela'.
2. The minister's form for these very persons (rulebook 1/22, Obrazac 1) asks for 'Uvjerenje broj: od (nadležno tijelo i datum)'.
3. The same sentence in the sister laws: 'dokumentima izdatim od nadležnog organa kojima je utvrđen status tog lica' (Kanton Sarajevo čl. 12; so too
   Hercegovačko-neretvanski čl. 12, Zeničko-dobojski čl. 14, Tuzlanski čl. 15 st. 1, Kanton 10 čl. 13, state law čl. 16). Čl. 12 is that sentence with
   'nadležnog organa' replaced by 'Zavoda', the name the act gives to the body competent for *legal aid*.

Read so, the duty can be met (`not_defect`). This is an inference, no clause: the word is a slip that stays in the text. `impossible_to_the_letter`
proves the reading not taken; it needs that the institute has no such paper to give, which follows from its tasks and from no express ban.

The employment service keeps the record of the unemployed (FBiH Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba čl. 14 st. 1)
and, as an institution with public powers, issues certificates on it (FBiH Zakon o upravnom postupku čl. 169 st. 1, 2). The model is for the unemployed,
the candidate's case; for the other statuses the reading is the same.
-/

namespace BihLaw.Findings.Bih4022

open BihLaw

inductive Body where
  /-- The legal aid institute, 'Zavod' of čl. 3 tač. f. -/
  | institute
  | employmentService
  deriving Repr, DecidableEq

/-- Someone who applies on the ground of čl. 11 st. 1 tač. e. -/
structure Applicant where
  /-- Entered in the employment service's record of the unemployed. -/
  registered : Bool
  deriving Repr

/-- A paper enclosed as proof of the status, by its issuer. -/
structure Paper where
  issuer : Body
  deriving Repr

/-- The bodies that can have issued a paper by which this applicant's unemployment was established: the employment service for those in its record. The
institute establishes no unemployment (čl. 11 st. 2, 37). -/
def CanExist (a : Applicant) (p : Paper) : Prop :=
  p.issuer = .employmentService ∧ a.registered = true

/-- Čl. 12 with čl. 15 st. 1 (quoted above). Condition: the applicant has the status, established in the record. Compliant: an existing paper by which it was
established, from a body that `from'` admits. -/
def proof (from' : Body → Prop) : Norm Applicant Paper :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
        gazette := "Narodne novine Županije Posavske 6/20", article := "čl. 12" }
    enacted := 20200617
    scope := fun a => a.registered = true
    deontic := .duty fun a p => from' p.issuer ∧ CanExist a p }

/-- The reading taken: the body competent for the status, here the employment service. -/
def CompetentBody (b : Body) : Prop := b = .employmentService

/-- **BIH-4022 is no defect**: the registered unemployed person encloses the employment service's certificate. -/
theorem not_defect : ¬ ImpossibleDuty (proof CompetentBody) :=
  not_impossibleDuty_of_meetable rfl fun _ h => ⟨⟨.employmentService⟩, rfl, rfl, h.1⟩

/-- Control, the reading not taken: only papers of the legal aid institute. -/
theorem impossible_to_the_letter : ImpossibleDuty (proof fun b => b = .institute) :=
  ⟨⟨true⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ ⟨h, he, _⟩ => Body.noConfusion (h.symm.trans he)⟩

end BihLaw.Findings.Bih4022
