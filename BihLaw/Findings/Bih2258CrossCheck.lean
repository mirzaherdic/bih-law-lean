import BihLaw.Defeasible

/-!
# BIH-2258, blind cross-check (MH-1968)

Independent second formalization, from the claim and the corpus text only. Čl. 380 (taking a bribe) and čl. 381 (giving one) both end with 'ili ko
posreduje pri ovakvom podmićivanju službene ili odgovorne osobe', in different bands. Čl. 49 st. 1 binds the court to 'granicama koje su
zakonom propisane za to krivično djelo'. Mitigation (čl. 50, 51) lowers floors only and is not needed: the witness sentences break ceilings.
Čl. 382b has bands of its own for a go-between where the office is in a body financed from public funds 'na nivou Federacije'; the situations
here are those outside it (an office in a canton or a municipality, or a responsible person of a company).
-/

namespace BihLaw.Findings.Bih2258CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sentence for the one offence. A fine added as 'sporedna kazna' (čl. 41 st. 2) changes no band. -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- What the bribe is for, within the bribed person's 'funkcija'. -/
inductive Purpose where
  /-- 'učini što ne bi smjela učiniti ili da ne učini što bi morala učiniti' (st. 1 of both articles) -/
  | undueAct
  /-- 'učini što bi morala učiniti ili da ne učini što ne bi smjela učiniti' (st. 2 of both) -/
  | dueAct
  deriving DecidableEq

/-- One person's going between a briber and the person bribed. -/
structure Situation where
  /-- 'službena ili odgovorna osoba u Federaciji', a foreign official, an arbiter or a lay judge -/
  covered : Bool
  purpose : Purpose
  /-- the bribed person 'zahtijeva' a gift or benefit -/
  demanded : Bool
  /-- the briber 'obeća' it -/
  promised : Bool
  /-- the bribed person 'primi obećanje' -/
  promiseAccepted : Bool
  /-- the gift or benefit was given and received ('učini', 'primi') -/
  handedOver : Bool
  /-- 'posreduje' -/
  mediates : Bool
  /-- goes between for the person bribed -/
  actsForReceiver : Bool
  /-- goes between for the briber -/
  actsForGiver : Bool

/-- Two readings of 'posreduje pri ovakvom podmićivanju'. -/
inductive Reading where
  /-- any go-between in the bribery the article describes -/
  | anySide
  /-- čl. 380 only the go-between of the receiver, čl. 381 only that of the giver -/
  | ownSide
  deriving DecidableEq

/-- Čl. 380: 'zahtijeva ili primi dar …, ili … primi obećanje dara'. -/
def PassiveBribery (s : Situation) : Prop := s.demanded = true ∨ s.promiseAccepted = true ∨ s.handedOver = true

/-- Čl. 381: 'učini ili obeća dar'. -/
def ActiveBribery (s : Situation) : Prop := s.promised = true ∨ s.handedOver = true

/-- The go-between of čl. 380. -/
def InReceiving (r : Reading) (p : Purpose) (s : Situation) : Prop :=
  s.covered = true ∧ s.purpose = p ∧ PassiveBribery s ∧ s.mediates = true ∧ (r = .ownSide → s.actsForReceiver = true)

/-- The go-between of čl. 381. -/
def InGiving (r : Reading) (p : Purpose) (s : Situation) : Prop :=
  s.covered = true ∧ s.purpose = p ∧ ActiveBribery s ∧ s.mediates = true ∧ (r = .ownSide → s.actsForGiver = true)

/-- Čl. 380 st. 1: 'od jedne do deset godina'; st. 2: 'od šest mjeseci do pet godina'. -/
def ReceivingBand : Purpose → Penalty → Prop
  | _, .fine => False
  | .undueAct, .prison m => 12 ≤ m ∧ m ≤ 120
  | .dueAct, .prison m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 381 st. 1: 'od šest mjeseci do pet godina'; st. 2: 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def GivingBand : Purpose → Penalty → Prop
  | .undueAct, .fine => False
  | .undueAct, .prison m => 6 ≤ m ∧ m ≤ 60
  | .dueAct, .fine => True
  | .dueAct, .prison m => m ≤ 36

/-- Čl. 380 st. 1 and 2: 'ili ko posreduje pri ovakvom podmićivanju službene ili odgovorne osobe'. -/
def receiving (r : Reading) (p : Purpose) : Norm Situation Penalty where
  source := kz (match p with | .undueAct => "čl. 380 st. 1, čl. 49 st. 1" | .dueAct => "čl. 380 st. 2, čl. 49 st. 1")
  scope := InReceiving r p
  deontic := .permission fun _ c => ReceivingBand p c

/-- Čl. 381 st. 1 and 2: 'ili ko posreduje pri ovakvom podmićivanju službene ili odgovorne osobe'. -/
def giving (r : Reading) (p : Purpose) : Norm Situation Penalty where
  source := kz (match p with | .undueAct => "čl. 381 st. 1, čl. 49 st. 1" | .dueAct => "čl. 381 st. 2, čl. 49 st. 1")
  scope := InGiving r p
  deontic := .duty fun _ c => GivingBand p c

/-- A municipal inspector wants money and a trader wants to pay it. A common acquaintance, acting for both, settles the sum and carries the money
from one to the other. -/
def witness (p : Purpose) : Situation :=
  { covered := true, purpose := p, demanded := true, promised := true, promiseAccepted := true, handedOver := true
    mediates := true, actsForReceiver := true, actsForGiver := true }

/-- Only čl. 380: the acquaintance passes on a demand, and the trader promises nothing. -/
def demandOnly (p : Purpose) : Situation :=
  { witness p with promised := false, promiseAccepted := false, handedOver := false }

/-- Only čl. 381: the acquaintance passes on an offer that was not asked for, and the inspector refuses it. -/
def offerOnly (p : Purpose) : Situation :=
  { witness p with demanded := false, promiseAccepted := false, handedOver := false }

/-- The conditions cross on both readings and one act holds both articles, with no clause on priority. -/
theorem unsettled (r : Reading) (p : Purpose) :
    ¬ Settled (receiving r p) (giving r p) ∧ ¬ Settled (giving r p) (receiving r p) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := demandOnly p)
      (by simp [receiving, InReceiving, PassiveBribery, demandOnly, witness])
      (by simp [giving, InGiving, ActiveBribery, demandOnly]))
    (not_moreSpecific_of (t := offerOnly p)
      (by simp [giving, InGiving, ActiveBribery, offerOnly, witness])
      (by simp [receiving, InReceiving, PassiveBribery, offerOnly]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A sentence allowed by čl. 380 and above the ceiling of čl. 381: six years for an undue act, four for a due one. -/
def sentence : Purpose → Penalty
  | .undueAct => .prison 72
  | .dueAct => .prison 48

/-- The collision, for both paragraphs and on both readings of 'posreduje'. -/
theorem conflict_on_each_reading (r : Reading) (p : Purpose) : GenuineConflict (receiving r p) (giving r p) := by
  refine ⟨witness p, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, sentence p, ?_, ?_⟩, unsettled r p⟩
  · simp [receiving, InReceiving, PassiveBribery, witness]
  · simp [giving, InGiving, ActiveBribery, witness]
  · cases p <;> simp [ReceivingBand, sentence]
  · cases p <;> simp [GivingBand, sentence]

/-- One go-between settles a bribe for an undue act and hands it over. The money is received (čl. 380 st. 1) and given (čl. 381 st. 1) in one act,
and each article punishes going between in it. Six years of prison lie in the band of the first and above the ceiling of the second. -/
theorem conflict : GenuineConflict (receiving .anySide .undueAct) (giving .anySide .undueAct) :=
  conflict_on_each_reading .anySide .undueAct

/-- The same for a due act: four years lie in the band of čl. 380 st. 2 and above the ceiling of čl. 381 st. 2. -/
theorem conflict_due_act : GenuineConflict (receiving .anySide .dueAct) (giving .anySide .dueAct) :=
  conflict_on_each_reading .anySide .dueAct

/-- Control: a go-between for one side only falls under one article on the narrower reading, so nothing collides there. -/
theorem no_collision_one_side (p : Purpose) (s : Situation) (h : s.actsForReceiver = false ∨ s.actsForGiver = false) :
    ¬ Collide (receiving .ownSide p) (giving .ownSide p) s := by
  intro hc
  have h1 : s.actsForReceiver = true := hc.1.1.2.2.2.2 rfl
  have h2 : s.actsForGiver = true := hc.2.1.1.2.2.2.2 rfl
  cases h with
  | inl h => rw [h1] at h; cases h
  | inr h => rw [h2] at h; cases h

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), each sentence would keep to its own band. The finding rests on
one offence described twice: the same person, the same going between, the same bribe and the same harm. -/
theorem no_collision_if_two (p : Purpose) : ∃ a b : Penalty, ReceivingBand p a ∧ GivingBand p b :=
  ⟨sentence p, .prison 12, by cases p <;> simp [ReceivingBand, sentence], by cases p <;> simp [GivingBand]⟩

end BihLaw.Findings.Bih2258CrossCheck
