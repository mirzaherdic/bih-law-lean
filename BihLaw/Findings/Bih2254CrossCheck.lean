import BihLaw.Defeasible

/-!
# BIH-2254, blind cross-check (MH-1969)

Independent second formalization, from the claim and the corpus text only: Krivični zakon FBiH čl. 393 st. 2 (access to computer
data despite protective measures) and čl. 397 st. 1 (joining a protected system by breaching the protection), with čl. 49 st. 1,
which binds the court to 'granicama koje su zakonom propisane za to krivično djelo'.

* **One offence or two** (`docs/method/conflicts.md`, "Two penalty bands for one act"). Read as one: the same person by the same
  act overcomes the same protection of the same holder. Čl. 393 st. 2 adds that data are reached; čl. 397 st. 1 has no harm that
  čl. 393 st. 2 leaves out, since that article too asks for access 'unatoč zaštitnim mjerama'. Čl. 397 st. 2 speaks of 'podatak
  dobijen na način iz stava 1', so that article also sees the data as what the break-in yields. No clause says so: if they were
  two offences (čl. 54 st. 1), nothing would collide, `no_collision_if_two`.
* **Specialis.** Joining a system or network is not yet reaching data or programs in it, and data can be reached despite protection by
  one who is in the system lawfully. The conditions cross. Were every joining an access to data or programs, čl. 397 would be
  the narrower rule and prevail: `settled_if_joining_is_access`.
* Mitigation (čl. 50, 51) lifts no ceiling. The offender is an adult (čl. 43 st. 3) acting with intent.
-/

namespace BihLaw.Findings.Bih2254CrossCheck

/-- The sentence for the act. -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- 'novčanom kaznom ili kaznom zatvora do …'; prison lasts at least 30 days (čl. 43 st. 1), written as one month. -/
def FineOrPrisonTo (max : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ max

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One act of an adult, done with intent, towards a computer system or network and the data in it. -/
structure Situation where
  /-- joins the system or network ('uključi se u sustav ili mrežu elektronske obrade podataka') -/
  joins : Bool
  /-- has no authority to join it -/
  joinsWithoutAuthority : Bool
  /-- joins 'kršenjem mjera zaštite' -/
  joinsByBreach : Bool
  /-- reaches computer data or programs ('pristupi računalnim podacima ili programima') -/
  reachesData : Bool
  /-- has no authority to reach them -/
  reachesWithoutAuthority : Bool
  /-- reaches them 'unatoč zaštitnim mjerama' -/
  reachesDespiteProtection : Bool
  /-- without authority intercepts the transfer of data or programs -/
  intercepts : Bool
  /-- 'organa vlasti, javne službe, javne ustanove ili privrednog društva od posebnog javnog interesa' (čl. 393 st. 4) -/
  publicBody : Bool
  /-- 'znatna šteta' was caused (čl. 393 st. 4) -/
  substantialDamage : Bool
  /-- uses the data obtained (čl. 397 st. 2) -/
  usesData : Bool

/-- The first form of čl. 393 st. 2: access despite protective measures. -/
def Access (s : Situation) : Prop :=
  s.reachesData = true ∧ s.reachesWithoutAuthority = true ∧ s.reachesDespiteProtection = true

/-- Čl. 393 st. 2: 'Ko unatoč zaštitnim mjerama neovlašćeno pristupi računalnim podacima ili programima ili neovlašćeno presreće
njihov prijenos, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' St. 4 takes the cases of a public body or of
substantial damage into its own band. The court may choose within the band. -/
def dataAccess : Norm Situation Penalty where
  source := kz "čl. 393 st. 2, čl. 49 st. 1"
  scope s := Access s ∨ s.intercepts = true
  exceptions := [{ source := kz "čl. 393 st. 4", holds := fun s => s.publicBody = true ∨ s.substantialDamage = true }]
  deontic := .permission fun _ p => FineOrPrisonTo 36 p

/-- Čl. 397 st. 1: 'Ko se neovlašćeno uključi u sustav ili mrežu elektronske obrade podataka kršenjem mjera zaštite, kaznit će se
novčanom kaznom ili kaznom zatvora do jedne godine.' St. 2 has its own band for one who uses the data so obtained. The court must
stay within the band. -/
def systemEntry : Norm Situation Penalty where
  source := kz "čl. 397 st. 1, čl. 49 st. 1"
  scope s := s.joins = true ∧ s.joinsWithoutAuthority = true ∧ s.joinsByBreach = true
  exceptions := [{ source := kz "čl. 397 st. 2", holds := fun s => s.usesData = true }]
  deontic := .duty fun _ p => FineOrPrisonTo 12 p

/-- A person breaks the password of a private person's computer over the network, gets in and opens the files. No use is made of
them and no substantial damage is caused. -/
def witness : Situation :=
  { joins := true, joinsWithoutAuthority := true, joinsByBreach := true
    reachesData := true, reachesWithoutAuthority := true, reachesDespiteProtection := true
    intercepts := false, publicBody := false, substantialDamage := false, usesData := false }

/-- Only čl. 393: an employee lawfully on the firm's network gets round the lock of files closed to them. -/
def insider : Situation := { witness with joinsWithoutAuthority := false, joinsByBreach := false }

/-- Only čl. 397: a person breaks the password of a neighbour's wireless network and opens no data or programs in it. -/
def networkOnly : Situation :=
  { witness with reachesData := false, reachesWithoutAuthority := false, reachesDespiteProtection := false }

/-- The conditions cross, both articles stand in one act and neither has a clause on priority. -/
theorem unsettled : ¬ Settled dataAccess systemEntry ∧ ¬ Settled systemEntry dataAccess :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := insider)
      (by simp [dataAccess, Access, insider, witness]) (by simp [systemEntry, insider]))
    (not_moreSpecific_of (t := networkOnly)
      (by simp [systemEntry, networkOnly, witness]) (by simp [dataAccess, Access, networkOnly, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A person breaks the password of a private person's computer over the network, gets in and opens the files. They joined the
system without authority by breaching its protection (čl. 397 st. 1), and reached the data without authority despite that
protection (čl. 393 st. 2). Two years of prison are within the band of čl. 393 st. 2 and above the ceiling of čl. 397 st. 1. -/
theorem conflict : GenuineConflict dataAccess systemEntry := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩, unsettled⟩
  · simp [dataAccess, Access, witness]
  · simp [dataAccess, witness]
  · simp [systemEntry, witness]
  · simp [systemEntry, witness]
  · simp [FineOrPrisonTo]
  · simp [FineOrPrisonTo]

/-- Čl. 393 st. 2 with its first form alone, the interception of a transfer left out. -/
def accessOnly : Norm Situation Penalty := { dataAccess with scope := Access }

/-- The result does not rest on comparing the two forms of čl. 393 st. 2 together. -/
theorem conflict_access_only : GenuineConflict accessOnly systemEntry := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := insider)
        (by simp [accessOnly, Access, insider, witness]) (by simp [systemEntry, insider]))
      (not_moreSpecific_of (t := networkOnly)
        (by simp [systemEntry, networkOnly, witness]) (by simp [accessOnly, Access, networkOnly]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [accessOnly, Access, witness]
  · simp [accessOnly, dataAccess, witness]
  · simp [systemEntry, witness]
  · simp [systemEntry, witness]
  · simp [FineOrPrisonTo]
  · simp [FineOrPrisonTo]

/-- Čl. 397 st. 1 if joining by a breach always meant reaching data or programs despite protection. -/
def entryAsAccess : Norm Situation Penalty :=
  { systemEntry with scope := fun s => systemEntry.scope s ∧ Access s }

/-- Control, the reading not taken: then čl. 397 st. 1 would be the special rule and its one year would prevail. The act keeps
the two apart: čl. 397 speaks of the system or network, čl. 393 of the data and programs. -/
theorem settled_if_joining_is_access : Settled entryAsAccess dataAccess :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.2, insider, by simp [dataAccess, Access, insider, witness],
      by simp [entryAsAccess, systemEntry, insider]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences ('jednom radnjom … više krivičnih djela', čl. 54 st. 1), a sentence would be determined for
each in its own band, and a pair of sentences honours both. -/
theorem no_collision_if_two : ∃ a b : Penalty, FineOrPrisonTo 36 a ∧ FineOrPrisonTo 12 b :=
  ⟨.prison 24, .prison 6, by simp [FineOrPrisonTo], by simp [FineOrPrisonTo]⟩

end BihLaw.Findings.Bih2254CrossCheck
