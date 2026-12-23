import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0774: criteria, standards and norms for higher education: adopted by the Government (HNK Zakon o visokom obrazovanju čl. 18 st. 1–2) vs by the Ministry within twelve months (čl. 129 st. 1 tač. b)

Formalized in MH-783.

Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 4/12,
never amended, in force 21 April 2012).
* Čl. 18 st. 1: 'Visokoškolska ustanova može početi s radom i obavljanjem djelatnosti ako ispunjava kriterije, standarde i
  normative za visoko obrazovanje ( u daljem tekstu: Standardi i normativi) koje propisuje Vlada.' St. 2: 'Standarde i
  normative iz stava 1. ovog člana donosi Vlada.'
* Čl. 129 st. 1: 'Ministarstvo će u roku dvanaest (12) mjeseci od dana stupanja na snagu ovog Zakona donijeti propise o:
  … b) kriterijima, standardima i normativima (član 18. ovog Zakona);'

One act, not two. Tač. b names its subject with the three words of čl. 18 st. 1 ('kriterije, standarde i normative') and
cites čl. 18, whose only act is the Government's. Every other item of st. 1 that cites an article cites the one that gives
the Ministry its act (tač. a čl. 15 st. 5, tač. c čl. 27 st. 5, tač. d čl. 33 st. 4, tač. e čl. 34 st. 4, tač. f čl. 38
st. 2, tač. g čl. 104 st. 1), so an item says who adopts the act of the cited article. The other reading, that the
Ministry adopts further rules implementing the Government's Standards and norms (čl. 139 st. 2 calls the acts of čl. 129
'provedbenih propisa'), would leave both provisions met; no article of the law names such rules, and čl. 139 st. 2 uses
the word for all the items alike, those that are the only act on their subject included. The finding names it as a doubt.

Is čl. 129 st. 1 tač. b *lex specialis* for the first act? Not taken, as in the certified BIH-0267: a transitional item
that cites the article it carries out sets a time limit for that article's act and carves no case out of it. The
situation is therefore the adoption of the act the law calls for, for both provisions alike.

Modelling choices.
* Both provisions are read as competence norms: a duty on who adopts the one act. The twelve months bear on the date, not
  on who adopts, and are not modelled.
* Conduct: the body that adopts the act. The Government is not the Ministry.
* Priority: one act (no *posterior*); no clause on which prevails; the same scope (no *specialis*):
  `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0774

/-- The regulation of criteria, standards and norms for higher education in the canton. -/
structure Adoption where
  /-- The act on 'kriteriji, standardi i normativi' of čl. 18, which the law calls for, is adopted. -/
  standardsAdopted : Bool
  deriving Repr

/-- The bodies the two provisions name. -/
inductive Body where
  | government
  | ministry
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12", article }

/-- Čl. 18 st. 2 with st. 1: "Standarde i normative iz stava 1. ovog člana donosi Vlada."

Conditions encoded: the act on criteria, standards and norms is adopted. Compliant: the Government adopts it. -/
def byGovernment : Norm Adoption Body :=
  { source := src "čl. 18 st. 2"
    scope := fun s => s.standardsAdopted = true
    deontic := .duty fun _ b => b = .government }

/-- Čl. 129 st. 1 tač. b: "Ministarstvo će u roku dvanaest (12) mjeseci od dana stupanja na snagu ovog Zakona donijeti
propise o: … b) kriterijima, standardima i normativima (član 18. ovog Zakona);"

Conditions encoded: the act of čl. 18 is adopted. Compliant: the Ministry adopts it. -/
def byMinistry : Norm Adoption Body :=
  { source := src "čl. 129 st. 1 tač. b"
    scope := fun s => s.standardsAdopted = true
    deontic := .duty fun _ b => b = .ministry }

/-- Witness: the act on criteria, standards and norms the law calls for is adopted. -/
def witness : Adoption := { standardsAdopted := true }

theorem collide : Collide byGovernment byMinistry witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: after the law entered into force the criteria, standards and norms on which institutions are
licensed (čl. 25 st. 3) are to be adopted. Čl. 18 says the Government adopts them, čl. 129 st. 1 tač. b the Ministry. One
law, the same act in both provisions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict byGovernment byMinistry :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where no such act is adopted, neither provision governs and nothing collides. -/
theorem no_collision_without_adoption (s : Adoption) (h : s.standardsAdopted = false) :
    ¬ Collide byGovernment byMinistry s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1)

end BihLaw.Findings.Bih0774
