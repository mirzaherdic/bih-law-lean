import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3160 (rejected): a judge or prosecutor of the state level on the management board of an association without budget money: allowed (state Zakon o sprečavanju sukoba interesa čl. 11 st. 2) vs forbidden (Zakon o VSTV čl. 82 st. 4)

Formalized in MH-2178.

**The law**
* Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine (18/24, in force 23. 3. 2024), čl. 11 st. 1: the office-holder 'ne može obavljati dužnost ovlaštenog lica u udruženju i fondaciji …, a koji se finansiraju iz budžeta …, u iznosu većem od 20.000 KM
  godišnje' (70.000 KM in sport). St. 2: 'Izuzetno od stava (1) ovog člana, nosilac javne funkcije može obavljati izvršnu funkciju u udruženju i fondaciji, koje se ne finansiraju iz budžeta bilo kojeg nivoa vlasti u Bosni i Hercegovini.'
  Čl. 5 st. 3: the office-holder 'poštuje zakonske i druge propise kojima se uređuju prava, obaveze i odgovornosti u obavljanju javne funkcije'.
* Zakon o Visokom sudskom i tužilačkom vijeću (25/04 to 50/24), čl. 82 as written by 63/23 (in force 23. 9. 2023), st. 4: 'Sudija ili tužilac ne smije biti advokat ili notar niti smije biti član upravnog ili nadzornog odbora javnog ili privatnog preduzeća ili drugih pravnih lica ili
  preduzetništva. Izuzetno, sudija ili tužilac može biti član organa upravljanja institucije nadležne za obuku u pravosuđu.' Čl. 4 st. 5 extends 'sudija' and 'tužilac' to the members of the Council.

**Whom the law on conflict of interest covers**: as in BIH-3159, on its words also the judges and prosecutors of the state level; if they are outside, nothing collides (`no_collision_if_outside`).

**Why it is rejected.** St. 2 opens with 'Izuzetno od stava (1) ovog člana': it lifts the ban of its own article and gives no right against the bans of other laws, which čl. 5 st. 3 leaves standing. A judge who stays off the board keeps both laws
(`no_collision`, `not_genuine`). An inference: 'može obavljati' could be read as a right of its own, since an association without budget money is outside st. 1 anyway.

**If st. 2 were such a right**, the conditions cross (a judge of an entity court or the board of a company are under čl. 82 only, a minister under čl. 11 only), so the later law prevails and the pair is settled too (`settled_if_right_of_its_own`). A genuine conflict needs čl. 82 cut
down to the cases both laws share (`genuine_if_common_cases_alone`). Whether an 'izvršna funkcija' includes a seat on the board, and whether 'druga pravna lica' includes associations, is taken as the finding has it; a no would also remove the collision.
-/

namespace BihLaw.Findings.Bih3160

inductive Role where
  /-- an elected or appointed person of the state level outside the judiciary -/
  | minister
  /-- judge of the Court of BiH or prosecutor of the Prosecutor's Office of BiH -/
  | stateJudge
  | entityJudge
  deriving Repr, DecidableEq

inductive Body where
  | company
  | association
  | sportsAssociation
  /-- the institution for judicial training (čl. 82 st. 4, second sentence) -/
  | trainingInstitution
  deriving Repr, DecidableEq

/-- A seat on the management board of a legal person. -/
structure Seat where
  role : Role
  body : Body
  /-- KM a year from any budget -/
  budget : Nat
  deriving Repr

inductive Act where
  | sit
  | decline
  deriving Repr, DecidableEq

def zssi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

def vstv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- 'Nosilac javne funkcije', čl. 4 tač. a and m, on the words. -/
def Holder (s : Seat) : Prop := s.role ≠ .entityJudge

/-- The cases of čl. 11 st. 2: an association or foundation without budget money. -/
def Unfunded (s : Seat) : Prop := (s.body = .association ∨ s.body = .sportsAssociation) ∧ s.budget = 0

/-- čl. 11 st. 2 as what it calls itself: an exception of st. 1. -/
def unfunded : Exception Seat := { source := zssi "čl. 11 st. 2", holds := Unfunded }

/-- čl. 11 (st. 1, with st. 2 as its exception). Conditions: an office-holder; an association above 20.000 KM of budget money a year, in sport above 70.000 KM. Compliant: not to take the office. -/
def associations : Norm Seat Act :=
  { source := zssi "čl. 11 st. 1"
    enacted := 20240323
    scope := fun s => Holder s ∧ ((s.body = .association ∧ 20000 < s.budget) ∨ (s.body = .sportsAssociation ∧ 70000 < s.budget))
    exceptions := [unfunded]
    deontic := .duty fun _ a => a = .decline }

/-- čl. 82 st. 4, second sentence. -/
def training : Exception Seat := { source := vstv "čl. 82 st. 4", holds := fun s => s.body = .trainingInstitution }

/-- Zakon o VSTV čl. 82 st. 4 (quoted above). Condition: a judge or prosecutor of any level. Compliant: not to sit on the board. -/
def judges : Norm Seat Act :=
  { source := vstv "čl. 82 st. 4"
    enacted := 20230923
    scope := fun s => s.role ≠ .minister
    exceptions := [training]
    deontic := .duty fun _ a => a = .decline }

/-- Both laws can be kept in every case. -/
theorem no_collision (s : Seat) : ¬ Collide associations judges s :=
  fun ⟨_, _, h⟩ => h .decline ⟨rfl, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict associations judges := fun ⟨s, h⟩ => no_collision s h.1

/-- A judge of the Court of BiH on the board of a mountaineering association without budget money. -/
def mountaineers : Seat := { role := .stateJudge, body := .association, budget := 0 }

theorem judges_applies : judges.applies mountaineers := by
  refine ⟨(by decide : Role.stateJudge ≠ .minister), ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Body.noConfusion h

/-! ## St. 2 as a right of its own -/

def ownRight : Norm Seat Act :=
  { source := zssi "čl. 11 st. 2"
    enacted := 20240323
    scope := fun s => Holder s ∧ Unfunded s
    deontic := .permission fun _ a => a = .sit }

theorem ownRight_mountaineers : ownRight.scope mountaineers := ⟨(by decide : Role.stateJudge ≠ .entityJudge), Or.inl rfl, rfl⟩

theorem ownRight_minister : ownRight.scope { mountaineers with role := .minister } := ⟨(by decide : Role.minister ≠ .entityJudge), Or.inl rfl, rfl⟩

theorem collide_if_right_of_its_own : Collide ownRight judges mountaineers :=
  ⟨Norm.applies_of_no_exceptions rfl ownRight_mountaineers, judges_applies, .sit, rfl, fun h => Act.noConfusion h⟩

/-- The board of a company is under čl. 82 only. -/
theorem judges_not_narrower : ¬ MoreSpecific judges ownRight :=
  not_moreSpecific_of (t := { mountaineers with body := .company }) (by decide : Role.stateJudge ≠ .minister)
    fun h => h.2.1.elim (fun h => Body.noConfusion h) fun h => Body.noConfusion h

/-- The conditions cross and 18/24 is the later law. -/
theorem settled_if_right_of_its_own : Settled ownRight judges := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact judges_not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => simp [PrevailsBy, judges, ownRight, vstv, zssi, Rank.Above, StateConstitutionOver] at hp
  | express => exact hp.elim (fun h => h) fun h => h.1

/-- Judges and prosecutors outside the law on conflict of interest. -/
theorem no_collision_if_outside (s : Seat) : ¬ Collide { ownRight with scope := fun s => s.role = .minister ∧ Unfunded s } judges s :=
  fun ⟨h1, h2, _⟩ => h2.1 h1.1.1

/-- The reading not taken: čl. 82 only for the seats both laws reach. Then it is special and earlier. -/
def commonCases : Norm Seat Act := { judges with scope := fun s => judges.scope s ∧ ownRight.scope s }

theorem genuine_if_common_cases_alone : GenuineConflict commonCases ownRight :=
  ⟨mountaineers,
    ⟨⟨⟨judges_applies.1, ownRight_mountaineers⟩, judges_applies.2⟩, Norm.applies_of_no_exceptions rfl ownRight_mountaineers, collide_if_right_of_its_own.2.2⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, { mountaineers with role := .minister }, ownRight_minister, fun h => h.1 rfl⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3160
