import BihLaw.Defeasible

/-!
# BIH-1967: when a local community in Unsko-sanski kanton becomes a legal person: on entry in the register (USK čl. 41 st. 1) vs as founded (FBiH 49/06 čl. 27)

Formalized in MH-1408. Federal law: Službene novine Federacije BiH 49/06, in force on 7. 9. 2006. Cantonal law: Službeni glasnik Unsko-sanskog kantona 8/11, in force on 28. 5. 2011.

Modelling choices.
* Situation: a local community (mjesna zajednica) and how far its founding has come. Conduct: whether a third party (a bank, a court) treats it as a legal
  person, within the rights and duties its statute and the founding decision give it.
* Founding: the council founds it (49/06 čl. 24 st. 1) in the manner and procedure of the municipality's statute (49/06 čl. 26 st. 3, USK čl. 39 st. 3).
  A municipal statute may make the entry a step of the founding itself. Then nothing is founded before the entry and nothing collides
  (`no_collision_if_entry_is_part_of_founding`). The witness is a municipality whose statute does not.
* 49/06 čl. 27 says 'ima', of every local community, with no further condition. The reading that it is silent on the moment is the doubt kept in the finding.
* Both are laws, of two legal orders. The cantonal law is later than 49/06, so čl. 58 st. 4 of 49/06, which ended contrary cantonal provisions on its entry into
  force, does not reach it.
-/

namespace BihLaw.Findings.Bih1967

open BihLaw

structure Community where
  /-- the council's decision on founding is in force -/
  decision : Bool
  /-- the municipality's statute makes the entry in the register a step of the founding -/
  entryPartOfFounding : Bool
  /-- the mayor's ruling on the entry is issued -/
  entered : Bool
  deriving Repr

/-- Founded in the manner and procedure of the municipality's statute. -/
def Community.Founded (m : Community) : Prop :=
  m.decision = true ∧ (m.entryPartOfFounding = true → m.entered = true)

/-- Whether it is treated as a legal person within the rights and duties of its statute and the founding decision. -/
structure Treatment where
  asLegalPerson : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- 49/06 čl. 27: "Mjesna zajednica ima svojstvo pravnog lica u okviru prava i dužnosti utvrđenih statutom i odlukom o osnivanju."
Čl. 24 st. 1: 'mjesnoj zajednici … koju osniva vijeće'; čl. 26 st. 3: "Mjesna zajednica osniva se na način i po postupku utvrđenom statutom jedinice
lokalne samouprave". -/
def fbihPerson : Norm Community Treatment :=
  { source := fbih "čl. 27"
    enacted := 20060907
    scope := Community.Founded
    deontic := .duty fun _ t => t.asLegalPerson = true }

/-- USK čl. 41 st. 1: "Općinski načelnik donosi rješenje o upisu mjesne zajednice u Registar mjesnih zajednica …, čime ista stiče svojstvo pravnog lica u
okviru prava i dužnosti utvrđenih statutom i odlukom o osnivanju." It acquires the status by the entry, so before it it has none. -/
def cantonPerson : Norm Community Treatment :=
  { source := canton "čl. 41 st. 1"
    enacted := 20110528
    scope := Community.Founded
    deontic := .duty fun m t => t.asLegalPerson = m.entered }

theorem collide {m : Community} (hf : m.Founded) (he : m.entered = false) : Collide fbihPerson cantonPerson m := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hf, ?_⟩
  intro t ⟨h1, h2⟩
  exact Bool.false_ne_true (he.symm.trans (h2.symm.trans h1))

def witness : Community := { decision := true, entryPartOfFounding := false, entered := false }

/-- The witness in words: the council has founded the local community as the municipality's statute lays down, its decision is in force, and the mayor has not
issued the ruling on the entry. Asked to open its account, a bank must treat it as a legal person under the federal law and may not yet do so under the
cantonal one. -/
theorem conflict : GenuineConflict fbihPerson cantonPerson :=
  ⟨witness, collide ⟨rfl, fun h => absurd h Bool.false_ne_true⟩ rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Once entered, both laws say the same. -/
theorem no_collision_once_entered {m : Community} (h : m.entered = true) : ¬ Collide fbihPerson cantonPerson m :=
  fun hc => hc.2.2 ⟨true⟩ ⟨rfl, h.symm⟩

theorem no_collision_if_entry_is_part_of_founding {m : Community} (h : m.entryPartOfFounding = true) :
    ¬ Collide fbihPerson cantonPerson m :=
  fun hc => no_collision_once_entered (hc.1.1.2 h) hc


end BihLaw.Findings.Bih1967
