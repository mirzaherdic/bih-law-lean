import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1201: who appoints the director of a private preschool institution in Kanton Sarajevo: the governing board, after a public competition and with the founder's consent (Zakon o predškolskom odgoju i obrazovanju čl. 48 st. 1) vs the founder (state Okvirni zakon čl. 37 st. 4)

Formalized in MH-959, the shape of the certified BIH-0563 (Županija Posavska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 1:
'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili propisima Republike
Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i općim aktima predškolske ustanove.' st. 4:
'Direktora privatne predškolske ustanove imenuje osnivač.' čl. 18 st. 3: 'Privatnu predškolsku ustanovu mogu osnovati
domaća i strana fizička i pravna lica …'. čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na privatne predškolske ustanove.'

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21,
31/22; amending laws applied by hand, MH-808; none touched the articles cited here), čl. 19 st. 1:
'Predškolsku ustanovu kao ustanovu … može osnovati domaće i strano pravno i fizičko lice (u daljnjem tekstu: Osnivač) u
svim oblicima svojine …'; st. 2: 'Predškolska ustanova kao javna ustanova …' is founded by a municipal council, the City
council or the Assembly of the Canton. čl. 48 st. 1: 'Direktora predškolske ustanove kao ustanove, imenuje i razrješava
upravni odbor predškolske ustanove, na osnovu javnog konkursa uz saglasnost osnivača.' st. 2: the same for a public
institution, on the Ministry's proposal and with the Government's consent. čl. 47 tač. b: the board 'imenuje i razrješava
direktora'. čl. 46 st. 2: the founder appoints the board of an institution 'kao ustanove'.

Modelling choices.
* Situation: a preschool institution of the canton whose director is to be appointed: whether it is set up 'kao javna
  ustanova' (čl. 19 st. 2), and whether its founder is a private person. The act never says 'privatna', but st. 1 of
  čl. 19 matches the framework's čl. 18 st. 3 in its founders, and čl. 48 st. 1 has no other object than institutions that
  are not public (čl. 50 st. 1 says 'koja nije javna ustanova'). That a public body might also found an institution
  outside st. 2 ('u svim oblicima svojine') is kept apart: the framework norm needs a private founder.
* Conduct: the organ that issues the act appointing the director. The founder's consent is not an appointment: the act
  names the board as the organ that 'imenuje' and the founder as the one whose 'saglasnost' is needed. An appointment is
  one act of one organ. That the founder also appoints the board (čl. 46 st. 2) does not make the board's act the
  founder's.
* Framework čl. 37 st. 1 leaves the cantons the procedure ('po postupku'), and only for the board's appointment; st. 4
  names the organ for private institutions and leaves nothing to the cantons.
* Binding force: framework čl. 3 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51
  (cantonal laws to be aligned within six months). No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide. No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1201

/-- A preschool institution in Kanton Sarajevo whose director is to be appointed. -/
structure Institution where
  /-- Set up as a public institution ('kao javna ustanova', KS čl. 19 st. 2). -/
  isPublic : Bool
  /-- Founded by a private person: a domestic or foreign natural or legal person (KS čl. 19 st. 1, framework čl. 18
  st. 3) that is no public authority. -/
  privateFounder : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | governingBoard
  | founder
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article := article }

/-- Framework čl. 37 st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.' (with čl. 18 st. 3, čl. 53 st. 2).

Conditions encoded: a private preschool institution: not public, with a private founder. Compliant: the founder
appoints. -/
def framework : Norm Institution Appointer :=
  (fixes (frameworkSource "čl. 37 st. 4")
    (fun s => s.isPublic = false ∧ s.privateFounder = true) Appointer.founder).toNorm

/-- KS čl. 48 st. 1: 'Direktora predškolske ustanove kao ustanove, imenuje i razrješava upravni odbor predškolske
ustanove, na osnovu javnog konkursa uz saglasnost osnivača.' (also čl. 47 tač. b).

Conditions encoded: a preschool institution 'kao ustanova' (čl. 19 st. 1), not a public one (st. 2 has its own rule).
Compliant: the governing board appoints. -/
def cantonLaw : Norm Institution Appointer :=
  (fixes (ksSource "čl. 48 st. 1") (fun s => s.isPublic = false) Appointer.governingBoard).toNorm

/-- Witness: a company has founded a private kindergarten in Ilidža (KS čl. 19 st. 1), and in 2026, at the end of the
first director's term, a director is to be appointed. -/
def witness : Institution := { isPublic := false, privateFounder := true }

/-- In the witness both norms govern: the institution is private and not a public one. The framework law makes the
founder the appointing organ; the cantonal law the governing board, the founder only consenting. One appointment, one
appointing organ: no conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework cantonLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- Control: a public institution falls under neither norm (framework čl. 37 st. 1 and KS čl. 48 st. 2 both name the
board). -/
theorem no_collision_public (p : Bool) : ¬ Collide framework cantonLaw { isPublic := true, privateFounder := p } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h.1

end BihLaw.Findings.Bih1201
