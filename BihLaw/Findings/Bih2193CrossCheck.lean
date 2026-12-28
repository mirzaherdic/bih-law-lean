import BihLaw.Defeasible

/-!
# BIH-2193, cross-check (MH-1939)

Zakon o srednjoj školi (Srednjobosanski kanton) čl. 95 against KZ FBiH čl. 121 st. 1, 119 st. 2 and 117 st. 2.

Written from the claim and the articles in `corpus/`, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2193CrossCheck

/-- The posts of čl. 95 st. 1, and every other. -/
inductive Post where
  | teacher
  | professionalAssociate
  | other
  deriving DecidableEq

/-- The sanction the judgment imposed (KZ čl. 117 st. 2, čl. 125 st. 1). -/
inductive Sentence where
  | released
  | warning
  | fine
  | suspended
  | prison (months : Nat)
  | longTerm
  deriving DecidableEq

/-- A convicted person who seeks a post. `years` counts the full years since the punishment was served, forgiven
or barred by limitation (for a suspended sentence since the end of probation, for a release since finality). -/
structure Case where
  post : Post
  finalConviction : Bool
  /-- The offence is laid down by a law in the Federation (KZ čl. 14 st. 1). -/
  federationOffence : Bool
  sentence : Sentence
  punishmentOver : Bool
  years : Nat
  /-- A security measure of the court still limits the right (KZ čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- A new offence, pending proceedings or an unfinished measure stops erasure, or čl. 125 st. 4 excludes it. -/
  erasureStopped : Bool
  /-- The court ordered erasure on request (čl. 125 st. 2). -/
  courtErased : Bool

/-- What is done with the application. -/
inductive Conduct where
  | giveThePost
  | refuse
  deriving DecidableEq

/-- KZ čl. 125 st. 1: the conviction is erased by law after one year (release, suspended sentence), three (fine,
prison up to one year), five (over one to three), ten (over three to five) or fifteen (over five to ten); st. 2: over
ten years only by the court. A judicial warning is not listed; it is never erased here, which no theorem uses. -/
def erased (s : Case) : Prop :=
  s.punishmentOver = true ∧ s.erasureStopped = false ∧
    match s.sentence with
    | .released => 1 ≤ s.years
    | .suspended => 1 ≤ s.years
    | .fine => 3 ≤ s.years
    | .warning => False
    | .prison m =>
        if m ≤ 12 then 3 ≤ s.years else if m ≤ 36 then 5 ≤ s.years
        else if m ≤ 60 then 10 ≤ s.years else if m ≤ 120 then 15 ≤ s.years
        else s.courtErased = true
    | .longTerm => False

def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o srednjoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04, 15/12"
    article }

/-- KZ čl. 125 st. 7: 'Brisanjem osude iz kaznene evidencije … počinitelj krivičnog djela smatra se
neosuđivanim.' It takes the person out of every bar that rests on the conviction. -/
def erasure : Exception Case := { source := kz "čl. 125 st. 1, 2, 7", holds := erased }

/-- KZ čl. 121 st. 1, 'osim onih koja su im ograničena sigurnosnom mjerom'. -/
def measure : Exception Case :=
  { source := kz "čl. 121 st. 1", holds := fun s => s.securityMeasure = true }

/-- KZ čl. 121 st. 1, '… ili nastupanjem pravne posljedice osude', with čl. 119 st. 2: consequences 'koje se sastoje u
zabrani sticanja određenih prava traju najduže deset godina od dana izdržane, oproštene ili zastarjele kazne'. For
those ten years a bar laid down by law may stand; afterwards it limits nothing. -/
def consequence : Exception Case :=
  { source := kz "čl. 119 st. 2, čl. 121 st. 1", holds := fun s => s.years < 10 }

/-- KZ čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
osobe uživaju sva prava … i mogu sticati sva prava', for the offences of čl. 14 st. 1 ('svih krivičnih djela
propisanih zakonima u Federaciji'). The bar at issue is a consequence of čl. 118 st. 2 tač. b (zvanja, pozivi, zanimanja). -/
def rehabilitated : Norm Case Conduct :=
  { source := kz "čl. 121 st. 1, čl. 119 st. 2, čl. 118 st. 2 tač. b"
    scope := fun s => s.finalConviction = true ∧ s.federationOffence = true ∧ s.punishmentOver = true ∧
      ((∃ m, s.sentence = .prison m) ∨ s.sentence = .longTerm)
    exceptions := [measure, consequence]
    deontic := .permission fun _ c => c = .giveThePost }

/-- KZ čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' So the conviction does not keep the
person from the post, unless a security measure does. -/
def noConsequence : Norm Case Conduct :=
  { source := kz "čl. 117 st. 2"
    scope := fun s => s.finalConviction = true ∧ s.federationOffence = true ∧
      (s.sentence = .fine ∨ s.sentence = .warning ∨ s.sentence = .suspended ∨ s.sentence = .released)
    exceptions := [measure]
    deontic := .permission fun _ c => c = .giveThePost }

/-- Čl. 95 st. 2: 'Nedostojnost za obavljanje poziva iz prethodnoga stava ovoga člana u svakom pojedinačnom slučaju procjenjuje upravni odbor škole.' -/
def unworthy : OpenTerm Case :=
  { term := "krivično djelo koje ga čini nedostojnim za obavljanje toga poziva"
    source := cantonal "čl. 95 st. 1, 2"
    decidedBy := "upravni odbor škole, u svakom pojedinačnom slučaju"
    why := "The article names no offences; the school board assesses the unworthiness case by case." }

/-- Čl. 95 st. 1: 'Za nastavnika i stručnog saradnika ne može biti izabrana osoba koja je pravosnažno osuđena za krivično djelo koje ga čini nedostojnim za obavljanje toga poziva.' No end is set. -/
def bar : Norm Case Conduct :=
  { source := cantonal "čl. 95 st. 1"
    scope := fun s => s.post ≠ .other ∧ s.finalConviction = true ∧ unworthy.Holds s
    exceptions := [erasure]
    deontic := .duty fun _ c => c = .refuse }

/-- Six years of prison, served eleven years ago: the ten years of čl. 119 st. 2 are over, the fifteen of čl. 125 st. 1 tač. f are not. The offence is one that is held to make the person unworthy. -/
def witness : Case :=
  { post := .teacher, finalConviction := true, federationOffence := true, sentence := .prison 72
    punishmentOver := true, years := 11, securityMeasure := false, erasureStopped := false, courtErased := false }

/-- The same person fined for the offence, one year after paying the fine (erased only after three). -/
def fined : Case := { witness with sentence := .fine, years := 1 }

/-- **The conflict.** If the body holds the offence to make the person unworthy, the school law bars them still, while the KZ lets them acquire every right again. Laws of two legal orders and no clause that gives way: nothing settles the pair
(`unsettled_of_order_ne`), and the dates are left out because *posterior* does not reach across them. -/
theorem conflict (h : Determined [unworthy] witness) : GenuineConflict rehabilitated bar := by
  refine ⟨witness, ⟨?_, ?_, .giveThePost, rfl, by simp [bar]⟩,
    unsettled_of_order_ne (by simp [rehabilitated, bar, kz, cantonal]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, rfl, Or.inl ⟨72, rfl⟩⟩, ?_⟩
    intro e he
    simp only [rehabilitated, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [measure, consequence, witness]
  · refine ⟨⟨by decide, rfl, h unworthy (List.mem_singleton.2 rfl)⟩, ?_⟩
    intro e he
    simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [erasure, erased, witness]

/-- The second limb of the claim: the bar also follows a fine, from which čl. 117 st. 2 lets no consequence follow. -/
theorem conflict_fine (h : Determined [unworthy] fined) : GenuineConflict noConsequence bar := by
  refine ⟨fined, ⟨?_, ?_, .giveThePost, rfl, by simp [bar]⟩,
    unsettled_of_order_ne (by simp [noConsequence, bar, kz, cantonal]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
    intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [measure, fined, witness]
  · refine ⟨⟨by decide, rfl, h unworthy (List.mem_singleton.2 rfl)⟩, ?_⟩
    intro e he
    simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [erasure, erased, fined, witness]

/-- Control: for the first ten years after prison the bar may stand and nothing collides. -/
theorem no_collision_within_ten_years (s : Case) (h : s.years < 10) :
    ¬ Collide rehabilitated bar s :=
  not_collide_of_defeated_left ⟨consequence, by simp [rehabilitated], h⟩

/-- Control: once the conviction is erased the bar is gone. So prison of at most five years never collides after ten
years, unless erasure is stopped. -/
theorem no_collision_once_erased (s : Case) (h : erased s) : ¬ Collide rehabilitated bar s :=
  not_collide_of_defeated_right ⟨erasure, by simp [bar], h⟩

/-- Control, the reading not taken: if the bar were a requirement of suitability for the post and no 'zabrana
sticanja prava' of čl. 118 st. 2, čl. 121 st. 1 would leave it alone (written as an exception of the permission) and
nothing would collide. -/
theorem no_collision_if_only_suitability (s : Case) :
    ¬ Collide { rehabilitated with
      exceptions := { source := bar.source, holds := bar.scope } :: rehabilitated.exceptions } bar s :=
  fun h => h.1.2 _ (List.mem_cons_self ..) h.2.1.1

end BihLaw.Findings.Bih2193CrossCheck
