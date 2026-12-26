import BihLaw.Defeasible

/-!
# BIH-2331, blind cross-check (MH-2157)

Independent second formalization, from the claim and the corpus text only. Read whole: Zakon o državljanstvu Federacije BiH (34/16) and Zakon o
državljanstvu BiH (consolidated text, 22/16); also rulebook 85/16 čl. 26, which asks for proof that the parent acquired the citizenship 'putem
naturalizacije nakon djetetovog rođenja'.

The entity's authorities decide on the child's application under state čl. 11 (state čl. 31 st. 2), in the Federation its Ministry of Internal
Affairs (FBiH čl. 33 tač. c). The conduct is that decision.
-/

namespace BihLaw.Findings.Bih2331CrossCheck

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

/-- How the parent acquired the citizenship of the Federation, and with it that of BiH (state čl. 2 st. 1), after FBiH čl. 4. -/
inductive Ground where
  /-- 'porijeklom', by birth on the territory or by adoption (tač. a to c) -/
  | descentBirthAdoption
  /-- 'naturalizacijom' (tač. d): čl. 8 to 13, the facilitated ones included -/
  | naturalisation
  /-- 'međunarodnim sporazumom' (tač. e; čl. 15) -/
  | internationalAgreement
  /-- change or choice of entity citizenship (tač. f) -/
  | changeOrChoice
  /-- the transitional rules of čl. 47 -/
  | transitional
  deriving DecidableEq

/-- 'odobren privremeni ili stalni boravak' of the child when the application is filed. -/
inductive Residence where
  | none | federation | elsewhereInBih
  deriving DecidableEq

/-- A foreign child for whom the citizenship of the Federation (so of BiH) is applied for by naturalisation. -/
structure Situation where
  /-- 'mlađe od 18 godina' -/
  age : Nat
  /-- how the one parent acquired the citizenship; that parent has it and files (FBiH čl. 10 st. 2; state čl. 11 st. 2) -/
  parentGround : Ground
  residence : Residence
  /-- consent of the child, asked for from about 14 (FBiH čl. 10 st. 3 'navršilo 14'; state čl. 11 st. 2 'starije od 14') -/
  childConsents : Bool
  /-- a ground on which 'Naturalizacija neće biti odobrena' (state čl. 9 st. 2; FBiH čl. 8 st. 2) -/
  refusalGround : Bool
  /-- the child has a ground of its own, as the child of a stateless person or refugee (FBiH čl. 11 st. 2; state čl. 12 st. 2), a descendant of
  an emigrant (čl. 12; čl. 13) or under an agreement (čl. 15; čl. 5 tač. e) -/
  ownGround : Bool

inductive Decision where
  | grant | refuse
  deriving DecidableEq

/-- State čl. 11 st. 1: 'Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije državljanstvo BiH
naturalizacijom ako ono ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine.' How the parent acquired it is not asked: čl. 5
lists five ways to 'steći' it. St. 2: consent of a child over 14. A right: the application may be granted. -/
def childRight : Norm Situation Decision where
  source := stateLaw "čl. 11 st. 1"
  scope s := s.age < 18 ∧ s.residence ≠ .none ∧ (14 ≤ s.age → s.childConsents = true)
  exceptions := [{ source := stateLaw "čl. 9 st. 2", holds := fun s => s.refusalGround = true }]
  deontic := .permission fun _ d => d = .grant

/-- The conditions of FBiH čl. 10. -/
def meetsFederationConditions (s : Situation) : Prop :=
  s.parentGround = .naturalisation ∧ s.residence = .federation ∧ (14 ≤ s.age → s.childConsents = true)

/-- FBiH čl. 10 st. 1: 'Dijete mlađe od 18 godina ima pravo steći državljanstvo Federacije naturalizacijom pod uvjetom: a) da je jedan roditelj
stekao državljanstvo Federacije naturalizacijom i b) da dijete ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine, s tim da
u momentu podnošenja zahtjeva ima privremeni boravak ili stalni boravak na teritoriji Federacije.' The two are joined by 'i'. Čl. 8 is for persons
of 18 and čl. 9 for spouses, so a child without a ground of its own can be granted the citizenship only under this article. -/
def parentNaturalised : Norm Situation Decision where
  source := fbihLaw "čl. 10 st. 1 tač. a"
  scope s := s.age < 18 ∧ s.ownGround = false
  deontic := .duty fun s d => d = .grant → meetsFederationConditions s

/-- A foreign child of ten with approved temporary residence in the Federation. One parent acquired the citizenship of the Federation, and of BiH,
after the birth, under an international agreement (FBiH čl. 15). No ground of refusal. -/
def witness : Situation :=
  { age := 10, parentGround := .internationalAgreement, residence := .federation, childConsents := true, refusalGround := false
    ownGround := false }

theorem unsettled : ¬ Settled childRight parentNaturalised ∧ ¬ Settled parentNaturalised childRight :=
  unsettled_of_order_ne (by simp [childRight, parentNaturalised, stateLaw, fbihLaw]) (fun h => h) (fun h => h)

/-- The child of `witness` is under 18, lives in BiH with approval and has a parent who acquired the citizenship of BiH: state čl. 11 gives it a
right to be naturalised. FBiH čl. 10 lets the Federation grant that only if the parent was naturalised, which an agreement is not (čl. 4 tač. d
and e). -/
theorem conflict : GenuineConflict childRight parentNaturalised := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .grant, rfl, ?_⟩, unsettled⟩
  · simp [childRight, witness]
  · simp [childRight, witness]
  · simp [parentNaturalised, witness]
  · simp [parentNaturalised]
  · simp [meetsFederationConditions, witness]

/-- It is tač. a that collides: every way of acquiring other than naturalisation gives the same collision for a child living in the Federation. -/
theorem collides_for_each_other_ground (g : Ground) (h : g ≠ .naturalisation) :
    Collide childRight parentNaturalised { witness with parentGround := g } := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .grant, rfl, ?_⟩
  · simp [childRight, witness]
  · simp [childRight, witness]
  · simp [parentNaturalised, witness]
  · simp [parentNaturalised]
  · simp [meetsFederationConditions, witness, h]

/-- Control: with a naturalised parent and the child living in the Federation the two agree. -/
theorem no_collision_if_naturalised (s : Situation) (hg : s.parentGround = .naturalisation) (hr : s.residence = .federation) :
    ¬ Collide childRight parentNaturalised s := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn fun _ => ⟨hg, hr, ha.1.2.2⟩

end BihLaw.Findings.Bih2331CrossCheck
