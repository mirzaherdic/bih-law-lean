import BihLaw.Defeasible

/-!
# BIH-1909 (rejected): later entry of the birth abroad of a citizen under the Republic's law: register of the parents' last common residence (FBiH Zakon o matičnim knjigama čl. 54 st. 1 tač. 1) vs of the applicant's residence (state instruction 30/16 čl. 3 st. 1, 4 st. 1)

Formalized in MH-1393. FBiH Zakon o matičnim knjigama ("ZMK", Službene novine Federacije BiH 37/12, 80/14), FBiH Zakon o državljanstvu Federacije BiH ("ZDF", 34/16),
state instruction 30/16.

* ZMK čl. 54 st. 1 tač. 1: a birth abroad of a citizen of BiH is entered in the register of 'posljednje zajedničko prebivalište roditelja djeteta u Federaciji'.
* Instruction čl. 3 st. 1: the application goes to the authority 'prema prebivalištu, odnosno boravištu podnosioca zahtjeva'; čl. 4 st. 1: that authority decides and 'isti
  vrši u matičnu knjigu'. Its persons became citizens under the law of the Republic, which ended on 1. 1. 1998 (state citizenship law čl. 46; the date: ZDF čl. 47 st. 2).

**Why it is rejected: a later and special law of the Federation takes these persons out of čl. 54.** The candidate did not compare the Federation's citizenship law.

* ZDF čl. 30 st. 5: the municipal registry service decides the applications 'koji se odnose na naknadni upis državljanstva Bosne i Hercegovine u matičnu knjigu rođenih za lica rođena
  prije 1.1.1998. godine', and this 'vrši se u skladu sa' the Republic's citizenship law and the state 'Uputstvom o naknadnom upisu u matičnu knjigu rođenih' (27/00 and
  57/09, the instruction that 30/16 replaced, čl. 8).
* St. 6 tač. a: the service is competent 'prema mjestu prebivališta podnosioca zahtjeva'; tač. b: for an applicant who never lived in the Federation, by the parents' last
  residence. St. 7: st. 6 applies 'ako propisom nadležnog organa Bosne i Hercegovine nije drugačije određeno'.
* St. 9 sends only the applications of st. 3 to ZMK čl. 54, and says nothing of the kind for st. 5.

So for these persons the Federation's law names the same register as the instruction, or gives way to it. The bylaws agree: the FBiH citizenship rulebook (85/16) čl. 56 has the
entry decided and made as 30/16 says, and the FBiH instruction on the registers (tač. 41 st. 3) knows a 'naknadnom upisu u matičnu knjigu rođenih uz konstataciju
činjenice državljanstva BiH po Uputstvu'. ZDF čl. 30 is an exception to ZMK čl. 54 here, and nothing collides (`not_genuine`); it asks for what the instruction asks (`agree`).

**The reading not taken.** ZDF čl. 30 st. 5 names the entry of citizenship, not of the birth. If the birth had first to be entered under čl. 54, the clash would
remain (`conflict_if_birth_left_to_registers_law`). It is not taken: citizenship is entered in the entry of the birth, so tač. a, which sends persons in no register of
the Federation (for the others see tač. c) to the municipality where they live, has that municipality make the entry; and the instruction st. 5 refers to governs the
later entry in the register of births as such.
-/

namespace BihLaw.Findings.Bih1909

open BihLaw

/-- A citizen of BiH born abroad, in no register in BiH, who lives in the Federation and whose parents had their last common residence there. Municipalities are numbers. -/
structure Person where
  /-- born before 1. 1. 1998, a citizen under the Republic's law -/
  underRepublicLaw : Bool
  /-- the municipality of the applicant's residence -/
  livesIn : Nat
  /-- the municipality of the parents' last common residence -/
  parentsLast : Nat
  deriving Repr

def registersLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 54 st. 1 tač. 1" }

def fbihCitizenshipLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := "čl. 30 st. 5, 6 tač. a" }

def instruction : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o naknadnom upisu činjenice rođenja i činjenice državljanstva u matične knjige lica koja su državljanstvo Bosne i Hercegovine stekla po propisima Republike Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 30/16", article := "čl. 4 st. 1" }

/-- ZMK čl. 54 st. 1 tač. 1 (quoted above) with the exceptions `es`. The conduct is the municipality whose register gets the entry. -/
def parentsRegister (es : List (Exception Person)) : Norm Person Nat :=
  { source := registersLaw
    enacted := 20120511
    scope := fun _ => True
    exceptions := es
    deontic := .duty fun p m => m = p.parentsLast }

/-- ZDF čl. 30 st. 5 and 6 tač. a (quoted above). -/
def applicantsRegister : Norm Person Nat :=
  { source := fbihCitizenshipLaw
    enacted := 20160505
    scope := fun p => p.underRepublicLaw = true
    deontic := .duty fun p m => m = p.livesIn }

/-- Instruction čl. 3 st. 1 and 4 st. 1 (quoted above). -/
def instructionRegister : Norm Person Nat :=
  { source := instruction
    enacted := 20160504
    scope := fun p => p.underRepublicLaw = true
    deontic := .duty fun p m => m = p.livesIn }

/-- ZDF čl. 30 st. 5 to 7 take the persons born before 1. 1. 1998 out of ZMK čl. 54. -/
def ownRule : Exception Person :=
  { source := fbihCitizenshipLaw, holds := fun p => p.underRepublicLaw = true }

/-- **The rejection**: where the instruction governs, čl. 54 does not. -/
theorem not_genuine : ¬ GenuineConflict (parentsRegister [ownRule]) instructionRegister :=
  fun ⟨_, hc, _⟩ => hc.1.2 ownRule (List.mem_singleton.2 rfl) hc.2.1.1

/-- The Federation's special rule and the instruction ask for the same register. -/
theorem agree (p : Person) : ¬ Collide applicantsRegister instructionRegister p :=
  fun hc => hc.2.2 p.livesIn ⟨rfl, rfl⟩

/-- Why it is an exception: within the Federation the later and narrower law prevails over čl. 54 where they collide. -/
theorem special_law_prevails : Settled applicantsRegister (parentsRegister []) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ⟨false, 1, 2⟩ trivial) (fun h => Bool.noConfusion h)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h

/-- The reading not taken: the birth stays under čl. 54. Lives in Sarajevo (1), parents last in Zenica (2). -/
theorem conflict_if_birth_left_to_registers_law : GenuineConflict (parentsRegister []) instructionRegister := by
  refine ⟨⟨true, 1, 2⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [parentsRegister, instructionRegister, registersLaw, instruction]) (fun h => h) (fun h => h)⟩
  intro m ⟨h1, h2⟩
  have h1' : m = 2 := h1
  have h2' : m = 1 := h2
  omega

end BihLaw.Findings.Bih1909
