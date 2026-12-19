import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0268: rulebook on the selection of primary school directors: adopted by the minister (USK Zakon o osnovnom odgoju i obrazovanju čl. 138 st. 2) vs adopted by the Government on the Ministry's proposal within six months (čl. 164 st. 1 tač. b)

Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26; amendments applied
in `corpus/`). Čl. 138 st. 2 and čl. 164 are the text of 19/23 (20/24 čl. 1 changed only čl. 138 st. 1, the
qualification; corrected in the MH-533 temporal recheck), so both have governed together since the law entered into
force (čl. 170: the eighth day after publication; 26 September 2023). Formalized in MH-622.

The provisions.
* Čl. 138 st. 2: 'Direktora javne osnovne škole imenuje i razrješava školski odbor, uz saglasnost ministra i provedene
  procedure utvrđene pravilnikom kojeg donosi ministar.'
* Čl. 139 st. 2: 'Školski odbor raspisuje konkurs za izbor direktora u dnevnim novinama koje izlaze na području Bosne i
  Hercegovine na način i postupak u skladu sa pravilnikom iz člana 138. ovog Zakona.'
* Čl. 164 st. 1 (heading 'Obaveze Vlade u donošenju i usklađivanju ostalih propisa i akata'): 'Vlada će na prijedlog
  Ministarstva, u roku od 6 mjeseci od dana stupanja na snagu ovog Zakona donijeti: … b) Pravilnik o kriterijima i
  načinu izbora direktora.'
* Čl. 165 st. 1: 'Ministar će u roku od šest mjeseci donijeti sve propise iz svoje nadležnosti utvrđene Zakonom.'

One act, not two (the reading taken). The rulebook of čl. 138 sets the procedure for appointing a director, and čl. 139
st. 2 says what it covers: the competition 'za izbor direktora' is run 'na način i postupak u skladu sa pravilnikom iz
člana 138.'. The Government's act is a rulebook 'o … načinu izbora direktora': the same subject in the same words
('način', 'izbor direktora'). The law calls for no other rulebook on the selection of directors and names no other
criteria for it besides the conditions of čl. 138 st. 1, which the law itself fixes. So both provisions are read as
naming the body that adopts the one rulebook on how directors of primary schools are selected. Unlike BIH-0267
(čl. 91 st. 1 tač. b cites '(član 15. Zakona)'), čl. 164 st. 1 tač. b cites no article, and its title adds 'kriterijima';
that the legislature meant two acts (the minister's on the procedure, the Government's on the criteria) is the doubt
the finding's explanation names. On that reading the two bodies can each adopt their act and nothing collides here.

Is čl. 164 st. 1 tač. b *lex specialis* for the first rulebook (the specialis question of a transitional 'Vlada će u
roku od … donijeti', BIH-0267)? Not taken, for the same reasons: čl. 164 orders the adoption of acts within a time
limit after the law's entry into force; it does not carve a special case out of čl. 138, and čl. 165 st. 1 gives the
minister the same six months for 'sve propise iz svoje nadležnosti utvrđene Zakonom', which takes in the rulebook of
čl. 138 st. 2. The situation is therefore restricted, for both provisions alike, to the rulebook the law calls for
after its entry into force (a restriction of the model goes into the situation type, not into one norm).

Modelling choices.
* Both provisions are read as competence norms naming the body that adopts the one act (a duty on who adopts it), as
  in BIH-0267 and BIH-0459. The six-month time limit of čl. 164 is a condition on the date, which does not touch who
  adopts; it is not modelled.
* Situation: the rulebook on the selection of primary school directors that the law calls for is adopted. Conduct:
  who adopts it and on whose proposal.
* A minister's act is not the Government's, and a minister's final act is not a proposal: no adoption meets both.
* Priority: one act (no *posterior*); no clause says which provision prevails; the same act in both (the same scope),
  so *lex specialis* does not decide: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0268

/-- The adoption of the rulebook on the selection of primary school directors that the law calls for. -/
structure Adoption where
  /-- The rulebook setting the procedure and manner of selecting directors of public primary schools (čl. 138 st. 2,
  čl. 139 st. 2, čl. 164 st. 1 tač. b) is adopted. -/
  rulebookAdopted : Bool
  deriving Repr

/-- The bodies that could adopt or propose the act. -/
inductive Body where
  | minister
  | ministry
  | government
  | none
  deriving DecidableEq, Repr

/-- The act adopting the rulebook: who adopts it and on whose proposal. -/
structure Act where
  adoptedBy : Body
  proposedBy : Body
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

/-- Čl. 138 st. 2: "Direktora javne osnovne škole imenuje i razrješava školski odbor, uz saglasnost ministra i
provedene procedure utvrđene pravilnikom kojeg donosi ministar." (with čl. 139 st. 2: the competition 'na način i
postupak u skladu sa pravilnikom iz člana 138.')

Conditions encoded: the rulebook is adopted. Compliant: the minister adopts it. -/
def byMinister : Norm Adoption Act :=
  { source := src "čl. 138 st. 2"
    scope := fun s => s.rulebookAdopted = true
    deontic := .duty fun _ a => a.adoptedBy = .minister }

/-- Čl. 164 st. 1 tač. b: "Vlada će na prijedlog Ministarstva, u roku od 6 mjeseci od dana stupanja na snagu ovog
Zakona donijeti: … b) Pravilnik o kriterijima i načinu izbora direktora."

Conditions encoded: the rulebook is adopted. Compliant: the Government adopts it on the Ministry's proposal. -/
def byGovernment : Norm Adoption Act :=
  { source := src "čl. 164 st. 1 tač. b"
    scope := fun s => s.rulebookAdopted = true
    deontic := .duty fun _ a => a.adoptedBy = .government ∧ a.proposedBy = .ministry }

/-- Witness: the rulebook on the selection of primary school directors the law calls for is adopted. -/
def witness : Adoption := { rulebookAdopted := true }

theorem collide : Collide byMinister byGovernment witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2, _⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: after the law entered into force (26 September 2023), the rulebook by which a school board
runs the competition for and appoints the director of a public primary school is to be adopted. Čl. 138 st. 2 says
the minister adopts it; čl. 164 st. 1 tač. b that the Government adopts it, within six months, on the Ministry's
proposal. One act cannot be adopted both by the minister and by the Government; and a board that appoints after the
procedure of a Government rulebook has not followed a procedure 'utvrđene pravilnikom kojeg donosi ministar'. One law,
the same act in both provisions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict byMinister byGovernment :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where no rulebook is adopted, neither provision governs and nothing collides. -/
theorem no_collision_without_adoption (s : Adoption) (h : s.rulebookAdopted = false) :
    ¬ Collide byMinister byGovernment s := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : s.rulebookAdopted = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

end BihLaw.Findings.Bih0268
