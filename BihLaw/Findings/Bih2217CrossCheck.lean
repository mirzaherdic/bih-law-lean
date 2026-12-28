import BihLaw.Defeasible

/-!
# BIH-2217, cross-check (MH-1942)

Second formalization, written from the claim and the articles' text only.

Zakon o koncesijama (Službene novine Federacije BiH 40/02, 61/06), čl. 10 st. 4: "Lice koje je pravosnažno osuđeno zbog
krivičnog djela protiv imovine, privrede, ustavnog poretka, zloupotrebe službenog ili druge odgovorne dužnosti ne može
biti imenovano za člana Komisije." Published 21 August 2002, in force on the eighth day (čl. 41). 61/06 did not touch
čl. 10; its čl. 9 st. 4 applies st. 4 to the changing members from the municipal list, who are left out here because that
sentence is later than the criminal code.

Krivični zakon FBiH, in force 1 August 2003 (čl. 421):
* čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna,
  sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."
* čl. 119 st. 2: "Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina
  od dana izdržane, oproštene ili zastarjele kazne, ako za pojedine pravne posljedice nije zakonom propisano kraće
  trajanje."
* čl. 121 st. 1: after the prison sentence convicted persons "mogu sticati sva prava, osim onih koja su im ograničena
  sigurnosnom mjerom ili nastupanjem pravne posljedice osude."
* čl. 14 st. 1: the general part applies "prema učiniteljima svih krivičnih djela propisanih zakonima u Federaciji".

Both are laws of the Federation, so the result turns on *lex specialis* against *lex posterior*, and that on what is
compared. Two comparisons are proved:
* the code's rule compared whole with a bar that is taken for convictions under laws in the Federation only: the bar is
  special and earlier, the code later and general, nothing settles the pair (`conflict`);
* the conditions as the articles write them: the bar also covers convictions under other codes and recent prison
  sentences, the code also covers other functions. The conditions cross, and the later code prevails
  (`settled_as_written`).
No words of either law choose between them.
-/

namespace BihLaw.Findings.Bih2217CrossCheck

/-- What the final judgment imposed (Krivični zakon FBiH čl. 41, 117 st. 2). -/
inductive Sanction where
  | prison
  | longTermPrison
  | fine
  | courtAdmonition
  | suspendedSentence
  | releasedFromPunishment
  deriving DecidableEq

/-- Čl. 117 st. 2: 'novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne'. -/
def Sanction.withoutConsequences : Sanction → Prop
  | .fine | .courtAdmonition | .suspendedSentence | .releasedFromPunishment => True
  | .prison | .longTermPrison => False

/-- The post to be filled; each is a function in a body of authority (čl. 118 st. 2 tač. a). -/
inductive Post where
  | permanentCommissionMember
  | otherFunctionInAuthority
  deriving DecidableEq

/-- A person with a final conviction considered for a post. -/
structure Situation where
  post : Post
  finalConviction : Bool
  /-- The offence is one laid down by a law in the Federation (čl. 14 st. 1), committed since 1 August 2003 (čl. 5). -/
  offenceUnderFederationLaw : Bool
  /-- An offence against property, the economy or the constitutional order, or abuse of office or other responsible duty. -/
  listedOffence : Bool
  sanction : Sanction
  /-- The punishment has been served, remitted or is time-barred. -/
  punishmentEnded : Bool
  /-- Full years since then (0 when it has not ended). -/
  yearsSinceEnd : Nat
  /-- The conviction has been erased; the person then counts as not convicted (čl. 125 st. 7). -/
  erased : Bool
  /-- A security measure still limits the person's rights (čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- Every other condition for the post is met. -/
  otherConditionsMet : Bool

/-- What the appointing body does with the candidate. -/
inductive Act where
  | appoint
  | passOver
  deriving DecidableEq

/-- The code leaves no consequence of the conviction in being: it never arose (čl. 117 st. 2), or its longest time has
run out (čl. 119 st. 2). -/
def NoConsequenceLeft (s : Situation) : Prop :=
  s.sanction.withoutConsequences ∨ (s.punishmentEnded = true ∧ 10 < s.yearsSinceEnd)

def barSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o koncesijama"
  gazette := "Službene novine Federacije BiH 40/02, 61/06"
  article := "čl. 10 st. 4"

def codeSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := "čl. 117 st. 2, čl. 119 st. 2, čl. 121 st. 1"

/-- The bar as written: a final conviction, by whatever court and code, for a listed offence, with no limit of sanction or
time. An erased conviction is left out (čl. 125 st. 7). -/
def bar : Norm Situation Act where
  source := barSource
  enacted := 20020829
  scope := fun s => s.post = .permanentCommissionMember ∧ s.finalConviction = true ∧ s.listedOffence = true ∧
    s.erased = false
  deontic := .duty fun _ c => c ≠ .appoint

/-- The bar taken for convictions under laws in the Federation only, the ones the code's general part governs. -/
def barFederationConvictions : Norm Situation Act :=
  { bar with scope := fun s => bar.scope s ∧ s.offenceUnderFederationLaw = true }

/-- The code's rule compared whole: it governs what follows from every conviction for an offence under a law in the
Federation, and allows the appointment once no consequence is left, no security measure stands in the way and every other
condition is met. -/
def code : Norm Situation Act where
  source := codeSource
  enacted := 20030801
  scope := fun s => s.finalConviction = true ∧ s.offenceUnderFederationLaw = true
  deontic := .permission fun s c => c = .appoint ∧ NoConsequenceLeft s ∧ s.securityMeasure = false ∧
    s.otherConditionsMet = true

/-- The code's rule with its conditions where the articles put them: the kind of sanction (čl. 117 st. 2, 'kad je …
izrečena') and the end of the ten years are conditions. -/
def codeAsWritten : Norm Situation Act where
  source := codeSource
  enacted := 20030801
  scope := fun s => s.finalConviction = true ∧ s.offenceUnderFederationLaw = true ∧ NoConsequenceLeft s ∧
    s.securityMeasure = false ∧ s.otherConditionsMet = true
  deontic := .permission fun _ c => c = .appoint

/-- Six years of prison for abuse of office under the Federation's code, served twelve years ago. Such a conviction is
erased only after fifteen years (čl. 125 st. 1 tač. f), so the ten years run out first. -/
def witness : Situation where
  post := .permanentCommissionMember
  finalConviction := true
  offenceUnderFederationLaw := true
  listedOffence := true
  sanction := .prison
  punishmentEnded := true
  yearsSinceEnd := 12
  erased := false
  securityMeasure := false
  otherConditionsMet := true

/-- The same person with a suspended sentence, not yet erased. -/
def suspendedWitness : Situation :=
  { witness with sanction := .suspendedSentence, punishmentEnded := false, yearsSinceEnd := 0 }

theorem bar_specialis : PrevailsBy .specialis barFederationConvictions code := by
  refine ⟨rfl, rfl, fun t h => ⟨h.1.2.1, h.2⟩, { witness with post := .otherFunctionInAuthority }, ⟨rfl, rfl⟩, ?_⟩
  intro h
  exact absurd h.1.1 (by decide)

theorem code_posterior : PrevailsBy .posterior code barFederationConvictions := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [code, barFederationConvictions, bar, codeSource, barSource]

theorem unsettled : ¬ Settled code barFederationConvictions ∧ ¬ Settled barFederationConvictions code :=
  (unsettled_specialis_posterior bar_specialis code_posterior).symm

/-- **The conflict, on the first comparison.** The witness was convicted of abuse of office, served six years and has been
free for twelve: the concession law forbids the appointment, the code lets the person acquire every right again. The
earlier law is the narrower one and the later law the general one. -/
theorem conflict : GenuineConflict code barFederationConvictions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, rfl⟩,
      .appoint, ⟨rfl, Or.inr ⟨rfl, by decide⟩, rfl, rfl⟩, fun h => h rfl⟩,
    unsettled⟩

/-- The same comparison after a suspended sentence (čl. 117 st. 2). -/
theorem conflict_after_suspended_sentence : GenuineConflictAt code barFederationConvictions suspendedWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, rfl⟩,
      .appoint, ⟨rfl, Or.inl trivial, rfl, rfl⟩, fun h => h rfl⟩,
    unsettled⟩

/-! ## The other comparison -/

/-- The bar as written is not narrower than the code's rule: it covers a conviction under another code. -/
theorem bar_not_specialis : ¬ MoreSpecific bar codeAsWritten :=
  not_moreSpecific_of (t := { witness with offenceUnderFederationLaw := false }) ⟨rfl, rfl, rfl, rfl⟩
    (fun h => absurd h.2.1 (by decide))

/-- **As the articles write their conditions, the later code prevails** and the pair is no defect. -/
theorem settled_as_written : Settled codeAsWritten bar := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, ?_, ?_, ?_⟩, ?_⟩
  · simp [codeAsWritten, bar, codeSource, barSource]
  · simp [bar]
  · simp [codeAsWritten, bar]
  · intro β hp
    cases β with
    | specialis => exact bar_not_specialis hp.2.2
    | posterior =>
      have h := hp.2.2.2.2
      simp [codeAsWritten, bar] at h
    | superior =>
      rcases hp.1 with h | h | h
      · exact absurd h.2 (by decide)
      · exact absurd h.1 (by decide)
      · exact h
    | express =>
      cases hp with
      | inl h => exact h
      | inr h => exact h.1

/-- The scope that decides is that of the bar: written for all codes, it is not narrower than the whole rule either. -/
theorem bar_not_specialis_whole : ¬ MoreSpecific bar code :=
  not_moreSpecific_of (t := { witness with offenceUnderFederationLaw := false }) ⟨rfl, rfl, rfl, rfl⟩
    (fun h => absurd h.2 (by decide))

/-- Within ten years of a prison sentence nothing collides on either comparison. -/
theorem no_collision_within_ten_years {s : Situation} (hp : s.sanction = .prison) (hy : s.yearsSinceEnd ≤ 10) :
    ¬ Collide code barFederationConvictions s := by
  intro ⟨_, _, _, ⟨_, h, _⟩, _⟩
  rcases h with h | h
  · rw [hp] at h; exact h
  · exact Nat.not_lt.2 hy h.2

end BihLaw.Findings.Bih2217CrossCheck
