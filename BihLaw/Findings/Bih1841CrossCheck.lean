import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1841, cross-check (MH-1701)

Second formalization, written without reading `BihLaw.Findings.Bih1841` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1701 and the text in `corpus/` of the FBiH Uputstvo o načinu vođenja
matičnih knjiga (51/13, 55/13, 82/13, 6/15, "the instruction") and the Zakon o matičnim knjigama (37/12, 80/14, "ZMK").

**A stillborn child is a child whose birth is entered under čl. 13.** Čl. 13 st. 1 enters the birth "na osnovu prijave rođenja
djeteta iz člana 15.", and čl. 15 st. 1 has the health institution report "rođenje djeteta u zdravstvenoj ustanovi (živo ili
mrtvo)"; čl. 14 st. 2 also speaks of the birth of a stillborn child. The law gives such a child no other place of entry.

**The place was changed on purpose.** Until the 2014 law births were entered where the child was born; čl. 77a speaks of
"promjene mjesne nadležnosti za vođenje matičnih knjiga rođenih (član 13.)". The instruction follows it for all other children
(tač. 72 st. 2: "čija se nadležnost utvrđuje prema članu 13."). Čl. 13 st. 4, which has the place of birth written as a datum in
the register, does not decide which register.
-/

namespace BihLaw.Findings.Bih1841CrossCheck

open BihLaw

/-- A municipality or city of the Federation, by number. -/
abbrev Municipality := Nat

/-- What happened to the child. -/
inductive Fate where
  | stillborn
  /-- born alive, died while still in the health institution (maternity ward) -/
  | diedInMaternityWard
  | lives
  deriving DecidableEq, Repr

/-- The birth of a child in the Federation. -/
structure Birth where
  fate : Fate
  birthplace : Municipality
  /-- where the mother has her registered residence in the Federation; `none` if she has none -/
  motherResidence : Option Municipality
  /-- child of foreigners or refugees, for whom čl. 13 st. 3 has its own order of places -/
  foreignParents : Bool
  /-- a found child of unknown parents, entered where it was found (čl. 18 st. 1) -/
  parentsUnknown : Bool
  deriving DecidableEq, Repr

def instruction : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uputstvo o načinu vođenja matičnih knjiga"
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
    article := "tač. 78 st. 2" }

def registersLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Instruction tač. 78 st. 2: "Za dijete iz stava 1. ove tačke [mrtvo rođeno], kao i novorođeno dijete koje umre dok se nalazi
u zdravstvenoj ustanovi (porodilištu), upis u matičnu knjigu rođenih i matičnu knjigu umrlih tog djeteta vrši matična služba
općine i grada prema mjestu u kojem je dijete rođeno." The conduct is the municipality whose service enters the birth. -/
def atBirthplace : Norm Birth Municipality :=
  { source := instruction
    scope := fun b => b.fate = .stillborn ∨ b.fate = .diedInMaternityWard
    deontic := .duty fun b c => c = b.birthplace }

/-- ZMK čl. 13 st. 3: children of foreigners and refugees are entered by registered residence, then temporary residence, then
place of birth. -/
def foreigners : Exception Birth :=
  { source := registersLaw "čl. 13 st. 3", holds := fun b => b.foreignParents = true }

/-- ZMK čl. 18 st. 1: "Dijete čiji su roditelji nepoznati upisuje se u matičnu knjigu rođenih koja se vodi za mjesto gdje je
dijete nađeno." -/
def foundChild : Exception Birth :=
  { source := registersLaw "čl. 18 st. 1", holds := fun b => b.parentsUnknown = true }

/-- ZMK čl. 13 st. 1: "Upis rođenja djeteta u matičnu knjigu rođenih obavlja matičar službe za matične knjige općine i grada u
kojoj majka djeteta ima prijavljeno prebivalište, a ako nema prijavljeno prebivalište, upis se obavlja u matičnoj službi općine
i grada u kojima je dijete rođeno". Any birth: the paragraph has no condition on whether the child lives. -/
def atMothersResidence : Norm Birth Municipality :=
  { source := registersLaw "čl. 13 st. 1"
    scope := fun _ => True
    exceptions := [foreigners, foundChild]
    deontic := .duty fun b c => c = b.motherResidence.getD b.birthplace }

/-- The two part exactly when the mother's registered residence is in another municipality than the place of birth. -/
theorem conflict_at {b : Birth} {m : Municipality} (hf : b.fate = .stillborn ∨ b.fate = .diedInMaternityWard)
    (hm : b.motherResidence = some m) (hne : m ≠ b.birthplace) (hs : b.foreignParents = false)
    (hu : b.parentsUnknown = false) : GenuineConflictAt atBirthplace atMothersResidence b := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hf,
    ⟨trivial, by simp [atMothersResidence, foreigners, foundChild, hs, hu]⟩, fun c hc => hne ?_⟩,
    unsettled_of_rank_ne (by simp [atBirthplace, atMothersResidence, instruction, registersLaw]) id id⟩
  have h1 : c = b.birthplace := hc.1
  have h2 : c = b.motherResidence.getD b.birthplace := hc.2
  rw [hm] at h2
  exact h2.symm.trans h1

/-- A mother with registered residence in Visoko (2) gives birth to a stillborn child in the clinic in Zenica (1). -/
def witness : Birth :=
  { fate := .stillborn, birthplace := 1, motherResidence := some 2, foreignParents := false, parentsUnknown := false }

/-- **The conflict.** The instruction has the birth entered in Zenica, where the child was born; the law it was issued under has
it entered in Visoko, where the mother has her registered residence. -/
theorem conflict : GenuineConflict atBirthplace atMothersResidence :=
  ⟨witness, conflict_at (Or.inl rfl) rfl (by decide) rfl rfl⟩

/-- The other half of the claim: a child born alive who dies in the maternity ward. -/
theorem conflict_died_in_ward : GenuineConflictAt atBirthplace atMothersResidence { witness with fate := .diedInMaternityWard } :=
  conflict_at (Or.inr rfl) rfl (by decide) rfl rfl

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior atMothersResidence atBirthplace :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: for a mother without a registered residence both rules name the place of birth. -/
theorem no_collision_without_residence {b : Birth} (h : b.motherResidence = none) :
    ¬ Collide atBirthplace atMothersResidence b :=
  fun hc => hc.2.2 b.birthplace ⟨rfl, by simp [h]⟩

end BihLaw.Findings.Bih1841CrossCheck
