import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2765: a legal person that hunts without the hunting permit: 10.000–15.000 KM (FBiH Zakon o lovstvu čl. 82 st. 1 tač. 15) vs 5.000–10.000 KM (čl. 83 st. 1 tač. 14)

Formalized in MH-1989. Text: Službene novine Federacije BiH 4/06, 8/10, 81/14; the amounts are of 8/10.
* čl. 82 st. 1: 'Novčanom kaznom u iznosu od 10.000 KM do 15.000 KM kaznit će se za prekršaj pravno lice ako: … 15. postupi protivno odredbama člana 56. st. 1. i 2. i člana 57. stav 1.al. od 1. do 12. i st. 4. i 5.;'
* čl. 83 st. 1: 'Novčanom kaznom u iznosu od 5.000 KM do 10.000 KM kaznit će se za prekršaj pravno lice ako: … 14. ne osigura odobrenje za odstrjel, odnosno lovnu kartu (član 56.);'
* čl. 56 st. 1: 'Lov krupne divljači vrši se na osnovu dozvole za lov, a lov sitne divljači na osnovu lovne karte.' St. 2: 'Strani i domaći lovci turisti love na osnovu dozvole za lov.' St. 3: 'Dozvolu za lov i lovnu kartu izdaje korisnik lovišta.'
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 2 st. 1, 19, 22 st. 4, 24 st. 1.

**How the words are read.**
* 'Odobrenje za odstrjel' in tač. 14 is the 'dozvola za lov' of čl. 56, which the item cites.
* Tač. 15 fines the legal person that hunts contrary to čl. 56 or 57. Tač. 14 fines the one that does not see to the paper for a hunt: its own, or, as user of the ground, one it lets others make.
* The conditions cross. Hunting beyond what the permit allows, or by a means čl. 57 forbids, falls only under tač. 15; the user that lets guests hunt without papers only under tač. 14.
* Where both hold there is one misdemeanour: one hunt without the paper of čl. 56. An inference; `no_collision_if_two` shows the other reading.
* A range allows the court every amount in it and forbids every other; the two share exactly 10.000 KM (`shared_amount`). Mitigation (ZP čl. 19) lowers a minimum, never a ceiling.

**The open doubts.**
* Tač. 14 may speak only to the user as the one who issues the papers, and tač. 15 only to the one who hunts: then nothing collides (`no_collision_if_two_addressees`). For it speaks čl. 84 st. 1 tač. 7, which says 'vrši lov bez lovne karte' of the
  hunter; against it, that tač. 14 does not say 'korisnik lovišta', as tač. 1, 6, 8, 12 and 15 of the same paragraph do.
* If tač. 15 also reaches the user that lets others hunt, and is compared whole, tač. 14 is the narrower rule and its lighter fine prevails (`settled_if_whole_and_user`).
-/

namespace BihLaw.Findings.Bih2765

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

/-- A hunt and a legal person's part in it. -/
structure Hunt where
  /-- The legal person hunts itself, through its people. -/
  hunts : Bool
  /-- It is the user of the ground and lets others hunt there. -/
  letsOthersHunt : Bool
  bigGame : Bool
  /-- The hunters are 'strani i domaći lovci turisti' (čl. 56 st. 2). -/
  tourists : Bool
  permit : Bool
  huntingCard : Bool
  /-- More or other game is hunted than the paper allows. -/
  beyondPaper : Bool
  /-- A breach of čl. 57 st. 1 al. 1 to 12, st. 4 or 5. -/
  breach57 : Bool
  /-- Mitigating circumstances and no graver consequences (ZP čl. 19). -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

/-- The paper čl. 56 st. 1 and 2 ask for is missing: the permit for big game and for tourists, the hunting card for small game. -/
def PaperMissing (s : Hunt) : Prop :=
  ((s.bigGame = true ∨ s.tourists = true) ∧ s.permit = false) ∨
  (s.bigGame = false ∧ s.tourists = false ∧ s.huntingCard = false)

/-- čl. 82 st. 1 tač. 15 (quoted above). Conditions: a legal person hunts; contrary to čl. 56 st. 1 or 2 (no paper, or not on its basis) or to the listed parts of čl. 57. Allowed: 10.000 to 15.000 KM. -/
def heavier : Norm Hunt FineKM :=
  { source := src "čl. 82 st. 1 tač. 15"
    scope := fun s => s.hunts = true ∧ (PaperMissing s ∨ s.beyondPaper = true ∨ s.breach57 = true)
    deontic := .permission fun _ c => 10000 ≤ c ∧ c ≤ 15000 }

/-- A fine of the lighter range: at most 10.000 KM; at least 5.000 KM, or with mitigation (ZP čl. 19) the least statutory fine for a legal person, 500 KM (ZP čl. 22 st. 4). -/
def InLighterRange (s : Hunt) (c : FineKM) : Prop :=
  c ≤ 10000 ∧ (5000 ≤ c ∨ (s.mitigated = true ∧ 500 ≤ c))

/-- čl. 83 st. 1 tač. 14 (quoted above). Conditions: a legal person hunts or, as user, lets others hunt; the paper of čl. 56 is missing. Compliant: a fine of its range. -/
def lighter : Norm Hunt FineKM :=
  { source := src "čl. 83 st. 1 tač. 14"
    scope := fun s => (s.hunts = true ∨ s.letsOthersHunt = true) ∧ PaperMissing s
    deontic := .duty InLighterRange }

/-- A hunting association, itself the user of the ground, has red deer hunted without a permit. -/
def deerHunt : Hunt :=
  { hunts := true, letsOthersHunt := false, bigGame := true, tourists := false, permit := false, huntingCard := true, beyondPaper := false, breach57 := false, mitigated := false }

/-- It lets guests hunt without a permit and does not hunt itself: čl. 83 only. -/
def guests : Hunt := { deerHunt with hunts := false, letsOthersHunt := true, tourists := true }

/-- It has a permit and shoots more than that allows: čl. 82 only. -/
def tooMany : Hunt := { deerHunt with permit := true, beyondPaper := true }

theorem missing : PaperMissing deerHunt := by simp [PaperMissing, deerHunt]

/-- The witness in words: the association above hunts big game contrary to čl. 56 st. 1 and has not secured the permit. Čl. 82 allows a fine of 12.000 KM; čl. 83 forbids every fine above 10.000 KM. Neither item is the narrower, and both
stand in one act without a clause between them. -/
theorem conflict : GenuineConflict heavier lighter :=
  ⟨deerHunt,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl missing⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, missing⟩,
      12000, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := tooMany) (by simp [heavier, tooMany, deerHunt]) (by simp [lighter, PaperMissing, tooMany, deerHunt]))
      (not_moreSpecific_of (t := guests) (by simp [lighter, PaperMissing, guests, deerHunt]) (by simp [heavier, guests, deerHunt]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The case both items share, taken alone on both sides: a legal person hunts without the paper. -/
def heavierAlone : Norm Hunt FineKM := { heavier with scope := fun s => s.hunts = true ∧ PaperMissing s }
def lighterAlone : Norm Hunt FineKM := { lighter with scope := fun s => s.hunts = true ∧ PaperMissing s }

theorem conflict_if_one_by_one : GenuineConflict heavierAlone lighterAlone :=
  ⟨deerHunt,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, missing⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, missing⟩,
      12000, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- tač. 15 whole, if it also reaches the user that lets others hunt. -/
def heavierWithUser : Norm Hunt FineKM :=
  { heavier with scope := fun s => (s.hunts = true ∨ s.letsOthersHunt = true) ∧ (PaperMissing s ∨ s.beyondPaper = true ∨ s.breach57 = true) }

theorem settled_if_whole_and_user : Settled lighter heavierWithUser :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2⟩, tooMany, by simp [heavierWithUser, tooMany, deerHunt], by simp [lighter, PaperMissing, tooMany, deerHunt]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- tač. 14, if it speaks only to the user that issues papers for the hunts of others. -/
def lighterIssuer : Norm Hunt FineKM :=
  { lighter with scope := fun s => s.hunts = false ∧ s.letsOthersHunt = true ∧ PaperMissing s }

theorem no_collision_if_two_addressees (s : Hunt) : ¬ Collide heavier lighterIssuer s := by
  intro ⟨h, h', _⟩
  have a : s.hunts = true := h.1.1
  have b : s.hunts = false := h'.1.1
  rw [a] at b
  cases b

/-- Without mitigation the two ranges share one amount. -/
theorem shared_amount (c : Nat) : ((10000 ≤ c ∧ c ≤ 15000) ∧ (5000 ≤ c ∧ c ≤ 10000)) ↔ c = 10000 := by omega

/-- The fines fixed for each of two misdemeanours (ZP čl. 24 st. 1). -/
structure Fixings where
  underArt82 : FineKM
  underArt83 : FineKM
  deriving Repr, DecidableEq

def heavierIfTwo : Norm Hunt Fixings :=
  { source := heavier.source, scope := heavier.scope, deontic := .duty fun _ f => 10000 ≤ f.underArt82 ∧ f.underArt82 ≤ 15000 }

def lighterIfTwo : Norm Hunt Fixings :=
  { source := lighter.source, scope := lighter.scope, deontic := .duty fun s f => InLighterRange s f.underArt83 }

theorem no_collision_if_two (s : Hunt) : ¬ Collide heavierIfTwo lighterIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨12000, 7000⟩ ⟨⟨by decide, by decide⟩, by decide, Or.inl (by decide)⟩

end BihLaw.Findings.Bih2765
