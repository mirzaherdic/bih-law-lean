import BihLaw.Defeasible

/-!
# BIH-2216, cross-check (MH-1940): licence of a secondary school teacher taken away whatever the sanction, Unsko-sanski kanton

Written from the articles, before the first module was opened.

* Zakon o srednjem obrazovanju, Službeni glasnik Unsko-sanskog kantona 29/25, čl. 122 st. 1: 'Licenca se oduzima nastavniku, vaspitaču i stručnom
  saradniku: a) koji je pravnosnažnom presudom osuđen za krivično djelo: nasilja u porodici, oduzimanje maloljetnog lica, zapuštanje i zlostavljanje
  maloljetnog lica ili rodoskrnavljenje, primanja ili davanja mita, protiv spolne slobode, čovječnosti i drugih dobara zaštićenih međunarodnim pravom, bez
  obzira na izrečenu krivičnu sankciju'. St. 2: the minister decides.
* Krivični zakon Federacije BiH čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska
  opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.'
* Čl. 118 st. 1 tač. c: among the consequences is 'oduzimanje dozvola ili odobrenja koja se izdaju odlukom organa vlasti ili statusa koji se priznaje odlukom
  organa vlasti'.

**The licence is such a permit.** The Ministry issues it (čl. 119 st. 2), it lasts five years (čl. 120 st. 1), and the minister's decision takes it away. The law calls
it a 'javna isprava'. If that kept it out of tač. c, taking it away would still end a right because of a conviction (čl. 117 st. 1). An inference: the
control `no_conflict_if_not_a_consequence` shows what the other reading would do.

**'Bez obzira na izrečenu krivičnu sankciju'** takes in fines and suspended sentences in so many words, so the canton's article cannot be read down
to the federal limit.

**No time question**: a loss of a right happens once, on the day the judgment is final (čl. 119 st. 1), so the ten years of st. 2 play no part.

**Order.** A canton's law and a federal law are of two legal orders and neither gives way in its words: nothing settles the pair.
-/

namespace BihLaw.Findings.Bih2216CrossCheck

/-- What the court imposed (KZ FBiH čl. 6, 41, 59). Prison in completed months. -/
inductive Sanction where
  | prison (months : Nat)
  | longTermPrison
  | fine
  | suspended
  | admonition
  | absolvedOfPunishment
  deriving DecidableEq

/-- The offences of čl. 122 st. 1 tač. a. -/
inductive Offence where
  | domesticViolence
  | takingAwayMinor
  | neglectOrAbuseOfMinor
  | incest
  | takingOrGivingBribe
  | sexualFreedom
  /-- Against humanity and other values protected by international law. -/
  | humanity
  | other
  deriving DecidableEq

inductive Role where
  | teacher
  | educator
  | associate
  | otherStaff
  deriving DecidableEq

/-- Čl. 117 st. 2: the sanctions after which 'pravne posljedice osude ne mogu nastupiti'. -/
def Sanction.NoConsequences : Sanction → Prop
  | .fine => True
  | .suspended => True
  | .admonition => True
  | .absolvedOfPunishment => True
  | _ => False

/-- The minister has the final judgment against a holder of a licence. -/
structure Case where
  role : Role
  hasLicence : Bool
  offence : Offence
  /-- The offence is prescribed by a law in the Federation (KZ FBiH čl. 14 st. 1). -/
  federationLaw : Bool
  sanction : Sanction
  /-- The conviction has been erased (čl. 125): the person counts as not convicted. -/
  erased : Bool

/-- What the minister decides because of the conviction. A withdrawal on another ground (tač. b) is not meant. -/
inductive Conduct where
  | withdraws
  | leaves
  deriving DecidableEq

def kz (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := art }

/-- Čl. 122 st. 1 tač. a, quoted above. Conditions: teacher, educator or associate with a licence; a final conviction for a listed offence; any
sanction. Exception: erasure. Content: the licence is taken away. -/
def withdrawal : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju"
        gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := "čl. 122 st. 1 tač. a" }
    enacted := 20260101
    scope := fun s => s.role ≠ .otherStaff ∧ s.hasLicence = true ∧ s.offence ≠ .other
    exceptions := [{ source := kz "čl. 125 st. 7", holds := fun s => s.erased = true }]
    deontic := .duty fun _ c => c = .withdraws }

/-- Čl. 117 st. 2 with čl. 118 st. 1 tač. c, quoted above. Conditions: an offence under a law in the Federation; a fine, an admonition, a suspended sentence or an
absolved offender. Content: no loss of the licence as a consequence of the conviction. -/
def noConsequence : Norm Case Conduct :=
  { source := kz "čl. 117 st. 2; čl. 118 st. 1 tač. c"
    enacted := 20030801
    scope := fun s => s.federationLaw = true ∧ s.sanction.NoConsequences
    deontic := .duty fun _ c => c ≠ .withdraws }

/-- A teacher with a suspended sentence for giving a bribe (KZ FBiH čl. 381), just final. -/
def witness : Case :=
  { role := .teacher, hasLicence := true, offence := .takingOrGivingBribe, federationLaw := true, sanction := .suspended, erased := false }

/-- **BIH-2216.** Suspended sentence for a bribe: the canton's law has the minister take the licence away, whatever the sanction; the criminal
code lets no loss of a right follow a suspended sentence. No decision honours both. -/
theorem conflict : GenuineConflict withdrawal noConsequence := by
  refine ⟨witness, ⟨⟨⟨by decide, rfl, by decide⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [withdrawal, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]
  · intro c ⟨h, h'⟩
    exact h' h
  · exact unsettled_of_order_ne (by simp [withdrawal, noConsequence, kz]) (fun h => h) (fun h => h)

/-- Control: after a sentence to prison čl. 117 st. 2 is silent, and nothing collides. -/
theorem no_collision_after_prison (s : Case) (m : Nat) (h : s.sanction = .prison m) :
    ¬ GenuineConflictAt withdrawal noConsequence s := by
  intro ⟨⟨_, ⟨⟨_, h'⟩, _⟩, _⟩, _⟩
  rw [h] at h'
  exact h'

/-- Control, the reading not taken: if taking the licence away were no legal consequence of the conviction, čl. 117 st. 2 would ask nothing of the minister. -/
theorem no_conflict_if_not_a_consequence :
    ¬ GenuineConflict withdrawal { noConsequence with deontic := .duty fun _ _ => True } :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h .withdraws ⟨rfl, trivial⟩

end BihLaw.Findings.Bih2216CrossCheck
