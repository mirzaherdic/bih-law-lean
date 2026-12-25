import BihLaw.Defeasible

/-!
# BIH-1798, cross-check (MH-1614)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

In Kanton Sarajevo a person ever convicted cannot be a member of the independent board or of the public complaints
board, nor police commissioner. The FBiH Krivični zakon limits bans that follow from a conviction to ten years after
the punishment and excludes them after a fine or a suspended sentence.
-/

namespace BihLaw.Findings.Bih1798CrossCheck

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

/-- The three posts. -/
inductive Post where
  /-- 'član Nezavisnog odbora' (čl. 27) -/
  | independentBoard
  /-- 'policijski komesar' (čl. 35) -/
  | commissioner
  /-- 'član Odbora za žalbe javnosti' (čl. 64) -/
  | complaintsBoard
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
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article }

/-- KZ čl. 125 st. 7: after erasure 'počinitelj krivičnog djela smatra se neosuđivanim'. -/
def erasure : Exception Case :=
  { source := kz "čl. 125 st. 7", holds := fun s => erased s = true }

/-- čl. 27: 'Član Nezavisnog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo'; čl. 64 st. 4:
'Član Odbora za žalbe javnosti može biti svako lice koje: … f) nije osuđivano za krivično djelo'; čl. 35: 'kandidat mora
ispunjavati sljedeće uslove: … e) da mu nije pravomoćnom presudom izrečena krivično pravna sankcija'.

'Osuđivan' is read as finally convicted (a legal consequence also starts only with finality, KZ čl. 119 st. 1), with any
sanction, as the text makes no distinction.
'Krivičnopravne sankcije' are punishments, warning measures, security and educational measures (KZ čl. 6); the fine and
the suspended sentence are among them (čl. 41, 59), a release from punishment is not. No limit of time. -/
def bar : Norm Case Conduct :=
  { source := cantonal "čl. 27 tač. f, čl. 35 tač. e, čl. 64 st. 4 tač. f"
    scope := fun s => s.final = true ∧ (s.post = .commissioner → s.sanction ≠ .released)
    exceptions := [erasure]
    deontic := .duty fun _ c => c = .excludes }

/-- A legal consequence of the conviction can still run: prison was imposed (čl. 117 st. 2) and ten years have not
passed since it ended (čl. 119 st. 2: 'traju najduže deset godina od dana izdržane, oproštene ili zastarjele
kazne'). Whether a law attaches one is left aside, which favours the canton. -/
def consequenceMayRun (s : Case) : Bool :=
  isPrison s.sanction && !(s.ended && decide (120 ≤ s.monthsSince))

/-- KZ čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im
ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude.' The two limits are the exceptions.
For the milder sanctions the same follows from čl. 117 st. 2: no ban can follow from the conviction, so the
conviction does not stop the appointment, whether or not the fine is paid or the probation over.

Reading: a ban on holding a function because of a conviction is a legal consequence of the conviction, whatever the
law that sets it calls it (čl. 118 st. 2 tač. a 'zabrana vršenja određenih poslova ili funkcija u organima vlasti',
tač. b 'zabrana sticanja određenih zvanja, poziva ili zanimanja'; čl. 117 st. 3 'mogu se propisati samo zakonom'). The
limits bind a cantonal law too: čl. 2 st. 1 counts the laws of the cantons in the criminal legislation of the
Federation, whose general part this law governs (čl. 1). -/
def eligible : Norm Case Conduct :=
  { source := kz "čl. 121 st. 1, čl. 119 st. 2, čl. 117 st. 2"
    scope := fun s => s.final = true ∧ (isPrison s.sanction = true → s.ended = true)
    exceptions :=
      [{ source := kz "čl. 121 st. 1", holds := fun s => s.securityBan = true },
       { source := kz "čl. 121 st. 1, čl. 119 st. 2", holds := fun s => consequenceMayRun s = true }]
    deontic := .permission fun _ c => c = .appoints }

/-- Neither law yields to the other, and they belong to different legal orders: nothing settles the pair. -/
theorem unsettled : ¬ Settled eligible bar ∧ ¬ Settled bar eligible :=
  unsettled_of_order_ne (by decide) id id

/-- Wherever both govern, the KZ allows the appointment the cantonal law forbids. -/
theorem genuineAt {s : Case} (ha : eligible.applies s) (hb : bar.applies s) :
    GenuineConflictAt eligible bar s :=
  ⟨⟨ha, hb, .appoints, rfl, by intro h; cases h⟩, unsettled⟩

/-- Sentenced to seven years in prison, served twelve years ago. -/
def longAgo (p : Post) : Case :=
  { post := p, sanction := .prison 84, final := true, ended := true, monthsSince := 144, securityBan := false,
    erasureStopped := false, neverErased := false, erasedByDecision := false }

/-- `longAgo` for every post: no legal consequence can last this long (čl. 119 st. 2), and the
conviction is erased only after fifteen years (čl. 125 st. 1 tač. f). -/
theorem conflict_after_ten_years (p : Post) : GenuineConflictAt eligible bar (longAgo p) := by
  refine genuineAt ⟨⟨rfl, fun _ => rfl⟩, ?_⟩ ⟨⟨rfl, fun _ h => by cases h⟩, ?_⟩
  · intro e he
    simp only [eligible, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact fun h => absurd h (show ¬ (false = true) by decide)
    · exact fun h => absurd h (show ¬ (consequenceMayRun (longAgo p) = true) by cases p <;> decide)
  · intro e he
    simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => absurd h (show ¬ (erased (longAgo p) = true) by cases p <;> decide)

/-- Fined, or given a suspended sentence, not yet erased: the fine paid, or the probation over, six months ago. -/
def mild (p : Post) (k : Sanction) : Case :=
  { post := p, sanction := k, final := true, ended := true, monthsSince := 6, securityBan := false,
    erasureStopped := false, neverErased := false, erasedByDecision := false }

/-- For every post here: the cantonal law bars a person fined or given a suspended sentence, though no legal
consequence can follow from such a conviction (čl. 117 st. 2). -/
theorem conflict_after_fine_or_suspended (p : Post) (k : Sanction) (hk : k = .fine ∨ k = .suspended) :
    GenuineConflictAt eligible bar (mild p k) := by
  rcases hk with rfl | rfl <;> cases p <;>
  · refine genuineAt ⟨⟨rfl, by decide⟩, ?_⟩ ⟨⟨rfl, fun _ h => by cases h⟩, ?_⟩
    · intro e he
      simp only [eligible, List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl <;> simp [consequenceMayRun, isPrison, mild]
    · intro e he
      simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at he
      subst he
      simp [erasure, erased, erasureAfter, mild]

/-- The person of `longAgo`: allowed by the KZ, barred by the canton. -/
theorem conflict : GenuineConflict eligible bar :=
  ⟨longAgo .independentBoard, conflict_after_ten_years _⟩

/-! ## Controls: what the finding rests on -/

/-- Once the conviction is erased the person counts as never convicted, and nothing collides. -/
theorem no_collision_once_erased (s : Case) (h : erased s = true) : ¬ Collide eligible bar s :=
  not_collide_of_defeated_right ⟨erasure, by simp [bar], h⟩

/-- After prison nothing collides in the first ten years: a cantonal law may then set a legal consequence. -/
theorem no_collision_within_ten_years (s : Case) (hp : isPrison s.sanction = true) (hm : s.monthsSince < 120) :
    ¬ Collide eligible bar s := by
  refine not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), ?_⟩
  have : ¬ 120 ≤ s.monthsSince := by omega
  simp [consequenceMayRun, hp, this]

end BihLaw.Findings.Bih1798CrossCheck
