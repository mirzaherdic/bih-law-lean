import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0266: pedagogical standards and norms for preschool education: adopted by the minister (USK Zakon o predškolskom odgoju i obrazovanju čl. 5 st. 2) vs adopted by the Government on the Ministry's proposal (čl. 34 st. 3; also čl. 15 st. 4 and čl. 91 st. 1 tač. a)

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26, the original text, not
amended; published 10. 3. 2026, in force on the eighth day, čl. 98). Formalized in MH-156.

The provisions.
* Čl. 5 st. 2 (heading 'Definiranje pojmova'): 'Pedagoški standardi i normativi za predškolski odgoj i obrazovanje
  (u daljnjem tekstu: pedagoški standardi i normativi) predstavljaju akt koji sadrži mjerila za ispunjenost uslova
  predškolske ustanove u pogledu prostora, opreme, odgojno-obrazovnih grupa, kvalifikacija zaposlenih te ga donosi
  ministar Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona (u daljnjem tekstu: Ministar).'
* Čl. 34 st. 3: 'Pedagoške standarde i normative iz stava (1) ovog člana donosi Vlada Unsko-sanskog kantona na
  prijedlog Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona uz konsultacije sa
  reprezentativnim sindikatom.' St. 1 names the same act ('u skladu s Pedagoškim standardima i normativima').
* Čl. 15 st. 4 says the same as čl. 34 st. 3 ('Pedagoške standarde i normative iz stava (1) ovoga člana na prijedlog
  Ministarstva donosi Vlada uz konsultacije sa reprezentativnim Sindikatom'), and čl. 91 st. 1 tač. a orders the
  Government to adopt them within six months of the law's entry into force. They agree with čl. 34 st. 3 and are not
  modelled separately.
* Čl. 96 st. 2 keeps the earlier standards (27/18, 31/21, 26/22, 25/25) in application until the new ones are
  adopted: the act the provisions above allocate is the new standards.

Modelling choices.
* Čl. 5 st. 2 is a definition, but its last clause ('te ga donosi ministar') says who adopts the act, as čl. 34 st. 3
  does; both are read as competence norms naming the body that adopts the one act (a duty on who adopts it), as in
  BIH-0459. The other parts of the definition (what the standards contain) are not in question.
* Situation: the standards and norms for preschool education under this law are adopted. Conduct: who adopts them,
  on whose proposal, and whether the representative union was consulted.
* An act adopted by the minister is not one adopted by the Government, and a minister's act is a final act, not a
  proposal: no adoption meets both provisions.
* Priority: one act (no *posterior*); no clause says which provision prevails; both govern the same act in every
  case (the same scope), so *lex specialis* does not decide: `unsettled_within_act`. A definition is not by itself
  special against an operative rule on the same act, and nothing in the law makes it so.
-/

namespace BihLaw.Findings.Bih0266

/-- The adoption of the standards and norms for preschool education the law calls for. -/
structure Adoption where
  /-- The pedagogical standards and norms for preschool education (čl. 5 st. 2, čl. 34 st. 1 and 3) are adopted. -/
  standardsAdopted : Bool
  deriving Repr

/-- The bodies that could adopt or propose the act. -/
inductive Body where
  | minister
  | ministry
  | government
  | none
  deriving DecidableEq, Repr

/-- The act adopting the standards: who adopts it, on whose proposal, and whether the representative union was
consulted. -/
structure Act where
  adoptedBy : Body
  proposedBy : Body
  unionConsulted : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- Čl. 5 st. 2: "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje … predstavljaju akt koji sadrži
mjerila … te ga donosi ministar Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona"

Conditions encoded: the standards are adopted. Compliant: the minister adopts them. -/
def byMinister : Norm Adoption Act :=
  { source := src "čl. 5 st. 2"
    scope := fun s => s.standardsAdopted = true
    deontic := .duty fun _ a => a.adoptedBy = .minister }

/-- Čl. 34 st. 3: "Pedagoške standarde i normative iz stava (1) ovog člana donosi Vlada Unsko-sanskog kantona na
prijedlog Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona uz konsultacije sa reprezentativnim
sindikatom."

Conditions encoded: the standards are adopted. Compliant: the Government adopts them, on the Ministry's proposal,
after consulting the representative union. -/
def byGovernment : Norm Adoption Act :=
  { source := src "čl. 34 st. 3"
    scope := fun s => s.standardsAdopted = true
    deontic := .duty fun _ a =>
      a.adoptedBy = .government ∧ a.proposedBy = .ministry ∧ a.unionConsulted = true }

/-- Witness: the new standards and norms for preschool education are adopted. -/
def witness : Adoption := { standardsAdopted := true }

theorem collide : Collide byMinister byGovernment witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2, _⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: the new standards and norms for preschool education, which the law calls for and until
which the 27/18 standards stay in application (čl. 96 st. 2), are to be adopted. Čl. 5 st. 2 says the minister adopts
them; čl. 34 st. 3 (and čl. 15 st. 4, čl. 91 st. 1 tač. a) that the Government adopts them on the Ministry's
proposal after consulting the representative union. One act cannot be adopted both by the minister and by the
Government. One law, the same act in both provisions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict byMinister byGovernment :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where no standards are adopted, neither provision governs and nothing collides. -/
theorem no_collision_without_adoption (s : Adoption) (h : s.standardsAdopted = false) :
    ¬ Collide byMinister byGovernment s := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : s.standardsAdopted = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

end BihLaw.Findings.Bih0266
