import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3321, cross-check (MH-2498): notice of an election rally in Unsko-sanski kanton

Written from the claim and the articles in `corpus/`, before the first module was opened.

State: Izborni zakon Bosne i Hercegovine čl. 7.1b st. 1 tač. b gives parties, coalitions, lists of independent candidates and
independent candidates the right 'organizirati i održavati javne skupove na kojima mogu slobodno iznositi svoje stavove kako bi
stekli podršku birača'; st. 2: 'Za javni skup iz tačke b) prethodnog stava nije potrebno odobrenje nadležnog organa, s tim što je
organizator dužan dvadeset i četiri (24) sata prije održavanja takvog skupa o tome obavijestiti organ nadležan za održavanje javnog
reda i mira.' Čl. 7.4 st. 1 tač. 1 forbids such rallies from 24 hours before the polls open until they close.

Canton: Zakon o slobodi mirnog okupljanja čl. 13 st. 1 (five days), st. 3 (48 hours), čl. 14 (no notice), čl. 31 st. 1 tač. a (the fine).

Modelling choices.
* Situation: a planned gathering, with every fact the two laws ask for. Conduct: not to hold it, or to hold it with notice given
  so many hours before. A gathering held without any notice is `held 0`.
* St. 2 is read with st. 1 as a permission: the subject has the right to hold the rally, and the only thing asked is notice 24 hours
  before ('nije potrebno odobrenje …, s tim što'). On the other reading st. 2 only lays down a minimum of notice, which a longer
  cantonal time respects: `no_collision_if_only_a_minimum`. It leaves the right of st. 1 out, so it is not taken.
* '24 sata prije' and 'najkasnije' are both read as the latest time.
* A late notice is no notice: the police are notified 'kada mu je dostavljeno potpuno i blagovremeno obavještenje' (čl. 13 st. 4), so
  čl. 31 st. 1 tač. a, which fines whoever does not deliver the notice of čl. 13 st. 1, also reaches the organiser who is late. Late
  notice is no ground to ban or stop the gathering (čl. 17, 25); the law forbids holding it so by the fine.
* Whether the organiser had 'naročito opravdani razlozi' (čl. 13 st. 3, defined in čl. 2 tač. f) is a fact of the situation. The
  result does not depend on it (`conflict_either_way`): 24 hours are too late for st. 1 and for st. 3.
* Čl. 15 st. 2 lets the police take a telephone call as notice. It concerns the form, not the time.
* Priority: a law of the state and a law of a canton are of two legal orders. Neither has a clause that gives way to the other (the
  cantonal law names only the Zakon o upravnom postupku as subsidiary, čl. 3), so neither is settled.
-/

namespace BihLaw.Findings.Bih3321CrossCheck

/-- A planned gathering. -/
structure Gathering where
  /-- The organiser is a party, a coalition, a list of independent candidates or an independent candidate (čl. 7.1b st. 1). -/
  electoralSubject : Bool
  /-- A public rally where the organiser presents its views to win the support of voters (čl. 7.1b st. 1 tač. b). -/
  rallyForVoters : Bool
  /-- It falls between 24 hours before the polls open and their closing (čl. 7.4 st. 1). -/
  electionSilence : Bool
  /-- It is held on the territory of the canton (čl. 1, čl. 2 tač. a). -/
  inCanton : Bool
  /-- An intentional and temporary gathering of persons in a public place (čl. 2 tač. a and b). -/
  inPublicPlace : Bool
  /-- It serves to express opinions without violence and convey common messages and views (čl. 2 tač. a). -/
  expressesViews : Bool
  /-- An immediate answer to an event in society (čl. 2 tač. e). -/
  spontaneous : Bool
  /-- It is held indoors ('u zatvorenom prostoru', čl. 14 st. 1 tač. b and c). -/
  indoors : Bool
  /-- The organiser finds more security measures needed (čl. 14, second paragraph). -/
  extraSecurity : Bool
  /-- 'Naročito opravdani razlozi' kept the organiser from giving notice five days before (čl. 13 st. 3, čl. 2 tač. f). -/
  unforeseenReasons : Bool
  deriving Repr

/-- What the organiser does. -/
inductive Conduct where
  | notHeld
  /-- The gathering is held, the police having been notified this many hours before. -/
  | held (noticeHours : Nat)
  deriving DecidableEq, Repr

def electionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

def assemblyLaw (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o slobodi mirnog okupljanja",
    gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article }

/-- Čl. 7.1b st. 1 tač. b with st. 2 (quoted above). Conditions: one of the four kinds of organiser, and a public rally to win the
support of voters. Exception: the silence of čl. 7.4 st. 1 tač. 1 ('održavanje skupova u cilju izborne kampanje'). Allowed: to hold
it when the police were notified at least 24 hours before. -/
def rallyRight : Norm Gathering Conduct :=
  { source := electionLaw "čl. 7.1b st. 1 tač. b, st. 2"
    scope := fun g => g.electoralSubject = true ∧ g.rallyForVoters = true
    exceptions := [{ source := electionLaw "čl. 7.4 st. 1 tač. 1", holds := fun g => g.electionSilence = true }]
    deontic := .permission fun _ c => ∃ h, c = .held h ∧ 24 ≤ h }

/-- The time asked by čl. 13: five days (120 hours), or 48 hours when 'naročito opravdani razlozi' stood in the way. -/
def Timely (g : Gathering) (hours : Nat) : Prop :=
  120 ≤ hours ∨ (g.unforeseenReasons = true ∧ 48 ≤ hours)

/-- Čl. 13 st. 1: 'Organizator mirnog okupljanja dostavlja nadležnom organu obavještenje o održavanju mirnog okupljanja (u daljem tekstu:
obavještenje) najkasnije pet dana prije održavanja mirnog okupljanja.'
St. 3: 'Izuzetno od stava (1) ovog člana obavještenje se dostavlja najkasnije 48 sati prije održavanja mirnog okupljanja kada
organizator mirnog okupljanja iz naročito opravdanih razloga obavještenje nije mogao dostaviti u roku iz stava (1) ovog člana.'
Čl. 31 st. 1 tač. a fines the organiser who 'ne dostavi nadležnom organu obavještenje o održavanju mirnog okupljanja (član 13.
stav (1) ovog Zakona)'.

Conditions: a gathering in the canton, in a public place, to express opinions and convey messages (čl. 2 tač. a). Exceptions of čl. 14:
a spontaneous gathering (st. 1 tač. a), and one held indoors (tač. b and c) unless the organiser finds more security measures needed
(second paragraph). Compliant: not to hold it, or to have given notice in time. -/
def noticeDuty : Norm Gathering Conduct :=
  { source := assemblyLaw "čl. 13 st. 1, st. 3, čl. 31 st. 1 tač. a"
    scope := fun g => g.inCanton = true ∧ g.inPublicPlace = true ∧ g.expressesViews = true
    exceptions := [
      { source := assemblyLaw "čl. 14 st. 1 tač. a", holds := fun g => g.spontaneous = true },
      { source := assemblyLaw "čl. 14 st. 1 tač. b, c, st. 2",
        holds := fun g => g.indoors = true ∧ g.extraSecurity = false }]
    deontic := .duty fun g c => ∀ h, c = .held h → Timely g h }

/-- A party's rally in a town square of the canton in the last weeks of the campaign, with or without unforeseen reasons. -/
def witness (reasons : Bool) : Gathering :=
  { electoralSubject := true, rallyForVoters := true, electionSilence := false, inCanton := true, inPublicPlace := true,
    expressesViews := true, spontaneous := false, indoors := false, extraSecurity := false, unforeseenReasons := reasons }

theorem right_applies (r : Bool) : rallyRight.applies (witness r) := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rallyRight, List.mem_singleton] at he
  subst he
  simp [witness]

theorem duty_applies (r : Bool) : noticeDuty.applies (witness r) := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [noticeDuty, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem collide (r : Bool) : Collide rallyRight noticeDuty (witness r) := by
  refine ⟨right_applies r, duty_applies r, .held 24, ⟨24, rfl, Nat.le_refl _⟩, ?_⟩
  intro h
  rcases h 24 rfl with h | ⟨_, h⟩ <;> omega

theorem unsettled : ¬ Settled rallyRight noticeDuty ∧ ¬ Settled noticeDuty rallyRight :=
  unsettled_of_order_ne (by simp [rallyRight, noticeDuty, electionLaw, assemblyLaw]) (fun h => h) (fun h => h)

/-- The collision is genuine whether or not the organiser had unforeseen reasons. -/
theorem conflict_either_way (r : Bool) : GenuineConflictAt rallyRight noticeDuty (witness r) :=
  ⟨collide r, unsettled⟩

/-- The witness: a certified party notifies the police 24 hours before an outdoor rally in a town of the canton, two weeks before the
elections, and holds it. The Izborni zakon gives it the right to do so without anyone's approval. The rally is also a planned
gathering in a public place to express opinions, so the cantonal law wanted the notice five days before, or 48 hours before
if the reasons could not be foreseen, and fines the party. -/
theorem conflict : GenuineConflict rallyRight noticeDuty :=
  ⟨witness false, conflict_either_way false⟩

/-! ## The reading not taken -/

/-- Čl. 7.1b st. 2 as a minimum of notice only, without the right of st. 1. -/
def minimumOnly : Norm Gathering Conduct :=
  { rallyRight with deontic := .duty fun _ c => ∀ h, c = .held h → 24 ≤ h }

/-- On that reading nothing collides: notice five days before meets both. -/
theorem no_collision_if_only_a_minimum (g : Gathering) : ¬ Collide minimumOnly noticeDuty g := by
  intro ⟨_, _, h⟩
  refine h (.held 120) ⟨?_, ?_⟩
  · intro k hk; cases hk; decide
  · intro k hk; cases hk; exact Or.inl (Nat.le_refl _)

/-- A gathering indoors, for which the organiser needs no more security, is outside the cantonal duty: no collision there. -/
theorem no_collision_indoors (g : Gathering) (hi : g.indoors = true) (hs : g.extraSecurity = false) :
    ¬ Collide rallyRight noticeDuty g :=
  fun h => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ⟨hi, hs⟩

end BihLaw.Findings.Bih3321CrossCheck
