import BihLaw.Defeasible

/-!
# BIH-2927 (rejected): a weapon seized from an owner found not liable is returned (Bosansko-podrinjski kanton, weapons law čl. 52 st. 5) vs it is confiscated where public safety requires (FBiH Zakon o krivičnom postupku čl. 412 st. 1, Zakon o prekršajima čl. 31 st. 4)

Decided in MH-2684. **The cantonal law** (10/17, 13/19, 11/21, 16/23; printed in Cyrillic, quoted here in Latin letters):
* čl. 52 st. 5: 'Ukoliko se u postupku utvrdi da vlasnik nije prekršajno, odnosno krivično odgovoran, oduzeto oružje, municija i isprave o oružju će se vratiti vlasniku, uz izdavanje potvrde o vraćanju privremeno oduzetih predmeta.'
* čl. 54, first paragraph: 'S oružjem i municijom i ispravama o oružju oduzetim u pravosnažno okončanom prekršajnom ili krivičnom postupku postupa se u skladu s odlukom nadležnog suda.'

**The federal laws**:
* Zakon o krivičnom postupku (ZKP) čl. 412 st. 1: 'Predmeti koji se po KZFBiH moraju oduzeti oduzet će se i kad se krivični postupak ne završi presudom kojom se optuženi proglašava krivim, ako to zahtijevaju interesi opće sigurnosti i interesi morala
  o čemu se donosi posebno rješenje.' St. 2: the judge or panel makes the ruling 'u trenutku kad je postupak završen, odnosno kad je obustavljen'.
* Krivični zakon (KZ) čl. 78 st. 1, 2: objects used for the offence 'bit će oduzeti', whoever owns them.
* Zakon o prekršajima (ZP) čl. 31 st. 4: 'Predmeti koji se prema zakonu mogu oduzeti ili se oduzimaju, oduzet će se i kada se prekršajni postupak ne završi odlukom kojom se okrivljeni oglašava odgovornim, ako to zahtjevaju interesi opće sigurnosti ili razlozi morala
  … O oduzimanju predmeta donosi se posebno rješenje.'

**Why nothing collides.** Under both federal laws the weapon of an owner who is not found liable is taken by one means only: a special ruling of the court that ends the proceedings. Čl. 54 of the cantonal law says what happens to a weapon taken in such proceedings
once they are final: what the court decided. A ruling under čl. 412 or čl. 31 st. 4 is a decision of the competent court in those very proceedings. So where the court confiscates, the cantonal law itself has the police follow the ruling; where it does not, čl. 52 st. 5
has them return the weapon, and no federal rule lets the police keep it. Čl. 52 st. 5 keeps its use: every case in which the court found no reason to confiscate.

**This is an inference.** Čl. 54 has no words 'izuzetno od člana 52.', and čl. 52 st. 5 names no exception. For it: čl. 54 speaks of every final proceeding, whatever its outcome; čl. 52 is headed 'Privremeno oduzimanje' and st. 5 ends the temporary seizure, while the
lasting fate of the weapon is the subject of čl. 54; and without it čl. 54 would say nothing for a proceeding that ends without liability. The other reading (čl. 52 st. 5 alone) is kept as a control: then the clash is genuine if the court finds that safety and morals require it.

Čl. 54 is written into what the cantonal law asks for, not as an `Exception`: it does not remove a class of situations, it makes the duty depend on what the court does (a choice of conduct).
-/

namespace BihLaw.Findings.Bih2927

open BihLaw

inductive Proceedings where
  | criminal
  | misdemeanour
  deriving DecidableEq, Repr

/-- A weapon the police temporarily seized, at the end of the proceedings. -/
structure Case where
  proceedings : Proceedings
  /-- seized under čl. 52 st. 1 or 2 -/
  temporarilySeized : Bool
  /-- the proceedings are final -/
  concluded : Bool
  /-- the owner was found liable -/
  ownerLiable : Bool
  /-- the accused, the owner or another person, was found guilty or liable -/
  accusedLiable : Bool
  /-- used or meant for the offence, or made by it (KZ čl. 78 st. 1; ZP čl. 31 st. 1, 2) -/
  objectOfOffence : Bool
  deriving DecidableEq, Repr

/-- What the court and the police do with the weapon. -/
structure Outcome where
  /-- the court confiscates it by a special ruling -/
  courtConfiscates : Bool
  /-- the police give it back to the owner -/
  returned : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 52 st. 5 read with čl. 54 -/
  | withArticle54
  /-- čl. 52 st. 5 by itself -/
  | alone
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article := "čl. 52 st. 5, čl. 54" }

def zkpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article := "čl. 412 st. 1" }

def zpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 31 st. 4" }

def safetyAndMorals : OpenTerm Case :=
  { term := "ako to zahtijevaju interesi opće sigurnosti i interesi morala", source := zkpSource
    decidedBy := "the judge or panel that ends the criminal proceedings (ZKP čl. 412 st. 2), on appeal the higher court"
    why := "the law gives no criteria for either interest" }

def safetyOrMorals : OpenTerm Case :=
  { term := "ako to zahtjevaju interesi opće sigurnosti ili razlozi morala", source := zpSource
    decidedBy := "the court that ends the misdemeanour proceedings, on appeal the cantonal court"
    why := "the law gives no criteria for either interest" }

/-- Čl. 52 st. 5 (quoted above). Conditions: a temporarily seized weapon; the proceedings established (read: finally) that the owner is not liable. Asked for: the return; with čl. 54, the return unless the court confiscated the weapon, and then what the court decided. -/
def cantonal (r : Reading) : Norm Case Outcome :=
  { source := cantonalSource
    scope := fun s => s.temporarilySeized = true ∧ s.concluded = true ∧ s.ownerLiable = false
    deontic := .duty fun _ c =>
      match r with
      | .withArticle54 => c.returned = !c.courtConfiscates
      | .alone => c.returned = true }

/-- ZKP čl. 412 st. 1 with KZ čl. 78 (quoted above). Conditions: criminal proceedings ended without a finding of guilt; an object of the offence; safety and morals require it. Asked for: the court's ruling, and so no return. -/
def criminalLaw : Norm Case Outcome :=
  { source := zkpSource
    scope := fun s => s.proceedings = .criminal ∧ s.concluded = true ∧ s.accusedLiable = false ∧ s.objectOfOffence = true ∧ safetyAndMorals.Holds s
    deontic := .duty fun _ c => c.courtConfiscates = true ∧ c.returned = false }

/-- ZP čl. 31 st. 4 with st. 1 and 2 (quoted above). The same for misdemeanour proceedings; safety or morals is enough. -/
def misdemeanourLaw : Norm Case Outcome :=
  { source := zpSource
    scope := fun s => s.proceedings = .misdemeanour ∧ s.concluded = true ∧ s.accusedLiable = false ∧ s.objectOfOffence = true ∧ safetyOrMorals.Holds s
    deontic := .duty fun _ c => c.courtConfiscates = true ∧ c.returned = false }

/-- The court confiscates the weapon and the police follow the ruling: both laws are kept. -/
theorem no_collision_criminal (s : Case) : ¬ Collide (cantonal .withArticle54) criminalLaw s :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl, rfl⟩

theorem no_collision_misdemeanour (s : Case) : ¬ Collide (cantonal .withArticle54) misdemeanourLaw s :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl, rfl⟩

/-- Neither federal rule is in a genuine conflict with čl. 52 st. 5 read with čl. 54, whatever the court finds safety and morals to require. -/
theorem not_genuine : ¬ GenuineConflict (cantonal .withArticle54) criminalLaw ∧ ¬ GenuineConflict (cantonal .withArticle54) misdemeanourLaw :=
  ⟨fun ⟨s, h⟩ => no_collision_criminal s h.1, fun ⟨s, h⟩ => no_collision_misdemeanour s h.1⟩

/-- Čl. 52 st. 5 is not emptied: where the court does not confiscate, the weapon must be returned. -/
theorem return_without_ruling (c : Outcome) (h : c.courtConfiscates = false) (hc : c.returned = !c.courtConfiscates) : c.returned = true := by
  rw [hc, h]; rfl

/-! ## Controls: čl. 52 st. 5 alone -/

/-- The owner threatened a neighbour with a registered pistol while not accountable (KZ čl. 36 st. 1) and was not found guilty. -/
def threat : Case := ⟨.criminal, true, true, false, false, true⟩

/-- The same end of misdemeanour proceedings. -/
def misdemeanour : Case := ⟨.misdemeanour, true, true, false, false, true⟩

theorem conflict_if_alone (h : Determined [safetyAndMorals] threat) : GenuineConflict (cantonal .alone) criminalLaw :=
  ⟨threat, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

theorem conflict_if_alone_misdemeanour (h : Determined [safetyOrMorals] misdemeanour) : GenuineConflict (cantonal .alone) misdemeanourLaw :=
  ⟨misdemeanour, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2927
