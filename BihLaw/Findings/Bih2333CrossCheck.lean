import BihLaw.Defeasible

/-!
# BIH-2333, blind cross-check (MH-2157)

Independent second formalization, from the claim and the corpus text only. Read whole: Zakon o državljanstvu Federacije BiH (34/16) and Zakon o
državljanstvu BiH (consolidated text, 22/16); also rulebook 85/16 čl. 15, 16 and 76 and Zakon o državljanstvu Republike Srpske čl. 6 to 9.

What the request of FBiH čl. 5 st. 2 does is a parameter: a condition of acquiring, or only the way to be entered in the registers. The conflict is
proved on the first reading, its absence on the second.
-/

namespace BihLaw.Findings.Bih2333CrossCheck

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 34/16"
    article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

inductive Birthplace where
  | federation | republikaSrpska | brcko | abroad
  deriving DecidableEq

/-- The citizenship of a parent when the child is born. -/
inductive Citizenship where
  | federation | republikaSrpska
  /-- of BiH, with no declared entity citizenship -/
  | bihOnly
  /-- a foreigner or stateless person -/
  | notBih
  deriving DecidableEq

structure Situation where
  /-- 'rođeno nakon stupanja na snagu Ustava' -/
  bornAfterConstitution : Bool
  birthplace : Birthplace
  parent : Citizenship
  otherParent : Citizenship
  /-- 'na zahtjev roditelja koji ima državljanstvo Federacije' -/
  requestFiled : Bool
  /-- the parents have agreed on the citizenship of Republika Srpska, where its law lets them (RS čl. 9 st. 2) -/
  agreedOnRs : Bool

/-- How the authorities treat the child: as a citizen of the Federation or not. -/
inductive Status where
  | citizen | notCitizen
  deriving DecidableEq

inductive RequestReading where
  /-- the child acquires on the request: 'stiče … na zahtjev', where st. 1 has 'stiče' alone for the other births -/
  | condition
  /-- the child is a citizen from birth (čl. 29 st. 1) and the request only opens the entry in the registers (čl. 30 st. 1) -/
  | entryOnly
  deriving DecidableEq

/-- FBiH čl. 5 st. 2: 'Ako je dijete rođeno u Republici Srpskoj, a u vrijeme rođenja djeteta jedan od roditelja je bio državljanin Federacije dok drugi
roditelj nije bio državljanin Bosne i Hercegovine, dijete stiče državljanstvo Federacije na zahtjev roditelja koji ima državljanstvo Federacije.' St. 1
has no item for this birth (tač. b asks for birth in the Federation, tač. a for two parents). Čl. 29 st. 1 dates the acquisition back to birth,
but only for a child who acquires. St. 1 limits the article to children born after the Constitution entered into force. -/
def onRequest (r : RequestReading) : Norm Situation Status where
  source := fbihLaw "čl. 5 st. 2"
  scope s := s.bornAfterConstitution = true ∧ s.birthplace = .republikaSrpska ∧ s.parent = .federation ∧ s.otherParent = .notBih
  deontic := .duty fun s c => match r with
    | .condition => c = .citizen ↔ s.requestFiled = true
    | .entryOnly => c = .citizen

/-- State čl. 28 st. 1: 'Dijete koje državljanstvo BiH stiče porijeklom … stiče državljanstvo entiteta roditelja … koji posjeduje državljanstvo BiH.'
By descent acquires a child 'čiji je jedan roditelj bio državljanin Bosne i Hercegovine u vrijeme rođenja djeteta i dijete je rođeno na teritoriji
Bosne i Hercegovine' (čl. 6 tač. b, for children 'rođeno nakon stupanja na snagu Ustava'); a citizen of the Federation is one of BiH (čl. 2 st. 1).
No request is asked for, though čl. 6 tač. d asks for an application where the law wants one; the entry is made 'bez posebne odluke' (čl. 39 st. 2).
Written for one parent a citizen of the Federation and the other no citizen of BiH: st. 2 has the parents of two entities. An agreement on
Republika Srpska under its own law is left out by the scope, as another entity citizenship. -/
def byDescent : Norm Situation Status where
  source := stateLaw "čl. 28 st. 1, čl. 6 tač. b"
  scope s := s.bornAfterConstitution = true ∧ s.birthplace ≠ .abroad ∧ s.parent = .federation ∧ s.otherParent = .notBih ∧ s.agreedOnRs = false
  deontic := .duty fun _ c => c = .citizen

/-- A child born in Banja Luka in 2020. The mother is a citizen of the Federation, the father a foreigner. The mother files no request (she
does not know of the rule, or died at the birth), and nothing was agreed on Republika Srpska. -/
def witness : Situation :=
  { bornAfterConstitution := true, birthplace := .republikaSrpska, parent := .federation, otherParent := .notBih, requestFiled := false
    agreedOnRs := false }

theorem unsettled (r : RequestReading) : ¬ Settled (onRequest r) byDescent ∧ ¬ Settled byDescent (onRequest r) :=
  unsettled_of_order_ne (by simp [onRequest, byDescent, stateLaw, fbihLaw]) (fun h => h) (fun h => h)

/-- The child of `witness` is a citizen of BiH by descent (state čl. 6 tač. b), so of the Federation (čl. 28 st. 1). Under FBiH čl. 5 st. 2 it is not
one while its mother has filed no request. -/
theorem conflict : GenuineConflict (onRequest .condition) byDescent := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled _⟩
  · simp [onRequest, witness]
  · simp [onRequest]
  · simp [byDescent, witness]
  · simp [byDescent]
  · intro c ⟨h1, h2⟩
    have h3 := h1.1 h2
    simp [witness] at h3

/-- Control: once the request is filed the two agree. -/
theorem no_collision_if_requested (s : Situation) (h : s.requestFiled = true) : ¬ Collide (onRequest .condition) byDescent s :=
  fun hc => hc.2.2 .citizen ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

/-- If the request only opens the entry, nothing collides. -/
theorem no_conflict_if_entry_only : ¬ GenuineConflict (onRequest .entryOnly) byDescent :=
  fun ⟨_, hc, _⟩ => hc.2.2 .citizen ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2333CrossCheck
