import BihLaw.Definitions

/-!
# BIH-2976 (rejected): is a member of the HOS a member of the armed forces of the Republic of BiH? (FBiH ZPP čl. 1 and čl. 4 item 3)

`definition_defect`, failure `unsatisfiable` as recorded (MH-1682), rejected in MH-3082. "ZPP": Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata (41/13, 90/17, 29/22, 6/26).

**The text.**
* Čl. 1: the law lays down the right to an early pension of 'bivših pripadnika Oružanih snaga Republike Bosne i Hercegovine (ARBiH, HVO, HOS, MUP-a RBiH i Odjela za unutarnje poslove/MUP-a HZHB)'.
* Čl. 4 item 3: 'Pripadnici Oružanih snaga Republike Bosne i Hercegovine (ARBiH, HVO, MUP-a RBiH i HZHB) (u daljnjem tekstu: OSRBIH), kojima je priznato učestvovanje …'
* Čl. 2 st. 1: 'Pojmovi i kategorije korisnika prava, prema ovom zakonu, primjenjivat će se kako je to utvrđeno propisima koji su bili na snazi u vrijeme ostvarivanja prava na povoljnu penziju, odnosno u
  vrijeme otpusta iz vojne službe, …' St. 2 sends the police to the regulations of the Republic and of the HZHB.

**The candidate's reading** (`Reading.twoLists`): each bracket is a full list of what the term means. Then a member of the HOS is in by čl. 1 and out by item 3, and no meaning satisfies both (`two_lists_unsatisfiable`).

**Why rejected.** The law has an article on its terms, čl. 2, and it takes them from earlier regulations. The brackets stand in the article on the subject of the law and in an item on one group of
beneficiaries; neither says 'u smislu ovog zakona' or 'smatra se'. On that reading (`Reading.earlierRules`) the term has one definition and a meaning (`earlier_rules_satisfiable`). The same holds if čl. 1 is
taken as the definition and the bracket of item 3 as the choice of the forces whose members have that right (`Reading.selection`, `selection_satisfiable`): čl. 1 gives no right by itself, čl. 4 opens with
'Izuzetno' and lists who has one. An inference: 'u daljnjem tekstu: OSRBIH' stands behind the shorter list; but it only gives the name a short form.

**What remains.** Whether a member of the HOS alone has the right of item 3 is a question for the earlier regulations, which are not in the corpus (the FBiH laws 33/04 čl. 2 and 54/19 čl. 2 do not name the HOS
either). That is a doubt about the scope of the right, no failure of a definition.
-/

namespace BihLaw.Findings.Bih2976

open BihLaw BihLaw.Definitions

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata",
    gazette := "Službene novine Federacije BiH 41/13, 90/17, 29/22, 6/26", article }

inductive Term where
  | oruzaneSnage
  deriving DecidableEq, Repr

inductive Formation where
  | arbih | hvo | hos | mupRbih | mupHzhb | other
  deriving DecidableEq, Repr

/-- Membership of a person in one formation. -/
structure Member where
  formation : Formation
  /-- the regulations čl. 2 refers to count the formation among the armed forces of the Republic -/
  byEarlierRules : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- each bracket is a full definition (not taken) -/
  | twoLists
  /-- čl. 1 defines, item 3 selects -/
  | selection
  /-- čl. 2: the term is that of the earlier regulations -/
  | earlierRules
  deriving DecidableEq, Repr

def inArticle1 (x : Member) : Bool :=
  match x.formation with
  | .other => false
  | _ => true

def inItem3 (x : Member) : Bool :=
  match x.formation with
  | .other | .hos => false
  | _ => true

/-- Čl. 1 (quoted above). -/
def article1 : Definition Term Member :=
  { term := .oruzaneSnage, source := zakon "čl. 1", scope := "",
    quote := "bivših pripadnika Oružanih snaga Republike Bosne i Hercegovine (ARBiH, HVO, HOS, MUP-a RBiH i Odjela za unutarnje poslove/MUP-a HZHB)"
    meaning := fun _ => inArticle1 }

/-- Čl. 4 item 3 (quoted above). -/
def item3 : Definition Term Member :=
  { term := .oruzaneSnage, source := zakon "čl. 4 st. 1 tač. 3", scope := "u daljnjem tekstu: OSRBIH",
    quote := "Pripadnici Oružanih snaga Republike Bosne i Hercegovine (ARBiH, HVO, MUP-a RBiH i HZHB) (u daljnjem tekstu: OSRBIH)"
    meaning := fun _ => inItem3 }

/-- Čl. 2 st. 1 (quoted above). -/
def article2 : Definition Term Member :=
  { term := .oruzaneSnage, source := zakon "čl. 2 st. 1", scope := "prema ovom zakonu",
    quote := "Pojmovi i kategorije korisnika prava, prema ovom zakonu, primjenjivat će se kako je to utvrđeno propisima koji su bili na snazi u vrijeme ostvarivanja prava na povoljnu penziju"
    meaning := fun _ x => x.byEarlierRules }

def openReading : Definitions.Reading :=
  { words := "(ARBiH, HVO, MUP-a RBiH i HZHB) (u daljnjem tekstu: OSRBIH)", source := zakon "čl. 4 st. 1 tač. 3",
    taken := "no definition: it names the forces whose members have the right of item 3, and a short form",
    why := "čl. 2 takes the terms from earlier regulations; read as a second full list beside čl. 1 the term would have no meaning" }

def oruzaneSnage : Reading → DefinitionSet Term Member
  | .twoLists => { defs := [article1, item3], defined := fun t => by cases t; exact ⟨article1, by simp, rfl⟩, readings := [openReading] }
  | .selection => { defs := [article1], defined := fun t => by cases t; exact ⟨article1, by simp, rfl⟩, readings := [openReading] }
  | .earlierRules => { defs := [article2], defined := fun t => by cases t; exact ⟨article2, by simp, rfl⟩, readings := [openReading] }

/-- **The rejection.** Taken from the earlier regulations the term has a meaning. -/
theorem earlier_rules_satisfiable : ¬ DefinitionUnsatisfiable (oruzaneSnage .earlierRules) :=
  not_unsatisfiable_of_satisfied (m := fun _ x => x.byEarlierRules) (by
    intro d hd
    cases List.mem_singleton.1 hd
    rfl)

/-- So too where čl. 1 defines and item 3 selects. -/
theorem selection_satisfiable : ¬ DefinitionUnsatisfiable (oruzaneSnage .selection) :=
  not_unsatisfiable_of_satisfied (m := fun _ => inArticle1) (by
    intro d hd
    cases List.mem_singleton.1 hd
    rfl)

/-- Either way it is fixed. -/
theorem earlier_rules_determined : (oruzaneSnage .earlierRules).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ article2 (List.mem_singleton.2 rfl)).trans (h₂ article2 (List.mem_singleton.2 rfl)).symm

/-- Control: two full lists leave no meaning, on a member of the HOS. -/
theorem two_lists_unsatisfiable : DefinitionUnsatisfiable (oruzaneSnage .twoLists) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ : m .oruzaneSnage ⟨.hos, true⟩ = true := congrFun (hm article1 (by simp [oruzaneSnage])) _
  have h₂ : m .oruzaneSnage ⟨.hos, true⟩ = false := congrFun (hm item3 (by simp [oruzaneSnage])) _
  exact Bool.noConfusion (h₁.symm.trans h₂)

end BihLaw.Findings.Bih2976
