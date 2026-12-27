import BihLaw.Defeasible

/-!
# BIH-3526, blind cross-check (MH-2548)

Independent second formalization, from the claim and the corpus text only: čl. 263 st. 5 and čl. 236 st. 3. The acts are those of čl. 263
st. 1 and 2 and of čl. 236 st. 1. The value and the number of persons matter to neither paragraph compared.

One offence or two? The code does not say when one act is several offences (čl. 56 st. 1). Here one person deals once with one thing,
and both articles punish the same harm: that what an offence brought in is kept from being found and taken back. They are read as one
offence described twice; `no_conflict_if_two` is the other reading. Čl. 52 st. 1 binds the court to the range of the law.
-/

namespace BihLaw.Findings.Bih3526CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence. No prison: `months = 0`. -/
structure Sentence where
  months : Nat
  fine : Bool

/-- What the offender does with the property, besides hiding. -/
inductive Dealing where
  | buys
  | takesInPledge
  | acquiresOtherwise
  /-- 'protura': passes it on -/
  | passesOn
  | exchanges
  | holds
  | usesInBusiness
  | convertsOrTransfers
  | nothing
  deriving DecidableEq

/-- The property the act is about. -/
inductive Property where
  /-- a thing obtained by the offence -/
  | thing
  /-- a thing got for it by sale or exchange -/
  | thingGotForIt
  /-- a claim or another right obtained by the offence ('nematerijalna' property, čl. 123 st. 1 tač. 25): no thing -/
  | right
  deriving DecidableEq

/-- Whose law makes the earlier act an offence. -/
inductive EarlierOffence where
  /-- 'krivičnog djela propisanog zakonima Republike Srpske' -/
  | ofRsLaw
  /-- of the law of the state, the Federation, Brčko or another country -/
  | ofOtherLaw
  deriving DecidableEq

/-- What the offender knows about the origin (čl. 33). -/
inductive Awareness where
  | knows
  /-- aware that it may come from an offence, but lightly believes that it does not -/
  | consciousNegligence
  /-- not aware of it, though bound to be and able to be -/
  | unconsciousNegligence
  | blameless
  deriving DecidableEq

/-- Does not know, but could and should have known. -/
def Awareness.Negligent (a : Awareness) : Prop := a = .consciousNegligence ∨ a = .unconsciousNegligence

structure Situation where
  property : Property
  earlier : EarlierOffence
  awareness : Awareness
  dealing : Dealing
  /-- 'prikriva' the thing -/
  hidesThing : Bool
  /-- hides or tries to hide its 'prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo' -/
  hidesOrigin : Bool
  /-- Hiding the thing hides where it is ('lokaciju'). -/
  hidingThingHides : hidesThing = true → hidesOrigin = true

/-- Two readings of čl. 263 st. 1. 'ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, …' closes the
list: either each act before it is enough alone, or all are ways of hiding. -/
inductive Reading where
  | eachActAlone
  | onlyHiding

/-- The act of čl. 263 st. 1: 'primi, zamijeni, drži, raspolaže njima, koristi u privrednom ili drugom poslovanju, vrši konverziju ili
njihov prijenos ili na drugi način prikrije ili pokuša prikriti'. Buying, taking in pledge and acquiring are receiving; passing on is
disposing. -/
def LaunderingAct : Reading → Situation → Prop
  | .eachActAlone, s => s.dealing ≠ .nothing ∨ s.hidesOrigin = true
  | .onlyHiding, s => s.hidesOrigin = true

/-- The act of čl. 236 st. 1: 'prikriva, protura, kupuje, prima u zalogu ili na drugi način pribavlja'. -/
def ConcealmentAct (s : Situation) : Prop :=
  s.hidesThing = true ∨ s.dealing = .passesOn ∨ s.dealing = .buys ∨ s.dealing = .takesInPledge ∨
    s.dealing = .acquiresOtherwise ∨ s.dealing = .exchanges

/-- 'novčanom kaznom ili kaznom zatvora do tri godine', prison from three months (čl. 46 st. 1). -/
def LaunderingRange (c : Sentence) : Prop := (c.months = 0 ∧ c.fine = true) ∨ (3 ≤ c.months ∧ c.months ≤ 36)

/-- 'novčanom kaznom ili kaznom zatvora do dvije godine'. In both ranges a fine beside prison is left open (čl. 44 st. 5). -/
def ConcealmentRange (c : Sentence) : Prop := (c.months = 0 ∧ c.fine = true) ∨ (3 ≤ c.months ∧ c.months ≤ 24)

/-- Čl. 263 st. 5: 'Ako je pri izvršenju krivičnog djela iz st. 1. i 2. ovog člana izvršilac postupao nehatno u odnosu na okolnost da su
novac ili imovinska korist pribavljeni krivičnim djelom, kazniće se novčanom kaznom ili kaznom zatvora do tri godine.' Through st. 1:
property obtained by an offence 'propisanog zakonima Republike Srpske'. What was got for the thing is left out; nothing depends on it. -/
def laundering (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 263 st. 5, čl. 263 st. 1, čl. 33, čl. 52 st. 1"
  scope s := LaunderingAct r s ∧ s.property ≠ .thingGotForIt ∧ s.earlier = .ofRsLaw ∧ s.awareness.Negligent
  deontic := .permission fun _ c => LaunderingRange c

/-- Čl. 236 st. 3: 'Ko djelo iz stava 1. ovog člana izvrši, a mogao je i bio dužan da zna da je stvar pribavljena krivičnim djelom,
kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' -/
def concealment : Norm Situation Sentence where
  source := kz "čl. 236 st. 3, čl. 236 st. 1, čl. 33, čl. 52 st. 1"
  scope s := ConcealmentAct s ∧ s.property ≠ .right ∧ s.awareness.Negligent
  deontic := .duty fun _ c => ConcealmentRange c

/-- Someone buys a machine far below its price, stolen in Republika Srpska, and hides it (from their creditors, say). They do not think
of a theft, though they could and should have. -/
def witness : Situation :=
  { property := .thing, earlier := .ofRsLaw, awareness := .unconsciousNegligence, dealing := .buys, hidesThing := true
    hidesOrigin := true, hidingThingHides := fun _ => rfl }

/-- On either reading the conditions cross: a claim is property and no thing (only čl. 263), and a thing from an offence of another
law falls under čl. 236 alone. Neither article speaks of the other. -/
theorem unsettled (r : Reading) :
    ¬ Settled (laundering r) concealment ∧ ¬ Settled concealment (laundering r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with property := .right })
      (by cases r <;> simp [laundering, LaunderingAct, witness, Awareness.Negligent]) (by simp [concealment, witness]))
    (not_moreSpecific_of (t := { witness with earlier := .ofOtherLaw })
      (by simp [concealment, ConcealmentAct, witness, Awareness.Negligent]) (by simp [laundering, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On both readings of the list in čl. 263 st. 1. -/
theorem conflict_on_each_reading (r : Reading) : GenuineConflictAt (laundering r) concealment witness := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨36, false⟩, ?_, ?_⟩, unsettled r⟩
  · cases r <;> simp [laundering, LaunderingAct, Awareness.Negligent, witness]
  · simp [laundering]
  · simp [concealment, ConcealmentAct, Awareness.Negligent, witness]
  · simp [concealment]
  · simp [LaunderingRange]
  · simp [ConcealmentRange]

/-- Someone buys a stolen machine and hides it, not knowing of the theft though they could and should have: receiving property and
hiding its location by negligence as to its origin (čl. 263 st. 5), buying and hiding a thing (čl. 236 st. 3). Three years are within
čl. 263 st. 5 and above the ceiling of čl. 236 st. 3. -/
theorem conflict : GenuineConflict (laundering .onlyHiding) concealment := ⟨witness, conflict_on_each_reading _⟩

/-- The two sentences, one for each offence, if the one act were two offences (čl. 56 st. 1: 'prethodno utvrditi kazne za svako od
tih djela'). -/
structure TwoSentences where
  laundering : Sentence
  concealment : Sentence

/-- Control: if the act were two offences, each range would bound its own sentence and nothing would collide. -/
theorem no_conflict_if_two (r : Reading) :
    ¬ GenuineConflict
      ({ source := (laundering r).source, scope := (laundering r).scope, exceptions := (laundering r).exceptions
         deontic := .duty fun _ c => LaunderingRange c.laundering } : Norm Situation TwoSentences)
      { source := concealment.source, scope := concealment.scope, exceptions := concealment.exceptions
        deontic := .duty fun _ c => ConcealmentRange c.concealment } := by
  intro ⟨_, hg⟩
  exact hg.1.2.2 ⟨⟨3, true⟩, ⟨3, true⟩⟩ (by simp [LaunderingRange, ConcealmentRange])

/-- Control: the crossing rests on words of the code. If čl. 263 also covered property from offences of other laws, and each act of its
list were enough alone, concealment would be strictly narrower and *lex specialis* would give it the case. The code writes
'propisanog zakonima Republike Srpske' in čl. 263 and not in čl. 236. -/
theorem settled_if_any_law :
    Settled concealment
      { laundering .eachActAlone with
        scope := fun s => LaunderingAct .eachActAlone s ∧ s.awareness.Negligent } := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨hact, _, hk⟩
    refine ⟨?_, hk⟩
    rcases hact with h | h | h | h | h | h
    · exact Or.inr (t.hidingThingHides h)
    all_goals exact Or.inl (by rw [h]; decide)
  · exact ⟨{ witness with property := .right }, by simp [LaunderingAct, witness, Awareness.Negligent], by simp [concealment, witness]⟩

end BihLaw.Findings.Bih3526CrossCheck
