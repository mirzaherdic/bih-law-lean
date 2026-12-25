import BihLaw.Defeasible

/-!
# BIH-1799, cross-check (MH-1614)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

In Tuzlanski kanton nobody with a criminal sanction can become director of the police administration (čl. 33 tač. e).
Under the FBiH Krivični zakon no legal consequence can follow from a fine or a suspended sentence.
-/

namespace BihLaw.Findings.Bih1799CrossCheck

/-- What the court pronounced for the criminal offence (KZ FBiH čl. 41, 59; čl. 117 st. 2 for the release). -/
inductive Sanction where
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora' -/
  | longTermPrison
  /-- 'novčana kazna' -/
  | fine
  /-- 'sudska opomena' -/
  | judicialAdmonition
  /-- 'uvjetna osuda' -/
  | suspended
  /-- 'učinitelj oslobođen kazne' -/
  | released
  deriving DecidableEq

/-- The post. -/
inductive Post where
  /-- 'директор Управе полиције'; the candidate must have the rank of chief inspector (čl. 33 tač. d), so a police officer -/
  | director
  deriving DecidableEq

/-- A person over 21 at the time of the offence (for younger ones a special law may provide otherwise, KZ čl. 14 st. 2;
added after the comparison) with one conviction who seeks the post and meets every other condition of the article (no criminal
proceedings run against them, no disciplinary sanction, and so on). -/
structure Case where
  post : Post
  sanction : Sanction
  /-- the judgment is final -/
  final : Bool
  /-- the punishment is served, remitted or time-barred ('izdržana, oproštena ili zastarjela'); for a suspended
  sentence the probation period is over; a release from punishment is over at once -/
  ended : Bool
  /-- full months since that day -/
  monthsSince : Nat
  /-- a security measure that bans such a function is in force (KZ čl. 71 tač. c, čl. 76) -/
  securityBan : Bool
  /-- a new offence or new proceedings stop the erasure (KZ čl. 125 st. 1, 5) -/
  erasureStopped : Bool
  /-- one of the offences whose conviction is never erased (KZ čl. 125 st. 4) -/
  neverErased : Bool
  /-- erased by a court (KZ čl. 125 st. 2), an amnesty (čl. 122) or a pardon (čl. 123) -/
  erasedByDecision : Bool

/-- What the appointing body does with the candidate. -/
inductive Conduct where
  | appoints
  | excludes
  deriving DecidableEq

/-- KZ čl. 125 st. 1 tač. a to f: months after which the conviction is erased by law. It gives no period for prison
over ten years (only a court may erase, st. 2), long-term prison (st. 4) or a judicial admonition. -/
def erasureAfter : Sanction → Option Nat
  | .prison m =>
    if m ≤ 12 then some 36 else if m ≤ 36 then some 60 else if m ≤ 60 then some 120
    else if m ≤ 120 then some 180 else none
  | .longTermPrison => none
  | .fine => some 36
  | .judicialAdmonition => none
  | .suspended => some 12
  | .released => some 12

/-- The conviction is erased (KZ čl. 125 st. 1, 2, 4, 5, 6; čl. 122, 123). -/
def erased (s : Case) : Bool :=
  s.erasedByDecision ||
    (!s.erasureStopped && !s.securityBan && !s.neverErased && s.ended &&
      match erasureAfter s.sanction with
      | some r => decide (r ≤ s.monthsSince)
      | none => false)

/-- KZ čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' True for prison only. -/
def isPrison : Sanction → Bool
  | .prison _ => true
  | .longTermPrison => true
  | _ => false

def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18", article }

/-- KZ čl. 125 st. 7: after erasure 'počinitelj krivičnog djela smatra se neosuđivanim'. -/
def erasure : Exception Case :=
  { source := kz "čl. 125 st. 7", holds := fun s => erased s = true }

/-- čl. 33: 'Za radno mjesto директора Управе полиције, kandidat mora ispunjavati sljedeće uvjete: … e) da mu nije
pravomoćnom presudom izrečena krivično pravna sankcija'.

'Krivičnopravne sankcije' are punishments, warning measures, security and educational measures (KZ čl. 6); the fine and
the suspended sentence are among them (čl. 41, 59), a release from punishment is not.
No limit of time. -/
def bar : Norm Case Conduct :=
  { source := cantonal "čl. 33 tač. e"
    scope := fun s => s.final = true ∧ s.sanction ≠ .released
    exceptions := [erasure]
    deontic := .duty fun _ c => c = .excludes }

/-- KZ čl. 117 st. 2 (quoted at `isPrison`): after a fine, a judicial admonition, a suspended sentence or a release from
punishment no legal consequence can arise. čl. 118 st. 2 tač. a names among them 'zabrana vršenja određenih poslova ili
funkcija u organima vlasti', and the police administration is such a body. So the conviction does not stop the
appointment. A ban by a security measure is no legal consequence and stays possible (čl. 71 tač. c): the exception.

Reading: a ban on a function because of a conviction is a legal consequence whatever the law that sets it calls it.
The limit binds a cantonal law too: čl. 2 st. 1 counts the laws of the cantons in the criminal legislation of the
Federation, whose general part this law governs (čl. 1). -/
def eligible : Norm Case Conduct :=
  { source := kz "čl. 117 st. 2, čl. 118 st. 2 tač. a"
    scope := fun s => s.final = true ∧ isPrison s.sanction = false
    exceptions := [{ source := kz "čl. 71 tač. c", holds := fun s => s.securityBan = true }]
    deontic := .permission fun _ c => c = .appoints }

/-- Neither law yields to the other, and they belong to different legal orders: nothing settles the pair. -/
theorem unsettled : ¬ Settled eligible bar ∧ ¬ Settled bar eligible :=
  unsettled_of_order_ne (by decide) id id

/-- Wherever both govern, the KZ allows the appointment the cantonal law forbids. -/
theorem genuineAt {s : Case} (ha : eligible.applies s) (hb : bar.applies s) :
    GenuineConflictAt eligible bar s :=
  ⟨⟨ha, hb, .appoints, rfl, by intro h; cases h⟩, unsettled⟩

/-- Fined, or given a suspended sentence, not yet erased: the fine paid, or the probation over, six months ago. -/
def mild (p : Post) (k : Sanction) : Case :=
  { post := p, sanction := k, final := true, ended := true, monthsSince := 6, securityBan := false,
    erasureStopped := false, neverErased := false, erasedByDecision := false }

/-- For every post here: the cantonal law bars a person fined or given a suspended sentence, though no legal
consequence can follow from such a conviction (čl. 117 st. 2). -/
theorem conflict_after_fine_or_suspended (p : Post) (k : Sanction) (hk : k = .fine ∨ k = .suspended) :
    GenuineConflictAt eligible bar (mild p k) := by
  rcases hk with rfl | rfl <;> cases p <;>
  · refine genuineAt ⟨⟨rfl, by decide⟩, ?_⟩ ⟨⟨rfl, by decide⟩, ?_⟩
    · intro e he
      simp only [eligible, List.mem_cons, List.not_mem_nil, or_false] at he
      subst he
      simp [mild]
    · intro e he
      simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at he
      subst he
      simp [erasure, erased, erasureAfter, mild]

/-- A chief inspector fined for an offence, the fine paid six months ago. -/
theorem conflict : GenuineConflict eligible bar :=
  ⟨mild .director .fine, conflict_after_fine_or_suspended _ _ (Or.inl rfl)⟩

/-! ## Controls: what the finding rests on -/

/-- Once the conviction is erased the person counts as never convicted, and nothing collides. -/
theorem no_collision_once_erased (s : Case) (h : erased s = true) : ¬ Collide eligible bar s :=
  not_collide_of_defeated_right ⟨erasure, by simp [bar], h⟩

/-- After prison this pair collides nowhere: the claim is only about the milder sanctions. -/
theorem no_collision_after_prison (s : Case) (hp : isPrison s.sanction = true) : ¬ Collide eligible bar s := by
  intro ⟨ha, _⟩
  have := ha.1.2
  rw [hp] at this
  cases this

end BihLaw.Findings.Bih1799CrossCheck
