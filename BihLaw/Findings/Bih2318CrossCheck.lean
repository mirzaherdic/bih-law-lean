import BihLaw.Defeasible

/-!
# BIH-2318, cross-check (MH-2152)

Second formalization, written without reading `BihLaw.Findings.Bih2318` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2152 and the text in `corpus/`.

**The law** (Zakon o državljanstvu BiH). Čl. 11 st. 1: "Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo
BiH ima pravo da dobije državljanstvo BiH naturalizacijom ako ono ima odobren privremeni ili stalni boravak na teritoriji Bosne
i Hercegovine." St. 2: a parent who is a citizen may apply in the child's name; a child over 14 must consent.

**The rulebook** (7/14). Čl. 3 st. 1: a foreigner with a foreign citizenship who applied under "čl. 9., 10., 11., 12. stav 2. i
12a. Zakona" may be given, at their request, a guarantee that they will acquire citizenship if they renounce the foreign one or
it ends otherwise. St. 2: the application holds two requests, for citizenship and for the guarantee or for release from it.
Čl. 2 st. 3: "Ako stranac iz člana 2. stav 1. Pravilnika ne dostavi dokaz o prestanku stranog državljanstva u roku važenja
garancije postupak se obustavlja, osim u slučaju iz člana 5. stav 2. Pravilnika." Čl. 2 st. 1 names no foreigner; the one meant
is that of čl. 3 st. 1. Čl. 4 st. 1: the guarantee is valid for two years.

**Does the law ask the child to give up the foreign citizenship?** Čl. 9 st. 1 tač. f and čl. 10 tač. b do so of others; čl. 11
does not. 'Naturalizacijom' does not bring in čl. 9 st. 1, whose tač. a asks for 18 years of age; and where a child stays under
part of čl. 9, čl. 12 st. 2 says so. Čl. 16 speaks of the cases 'gdje ovaj zakon propisuje gubitak ranijeg državljanstva', so not of all.
Čl. 4 lets citizens hold another citizenship only under a bilateral treaty. It is no condition of čl. 11 and gives no ground
to refuse or stop an application; were it one, čl. 9 tač. f and čl. 10 tač. b would be idle. `no_conflict_if_art4_limits`
shows what the other reading gives. Čl. 49 has the ministry specify the guarantee for čl. 9, 10, 12 and 14, not for čl. 11.
-/

namespace BihLaw.Findings.Bih2318CrossCheck

open BihLaw

/-- A child for whom citizenship is sought under čl. 11, when the procedure has to be ended. -/
structure Child where
  age : Nat
  /-- a parent has acquired the citizenship of BiH -/
  parentAcquired : Bool
  /-- the parent, a citizen, has applied in the child's name (čl. 11 st. 2) -/
  applied : Bool
  /-- the child consents (needed over 14, čl. 11 st. 2) -/
  consents : Bool
  /-- temporary or permanent residence in BiH is approved -/
  residence : Bool
  /-- the child has a foreign citizenship -/
  foreignCitizenship : Bool
  /-- BiH has a treaty on dual citizenship with that country -/
  dualTreaty : Bool
  /-- a guarantee was issued (rulebook čl. 3 st. 1) -/
  guaranteeIssued : Bool
  /-- its two years have passed (rulebook čl. 4 st. 1) -/
  guaranteeExpired : Bool
  /-- proof that the foreign citizenship ended was delivered in that time -/
  proofDelivered : Bool
  /-- the ministry has released the child from the guarantee (rulebook čl. 5 st. 2 and 3) -/
  released : Bool
  /-- the authority has found one of the grounds of čl. 9 st. 2 (security, public order, the interests of BiH) -/
  refusedUnderArt9 : Bool
  deriving DecidableEq, Repr

/-- How the authority ends the procedure. -/
inductive Decision where
  | grant
  | discontinue
  | refuse
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 7/14"
    article }

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- What makes a child an applicant under čl. 11: under 18, a parent who acquired citizenship, the application, the consent. -/
def applicant (c : Child) : Prop :=
  c.age < 18 ∧ c.parentAcquired = true ∧ c.applied = true ∧ (14 < c.age → c.consents = true)

/-- Rulebook čl. 5 st. 1: a foreigner from a country with a treaty on dual citizenship needs no guarantee. -/
def treatyException : Exception Child := ⟨rulebook "čl. 5 st. 1", fun c => c.dualTreaty = true⟩

/-- Rulebook čl. 2 st. 3, 'osim u slučaju iz člana 5. stav 2.': renunciation not allowed or not reasonably to be asked, and
the ministry has released the applicant. -/
def releaseException : Exception Child := ⟨rulebook "čl. 2 st. 3; čl. 5 st. 2", fun c => c.released = true⟩

/-- Rulebook čl. 2 st. 3 with čl. 3 st. 1 and 2: an applicant under čl. 11 with a foreign citizenship, to whom a guarantee was
issued, brought no proof that it ended while the guarantee was valid. The procedure is discontinued. -/
def discontinued : Norm Child Decision where
  source := rulebook "čl. 2 st. 3; čl. 3 st. 1; čl. 3 st. 2"
  enacted := 20140129
  scope c := applicant c ∧ c.foreignCitizenship = true ∧ c.guaranteeIssued = true ∧ c.guaranteeExpired = true ∧
    c.proofDelivered = false
  exceptions := [treatyException, releaseException]
  deontic := .duty fun _ d => d = .discontinue

/-- Čl. 9 st. 2: 'Naturalizacija neće biti odobrena' where security, public order or the interests of BiH stand against it. It
speaks of naturalization in general, so it is applied to čl. 11 too. -/
def securityException : Exception Child := ⟨law "čl. 9 st. 2", fun c => c.refusedUnderArt9 = true⟩

/-- Čl. 11 st. 1 and 2: a child under 18, a parent who acquired citizenship, approved temporary or permanent residence, the
application and the consent. The child has the right to citizenship, so the authority must grant it. -/
def right : Norm Child Decision where
  source := law "čl. 11 st. 1"
  scope c := applicant c ∧ c.residence = true
  exceptions := [securityException]
  deontic := .duty fun _ d => d = .grant

/-- A child of ten with approved temporary residence and a foreign citizenship, from a country without a treaty; the mother
acquired the citizenship of BiH and applied. A guarantee was issued, two years passed, and no proof came that the foreign
citizenship ended. -/
def witness : Child := ⟨10, true, true, false, true, true, false, true, true, false, false, false⟩

/-- For the child of `witness` čl. 2 st. 3 orders the procedure discontinued, and čl. 11 st. 1 gives the right to citizenship,
as residence is the only condition it sets. The procedure cannot be both discontinued and ended by granting citizenship. The
rulebook ranks below the law and neither yields. -/
theorem conflict : GenuineConflict discontinued right := by
  refine ⟨witness, ⟨⟨by simp [discontinued, applicant, witness], ?_⟩, ⟨by simp [right, applicant, witness], ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp [discontinued] at he
    rcases he with rfl | rfl <;> simp [treatyException, releaseException, witness]
  · intro e he
    simp [right] at he
    subst he
    simp [securityException, witness]
  · intro d ⟨h, h'⟩
    exact Decision.noConfusion (Eq.trans (Eq.symm h) h')

/-- The law's norm prevails (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior right discontinued :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Once the foreign citizenship has ended and the proof is in, nothing collides: the clash is the demand itself. -/
theorem no_collision_with_proof {c : Child} (h : c.proofDelivered = true) : ¬ Collide discontinued right c := by
  intro ⟨ha, _, _⟩
  have := ha.1.2.2.2.2
  rw [h] at this
  cases this

/-- Čl. 4 read as a limit on the right of čl. 11: no citizenship while a foreign one without a treaty remains. -/
def art4Exception : Exception Child :=
  ⟨law "čl. 4", fun c => c.foreignCitizenship = true ∧ c.dualTreaty = false ∧ c.proofDelivered = false⟩

/-- Control: on that reading, which čl. 4 does not state, there is no conflict. -/
theorem no_conflict_if_art4_limits :
    ¬ GenuineConflict discontinued { right with exceptions := [securityException, art4Exception] } := by
  intro ⟨c, ⟨ha, hb, _⟩, _⟩
  have ht : c.dualTreaty = false := by
    have := ha.2 treatyException (List.Mem.head _)
    simpa [treatyException] using this
  exact hb.2 art4Exception (List.Mem.tail _ (List.Mem.head _)) ⟨ha.1.2.1, ht, ha.1.2.2.2.2⟩

end BihLaw.Findings.Bih2318CrossCheck
